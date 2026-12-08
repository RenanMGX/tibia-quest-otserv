#!/usr/bin/env python3
"""Lightweight RFC 6455 WebSocket-to-TCP proxy for OTClient Web."""

import asyncio
import base64
import hashlib
import os
import socket
import struct

WS_GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"

LISTEN_HOST = os.environ.get("WS_PROXY_HOST", "127.0.0.1")
LISTEN_PORT = int(os.environ.get("WS_PROXY_PORT", "8080"))
TARGET_HOST = os.environ.get("GAME_TCP_HOST", "otserver-game")
LOGIN_PORT = int(os.environ.get("GAME_LOGIN_PORT", "7171"))
WORLD_PORT = int(os.environ.get("GAME_WORLD_PORT", "7172"))
MAX_WS_FRAME_BYTES = 262144  # 256 KB max per frame to isolate one client from blocking others
STREAM_BUFFER_LIMIT = 262144
WRITE_TIMEOUT_SECONDS = 30.0
PING_INTERVAL_SECONDS = 20.0
READ_TIMEOUT_SECONDS = 120.0
MAX_TOTAL_CONNECTIONS = int(os.environ.get("WS_MAX_TOTAL_CONNECTIONS", "500"))
MAX_CONNECTIONS_PER_IP = int(os.environ.get("WS_MAX_CONNECTIONS_PER_IP", "12"))
PORT_MAP = {
    LOGIN_PORT: LOGIN_PORT,
    WORLD_PORT: WORLD_PORT,
    443: WORLD_PORT,
}

_active_total = 0
_active_per_ip: dict[str, int] = {}


def encode_ws_frame(opcode: int, payload: bytes) -> bytes:
    header = bytearray([0x80 | (opcode & 0x0F)])
    length = len(payload)
    if length < 126:
        header.append(length)
    elif length < 65536:
        header.append(126)
        header.extend(struct.pack("!H", length))
    else:
        header.append(127)
        header.extend(struct.pack("!Q", length))
    return bytes(header) + payload


async def read_ws_frame(reader: asyncio.StreamReader) -> tuple[bool, int, bytes] | None:
    try:
        hdr = await reader.readexactly(2)
    except (asyncio.IncompleteReadError, ConnectionError):
        return None

    b1, b2 = hdr[0], hdr[1]
    fin = bool(b1 & 0x80)
    opcode = b1 & 0x0F
    masked = bool(b2 & 0x80)
    length = b2 & 0x7F

    if length == 126:
        length = struct.unpack("!H", await reader.readexactly(2))[0]
    elif length == 127:
        length = struct.unpack("!Q", await reader.readexactly(8))[0]

    if length > MAX_WS_FRAME_BYTES:
        raise ValueError("WebSocket frame exceeds max allowed size")

    mask_key = await reader.readexactly(4) if masked else b""
    raw_payload = await reader.readexactly(length) if length > 0 else b""

    if masked and length > 0:
        repeated_mask = (mask_key * ((length + 3) // 4))[:length]
        payload_bytes = (
            int.from_bytes(raw_payload, "big") ^ int.from_bytes(repeated_mask, "big")
        ).to_bytes(length, "big")
    else:
        payload_bytes = raw_payload

    return fin, opcode, payload_bytes


async def handle_client(ws_reader: asyncio.StreamReader, ws_writer: asyncio.StreamWriter) -> None:
    global _active_total
    tcp_writer: asyncio.StreamWriter | None = None
    client_ip = ""
    counted = False
    try:
        raw_req = await asyncio.wait_for(ws_reader.readuntil(b"\r\n\r\n"), timeout=10.0)
        lines = raw_req.decode("latin1").split("\r\n")
        request_line = lines[0].split()
        if len(request_line) < 2:
            ws_writer.close()
            return

        path = request_line[1].split("?", 1)[0].rstrip("/")
        port_str = path.rsplit("/", 1)[-1]
        if not port_str.isdigit() or int(port_str) not in PORT_MAP:
            ws_writer.write(b"HTTP/1.1 403 Forbidden\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
            ws_writer.close()
            return

        target_port = PORT_MAP[int(port_str)]
        headers = {}
        for line in lines[1:]:
            if ":" in line:
                k, v = line.split(":", 1)
                headers[k.strip().lower()] = v.strip()

        fwd = headers.get("x-forwarded-for", "")
        client_ip = (
            fwd.split(",")[0].strip()
            if fwd
            else headers.get("x-real-ip", "").strip()
        )
        if not client_ip:
            peer = ws_writer.get_extra_info("peername")
            client_ip = peer[0] if peer else "unknown"

        if _active_total >= MAX_TOTAL_CONNECTIONS or _active_per_ip.get(client_ip, 0) >= MAX_CONNECTIONS_PER_IP:
            ws_writer.write(b"HTTP/1.1 429 Too Many Requests\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
            ws_writer.close()
            return

        _active_total += 1
        _active_per_ip[client_ip] = _active_per_ip.get(client_ip, 0) + 1
        counted = True

        ws_key = headers.get("sec-websocket-key")
        if not ws_key:
            ws_writer.write(b"HTTP/1.1 400 Bad Request\r\nConnection: close\r\n\r\n")
            await ws_writer.drain()
            ws_writer.close()
            return

        accept_val = base64.b64encode(
            hashlib.sha1((ws_key + WS_GUID).encode("ascii")).digest()
        ).decode("ascii")

        resp = [
            "HTTP/1.1 101 Switching Protocols",
            "Upgrade: websocket",
            "Connection: Upgrade",
            f"Sec-WebSocket-Accept: {accept_val}",
        ]
        protocols = headers.get("sec-websocket-protocol", "")
        if "binary" in [p.strip().lower() for p in protocols.split(",")]:
            resp.append("Sec-WebSocket-Protocol: binary")
        resp.append("\r\n")

        tcp_reader, tcp_writer = await asyncio.wait_for(
            asyncio.open_connection(TARGET_HOST, target_port, limit=STREAM_BUFFER_LIMIT),
            timeout=10.0,
        )

        for writer in (ws_writer, tcp_writer):
            sock = writer.get_extra_info("socket")
            if sock is not None:
                try:
                    sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
                except OSError:
                    pass

        ws_writer.write("\r\n".join(resp).encode("ascii"))
        await asyncio.wait_for(ws_writer.drain(), timeout=WRITE_TIMEOUT_SECONDS)

        ws_write_lock = asyncio.Lock()

        async def send_ws_frame(opcode: int, payload: bytes) -> None:
            async with ws_write_lock:
                ws_writer.write(encode_ws_frame(opcode, payload))
                await asyncio.wait_for(ws_writer.drain(), timeout=WRITE_TIMEOUT_SECONDS)

        async def ws_to_tcp() -> None:
            frag_buf = bytearray()
            while True:
                frame = await asyncio.wait_for(read_ws_frame(ws_reader), timeout=READ_TIMEOUT_SECONDS)
                if frame is None:
                    break
                fin, opcode, payload = frame
                if opcode == 0x8:  # Close
                    break
                if opcode == 0x9:  # Ping
                    await send_ws_frame(0xA, payload)
                    continue
                if opcode == 0xA:  # Pong
                    continue
                if opcode in (0x1, 0x2):
                    if fin:
                        tcp_writer.write(payload)
                        await asyncio.wait_for(tcp_writer.drain(), timeout=WRITE_TIMEOUT_SECONDS)
                    else:
                        if len(payload) > MAX_WS_FRAME_BYTES:
                            break
                        frag_buf = bytearray(payload)
                elif opcode == 0x0:
                    if len(frag_buf) + len(payload) > MAX_WS_FRAME_BYTES:
                        break
                    frag_buf.extend(payload)
                    if fin:
                        tcp_writer.write(bytes(frag_buf))
                        await asyncio.wait_for(tcp_writer.drain(), timeout=WRITE_TIMEOUT_SECONDS)
                        frag_buf.clear()

        async def tcp_to_ws() -> None:
            while True:
                try:
                    header = await tcp_reader.readexactly(2)
                except (asyncio.IncompleteReadError, ConnectionError):
                    break
                pkt_len = struct.unpack("<H", header)[0]
                if pkt_len == 0:
                    continue
                try:
                    body = await tcp_reader.readexactly(pkt_len)
                except (asyncio.IncompleteReadError, ConnectionError):
                    break
                await send_ws_frame(0x2, header + body)

        async def ws_heartbeat() -> None:
            while True:
                await asyncio.sleep(PING_INTERVAL_SECONDS)
                await send_ws_frame(0x9, b"hb")

        tasks = [
            asyncio.create_task(ws_to_tcp()),
            asyncio.create_task(tcp_to_ws()),
            asyncio.create_task(ws_heartbeat()),
        ]
        _, pending = await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
        for task in pending:
            task.cancel()
        await asyncio.gather(*pending, return_exceptions=True)
    except Exception:
        pass
    finally:
        if counted:
            _active_total = max(0, _active_total - 1)
            rem = _active_per_ip.get(client_ip, 1) - 1
            if rem <= 0:
                _active_per_ip.pop(client_ip, None)
            else:
                _active_per_ip[client_ip] = rem
        if tcp_writer is not None:
            tcp_writer.close()
        ws_writer.close()


async def main() -> None:
    server = await asyncio.start_server(
        handle_client, LISTEN_HOST, LISTEN_PORT, limit=STREAM_BUFFER_LIMIT
    )
    print(f"WebSocket proxy listening on {LISTEN_HOST}:{LISTEN_PORT} -> {TARGET_HOST}:{PORT_MAP}")
    async with server:
        await server.serve_forever()


if __name__ == "__main__":
    asyncio.run(main())

import argparse
import shutil
import zipfile
import re
from pathlib import Path


OFFICIAL_RSA = (
    b"132127743205872284062295099082293384952776326496165507967876361843343953435544"
    b"496682053323833394351797728954155097012103928360786959821132214473291575712138"
    b"800495033169914814069637740318278150290733684032524174782740134357629699062987"
    b"023311132821016569775488792221429527047321331896351555606801473202394175817"
)
OTSERVER_RSA = (
    b"109120132967399429278860960508995541528237502902798129123468757937266291492576"
    b"446330739696001110603907230888610072655818825358503429057592827629436413108566"
    b"029093628212635953836686562675849720620786279431090218017681061521755056710823"
    b"876476444260558147179707119674283982419152118103759076030616683978566631413"
)

LOGIN_HOSTS = (
    b"login01.tibia.com",
    b"login02.tibia.com",
    b"login03.tibia.com",
    b"login04.tibia.com",
    b"tibia01.cipsoft.com",
    b"tibia02.cipsoft.com",
    b"tibia03.cipsoft.com",
    b"tibia04.cipsoft.com",
)
LOGIN_RECORDS_OFFSET = 0x48BD60
LOGIN_RECORD_SIZE = 8
UPDATE_WARNING_CALL_OFFSET = 0xA9683
UPDATE_WARNING_CALL = bytes.fromhex("E878B00300")
UPDATE_WARNING_DISABLED = bytes.fromhex("B800000000")
SOURCE_FILES = ("Tibia.exe", "Tibia.dat", "Tibia.spr", "Tibia.pic")
WINDOWS_RESERVED_NAMES = {
    "CON", "PRN", "AUX", "NUL",
    *(f"COM{i}" for i in range(1, 10)),
    *(f"LPT{i}" for i in range(1, 10)),
}


def replace_once(data: bytearray, original: bytes, replacement: bytes) -> None:
    if data.count(original) != 1:
        raise RuntimeError(
            f"expected exactly one occurrence of {original[:24]!r}, found {data.count(original)}"
        )
    offset = data.find(original)
    data[offset : offset + len(original)] = replacement


def validate_host(host: str) -> bytes:
    if not host:
        raise RuntimeError("GAME_PUBLIC_HOST cannot be empty")
    try:
        encoded = host.encode("ascii")
    except UnicodeEncodeError as exc:
        raise RuntimeError("GAME_PUBLIC_HOST must contain ASCII characters only") from exc
    if len(encoded) > min(map(len, LOGIN_HOSTS)):
        raise RuntimeError(
            f"GAME_PUBLIC_HOST is {len(encoded)} characters; the client supports at most "
            f"{min(map(len, LOGIN_HOSTS))}"
        )
    if any(char.isspace() for char in host) or "\0" in host:
        raise RuntimeError("GAME_PUBLIC_HOST cannot contain whitespace or NUL")
    return encoded


def validate_server_name(name: str) -> str:
    name = name.strip()
    if not name:
        raise RuntimeError("GAME_SERVER_NAME cannot be empty")
    if len(name) > 100:
        raise RuntimeError("GAME_SERVER_NAME is too long")
    if re.search(r'[<>:"/\\|?*\x00-\x1f]', name):
        raise RuntimeError("GAME_SERVER_NAME contains invalid Windows filename characters")
    if name.endswith("."):
        raise RuntimeError("GAME_SERVER_NAME cannot end with a dot")
    stem = name.split(".", 1)[0].upper()
    if stem in WINDOWS_RESERVED_NAMES:
        raise RuntimeError("GAME_SERVER_NAME uses a reserved Windows filename")
    return name


def patch_executable(executable: bytes, host: str, port: int) -> bytes:
    encoded_host = validate_host(host)
    if not 1 <= port <= 65535:
        raise RuntimeError("GAME_LOGIN_PORT must be between 1 and 65535")

    data = bytearray(executable)
    for original in LOGIN_HOSTS:
        replace_once(data, original, encoded_host.ljust(len(original), b"\0"))

    for index in range(len(LOGIN_HOSTS)):
        port_offset = LOGIN_RECORDS_OFFSET + index * LOGIN_RECORD_SIZE + 4
        current_port = int.from_bytes(data[port_offset : port_offset + 2], "little")
        if current_port != 7171:
            raise RuntimeError(
                f"unexpected login port at record {index}: {current_port}, expected 7171"
            )
        data[port_offset : port_offset + 2] = port.to_bytes(2, "little")

    replace_once(data, OFFICIAL_RSA, OTSERVER_RSA)

    if UPDATE_WARNING_CALL_OFFSET is not None:
        warning_call = data[
            UPDATE_WARNING_CALL_OFFSET : UPDATE_WARNING_CALL_OFFSET + len(UPDATE_WARNING_CALL)
        ]
        if warning_call != UPDATE_WARNING_CALL:
            raise RuntimeError(
                f"unexpected update warning signature: {warning_call.hex()}, "
                f"expected {UPDATE_WARNING_CALL.hex()}"
            )
        data[
            UPDATE_WARNING_CALL_OFFSET : UPDATE_WARNING_CALL_OFFSET
            + len(UPDATE_WARNING_DISABLED)
        ] = UPDATE_WARNING_DISABLED

    return bytes(data)


def create_zip(source_dir: Path, executable_name: str, output_file: Path) -> None:
    output_file.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output_file, "w", compression=zipfile.ZIP_STORED) as archive:
        for name in SOURCE_FILES:
            path = source_dir / name
            archive_name = f"{executable_name}.exe" if name == "Tibia.exe" else name
            info = zipfile.ZipInfo(archive_name, date_time=(1980, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_STORED
            info.external_attr = 0o100644 << 16
            archive.writestr(info, path.read_bytes())


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--host", required=True)
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--server-name", required=True)
    args = parser.parse_args()
    server_name = validate_server_name(args.server_name)

    for name in SOURCE_FILES:
        if not (args.source / name).is_file():
            raise RuntimeError(f"missing source client file: {name}")

    args.output.mkdir(parents=True, exist_ok=True)
    for name in SOURCE_FILES:
        shutil.copy2(args.source / name, args.output / name)

    executable_path = args.output / "Tibia.exe"
    executable_path.write_bytes(patch_executable(executable_path.read_bytes(), args.host, args.port))
    create_zip(args.output, server_name, args.output.parent / "client.zip")
    named_zip = args.output.parent / f"{server_name}.zip"
    named_zip.write_bytes((args.output.parent / "client.zip").read_bytes())
    named_executable = args.output / f"{server_name}.exe"
    executable_path.rename(named_executable)
    print(f"Client created as {server_name}.exe for {args.host}:{args.port}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Corrige a corrida de texturas do WebClient direto no otclient.wasm.

O motor (OTClient Redemption) desenha em varias threads. Quando a textura de um
item/criatura nao esta na memoria, ThingType::getTexture chama loadTexture na
hora, sem trava: duas threads carregam a mesma textura, uma libera a que a outra
esta usando e o cliente morre com "RuntimeError: table index is out of bounds".
O coletor (GarbageCollection::thingType) tambem apaga a textura sem conferir se
ela voltou a ser usada desde a varredura.

O repo nao tem o codigo-fonte desse binario, por isso a correcao e feita nele:
  - ThingType ganha uma trava no byte livre 141 (o construtor passa a zera-lo);
  - getTexture, loadTexture assincrono e unload so mexem na textura com a trava;
  - unload confere de novo os 60 s sem uso antes de apagar.

Uso:
  python scripts/patch_webclient_wasm.py           # aplica (nao repete)
  python scripts/patch_webclient_wasm.py --check   # so confere
"""
import hashlib
import sys
from pathlib import Path

WASM = Path(__file__).resolve().parent.parent / "client" / "otclient-web" / "otclient.wasm"
ORIGINAL_SHA256 = "4edbe77777177ef4cda9a9879aa6d0a2fb318fc9f9f4c0d7321b3d01bbe1949d"
PATCHED_SHA256 = "55e3f92282c1bafe1ee0113d536876e9c10dbda40fe30072f3fcd61f0ab0a767"

# Indices no binario original
FIRST_FUNC = 314          # funcoes importadas
F_GET_TEXTURE = 2467      # ThingType::getTexture(ret, this, fase)
F_LOAD_TEXTURE = 6566     # ThingType::loadTexture(this, fase)
F_CONSTRUCTOR = 7348      # ThingType::ThingType()
F_UNLOAD_TASK = 20743     # tarefa do coletor: unload() de cada item da lista
F_ASYNC_TASK = 21234      # tarefa do carregamento assincrono
IMP_FIND_CATCH, IMP_INVOKE_VII, IMP_RESUME, IMP_INVOKE_VIII = 0, 1, 3, 4
G_STACK, G_THREW = 0, 10
CLOCK_ADDR = 1575864      # g_clock em ms (i64 atomico)
LOCK, LAST_USE, TEXTURES, TEXTURE_SIZE = 141, 144, 128, 20
IDLE_MS = 60000


def read_u(buf, pos):
    result = shift = 0
    while True:
        byte = buf[pos]
        pos += 1
        result |= (byte & 0x7F) << shift
        shift += 7
        if byte < 0x80:
            return result, pos


def u(value):
    out = bytearray()
    while True:
        byte = value & 0x7F
        value >>= 7
        if not value:
            out.append(byte)
            return bytes(out)
        out.append(byte | 0x80)


def s(value):
    out = bytearray()
    while True:
        byte = value & 0x7F
        value >>= 7
        if (value == 0 and not byte & 0x40) or (value == -1 and byte & 0x40):
            out.append(byte)
            return bytes(out)
        out.append(byte | 0x80)


def get(i): return b"\x20" + u(i)
def put(i): return b"\x21" + u(i)
def i32(v): return b"\x41" + s(v)
def i64(v): return b"\x42" + s(v)
def call(i): return b"\x10" + u(i)
def load(off): return b"\x28\x02" + u(off)
def store(off): return b"\x36\x02" + u(off)
def gget(i): return b"\x23" + u(i)
def gset(i): return b"\x24" + u(i)


END, ADD, SUB, EQZ, EQ = b"\x0b", b"\x6a", b"\x6b", b"\x45", b"\x46"
BLOCK, LOOP, IF, RETURN, UNREACHABLE = b"\x02\x40", b"\x03\x40", b"\x04\x40", b"\x0f", b"\x00"
def br(d): return b"\x0c" + u(d)
def br_if(d): return b"\x0d" + u(d)


def lock(thing):
    # while (xchg(trava, 1)) dorme ate 50 us
    return (LOOP + get(thing) + i32(1) + b"\xfe\x43\x00" + u(LOCK)
            + IF + get(thing) + get(thing) + load(140) + i64(50000)
            + b"\xfe\x01\x02" + u(140) + b"\x1a" + br(1) + END + END)


def unlock(thing):
    return get(thing) + i32(0) + b"\xfe\x19\x00" + u(LOCK)


def texture(thing, phase):
    return get(thing) + load(TEXTURES) + get(phase) + i32(TEXTURE_SIZE) + b"\x6c" + ADD + load(0)


def guarded(thing, tmp, invoke):
    # chama via invoke_*: se der excecao, solta a trava antes de repassar
    return (gget(G_THREW) + i32(0) + store(0) + invoke
            + gget(G_THREW) + load(0) + put(tmp) + gget(G_THREW) + i32(0) + store(0)
            + unlock(thing)
            + get(tmp) + i32(1) + EQ + IF + call(IMP_FIND_CATCH) + call(IMP_RESUME) + UNREACHABLE + END)


def body(locals_i32, code):
    return u(1) + u(locals_i32) + b"\x7f" + code + END


def replace_once(data, old, new, what):
    if data.count(old) != 1:
        raise SystemExit(f"[ERRO] {what}: esperava 1 ocorrencia, achei {data.count(old)}")
    return data.replace(old, new)


def patch(wasm):
    sections, pos = [], 8
    while pos < len(wasm):
        sid = wasm[pos]
        size, start = read_u(wasm, pos + 1)
        sections.append([sid, wasm[start:start + size]])
        pos = start + size
    sec = {sid: data for sid, data in sections}

    count, p = read_u(sec[3], 0)
    f_orig_get, f_orig_unload, f_locked_load = (FIRST_FUNC + count + i for i in range(3))
    sec[3] = u(count + 3) + sec[3][p:] + u(5) + u(0) + u(2)

    # tabela: +2 posicoes para chamar getTexture/loadTexture originais via invoke_*
    assert sec[4][:3] == b"\x01\x70\x01"
    tmin, p = read_u(sec[4], 3)
    tmax, _ = read_u(sec[4], p)
    assert tmin == tmax
    sec[4] = b"\x01\x70\x01" + u(tmin + 2) + u(tmax + 2)
    assert sec[9][:5] == b"\x01\x00\x41\x01\x0b"
    n_elem, p = read_u(sec[9], 5)
    slot_get, slot_load = 1 + n_elem, 2 + n_elem
    assert slot_get == tmin
    sec[9] = sec[9][:5] + u(n_elem + 2) + sec[9][p:] + u(f_orig_get) + u(F_LOAD_TEXTURE)

    n_code, p = read_u(sec[10], 0)
    assert n_code == count
    bodies = []
    for _ in range(n_code):
        size, p = read_u(sec[10], p)
        bodies.append(sec[10][p:p + size])
        p += size
    at = lambda f: f - FIRST_FUNC

    # construtor: i64.store 133 -> 134 (128..135 ja zerados), passa a zerar o 141
    bodies[at(F_CONSTRUCTOR)] = replace_once(
        bodies[at(F_CONSTRUCTOR)], b"\x37\x00" + u(133), b"\x37\x00" + u(134), "construtor")

    # tarefa assincrona: usa o loadTexture com trava
    bodies[at(F_ASYNC_TASK)] = replace_once(
        bodies[at(F_ASYNC_TASK)], call(F_LOAD_TEXTURE), call(f_locked_load), "tarefa assincrona")

    original_get = bodies[at(F_GET_TEXTURE)]
    original_unload = bodies[at(F_UNLOAD_TASK)]

    # getTexture(ret=0, this=1, fase=2)
    bodies[at(F_GET_TEXTURE)] = body(1, (
        lock(1)
        + BLOCK + get(1) + b"\x2d\x00" + u(17) + br_if(0)          # tipo nulo
        + texture(1, 2) + EQZ + br_if(0)                            # ainda sem textura
        + get(0) + get(1) + get(2) + call(f_orig_get) + unlock(1) + RETURN + END
        + guarded(1, 3, i32(slot_get) + get(0) + get(1) + get(2) + call(IMP_INVOKE_VIII))))

    # tarefa do coletor(self=0); locais: 1=item 2=fim 3=pilha 4=ThingType
    bodies[at(F_UNLOAD_TASK)] = body(4, (
        gget(G_STACK) + i32(16) + SUB + b"\x22" + u(3) + gset(G_STACK)
        + get(0) + load(4) + put(1) + get(0) + load(8) + put(2)
        + BLOCK + LOOP
        + get(1) + get(2) + EQ + br_if(1)
        + get(1) + load(0) + put(4)
        + lock(4)
        + i32(CLOCK_ADDR) + b"\xfe\x11\x03\x00" + get(4) + b"\x29\x03" + u(LAST_USE) + b"\x7d"
        + i64(IDLE_MS) + b"\x55" + IF
        + get(3) + get(1) + store(4)
        + get(3) + get(1) + i32(8) + ADD + store(8)
        + get(3) + call(f_orig_unload)
        + END
        + unlock(4)
        + get(1) + i32(8) + ADD + put(1) + br(0)
        + END + END
        + get(3) + i32(16) + ADD + gset(G_STACK)))

    # loadTexture com trava(this=0, fase=1)
    locked_load = body(1, (
        lock(0)
        + texture(0, 1) + IF + unlock(0) + RETURN + END
        + guarded(0, 2, i32(slot_load) + get(0) + get(1) + call(IMP_INVOKE_VII))))

    bodies += [original_get, original_unload, locked_load]
    sec[10] = u(len(bodies)) + b"".join(u(len(b)) + b for b in bodies)
    return wasm[:8] + b"".join(bytes([sid]) + u(len(sec[sid])) + sec[sid] for sid, _ in sections)


def main():
    data = WASM.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest == PATCHED_SHA256:
        print("[OK] otclient.wasm ja esta corrigido.")
        return 0
    if digest != ORIGINAL_SHA256:
        print("[ERRO] otclient.wasm e outra versao: revise os indices antes de corrigir.", digest)
        return 1
    if "--check" in sys.argv:
        print("[ERRO] otclient.wasm sem a correcao da corrida de texturas.")
        return 1
    out = patch(data)
    if hashlib.sha256(out).hexdigest() != PATCHED_SHA256:
        print("[ERRO] resultado inesperado, nada foi gravado.")
        return 1
    WASM.write_bytes(out)
    print("[OK] otclient.wasm corrigido.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

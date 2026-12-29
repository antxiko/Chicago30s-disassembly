#!/usr/bin/env python3
"""La cinta (TSX), en las dos direcciones.

  prepara   de los bloques a los binarios que se desensamblan, cada uno en la direccion donde se ejecuta:
              topo.raw       0x9470  la presentacion de Topo Soft
              cargador.raw   0xC738  lo primero del segundo programa: pone RAM y se lleva la lectura a 0x2710
              lectura.raw    0x2710  viene en 0xC752: lee los cinco bloques grandes
              cargador2.raw  0xC854  las rutinas de ranuras del cargador
              prueba.raw     0xC350  busca donde hay RAM
              ranuras.raw    0xAFC8  viene en 0xC3D2: la ENASLT de la BIOS, copiada en RAM
              portada.raw    0x87F0  la pantalla de carga y quien la pinta
              graficos.raw   0x5C5F  el marco de la partida y el mapa de las cuatro fases
              juego.raw      0x8000  el programa, en tres bloques seguidos
  monta     de lo ensamblado (work/monta/*.bin) y src/cinta.json a la cinta entera, y mira que su sha256 es el de la original
"""
import hashlib
import json
import os
import struct
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W = os.path.join(RAIZ, "work")
SHA = "0c3cfc5f6218102f940638d5800ad9373b6e31771b5f92b55c7be18b6a71e9a0"
NOMBRES = {4: b"\xEA" * 10 + b"TOPO  ", 6: b"\xD0" * 10 + b"LOGOTO", 8: b"\xEA" * 10 + b"CH 30'", 10: b"\xD0" * 10 + b"LOAD  ", 12: b"\xD0" * 10 + b"TEST  "}
CABECERA = {7: (0x9470, 0xA50D, 0x9470), 11: (0xC738, 0xC899, 0xC738), 13: (0xC350, 0xC44C, 0xC350)}
# de que listados sale cada bloque, y cuanto mide cada uno
TROZOS = {7: (("topo", 4254),), 11: (("cargador", 0x1A), ("lectura", 0x102), ("cargador2", 0x46)), 13: (("prueba", 0x82), ("ranuras", 0x7B)), 14: (("portada", 0x1B98),), 15: (("graficos", 0x23A1),)}
JUEGO = {16: 0x2860, 17: 0x2840, 18: 0x2860}                   # el programa, en tres bloques: lo que mide cada uno
BASIC = {5: "autoejecutable.bas", 9: "carga.bas"}


def lee(*r):
    with open(os.path.join(*r), "rb") as f:
        return f.read()


def bloques():
    """{numero de bloque del TSX: datos}, los que llevan"""
    return {n: lee(W, "cinta", "block%02d.raw" % n) for n in range(4, 19)}


def cierra(marca, d):
    """Un bloque como los del Spectrum: la marca, los datos y el XOR de todo."""
    x = marca
    for v in d:
        x ^= v
    return bytes([marca]) + d + bytes([x])


def prepara():
    b, sale = bloques(), {}
    for n, x in NOMBRES.items():
        assert b[n] == x, n
    for n, c in CABECERA.items():
        assert b[n][:6] == struct.pack("<HHH", *c), n
        b[n] = b[n][6:]
    for n in range(14, 19):
        assert b[n] == cierra(0xFF, b[n][1:-1]), n
        b[n] = b[n][1:-1]
    for n, t in TROZOS.items():
        i = 0
        for m, k in t:
            sale[m], i = b[n][i:i + k], i + k
        assert i == len(b[n]), n
    assert all(len(b[n]) == k for n, k in JUEGO.items())
    sale["juego"] = b"".join(b[n] for n in JUEGO)
    for m, d in sale.items():
        with open(os.path.join(W, m + ".raw"), "wb") as f:
            f.write(d)


def monta(d):
    datos = dict(NOMBRES)
    for n, t in TROZOS.items():
        x = b"".join(lee(d, m + ".bin") for m, _k in t)
        datos[n] = struct.pack("<HHH", *CABECERA[n]) + x if n in CABECERA else cierra(0xFF, x)
    for n, f in BASIC.items():
        with open(os.path.join(RAIZ, "src", f), encoding="ascii") as h:
            t = h.read().rstrip("\n").replace("\n", "\r\n").encode("ascii") + b"\r\n"
        datos[n] = t.ljust(256, b"\x1A")
    j, i = lee(d, "juego.bin"), 0
    for n, k in JUEGO.items():
        datos[n], i = cierra(0xFF, j[i:i + k]), i + k
    with open(os.path.join(RAIZ, "src", "cinta.json"), encoding="utf-8") as f:
        man = json.load(f)
    out = bytearray(b"ZXTape!\x1a" + bytes(man["version"]))
    for n, b in enumerate(man["blocks"]):
        head, pay = bytes.fromhex(b["head"]), datos.get(n, b"")
        out.append(b["id"])
        if b["id"] == 0x4B:
            out += struct.pack("<I", len(head) + len(pay))
        elif b["id"] == 0x10:
            head += struct.pack("<H", len(pay))
        out += head + pay
    return bytes(out)


def main():
    if sys.argv[1] == "prepara":
        prepara()
        return 0
    t = monta(sys.argv[2])
    h = hashlib.sha256(t).hexdigest()
    print("  la cinta: %d bytes  %s  %s" % (len(t), h, "IDENTICA a la original" if h == SHA else "DISTINTA"))
    return h != SHA


if __name__ == "__main__":
    sys.exit(main())

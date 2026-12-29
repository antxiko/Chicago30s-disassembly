#!/usr/bin/env python3
"""Como estan guardadas las cosas en la cinta: las piezas del decorado, el mapa, las figuras con mascara, las letras y la pantalla de carga.

Sin numpy ni PIL: los tests del listado lo usan con el Python de Windows.
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
M = bytearray(65536)                                          # la memoria, como la deja la cinta
for _m, _o in (("graficos", 0x5C5F), ("portada", 0x87F0), ("juego", 0x8000)):
    with open(os.path.join(RAIZ, "work", _m + ".raw"), "rb") as _f:
        _d = _f.read()
    if _m == "portada":
        PORTADA = _d
    else:
        M[_o:_o + len(_d)] = _d

PIEZAS, FIGURAS, LETRAS, SUELO = 0xDEA8, 0xBB80, 0xA76E, 0xBC34
N_PIEZAS, N_FIGURAS = 52, 45
# las cuatro calles: donde empieza y donde acaba el mapa de cada una
CALLES = ((0x7A20, 0x7B10), (0x7B20, 0x7C7C), (0x7C88, 0x7E14), (0x7E28, 0x7F44))


def w(a):
    return M[a] | M[a + 1] << 8


def bits(d, ancho):
    """Filas de puntos (0 o 1) de una tira de bytes"""
    return [[d[i + k // 8] >> (7 - k % 8) & 1 for k in range(8 * ancho)] for i in range(0, len(d), ancho)]


def pieza(n):
    """Del 1 al 52: 32 por 32 puntos. La 0 no es un dibujo: es negro."""
    return bits(M[PIEZAS + 0x80 * (n - 1):][:0x80], 4) if n else [[0] * 32 for _ in range(32)]


def mapa(c):
    """Las columnas de una calle, de cuatro casillas de arriba abajo; se quitan los dos bits altos, que son marcas de la partida"""
    a, b = CALLES[c]
    return [[M[k + i] & 0x3F for i in range(4)] for k in range(a, b, 4)]


def figura(n):
    """(ancho en bytes, alto, mascara, dibujo): la mascara lleva unos donde se ve el fondo"""
    a, an, al = w(FIGURAS + 4 * n), max(1, M[FIGURAS + 4 * n + 2]), M[FIGURAS + 4 * n + 3]
    d = M[a:a + 2 * an * al]
    m = b"".join(d[2 * an * k:2 * an * k + an] for k in range(al))
    g = b"".join(d[2 * an * k + an:2 * an * k + 2 * an] for k in range(al))
    return an, al, bits(m, an), bits(g, an)


def texto(a):
    """Hasta un 255; la A es un cero y la Ñ va en su sitio"""
    s = ""
    while M[a] != 0xFF:
        s += " " if M[a] == 0x20 else "ABCDEFGHIJKLMNÑOPQRSTUVWXYZ"[M[a]]
        a += 1
    return s

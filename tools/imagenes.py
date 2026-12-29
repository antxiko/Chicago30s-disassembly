#!/usr/bin/env python3
"""Las imagenes de la web, dibujadas desde los datos de la cinta (tools/formatos.py), y las del publico, del juego ejecutado (tools/partida.py).

Uso: imagenes.py carpeta
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pantalla  # noqa: E402
import partida as P  # noqa: E402

# los tres colores de cada calle, como los pone 0x9FD6: hasta la linea 64, hasta la 96 y hasta la 128
COLORES = ((10, 10, 14), (11, 11, 11), (14, 14, 14), (14, 14, 11))
POR_FILA = 27                                                 # columnas del mapa en cada tira


def dibuja(i, s=1):
    return pantalla.a_imagen(np.asarray(i, np.uint8), s).convert("RGB")


def en_color(b, tinta, papel=1):
    return np.where(np.asarray(b, np.uint8) > 0, np.asarray(tinta, np.uint8), papel).astype(np.uint8)


def calle(c):
    """La calle entera: 128 lineas y 32 puntos por columna del mapa"""
    b = np.hstack([np.vstack([np.array(F.pieza(t), np.uint8) for t in col]) for col in F.mapa(c)])
    a = np.repeat(np.array(COLORES[c], np.uint8), (64, 32, 32))[:, None]
    return en_color(b, np.broadcast_to(a, b.shape))


def suelo():
    """El adoquinado: 16 lineas de 32 puntos, repetidas"""
    return en_color(F.bits(F.M[F.SUELO:F.SUELO + 0x40], 4), 15)


def en_tiras(c):
    m, n = calle(c), 32 * POR_FILA
    m = np.vstack([m, np.tile(suelo(), (1, m.shape[1] // 32))])
    k = -(-m.shape[1] // n)
    o = np.full((k * 152 - 8, n), 5, np.uint8)
    for j in range(k):
        t = m[:, j * n:(j + 1) * n]
        o[j * 152:j * 152 + 144] = 1
        o[j * 152:j * 152 + 144, :t.shape[1]] = t
    return o


def figura(n, tinta=15, fondo=5):
    _an, _al, m, g = F.figura(n)
    m, g = np.array(m, np.uint8), np.array(g, np.uint8)
    return np.where(g > 0, tinta, np.where(m > 0, fondo, 1)).astype(np.uint8)


def tira(figs, s=3, hueco=6, fondo=5):
    al = max(f.shape[0] for f in figs)
    o = np.full((al + 8, sum(f.shape[1] + hueco for f in figs) + hueco), fondo, np.uint8)
    x = hueco
    for f in figs:
        o[4 + al - f.shape[0]:4 + al, x:x + f.shape[1]] = f
        x += f.shape[1] + hueco
    return dibuja(o, s)


def en_msx(puntos, colores, tabla):
    """Una pantalla como la del Spectrum, con los colores que le da la tabla del juego"""
    b = np.unpackbits(np.frombuffer(bytes(puntos), np.uint8).reshape(192, 32), axis=1)
    a = np.frombuffer(bytes(colores), np.uint8).reshape(24, 32).repeat(8, 0).repeat(8, 1)
    t = np.frombuffer(bytes(tabla), np.uint8)
    br = (a >> 3) & 8
    return np.where(b, t[(a & 7) | br], t[(a >> 3 & 7) | br])


def del_spectrum(d):
    """Las 192 lineas de arriba abajo"""
    o = bytearray(6144)
    for y in range(192):
        t, c, ln = y // 64, y // 8 % 8, y % 8
        o[32 * y:32 * y + 32] = d[t * 2048 + ln * 256 + c * 32:][:32]
    return o


def main(d):
    os.makedirs(d, exist_ok=True)

    def pon(n, im):
        im.save(os.path.join(d, n + ".png"), optimize=True)
        print("%-26s %s" % (n, im.size))
    p = F.PORTADA
    pon("pantalla_carga", dibuja(en_msx(del_spectrum(p[0x97:0x1897]), p[0x1897:0x1B97], p[0x87:0x97]), 2))
    pon("teatro", dibuja(en_msx(del_spectrum(F.M[0x5C5F:0x745F]), F.M[0x745F:0x775F], F.M[0x9CAB:0x9CBB]), 2))
    for c in range(4):
        i = en_tiras(c)
        pon("mapa_calle_%d" % (c + 1), dibuja(i, 2))
        pon("mapa_calle_%d_peq" % (c + 1), dibuja(i))
    pon("protagonista_anda", tira([figura(n) for n in (3, 4, 5, 0, 1, 2)]))
    pon("protagonista_dispara", tira([figura(n) for n in (9, 12, 11, 10, 8)]))
    pon("protagonista_salta_y_se_tumba", tira([figura(n) for n in (7, 6, 13, 14)]))
    pon("ganster_anda", tira([figura(n) for n in (0x12, 0x13, 0x14, 0x0F, 0x10, 0x11)]))
    pon("ganster_agachado", tira([figura(n) for n in (0x15, 0x16)]))
    pon("ganster_asomado", tira([figura(n) for n in (0x19, 0x1B, 0x1D, 0x1F, 0x21)]))
    pon("coche", tira([np.hstack([figura(0x2B), figura(0x2C)])]))
    pon("bomba_y_fuego", tira([figura(n) for n in (0x29, 0x2A, 0x25, 0x26, 0x27, 0x28)]))
    pon("tapa", tira([figura(n) for n in (0x23, 0x24)]))
    pz = np.full((4 * 36 + 4, 13 * 36 + 4), 5, np.uint8)
    for n in range(52):
        y, x = n // 13 * 36 + 4, n % 13 * 36 + 4
        pz[y:y + 32, x:x + 32] = en_color(F.pieza(n + 1), 15)
    pon("piezas", dibuja(pz, 2))
    g, v = P.partida(), []
    for n in (4, 3, 2, 1):
        g.mem[P.VIDAS] = n
        g.llama(0x9B56)
        v.append(g.indices()[152:192])
        v.append(np.full((4, 256), 1, np.uint8))
    pon("publico", dibuja(np.vstack(v[:-1]), 2))


if __name__ == "__main__":
    main(sys.argv[1])

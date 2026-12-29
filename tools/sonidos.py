#!/usr/bin/env python3
"""La cancion y el disparo, que es todo lo que suena: se ejecutan las rutinas del juego, se apunta lo que escriben en el PSG y se sintetiza a su ritmo.

La cancion la toca la interrupcion, 50 veces por segundo; el disparo lo repite la partida una vez por vuelta.
Uso: sonidos.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import partida as P  # noqa: E402
from maquina import HZ, VUELTA  # noqa: E402

TOCA, ESTADO, FIN = 0xA8B9, 0xADA4, 0xAE52
MS = 50


def cancion(tope=50 * 600):
    """([escrituras de cada cuadro], por cual vuelve a empezar)"""
    g = P.cargado()
    g.hasta_pc(0xA868)                                        # ya ha apuntado las tres voces
    g.z.iff = 0
    g.z.sp = 0x7FF0
    g.al_psg()
    out, vistos = [], {}
    for k in range(tope):
        e = bytes(g.mem[ESTADO:FIN])
        if e in vistos:
            return out, vistos[e]
        vistos[e] = k
        g.llama(TOCA)
        out.append([(r, v) for _t, r, v in g.al_psg() if r < 14])
    raise RuntimeError("no vuelve a empezar")


def disparo():
    """Un disparo en la partida, a cuadros"""
    g = P.partida()
    g.mem[0x96FA] = 0xC9
    for k in range(6):
        g.mem[P.OTROS + 30 * k] = 0
    P.vueltas(g, 4)
    g.al_psg()
    t0 = g.ciclos
    g.pulsa("P", "espacio")
    P.vueltas(g, 1)
    g.pulsa()
    P.vueltas(g, 14)
    v = [(t, r, x) for t, r, x in g.al_psg() if r < 14]
    o = [[] for _ in range(60)]
    t0 = v[0][0]
    for t, r, x in v:
        o[min(59, int((t - t0) * MS / HZ))].append((r, x))
    return o


def main(d):
    import numpy as np
    from psg_sintesis import MUESTREO, a_mp3, desarrolla, sintetiza
    os.makedirs(d, exist_ok=True)

    def pon(n, cu, v):
        todo, fundido = desarrolla(cu, v, hz=MS, fundido=4.0)
        w = sintetiza(todo, hz=MS, psg0={7: 0xB8})
        if len(w) < MUESTREO:
            w = np.concatenate([w, np.zeros(MUESTREO - len(w), np.int16)])
        a_mp3(w, os.path.join(d, n + ".mp3"), fundido, hz=MS)
        print("%-10s %6.2f s, vuelve a %s, %d bytes, maximo %d" % (n, len(cu) / MS, v, os.path.getsize(os.path.join(d, n + ".mp3")), abs(w).max()))
    pon("cancion", *cancion())
    pon("disparo", disparo(), None)


if __name__ == "__main__":
    main(sys.argv[1])

#!/usr/bin/env python3
"""El juego en el emulador: el menu, una partida y cualquiera de las cuatro calles."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import INICIO, VUELTA, Maquina  # noqa: E402

BASE = {}


def cuadros(g, n):
    for _ in range(n):
        g.un_cuadro()


def _pon(k):
    g = BASE["g"].vuelve(BASE[k])
    g.pulsa()
    return g


def cargado():
    if "cargado" not in BASE:
        g = Maquina().carga()
        BASE["g"], BASE["cargado"] = g, g.guarda()
    return _pon("cargado")


VIDAS, CALLE, MAPA, PASO, MANDO = 0xA364, 0xA43B, 0xA44C, 0xA449, 0xA450
EN_COCHE, COCHE, DEMO, ACABADA = 0xA480, 0xA481, 0xA48B, 0xA366
YO, OTROS, BALAS, SUYAS = 0xA516, 0xA534, 0xA606, 0xA63A       # el protagonista, los seis enemigos (30 bytes) y las balas (13): cuatro suyas y cuatro de ellos
ANDA_COCHE, LLEGA_COCHE, SONIDO = 0xA47F, 0xA47E, 0xA368
ENTRADA = {1: 0x8199, 2: 0x81CC, 3: 0x81E7}                     # las rutinas que preparan la segunda calle y las dos siguientes


def toca(g, *t, n=12, luego=10):
    g.pulsa(*t)
    cuadros(g, n)
    g.pulsa()
    cuadros(g, luego)


def menu():
    """La demostracion con los letreros encima, recien puesta"""
    if "menu" not in BASE:
        g = cargado()
        cuadros(g, 60)
        toca(g, "espacio", n=20)                                # la musica suena hasta que se toca una tecla
        for _ in range(60):
            if g.un_cuadro(VUELTA) == VUELTA:
                break
        BASE["menu"] = g.guarda()
    return _pon("menu")


def _hasta(g, a, n=3000):
    for _ in range(n):
        if g.un_cuadro(a) == a:
            return g
    raise RuntimeError("no llega a %04X: pc=%04X" % (a, g.pc))


def partida(calle=0):
    """Recien empezada, con la C; las calles 1, 2 y 3 las prepara la rutina del juego que lo hace al acabar la anterior"""
    if calle not in BASE:
        g = menu()
        g.pulsa("C")
        _hasta(g, 0x8064)
        g.pulsa()
        _hasta(g, VUELTA)
        if calle:
            g.llama(ENTRADA[calle])
        BASE[calle] = g.guarda()
    return _pon(calle)


def vueltas(g, n=1):
    """n vueltas del bucle de la partida"""
    for _ in range(n):
        g.un_cuadro(VUELTA)
        while g.pc != VUELTA:
            g.un_cuadro(VUELTA)

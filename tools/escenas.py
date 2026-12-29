#!/usr/bin/env python3
"""Los GIF: el juego ejecutado (tools/maquina.py) y las imagenes que pinta el haz, a su ritmo (50 cuadros por segundo).

En algunas se escribe antes en la memoria para no esperar. TOCADO dice que.
Uso: escenas.py carpeta [escena ...]
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pantalla  # noqa: E402
import partida as P  # noqa: E402

TOCADO = {}


class Camara:
    def __init__(self, g, caja=(0, 0, 256, 192), cada=1):
        self.g, self.im, self.t, self.k, self.caja, self.cada = g, [], [], 0, caja, cada

    def cuadros(self, n, *pcs):
        for _ in range(n):
            r = self.g.un_cuadro(*pcs)
            if r is not None and r in pcs:
                return r
            if self.k % self.cada == 0:
                x, y, z, w = self.caja
                i = np.frombuffer(bytes(self.g.cuadro), np.uint8).reshape(192, 256)[y:w, x:z]
                if not self.im or (i != self.im[-1]).any():
                    self.im.append(i.copy())
                    self.t.append(self.k)
            self.k += 1
        return None

    def guarda(self, ruta, escala=2, cola=1.0):
        """El GIF cuenta en centesimas y un cuadro son dos."""
        t = [2 * k for k in self.t] + [2 * self.k + int(100 * cola)]
        ims = [pantalla.a_imagen(i, escala) for i in self.im]
        ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=[10 * (b - a) for a, b in zip(t, t[1:])], loop=0, disposal=1, optimize=False)
        print("%-24s %5d imagenes %6.1f s %6d KB" % (os.path.basename(ruta), len(ims), t[-1] / 100, os.path.getsize(ruta) // 1024), flush=True)


def graba(nombre, tocado=None):
    def d(f):
        ESCENAS[nombre] = f
        if tocado:
            TOCADO[nombre] = tocado
        return f
    return d


ESCENAS = {}
ESCENA = (32, 0, 224, 144)                                    # lo que se ve entre los telones
NO_MUERE = "nada mata al protagonista (dos saltos en 0x9024 y 0x90CA)"


def no_muere(g):
    g.pon(0x9024, [0x18, 0x15])
    g.pon(0x90CA, [0x18, 0x19])


def anda(c, *pasos):
    """pasos: (teclas, vueltas de la partida)"""
    for t, n in pasos:
        c.g.pulsa(*t)
        for _ in range(n):
            while c.cuadros(1, P.VUELTA) is None:
                pass
    c.g.pulsa()


def sin_nadie(g):
    for k in range(6):
        g.mem[P.OTROS + 30 * k] = 0


def nadie_sale(g):
    """Un ret al principio de la rutina que saca enemigos"""
    sin_nadie(g)
    g.mem[0x96FA] = 0xC9


def pon_en(g, a):
    g.mem[P.MAPA], g.mem[P.MAPA + 1], g.mem[P.PASO] = a & 255, a >> 8, 2


@graba("presentacion")
def presentacion(r):
    P.BASE.clear()
    g = P.Maquina()
    g.carga(0x9470)
    c = Camara(g, cada=2)
    c.cuadros(3000, 0xC738, 0xE1)
    c.guarda(r)


@graba("menu")
def menu(r):
    g = P.menu()
    P.cuadros(g, 420)
    c = Camara(g)
    c.cuadros(900)
    c.guarda(r)


@graba("empieza")
def empieza(r):
    g = P.menu()
    P.cuadros(g, 550)
    c = Camara(g)
    c.cuadros(30)
    g.pulsa("C")
    c.cuadros(300, 0x8064)
    g.pulsa()
    c.cuadros(60)
    anda(c, (("P",), 40), ((), 6), (("P", "espacio"), 14), (("P",), 20))
    c.guarda(r)


@graba("lo_que_sabe_hacer", "no salen enemigos (un ret en 0x96FA)")
def sabe(r):
    g = P.partida()
    nadie_sale(g)
    P.vueltas(g, 4)
    c = Camara(g, ESCENA)
    anda(c, (("P",), 18), ((), 4), (("P", "espacio"), 8), (("P", "Q", "espacio"), 8), (("Q", "espacio"), 8), (("O", "Q", "espacio"), 8), (("O", "espacio"), 8), (("A",), 6), (("A", "espacio"), 8), (("Q",), 2), ((), 18), (("O",), 10), (("O", "Q"), 2), ((), 18))
    c.guarda(r)


@graba("bomba", "no salen enemigos (un ret en 0x96FA)")
def bomba(r):
    g = P.partida()
    nadie_sale(g)
    P.vueltas(g, 4)
    c = Camara(g, ESCENA)
    anda(c, ((), 4), (("Q",), 4), (("A", "espacio"), 3), ((), 66), (("P",), 10))
    c.guarda(r)


@graba("sube_al_muro", "no salen enemigos (un ret en 0x96FA)")
def muro(r):
    g = P.partida()
    nadie_sale(g)
    g.pulsa("P")
    for _ in range(400):
        P.vueltas(g, 1)
        if g.mem[g.w(P.MAPA) + 15] == 0x2A and g.mem[P.PASO] == 8:
            break
    g.pulsa()
    c = Camara(g, ESCENA)
    anda(c, ((), 5), (("Q",), 2), ((), 18), (("P",), 8), (("O",), 9), ((), 4), (("A",), 2), ((), 16))
    c.guarda(r)


def juega(nombre, calle, a, *pasos):
    @graba(nombre, NO_MUERE + "; se empieza a mitad de la calle")
    def f(r):
        g = P.partida(calle)
        no_muere(g)
        pon_en(g, a)
        P.vueltas(g, 30)
        c = Camara(g)
        anda(c, *pasos)
        c.guarda(r)


TIRA = ((("P",), 14), (("P", "espacio"), 8), (("P", "Q"), 2), ((), 10), (("A", "espacio"), 6), (("P",), 16), (("O", "espacio"), 8), (("P", "Q", "espacio"), 8), (("P",), 16))
juega("calle_1", 0, 0x7A50, *TIRA)
juega("calle_2", 1, 0x7B60, *TIRA)
juega("calle_3", 2, 0x7D00, *TIRA)
juega("calle_4", 3, 0x7E60, *TIRA)


@graba("pierde_el_coche", "al coche se le dejan 60 vueltas de las 430; " + NO_MUERE)
def pierde(r):
    g = P.partida(1)
    no_muere(g)
    P.vueltas(g, 30)
    c = Camara(g, ESCENA)
    g.pon(P.COCHE, [60, 0])
    anda(c, (("P",), 12), (("P", "espacio"), 8), (("P",), 60))
    c.guarda(r)


@graba("ventana", "se abre una ventana delante, sin esperar a que toque; " + NO_MUERE)
def ventana(r):
    g = P.partida(1)
    g.mem[P.EN_COCHE] = 0
    no_muere(g)
    pon_en(g, 0x7BC8)
    g.mem[P.PASO] = 2
    P.vueltas(g, 2)
    m = next(a for a in range(g.w(P.MAPA) + 12, g.w(P.MAPA) + 28) if g.mem[a] & 0x3F in (0x14, 0x15, 0x16))
    g.mem[m] = 0x14
    nadie_sale(g)
    c = Camara(g, ESCENA)
    anda(c, ((), 4))
    g.mem[0x96FA], g.mem[P.PASO] = 0x3A, 4                    # deja que el juego ponga uno, y ninguno mas
    for _ in range(200):
        g.mem[0xA488] = 1
        g.mem[0xA448] = 0
        anda(c, ((), 1))
        if any(g.mem[P.OTROS + 30 * k] == 0x14 for k in range(6)):
            break
        sin_nadie(g)
    g.mem[0x96FA] = 0xC9
    anda(c, ((), 100))
    c.guarda(r)


@graba("alcantarilla", "se elige que salga por la alcantarilla y que la tapa salte")
def tapa(r):
    g = P.partida(2)
    g.mem[P.EN_COCHE] = 0
    no_muere(g)
    nadie_sale(g)
    pon_en(g, 0x7D00)
    g.pulsa("P")
    P.vueltas(g, 30)
    g.pulsa()
    P.vueltas(g, 3)
    m = g.w(P.MAPA) + 23
    g.pon(P.OTROS, [5, 21, 0x7A, 0, 0, 0, 0x20, 0, 0x14, 0, 0, 0, 0, 0, 0, 0x23, 0, 0, 0, 0x20, 0, 0, 0, 7, 15, m & 255, m >> 8, 0, 0, 0])
    c = Camara(g, ESCENA)
    anda(c, ((), 110))
    c.guarda(r)


def al_coche(g):
    g.mem[P.EN_COCHE] = 0
    sin_nadie(g)
    g.mem[P.LLEGA_COCHE], g.mem[0xA488] = 0, 1
    P.vueltas(g, 1)
    assert g.mem[P.OTROS] == 10


@graba("coche_de_los_gansteres", "se le hace salir sin esperar; " + NO_MUERE)
def coche(r):
    g = P.partida(1)
    no_muere(g)
    P.vueltas(g, 2)
    al_coche(g)
    c = Camara(g, ESCENA)
    anda(c, ((), 14), (("Q",), 2), ((), 60), (("A",), 40), ((), 100))
    c.guarda(r)


@graba("acaba_con_el_coche", "se le hace salir sin esperar y se le deja un solo golpe de aguante; " + NO_MUERE)
def rompe(r):
    g = P.partida(1)
    no_muere(g)
    P.vueltas(g, 2)
    al_coche(g)
    for _ in range(60):
        P.vueltas(g, 1)
        if g.mem[P.OTROS + 0x17] == 0x20:
            break
    g.mem[P.ANDA_COCHE] = 1
    x = g.mem[P.OTROS + 1]
    c = Camara(g, ESCENA)
    anda(c, ((), 6))
    g.pon(P.BALAS, [0x32, x + 1, 0x30, 0, 0, 0, 0x40, 0, 0x2A, 0, 0x20, 0, 0])
    anda(c, ((), 50))
    c.guarda(r)


def pierde_una(r, vidas):
    g = P.partida()
    nadie_sale(g)
    P.vueltas(g, 6)
    g.mem[P.VIDAS] = vidas
    g.pon(P.SUYAS, [7, 24, 0x6B, 0, 0, 0, 0x20, 0, 0x29, 0, 0x20, 0, 0])
    c = Camara(g)
    c.cuadros(330)
    c.guarda(r)


@graba("muere", "se le pone una bala delante")
def muere(r):
    pierde_una(r, 4)


@graba("se_acaba_la_partida", "se le pone una bala delante con la ultima vida")
def acaba(r):
    pierde_una(r, 1)


def fin(nombre, calle):
    @graba(nombre, "se le pone cerca del final, sin enemigos")
    def f(r):
        g = P.partida(calle)
        nadie_sale(g)
        g.mem[P.VIDAS] = 3
        pon_en(g, (0x7B10, 0x7C7C, 0x7E14, 0x7F44)[calle] - 0x1C - 12)
        P.vueltas(g, 1)
        c = Camara(g)
        anda(c, (("P",), 60))
        c.cuadros(120)
        c.guarda(r)


fin("acaba_una_calle", 0)
fin("acaba_el_juego", 3)


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for e in sys.argv[2:] or ESCENAS:
        ESCENAS[e](os.path.join(sys.argv[1], e + ".gif"))

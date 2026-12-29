"""El juego ejecutado (tools/maquina.py): lo que dice la web, comprobado. Necesita numpy, PIL y la BIOS de un MSX1."""
import os
import sys
import unittest

import numpy as np

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import imagenes as I  # noqa: E402
import partida as P  # noqa: E402

BALA = [7, 24, 0x68, 0, 0, 0, 0x20, 0, 0x29, 0, 0x20, 0, 0]


def solo():
    g = P.partida()
    E.nadie_sale(g)
    P.vueltas(g, 3)
    return g


class Decorado(unittest.TestCase):
    def test_el_mapa_dibujado_es_el_de_la_pantalla(self):
        """En las cuatro calles, en varios sitios: ni un punto distinto en las 144 lineas de la escena, menos donde esta el protagonista."""
        for c in range(4):
            m = np.vstack([I.calle(c), np.tile(I.suelo(), (1, len(F.mapa(c))))])
            for k in (0, 5, 17, 40):
                g = P.partida(c)
                E.nadie_sale(g)
                a = F.CALLES[c][0] + 4 * k
                g.mem[P.MAPA], g.mem[P.MAPA + 1], g.mem[P.PASO], g.mem[P.EN_COCHE] = a & 255, a >> 8, 8, 0
                g.pon(P.COCHE, [0, 0])
                for x in range(0x7A18, 0x7F44):
                    if F.M[x] in (0x14, 0x15, 0x16):
                        g.mem[x] = F.M[x]
                P.vueltas(g, 2)
                n = g.mem[P.PASO]
                a = (g.w(P.MAPA) - F.CALLES[c][0]) // 4 * 32 + n
                v = g.indices()[:128, 32:224]
                d = v != m[:128, a:a + 192]
                d[:, 80:128] = False                          # el protagonista, en el centro
                self.assertEqual(int(d.sum()), 0, (c, k, n))

    def test_la_pantalla_de_carga(self):
        g = P.cargado()
        p = F.PORTADA
        v = I.en_msx(I.del_spectrum(p[0x97:0x1897]), p[0x1897:0x1B97], p[0x87:0x97])
        self.assertEqual(int((np.where(v == 0, 1, v) != np.where(g.indices() == 0, 1, g.indices())).sum()), 0)


class Reglas(unittest.TestCase):
    def test_como_se_empieza(self):
        g = P.partida()
        self.assertEqual((g.mem[P.VIDAS], g.mem[P.CALLE], g.mem[P.EN_COCHE], g.w(P.MAPA)), (4, 0, 0, 0x7A20))

    def test_las_calles_se_encadenan_y_no_hay_final(self):
        """Al llegar al borde de cada calle: una vida mas y a la siguiente; tras la cuarta, la demostracion."""
        for c in range(4):
            g = P.partida(c)
            E.nadie_sale(g)
            g.mem[P.VIDAS] = 2
            a = F.CALLES[c][1] - 0x1C - 4
            g.mem[P.MAPA], g.mem[P.MAPA + 1] = a & 255, a >> 8
            g.pulsa("P")
            for _ in range(100):
                P.vueltas(g, 1)
                if g.mem[P.CALLE] != c or g.mem[P.DEMO]:
                    break
            if c < 3:
                self.assertEqual((g.mem[P.CALLE], g.mem[P.VIDAS], g.mem[P.EN_COCHE]), (c + 1, 3, int(c < 2)))
            else:
                self.assertEqual(g.mem[P.DEMO], 1)

    def test_una_bala_mata(self):
        g = solo()
        g.pon(P.SUYAS, BALA)
        for _ in range(60):
            P.vueltas(g, 1)
        self.assertEqual(g.mem[P.VIDAS], 3)

    def test_la_cuarta_bala_mata_sin_verse(self):
        """La misma bala en el cuarto hueco: la escena es igual que sin bala, y mata lo mismo."""
        def escena(hueco):
            g = solo()
            if hueco is not None:
                g.pon(P.SUYAS + 13 * hueco, BALA)
            P.vueltas(g, 4)
            v = g.indices()[:144].copy()
            for _ in range(60):
                P.vueltas(g, 1)
            return v, g.mem[P.VIDAS]
        nada, cuarta, primera = escena(None), escena(3), escena(0)
        self.assertTrue((nada[0] == cuarta[0]).all())
        self.assertFalse((nada[0] == primera[0]).all())
        self.assertEqual((nada[1], cuarta[1], primera[1]), (4, 3, 3))

    def test_se_sube_y_se_baja_del_muro(self):
        g = solo()
        g.pulsa("P")
        for _ in range(400):
            P.vueltas(g, 1)
            if g.mem[g.w(P.MAPA) + 15] == 0x2A and g.mem[P.PASO] == 8:
                break
        g.pulsa("Q")
        P.vueltas(g, 2)
        g.pulsa()
        P.vueltas(g, 18)
        self.assertEqual((g.mem[P.YO + 0x1D], g.mem[P.YO + 2]), (1, 0x3C))
        g.pulsa("A")
        P.vueltas(g, 2)
        g.pulsa()
        P.vueltas(g, 10)
        self.assertEqual((g.mem[P.YO + 0x1D], g.mem[P.YO + 2]), (0, 0x5C))

    def test_la_bomba(self):
        """Saltando, abajo y disparo: cae, arde 56 vueltas y hasta entonces no hay otra."""
        g = self.con_bomba()
        self.assertEqual((g.mem[P.BALAS], g.mem[0xA483]), (0x32, 1))
        ardio = 0
        for _ in range(80):
            P.vueltas(g, 1)
            ardio += g.mem[P.BALAS] == 6
        self.assertEqual((ardio, g.mem[P.BALAS], g.mem[0xA483]), (56, 0, 0))

    def con_bomba(self):
        g = solo()
        g.pulsa("Q")
        P.vueltas(g, 3)
        g.pulsa("A", "espacio")
        P.vueltas(g, 2)
        g.pulsa()
        return g

    def test_tras_la_bomba_se_pierde_un_disparo(self):
        """El asomado que dispara despues de la bomba no saca bala: escribe en la ficha del protagonista."""
        for con in (False, True):
            g = self.con_bomba() if con else solo()
            P.vueltas(g, 14)
            m = g.w(P.MAPA) + 16
            ficha = [4, 20, 0x48, 0, 0, 0, 0x20, 0, 2, 0, 0, 0, 0, 0, 0, 0x19, 0, 0, 0, 0, 0, 0, 0, 4, 0xFF, m & 255, m >> 8, 0, 0, 0]
            g.pon(P.OTROS, ficha)
            P.vueltas(g, 2)
            self.assertEqual((g.mem[P.SUYAS], g.mem[P.YO]), (0, 7) if con else (7, 0))

    def test_tocar_a_un_ganster(self):
        """En la cinta espaniola mata; con los bytes de la inglesa en 0x8FF5, no."""
        for bytes_, vidas in ((None, 3), ([0xFE, 0x0A, 0, 0], 4)):
            g = solo()
            if bytes_:
                self.assertEqual(bytes(g.mem[0x8FF5:0x8FF9]).hex(), "fd7e05a7")
                g.pon(0x8FF5, bytes_)
            g.pon(P.OTROS, [2, 18, 0x5C, 0, 0, 0, 0x20, 0, 30, 60, 0, 0, 0, 0, 0, 0x0F, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x6F, 0xA4, 0])
            for _ in range(30):
                P.vueltas(g, 1)
                if g.mem[P.OTROS + 1] < 13:
                    break
            for _ in range(20):
                P.vueltas(g, 1)
            self.assertEqual(g.mem[P.VIDAS], vidas)

    def test_el_coche_dura_430_vueltas(self):
        g = P.partida(1)
        E.nadie_sale(g)
        self.assertEqual(g.w(P.COCHE), 430)
        n = 0
        while g.mem[P.EN_COCHE]:
            P.vueltas(g, 1)
            n += 1
        self.assertEqual(n, 430)

    def test_una_bala_deja_el_coche_en_veinte(self):
        g = P.partida(1)
        E.nadie_sale(g)
        P.vueltas(g, 3)
        b = [7, 18] + BALA[2:]
        g.pon(P.SUYAS, b)
        P.vueltas(g, 6)
        self.assertGreater(g.w(P.COCHE), 400)                 # agachado dentro, ni le toca
        g.pulsa("espacio")
        P.vueltas(g, 1)
        g.pon(P.SUYAS, b)
        P.vueltas(g, 6)
        self.assertLessEqual(g.w(P.COCHE), 20)

    def test_el_coche_de_los_gansteres_aguanta_tres_bombas(self):
        g = P.partida(1)
        E.no_muere(g)
        P.vueltas(g, 2)
        E.al_coche(g)
        for _ in range(60):
            P.vueltas(g, 1)
            if g.mem[P.OTROS + 0x17] == 0x20:
                break
        a = [g.mem[P.ANDA_COCHE]]
        g.mem[P.OTROS + 0x18] = 200
        for _ in range(3):
            g.pon(P.BALAS, [7, g.mem[P.OTROS + 1] + 1, 0x70, 0, 0, 0, 0x10, 0, 0x29, 0, 0x20, 0, 0])
            P.vueltas(g, 1)
            self.assertEqual(g.mem[P.ANDA_COCHE], a[-1])      # las balas no le hacen nada
            g.pon(P.BALAS, [6, g.mem[P.OTROS + 1] + 2, 0x68, 0, 0, 0, 0x40, 1, 0x26, 0, 0x20, 0, 0])
            P.vueltas(g, 20)
            a.append(g.mem[P.ANDA_COCHE])
        self.assertEqual(a, [7, 4, 1, 0])

    def test_vidas_infinitas(self):
        """H y V a la vez: la instruccion pasa de DEC A a AND A, y otra vez a DEC A."""
        g = solo()
        for v, vidas in ((0xA7, 4), (0x3D, 3)):
            g.pulsa("H", "V")
            P.cuadros(g, 30)
            g.pulsa()
            P.cuadros(g, 20)
            g.pulsa("F1")                                     # la H tambien es la pausa: se sale con una tecla
            P.cuadros(g, 10)
            g.pulsa()
            P.vueltas(g, 3)
            self.assertEqual(g.mem[0x9B2F], v)
            g.pon(P.SUYAS, BALA)
            for _ in range(60):
                P.vueltas(g, 1)
            self.assertEqual(g.mem[P.VIDAS], vidas)


if __name__ == "__main__":
    unittest.main()

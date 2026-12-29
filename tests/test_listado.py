"""Lo que dicen los listados, comprobado sin ejecutar el juego. Sin numpy ni PIL."""
import glob
import hashlib
import json
import os
import re
import shutil
import sys
import tempfile
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import monta_cinta  # noqa: E402

ORG = {"topo": 0x9470, "cargador": 0xC738, "lectura": 0x2710, "cargador2": 0xC854, "prueba": 0xC350, "ranuras": 0xAFC8, "portada": 0x87F0, "graficos": 0x5C5F, "juego": 0x8000}
CODIGO = [m for m in ORG if m != "graficos"]


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


def crudo(m):
    with open(os.path.join(RAIZ, "work", m + ".raw"), "rb") as f:
        return f.read()


class Cinta(unittest.TestCase):
    def test_la_cinta_se_monta(self):
        """Con los trozos sale el sha256 de la original. make verify lo hace con lo reensamblado."""
        d = tempfile.mkdtemp(dir=os.path.join(RAIZ, "work"))
        try:
            for m in tuple(ORG):
                with open(os.path.join(d, m + ".bin"), "wb") as f:
                    f.write(crudo(m))
            self.assertEqual(hashlib.sha256(monta_cinta.monta(d)).hexdigest(), monta_cinta.SHA)
        finally:
            shutil.rmtree(d)


class Listados(unittest.TestCase):
    def test_todo_explicado(self):
        for m, org in ORG.items():
            n = len(crudo(m))
            hecho = bytearray(n)
            for k, a, b in json.loads(lee("work", m + ".trace.json"))["blocks"]:
                if k == "c":
                    hecho[a - org:b - org] = b"\1" * (b - a)
            for ln in lee("src", m + ".notes").splitlines():
                if ln.startswith("D "):
                    a, b = (int(x, 0) for x in ln.split()[1:3])
                    hecho[max(0, a - org):b - org] = b"\1" * (min(b, org + n) - max(a, org))
            self.assertEqual(hecho.count(0), 0, m)

    def test_el_liston(self):
        """El de la serie: 40 % de instrucciones comentadas como minimo, y 0 rutinas flojas."""
        import subprocess
        for m in CODIGO:
            t = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "densidad.py"), os.path.join(RAIZ, "src", m + ".asm")], capture_output=True, text=True, check=True).stdout
            self.assertGreaterEqual(float(re.search(r"([0-9.]+) %\s*$", t)[1]), 40.0, m)
            self.assertRegex(t, r"---- 0 rutinas por debajo del 10 %")

    def test_los_comentarios_dicen_algo(self):
        """Ninguno se queda en "vuelve", "lo aparta" o "avanza en la tabla"."""
        import contexto
        for m in CODIGO[1:]:
            t = [ln.split(" ", 2)[2] for ln in lee("src", m + ".notes").splitlines() if ln.startswith("C ")]
            self.assertEqual([x for x in t if contexto.generico(x) or x == contexto.PONE], [], m)

    def test_ninguna_rutina_llamada_sin_nombre(self):
        for m in ORG:
            self.assertEqual(re.findall(r"call L_[0-9A-F]{4}", lee("src", m + ".asm")), [], m)

    def test_segunda_linea(self):
        for m in ORG:
            self.assertRegex(lee("src", m + ".asm").splitlines()[1], r"^; CHICAGO 30'S - MSX \(Topo Soft\) - ")

    def test_nada_de_mas(self):
        self.assertEqual({os.path.basename(x)[:-4] for x in glob.glob(os.path.join(RAIZ, "src", "*.asm"))}, set(ORG))

    def test_nada_de_otros_juegos(self):
        malos = ["guillermo" + " tell", "living" + "stone", "last" + " mission", "goo" + "dy", "gonz" + "zalezz", "cor" + "sarios", "cosa " + "nostra", "cosmic" + " sheriff", "turbo" + " girl", "mega" + "nova", "phan" + "tis", "hun" + "dra", "nona" + "med", "con" + "sola"]
        for f in glob.glob(os.path.join(RAIZ, "src", "*")) + glob.glob(os.path.join(RAIZ, "tools", "*.*")) + [os.path.join(RAIZ, "Makefile")]:
            if os.path.isfile(f) and "contenido_web" not in f and not f.endswith("z80msx.dll"):
                with open(f, encoding="utf-8", errors="replace") as h:
                    t = h.read().lower()
                for x in malos:
                    self.assertNotRegex(t, r"\b%s\b" % re.escape(x), os.path.basename(f))


class Datos(unittest.TestCase):
    def test_las_calles(self):
        """Cuantas columnas tiene cada una, y que sus piezas son justo las que el juego prepara corridas."""
        self.assertEqual([len(F.mapa(c)) for c in range(4)], [60, 87, 99, 71])
        for c, a in enumerate((0xA48E, 0xA4A4, 0xA4BA, 0xA4D0)):
            usadas = {p for col in F.mapa(c) for p in col} - {0}
            self.assertLessEqual(usadas, set(F.M[a:a + 22]), c)

    def test_las_dos_listas_que_sobran(self):
        """Dos calles mas de las que hay mapa: una lista de dos piezas para cada una."""
        self.assertEqual(bytes(F.M[0xA4E6:0xA4EA]), bytes([1, 2, 1, 2]))

    def test_los_textos(self):
        t = [F.texto(a) for a in (0xA4EA, 0xA4F4, 0xA4FF, 0xA50A, 0xF8A8, 0xF8BA, 0xF8C3, 0xF8D4, 0xF8DB)]
        self.assertEqual(t, ["T TECLADO", "J JOYSTICK", "C COMIENZO", "PROGRAMADOR", "JOSE MANUEL MUÑOZ", "GRAFISTA", "ROBERTO P ACEBES", "MUSICO", "GOMINOLAS"])

    def test_las_figuras_van_seguidas(self):
        """45, y cada una acaba donde empieza la siguiente."""
        a = [F.w(F.FIGURAS + 4 * n) for n in range(F.N_FIGURAS)]
        for n in range(F.N_FIGURAS - 1):
            an, al = F.M[F.FIGURAS + 4 * n + 2], F.M[F.FIGURAS + 4 * n + 3]
            self.assertEqual(a[n] + max(1, 2 * an * al), a[n + 1], n)

    def test_todas_las_frases_se_tocan(self):
        """Las trece frases de la cancion salen en alguna de las tres voces: no hay ninguna escondida."""
        v = bytes(F.M[0xB25D:0xB2F8])
        self.assertEqual({v[k + 1] for k in range(len(v) - 1) if v[k] == 0x8C}, set(range(13)))

    def test_se_pintan_siete_balas_de_ocho(self):
        t = lee("src", "juego.asm")
        i = t.index("\npinta_las_balas:")
        self.assertIn("ld b,007h", t[i:i + 200])
        i = t.index("\nacaba_de_deshacer:")
        self.assertIn("ld b,008h", t[i:i + 1500])


if __name__ == "__main__":
    unittest.main()

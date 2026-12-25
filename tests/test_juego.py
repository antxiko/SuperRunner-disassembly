"""Lo que se comprueba ejecutando el cartucho en tools/maquina.py. Piden gcc, PIL y las ROM de un MSX2 (variable MSX2_ROMS); sin ellas, fallan."""
import json
import os
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))


def aparte(orden):
    """Cada prueba en su proceso: la maquina es una por proceso. Devuelve lo que valga la expresion, por JSON."""
    r = subprocess.run([sys.executable, "-c", "import sys, json; sys.path.insert(0, %r)\n%s\nprint('@' + json.dumps(r))" % (os.path.join(RAIZ, "tools"), orden)], capture_output=True, text=True)
    if r.returncode:
        raise AssertionError(r.stderr[-2000:])
    return json.loads([x for x in r.stdout.splitlines() if x.startswith("@")][-1][1:])


class Dibujos(unittest.TestCase):
    def test_campos(self):
        """Tres etapas enteras dibujadas desde la ROM y las mismas en la VRAM (las 21, con tools/coteja.py)."""
        r = aparte("import coteja as C\nm = C.maquina()\nr = [C.etapa(m, n) for n in (0, 4, 8)]")
        self.assertEqual([x[1] for x in r], [0, 0, 0])
        self.assertGreater(sum(x[0] for x in r), 4000000)

    def test_sala_del_final(self):
        self.assertEqual(aparte("import coteja as C\nr = C.sala()"), 0)

    def test_presentacion_y_titulo(self):
        r = aparte("""import maquina as M, dibujo as D, formatos as F
from PIL import Image
m = M.Maquina(); m.tecla(); m.pinta(); m.hasta(0xA357); m.corre(2)
P = [F.rgb(F.w(14, 0xB5C3 + 2 * i)) for i in range(16)]
j = (14, 0xB153)
e = D.emblema(P); D.texto(e, 96, 136, "PRESENTS", P, juego=j)
d = lambda a, b: sum(x != y for x, y in zip(a.getdata(), b.getdata()))
r = [d(e, m.foto())]
m.hasta(0xA396); m.corre(2)
e = Image.new("RGB", (256, 192), P[0]); D.texto(e, 64, 80, "MIKI & FUJIWARA", P, juego=j); D.texto(e, 80, 96, "PRODUCTION", P, juego=j)
r.append(d(e, m.foto()))
m.hasta(0xA105, tope=3000); m.corre(1)
t = bytes(D.trazo().getdata()); p = m.puntos(0)
r.append(sum(p[i] != t[i] for i in range(256 * 192)))""")
        self.assertEqual(r, [0, 0, 0])

    def test_figuras(self):
        """Corredores y cosas, montados desde la ROM, iguales punto por punto a lo que se ve durante la partida."""
        v = aparte("import coteja as C\nr = [list(map(str, k)) for k in C.figuras(29)]")
        self.assertGreater(len(v), 45)


class Juego(unittest.TestCase):
    def test_claves(self):
        r = aparte("import pruebas as X\nr = X.claves()")
        self.assertEqual((len(r), r["TAKE"], r["WATA"], sorted(r.values())), (20, 2, 21, list(range(2, 22))))

    def test_claves_entre_dos(self):
        r = aparte("import pruebas as X\nr = X.claves(True)")
        self.assertEqual((r["TAKE"], r["WATA"], sorted(r.values())), (1, 20, list(range(1, 21))))

    def test_teclas_secretas(self):
        r = aparte("import pruebas as X\nr = X.secretas()")
        self.assertTrue(r["parado"] and r["sigue"])
        self.assertEqual((r["CTRL+CODE+F3"], r["GRAPH+CODE+F1, etapa"], r["CAPS+F1+F2+F3"]), ([31, 31], 2, "ACF9"))
        self.assertEqual(r["ESC+F5, energia antes y despues"][1], 31)
        self.assertLess(r["ESC+F5, energia antes y despues"][0], 31)
        self.assertEqual(r["SHIFT+F2, segundos antes y despues"][1], 59)

    def test_sin_tiempo(self):
        r = aparte("import pruebas as X\nr = X.sin_tiempo()")
        self.assertEqual((r["energia"], r["CONTINUE seguiria en la etapa"]), ([0, 0], 1))

    def test_gana_el_ordenador(self):
        r = aparte("import pruebas as X\nr = X.gana_el_ordenador()")
        self.assertEqual((r["gana"], r["etapa siguiente"]), (0xCCDD, 1))

    def test_de_dos(self):
        r = aparte("import pruebas as X\nr = X.de_dos()")
        self.assertEqual((r["ordenador"], r["en_pie"], r["salta el segundo"]), (0, 3, 8))
        self.assertGreater(r["avanza el segundo"], 150)

    def test_objetos(self):
        r = aparte("import pruebas as X\nr = X.objetos()")
        self.assertTrue(r["cohete cogido detras: despedido el primero"] and r["y al que lo coge, nada"] and r["platano: resbala"])
        self.assertEqual((r["muelle, el de detras"], r["muelle, el primero"]), ([1], [255]))
        self.assertEqual([v for k, v in r.items() if k[:4] in ("aro:", "bult", "iman")], [2, 2, 2])
        self.assertEqual((r["leche"], r["frasco azul"], r["blancas"], r["enemigo contra el ordenador: energia"]), (2, 3, 10, 31))
        self.assertEqual(r["enemigo: energia"][0] - r["enemigo: energia"][1], 3)

    def test_el_final_lo_decide_los_puntos(self):
        self.assertEqual(aparte("import pruebas as X\nr = X.final_del_otro()[0]")["con_mas_puntos"], "CCDD")


class Partidas(unittest.TestCase):
    """Las teclas apuntadas, desde el encendido y sin escribir en la memoria."""

    def test_partida_entera(self):
        r = aparte("""import escenas as E, maquina as M
p = E.lee("partida.json"); m = M.Maquina(); m.tecla(); r = []
for n, ini, fin in p["etapas"]:
    E.repite(m, p["teclas"], fin, m.cuadro); r.append([m.b(0xCF14), m.b(0xCF1F), m.w(0xCD06)])
m.tecla(); m.hasta(0xACF9, tope=9000); m.hasta(0xA806, tope=30000)""")
        self.assertEqual(r, [[n, r[n][1], 0xCCBA] for n in range(20)])

    def test_roma(self):
        r = aparte("""import escenas as E, maquina as M
p = E.lee("roma.json"); m = M.Maquina(); m.tecla()
E.repite(m, p["teclas"], p["etapas"][0][2]); r = [m.b(0xCF14), m.w(0xCD06)]
m.tecla(); m.hasta(0xACF9, tope=9000)""")
        self.assertEqual(r, [20, 0xCCBA])


class Sonido(unittest.TestCase):
    def test_duraciones(self):
        r = aparte("import sonidos as S\nr = [S.saca(n)[0] for n in (1, 5, 6)] + [S.saca(7, True)[0]]")
        for a, b in zip(r, (6.34, 42.67, 27.99, 1.79)):
            self.assertAlmostEqual(a, b, delta=0.05)


if __name__ == "__main__":
    unittest.main()

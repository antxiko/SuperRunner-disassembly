"""Lo que se comprueba leyendo la ROM y el listado, sin emulador, numpy ni PIL. Hace falta haber hecho `make listado`."""
import hashlib
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
import formatos as F  # noqa: E402
import presupuesto  # noqa: E402

ASM = [os.path.join(RAIZ, "src", "superrunner_b%02X.asm" % b) for b in range(16)]
CODIGO = (0, 1, 2, 3, 14)


def lee(p):
    with open(p, encoding="utf-8") as f:
        return f.read()


def instrucciones(b):
    """[(direccion, instruccion, comentario)]"""
    r = []
    for ln in lee(ASM[b]).splitlines():
        m = re.match(r"^\t([a-z][^;]*?)\s*;([0-9a-f]{4})\b(.*)$", ln)
        if m and not ln.startswith("\tdef"):
            r.append((int(m.group(2), 16), " ".join(m.group(1).split()), m.group(3).strip(" ;")))
    return r


class Rom(unittest.TestCase):
    def test_volcado(self):
        self.assertEqual(hashlib.sha1(F.ROM).hexdigest(), "3202af113265e67e130a0b948dc167a9f9e9cc79")
        self.assertEqual((len(F.ROM), F.ROM[:2], F.w(0, 0x4002)), (0x20000, b"AB", 0x4010))

    def test_mapper_de_ascii(self):
        """El arranque esta dos veces, en el banco 0 y, enlazado aparte, en el 0x0E: los dos con 0x6800, 0x7000 y 0x7800."""
        p = bytes.fromhex("3e013200683c3200703c320078fbc9")
        self.assertEqual([i for i in range(len(F.ROM)) if F.ROM.startswith(p, i)], [0x55, 0x1D83B])

    def test_sin_anio(self):
        self.assertFalse(b"1987" in F.ROM or b"1988" in F.ROM or b"1986" in F.ROM)


class Listado(unittest.TestCase):
    def test_ni_un_byte_sin_explicar(self):
        self.assertEqual(sum(z - a for b in C.BANCOS for a, z in presupuesto.huecos(b)), 0)

    def test_comentarios(self):
        i = [x for b in CODIGO for x in instrucciones(b)]
        self.assertGreater(len(i), 16500)
        self.assertGreater(sum(bool(c) for _, _, c in i) / len(i), 0.44)

    def test_rutinas_con_nombre(self):
        """Todo lo que se llama con call tiene nombre propio, no L_XXXX."""
        for b in CODIGO:
            self.assertEqual([i for _, i, _ in instrucciones(b) if re.match(r"call .*L_[0-9A-F]{4}", i)], [])

    def test_sin_nombres_de_otro_juego(self):
        t = "".join(lee(p) for p in ASM)
        for d in ("tools", "tests", "src"):
            for n in sorted(os.listdir(os.path.join(RAIZ, d))):
                if n.endswith((".py", ".notes", ".mano", ".c", ".tsv", ".entries")) and n not in ("test_listado.py", "test_web.py"):
                    t += lee(os.path.join(RAIZ, d, n))
        for mal in ("Kimengumi", "kimengumi", "Butamaru", "Dragon Buster", "dragonbuster", "Dragon Slayer", "Zenji", "Chie", "vitalidad", "el heroe"):
            self.assertNotIn(mal, t)


class Datos(unittest.TestCase):
    def test_etapas(self):
        m = [F.mapa(n) for n in range(F.ETAPAS)]
        self.assertTrue(all(len(x) % 8 == 0 for x in m))
        self.assertEqual([F.meta(n) for n in (0, 1, 20)], [3200, 11936, 15824])
        self.assertEqual([F.minutos(n) for n in range(21)], [1, 3, 3, 1, 2, 2, 1, 2, 1, 2, 3, 2, 4, 4, 5, 3, 5, 6, 5, 5, 6])
        self.assertEqual((F.nombre(0), F.nombre(15), F.nombre(20)), ("SIND", "RAJASTHAN", "ROMA"))

    def test_claves(self):
        k = [F.clave(n) for n in range(F.CLAVES)]
        self.assertEqual((k[0], k[-1], len(set(k)), {len(x) for x in k}), ("TAKE", "WATA", 20, {4}))
        # b03:A2C1 mira 21: el puntero que hace el 21 son dos letras de TAKE, y la primera letra a la que lleva no se puede escribir
        a = F.w(3, 0xAB7B + 40)
        self.assertEqual(a, 0x4154)
        self.assertGreater(F.b(0, a), 0x5A)

    def test_mapas_sin_uso(self):
        """09:ACC2 y 0C:A10E se descomprimen en columnas enteras, y ninguna tabla lleva a ellos."""
        for b, a, n, col in ((9, 0xACC2, 393, 532), (12, 0xA10E, 292, 342)):
            self.assertEqual(len(F.suelta(F.ROM, F.o(b, a), n)), 8 * col)
            self.assertNotIn((b, a), [(F.b(0, 0x4B59 + 5 * k), F.w(0, 0x4B5A + 5 * k)) for k in range(21)])

    def test_casillas_repetidas(self):
        """0D:A309: los mismos 72 dibujos y colores que UTTAR (06:BABA)."""
        p = F.o(13, 0xA309)
        n1, n2 = F.w(13, 0xA309), F.w(13, 0xA30B)
        self.assertEqual((F.suelta(F.ROM, p + 4, n1), F.suelta(F.ROM, p + 4 + n1, n2)), F.casillas(5))

    def test_cola_del_banco_3(self):
        self.assertEqual(F.ROM[0x75BF:0x8000], F.ROM[0x55C6:0x55C6 + 0xA41])

    def test_sonidos_pedidos(self):
        """Los bits de 0xCF88 que se encienden en la carrera: todos menos el 0x0080, que lo piden los creditos por la direccion que reciben."""
        bits = set()
        for b in CODIGO:
            l = instrucciones(b)
            for k, (_, i, _) in enumerate(l[:-2]):
                m = re.match(r"or 0?([0-9a-f]+)h", i)
                if m and l[k + 2][1] == "ld (0cf88h),hl":
                    bits.add(int(m.group(1), 16) << (8 if l[k + 1][1] == "ld h,a" else 0))
        self.assertEqual(bits | {0x4000}, {1 << i for i in range(16)} - {0x80})
        c = [i for _, i, _ in instrucciones(14)]
        k = c.index("ld hl,(0ec4ah)")
        self.assertEqual((c[k - 1], c[k + 1]), ("ld a,080h", "ld (hl),a"))

    def test_textos(self):
        v = [x.rstrip("\n").split("\t") for x in lee(os.path.join(RAIZ, "tools", "traducciones.tsv")).splitlines()][1:]
        self.assertGreater(len(v), 80)
        for d, o, es, en in v:
            b, a = d.split(":")
            self.assertEqual(F.cadena(int(b, 16), int(a, 16)).decode("ascii"), o)
            self.assertTrue(es and en)

    def test_partida_guardada(self):
        """Solo teclas: cuadro y que se aprieta."""
        p = json.loads(lee(os.path.join(RAIZ, "tools", "partida.json")))
        self.assertEqual([e[0] for e in p["etapas"]], list(range(20)))
        self.assertTrue(all(len(x) == 2 and isinstance(x[0], int) and re.fullmatch(r"(|[a-zA-Z+]+)", x[1]) for x in p["teclas"]))


if __name__ == "__main__":
    unittest.main()

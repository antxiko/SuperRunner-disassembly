#!/usr/bin/env python3
"""Que bytes de la ROM se leen o se ejecutan en la partida entera, el final, los creditos, ROMA, el titulo con las tres demostraciones y una
partida de dos: para lo que se da por no usado. Uso: lecturas.py"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402

DUDAS = {"mapa 0C:A10E": (12, 0xA10E, 292), "mapa 09:ACC2": (9, 0xACC2, 393), "letras 0D:A309": (13, 0xA309, 0x265), "caracol 0A:AF28": (10, 0xAF28, 80), "bota 0B:AF78": (11, 0xAF78, 80), "letrero 0F:B9D0": (15, 0xB9D0, 80),
         "colores 04:BED2": (4, 0xBED2, 85), "color 04:BF91": (4, 0xBF91, 18), "sonido 01:74B6": (1, 0x74B6, 20), "cola 03:B5BF": (3, 0xB5BF, 2625), "cabecera 0E:B7E6": (14, 0xB7E6, 16)}


def mide():
    tot = bytearray(0x20000)

    def suma(m):
        for i in range(0x20000):
            tot[i] |= m.hecho[i] << 1 | m.leido[i]
    m = M.Maquina()
    p = E.lee("partida.json")
    m.tecla()
    E.repite(m, p["teclas"], p["etapas"][-1][2])
    m.tecla()
    m.hasta(0xA806, tope=60000)
    suma(m)
    m = M.Maquina()
    p = E.lee("roma.json")
    m.tecla()
    E.repite(m, p["teclas"], p["fin"])
    suma(m)
    m = M.Maquina()
    m.tecla()
    m.corre(16000)
    suma(m)
    return tot


if __name__ == "__main__":
    t = mide()
    for n, (b, a, k) in DUDAS.items():
        print("%-20s %d de %d bytes leidos o ejecutados" % (n, sum(1 for x in t[F.o(b, a):F.o(b, a) + k] if x), k))
    print("toda la ROM: %d ejecutados (principio de instruccion), %d leidos como datos" % (sum(x >> 1 for x in t), sum(x & 1 for x in t)))

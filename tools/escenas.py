#!/usr/bin/env python3
"""Los GIF jugados: el cartucho en tools/maquina.py, solo con teclas (los guiones de partida.json y roma.json, o los de aqui). Uno de cada tres
cuadros, a 20 por segundo: el ritmo del MSX, parpadeo de los sprites incluido.

Uso: escenas.py <carpeta> [nombre...]"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402
import pruebas as X  # noqa: E402


class Camara:
    def __init__(self, m, cada=3):
        self.m, self.cada, self.f, self.on, self.k = m, cada, [], False, 0
        m.cada = self.mira

    def mira(self, m):
        if self.on:
            if self.k % self.cada == 0:
                self.f.append(m.foto())
            self.k += 1

    def graba(self, si=True):
        self.on, self.k = si, 0
        self.m.pinta(si)
        if si:
            self.f = []

    def guarda(self, ruta, salta=1):
        """Un GIF de 32 colores como mucho, con los cuadros repetidos juntos."""
        from PIL import Image
        f, dur = [], []
        for im in self.f[::salta]:
            b = im.tobytes()
            if f and f[-1][0] == b:
                dur[-1] += self.cada * salta * 1000 / 60
            else:
                f.append((b, im))
                dur.append(self.cada * salta * 1000 / 60)
        cs = {}
        for _, im in f:
            for n, c in im.getcolors(70000):
                cs[c] = cs.get(c, 0) + n
        cs = sorted(cs, key=cs.get, reverse=True)[:255]
        pal = Image.new("P", (1, 1))
        pal.putpalette([x for c in cs for x in c] + [0] * (768 - 3 * len(cs)))
        q = [im.quantize(palette=pal, dither=Image.NONE) for _, im in f]
        q[0].save(ruta, save_all=True, append_images=q[1:], duration=[round(d) for d in dur], loop=0, optimize=False)
        print("%-34s %4d imagenes, %6.1f s, %5d KB" % (os.path.basename(ruta), len(q), sum(dur) / 1000, os.path.getsize(ruta) // 1024), flush=True)


def repite(m, guion, hasta, desde=0):
    """Aprieta las teclas apuntadas, cada una en su cuadro, y nada mas."""
    for c, k in guion:
        if c < desde or c >= hasta:
            continue
        m.corre(c - m.cuadro)
        m.tecla(*(k.split("+") if k else []))
    m.corre(hasta - m.cuadro)


def lee(n):
    with open(os.path.join(AQUI, n), encoding="utf-8") as f:
        return json.load(f)


def presentacion(d):
    m = M.Maquina()
    m.tecla()
    m.hasta(0xA33C)                                  # la pantalla ya esta en negro
    c = Camara(m)
    c.graba()
    m.hasta(0x4EB6)
    c.guarda(os.path.join(d, "jugado_presentacion.gif"), 2)
    c.graba()
    m.hasta(0x4ED9, tope=9000)
    c.guarda(os.path.join(d, "jugado_titulo.gif"), 2)
    for i, n in enumerate((0, 2, 4)):                # la demostracion que toca detras de cada titulo
        c.graba(False)
        m.hasta(0x4F85, tope=9000)
        assert m.b(0xCF14) == n
        while not m.b(0xCF20):
            m.corre(1)
        m.corre(60)
        c.graba()
        m.corre(600)
        c.guarda(os.path.join(d, "jugado_demostracion_%d.gif" % (i + 1)))
        c.graba(False)
        m.hasta(0x4ECA, tope=30000)


def menu(d):
    j = X.al_menu()
    m = j.m
    c = Camara(m)
    c.graba()
    m.corre(40)
    X.toca(j, "abajo", 4, 30)
    X.toca(j, "arriba", 4, 30)
    X.toca(j, "A", 4, 2)
    X.espera_menu(j)
    m.corre(30)
    X.toca(j, "abajo", 4, 20)
    X.toca(j, "abajo", 4, 20)
    X.toca(j, "A", 6, 30)
    for ch in "WATA":
        while m.b(0xD095) != ord(ch) - 65:
            j.pon("derecha" if (ord(ch) - 65 - m.b(0xD095)) % 28 <= 14 else "izquierda")
            m.corre(1)
        j.pon("")
        m.corre(20)
        X.toca(j, "A", 3, 20)
    m.hasta(0x4F6C)
    c.guarda(os.path.join(d, "jugado_menu_y_clave.gif"), 2)


def partida(d):
    """De cada etapa: la salida, un trozo de en medio y la llegada; y detras, el final y los creditos."""
    p = lee("partida.json")
    m = M.Maquina()
    c = Camara(m)
    m.tecla()
    for n, ini, fin in p["etapas"]:
        t = os.path.join(d, "jugado_%02d_%s" % (n + 1, F.nombre(n).lower()))
        medio = ini + (fin - ini) // 2
        for ruta, x, y in ((t + ".gif", medio, medio + 420), (t + "_llegada.gif", fin - 60, fin + 300)):
            if os.path.exists(ruta) or ruta.endswith("llegada.gif") and n not in (0, 19):
                continue                              # borrar los que haya para volver a hacerlos
            repite(m, p["teclas"], x, m.cuadro)
            assert m.b(0xCF14) == n and m.b(0xCF20)
            c.graba()
            repite(m, p["teclas"], y, m.cuadro)
            c.guarda(ruta)
            c.graba(False)
    repite(m, p["teclas"], p["fin"], m.cuadro)
    if len(p["etapas"]) == 20:
        final(d, m, c)


def final(d, m, c):
    m.tecla()
    m.hasta(0xACF9, tope=9000)
    c.graba()
    m.hasta(0xA69C, tope=9000)
    c.guarda(os.path.join(d, "jugado_final.gif"), 2)
    c.graba()
    m.hasta(0xA806, tope=30000)
    m.corre(60)
    c.guarda(os.path.join(d, "jugado_creditos.gif"), 2)


def roma(d):
    p = lee("roma.json")
    m = M.Maquina()
    c = Camara(m)
    m.tecla()
    fin = p["etapas"][0][2]
    repite(m, p["teclas"], fin - 2400)
    c.graba()
    repite(m, p["teclas"], fin - 1980, m.cuadro)
    c.guarda(os.path.join(d, "jugado_21_roma.gif"))


def de_dos(d):
    """Dos personas: el segundo, con el mando 2."""
    j = X.en_carrera(dos=True)
    m = j.m
    c = Camara(m)
    c.graba()
    for k, n in (("derecha+derecha2", 100), ("derecha+derecha2+A2", 30), ("derecha+derecha2", 90), ("derecha+A+derecha2", 30), ("derecha+derecha2+B2", 20), ("derecha+derecha2", 150)):
        j.pon(k)
        m.corre(n)
    c.guarda(os.path.join(d, "jugado_dos_jugadores.gif"))


def fin_de_la_partida(d):
    j = X.en_carrera(dos=True)
    m = j.m
    c = Camara(m)
    m.corre(3400)
    c.graba()
    m.hasta(0x4F45, tope=9000)
    c.guarda(os.path.join(d, "jugado_fin_de_la_partida.gif"))


def del_otro(d):
    """El final con el rival por delante: escribe sus puntos en la memoria."""
    _, j = X.final_del_otro()
    j.m.hasta(0xADBA)
    c = Camara(j.m)
    c.graba()
    j.m.corre(1100)
    c.guarda(os.path.join(d, "final_si_el_rival_tiene_mas_puntos.gif"), 2)


if __name__ == "__main__":
    for n in sys.argv[2:] or ("presentacion", "menu", "de_dos", "fin_de_la_partida", "del_otro", "roma", "partida"):
        globals()[n](sys.argv[1])

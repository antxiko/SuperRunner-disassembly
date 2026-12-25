#!/usr/bin/env python3
"""Juega una partida entera de Super Runner contra el ordenador y guarda SOLO las teclas, en tools/partida.json.

El buscador prueba en una copia de la maquina (guarda y recupera el estado) unos cuantos planes de teclas, los puntua leyendo la RAM y se queda
con el mejor; no escribe nunca en la memoria. La partida se repite despues desde el encendido con las teclas apuntadas y nada mas (repite()).

Lo que mira, segun el listado: X del corredor 0xCCBA, Y 0xCCC2, estado 0xCCC4, lleva la pelota 0xCCCD, energia 0xCCD4; la pelota 0xCE0A / 0xCDF4,
su estado 0xCDF3; la meta 0xCF12; carrera en marcha 0xCF20; ganador 0xCD06.

Uso:  jugador.py [semilla]       juega de principio a fin
"""
import json
import os
import random
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import maquina as Q  # noqa: E402

SALIDA = os.path.join(AQUI, "partida.json")
ACCIONES = ["derecha", "derecha+A", "derecha+B", "izquierda", "izquierda+B", "izquierda+A", "A", "B", "abajo", ""]
PESOS = [10, 6, 5, 2, 1, 1, 1, 1, 1, 1]


class Jugador:
    def __init__(self, m, semilla=1, dice=print):
        self.m, self.az, self.dice = m, random.Random(semilla), dice
        self.teclas = []                              # [cuadro, teclas]: lo que hay que apretar

    # ------------------------------------------------- las teclas, apuntadas
    def pon(self, k):
        if not self.teclas or self.teclas[-1][1] != k:
            self.teclas.append([self.m.cuadro, k])
        self.m.tecla(*(k.split("+") if k else []))

    def plan(self, p):
        for k, n in p:
            self.pon(k)
            self.m.corre(n)

    # ------------------------------------------------- lo que vale un sitio
    def vale(self):
        m = self.m
        en = m.b(0xCCD4)
        if m.b(0xCF20) == 0:
            if m.b(0xCF1F):
                return 1e6 if m.w(0xCD06) == 0xCCBA else -1e6
            return -2e6 + en
        x, y, est = m.w(0xCCBA), m.b(0xCCC2), m.b(0xCCC4)
        bola, by = m.w(0xCE0A), m.b(0xCDF4)
        rx = m.w(0xCCDD)
        v = 6 * min(en, 24) + (40 if m.b(0xCCD2) else 0) * 6 + (150 if m.b(0xCCCE) >= 2 else 0) - (120 if est in (11, 12, 13, 14) else 0)
        if en < 6:
            v -= 150 * (6 - en)
        if m.b(0xCCCD):
            v += 1500 + 1.0 * x + 0.3 * max(-100, min(x - rx, 250))
        elif m.b(0xCDF3) == 0:
            v += 0.5 * x
        else:
            v += 0.6 * bola - 1.0 * abs(bola - x) - 0.8 * abs(by - y - 8) - 0.6 * max(0, bola - 0) * (m.b(0xCCF0) != 0)
            if m.b(0xCCF0):                            # la lleva el ordenador: cuanto mas cerca de la meta, peor
                v -= 0.4 * bola
        return v

    def azar(self, largo):
        p, n = [], 0
        while n < largo:
            k = self.az.choices(ACCIONES, PESOS)[0]
            d = self.az.choice([4, 8, 12, 16, 24, 40])
            p.append((k, d))
            n += d
        return p

    # ------------------------------------------------- una etapa
    def etapa(self, probar=26, largo=110, firme=36):
        """De la salida al ganador. True si gana."""
        m = self.m
        mejor_plan = None
        ini = m.cuadro
        while m.b(0xCF20) and not m.b(0xCF1F):
            e, base = m.guarda(), len(self.teclas)
            ult = list(self.teclas)
            cand = [[("derecha", largo)], [("derecha+B", 8), ("derecha", 8)] * (largo // 16), [("derecha+A", 24), ("derecha", 8)] * (largo // 32 + 1),
                    [("izquierda", 24), ("izquierda+B", 8), ("derecha", largo - 32)]]
            if mejor_plan:
                cand.insert(0, mejor_plan)
            r = []
            for i in range(probar):
                p = cand[i] if i < len(cand) else (self.muta(r) if r and self.az.random() < .4 else self.azar(largo))
                m.carga(e)
                self.teclas = list(ult)
                s = 0
                for k, n in p:
                    self.pon(k)
                    m.corre(n)
                    if m.b(0xCF20) == 0:
                        break
                s = self.vale()
                r.append((s, i, p))
            s, _, p = max(r)
            m.carga(e)
            self.teclas = ult
            q, n = [], 0
            resto = list(p)
            while resto and n < firme:
                k, d = resto.pop(0)
                t = min(d, firme - n)
                q.append((k, t))
                n += t
                if t < d:
                    resto.insert(0, (k, d - t))
            self.plan(q)
            mejor_plan = resto + [("derecha", firme)]
        return m.b(0xCF1F) and m.w(0xCD06) == 0xCCBA

    def muta(self, r):
        p = list(max(r)[2])
        i = self.az.randrange(len(p))
        p[i] = (self.az.choices(ACCIONES, PESOS)[0], self.az.choice([4, 8, 16, 24]))
        return p


def empieza(j):
    """El titulo, PLAYER1 VS COMPUTER y START, con espacio y nada mas."""
    m = j.m
    j.pon("")
    m.hasta(0x4ECA)
    m.corre(60)
    j.pon("A")
    m.hasta(0x4EE5)
    m.corre(1)
    j.pon("")
    for _ in range(2):
        m.hasta(0xA345)                               # el menu espera
        m.corre(4)
        j.pon("A")
        m.corre(6)
        j.pon("")
        m.corre(60)


def a_la_salida(j, tope=6000):
    m = j.m
    j.pon("")
    fin = m.cuadro + tope
    while m.cuadro < fin and not m.b(0xCF20):
        m.corre(1)
    return bool(m.b(0xCF20))


def main(argv):
    m = Q.Maquina()
    j = Jugador(m, int(argv[1]) if len(argv) > 1 else 1)
    empieza(j)
    marcas = []
    while True:
        assert a_la_salida(j)
        n, ini = m.b(0xCF14), m.cuadro
        e, t = m.guarda(), list(j.teclas)
        for vez in range(12):
            if vez:
                m.carga(e)
                j.teclas = list(t)
                j.az.seed(1000 * n + vez)
            if j.etapa(probar=26 + 8 * vez):
                break
            print("etapa %d: intento %d perdido, x %d de %d, energia %d" % (n + 1, vez + 1, m.w(0xCCBA), m.w(0xCF12), m.b(0xCCD4)), flush=True)
        else:
            return 1
        print("etapa %d ganada en %d cuadros; energia %d, tiempo %d:%02d, puntos %d" % (
            n + 1, m.cuadro - ini, m.b(0xCCD4), m.b(0xCF22), m.b(0xCF23), 10 * m.w(0xCCBE)), flush=True)
        marcas.append([n, ini, m.cuadro])
        j.pon("")
        json.dump(dict(teclas=j.teclas, etapas=marcas, fin=m.cuadro), open(SALIDA, "w", encoding="utf-8"))
        if n == 19:
            break
    m.corre(1200)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

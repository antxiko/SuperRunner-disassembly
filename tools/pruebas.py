#!/usr/bin/env python3
"""Lo que se afirma del juego y no se ve en la partida, comprobado con las teclas desde el encendido. Donde se escribe en la memoria, se dice.

Uso:  pruebas.py [nombre]"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402


def al_menu():
    j = J.Jugador(M.Maquina())
    m = j.m
    j.pon("")
    m.hasta(0x4ECA)
    m.corre(60)
    j.pon("A")
    m.hasta(0x4EE5)
    m.corre(1)
    j.pon("")
    m.hasta(0xA345)
    m.corre(4)
    return j


def toca(j, k, n=4, luego=6):
    j.pon(k)
    j.m.corre(n)
    j.pon("")
    j.m.corre(luego)


def espera_menu(j):
    j.m.corre(8)
    j.m.hasta(0xA345)
    j.m.corre(4)


def con_clave(clave, dos=False):
    """PASSWORD, letra a letra con los cursores y el espacio. Devuelve el jugador, con la etapa montandose."""
    j = al_menu()
    m = j.m
    if dos:
        toca(j, "abajo")
    toca(j, "A")
    espera_menu(j)
    toca(j, "abajo")
    toca(j, "abajo")
    j.pon("A")
    m.hasta(0xA0C2)
    m.corre(4)
    j.pon("")
    m.corre(30)
    for c in clave:
        v = ord(c) - 65
        while m.b(0xD095) != v:
            d = (v - m.b(0xD095)) % 28
            j.pon("derecha" if d <= 14 else "izquierda")
            a = m.b(0xD095)
            while m.b(0xD095) == a:
                m.corre(1)
            j.pon("")
            m.corre(3)
        m.corre(20)
        j.pon("A")
        m.corre(3)
        j.pon("")
        m.corre(20)
    return j


def claves(dos=False):
    """{clave: etapa a la que lleva, contando desde 1}"""
    r = {}
    for n in range(F.CLAVES):
        j = con_clave(F.clave(n), dos)
        j.m.hasta(0x4F55)
        r[F.clave(n)] = j.m.b(0xCF14) + 1
    return r


def en_carrera(clave=None, dos=False):
    if clave:
        j = con_clave(clave, dos)
    else:
        j = al_menu()
        if dos:
            toca(j, "abajo")
        toca(j, "A")
        espera_menu(j)
        toca(j, "A")
    assert J.a_la_salida(j)
    return j


def pausa(j):
    toca(j, "ESC", 3, 6)
    j.m.corre(4)


def secretas():
    """Las combinaciones de teclas, en la primera etapa."""
    r = {}
    j = en_carrera()
    m = j.m
    m.corre(600)
    e0 = m.guarda()
    r["energia antes"] = (m.b(0xCCD4), m.b(0xCCF7))
    pausa(j)
    c = m.b(0xCF17)
    m.corre(60)
    r["parado"] = m.b(0xCF17) == c
    toca(j, "CTRL+KANA+F3", 4, 10)
    r["CTRL+CODE+F3"] = (m.b(0xCCD4), m.b(0xCCF7))
    s = m.b(0xCF23)
    toca(j, "SHIFT+F2", 30, 5)
    r["SHIFT+F2, segundos antes y despues"] = (s, m.b(0xCF23))
    toca(j, "ESC", 3, 20)
    r["sigue"] = m.b(0xCF17) != c
    m.carga(e0)
    pausa(j)
    j.pon("GRAPH+KANA+F1".replace("GRAPH", "B"))
    m.corre(4)
    j.pon("")
    m.hasta(0x4F55)
    r["GRAPH+CODE+F1, etapa"] = m.b(0xCF14) + 1
    m.carga(e0)
    pausa(j)
    j.pon("CAPS+F1+F2+F3")
    m.corre(4)
    j.pon("")
    r["CAPS+F1+F2+F3"] = "%04X" % m.hasta(0xACF9)
    m.carga(e0)
    a = m.b(0xCCD4)
    j.pon("ESC+F5")
    m.corre(6)
    j.pon("")
    m.corre(6)
    r["ESC+F5, energia antes y despues"] = (a, m.b(0xCCD4))
    return r


def sin_tiempo():
    """Dos personas quietas en la etapa 1: a los 60 segundos del reloj, los dos a cero y fin de la partida."""
    j = en_carrera(dos=True)
    m = j.m
    c = m.cuadro
    m.hasta(0x5037, tope=9000)
    r = dict(segundos=round((m.cuadro - c) / 59.92, 1), energia=(m.b(0xCCD4), m.b(0xCCF7)))
    m.hasta(0x4EE0)
    r["CONTINUE seguiria en la etapa"] = m.b(0xCF14) + 1
    return r


def gana_el_ordenador():
    """Quieto contra el ordenador: llega el, y la etapa se repite."""
    j = en_carrera()
    m = j.m
    c = m.cuadro
    m.hasta(0xAA35, tope=9000)
    r = dict(segundos=round((m.cuadro - c) / 59.92, 1), gana=m.z.l | m.z.h << 8)
    m.hasta(0x4F55, tope=9000)
    r["etapa siguiente"] = m.b(0xCF14) + 1
    return r


def de_dos():
    """Dos personas en la etapa 1: quien lleva la pelota gana energia y el otro la pierde; el segundo corre con el mando 2."""
    j = en_carrera(dos=True)
    m = j.m
    r = dict(ordenador=m.b(0xCCF9), en_pie=m.b(0xCF1E))
    x = m.w(0xCCDD)
    j.pon("derecha2")
    m.corre(120)
    j.pon("")
    r["avanza el segundo"] = m.w(0xCCDD) - x
    j.pon("A2")
    m.corre(6)
    r["salta el segundo"] = m.b(0xCCE7)
    j.pon("")
    m.corre(600)
    r["energia"] = (m.b(0xCCD4), m.b(0xCCF7))
    return r


def insiste(j, veces=12):
    """El buscador, con otra semilla cada vez que pierde (vuelve a la salida guardada)."""
    e, t = j.m.guarda(), list(j.teclas)
    for v in range(veces):
        if v:
            j.m.carga(e)
            j.teclas = list(t)
            j.az.seed(v)
        if j.etapa(probar=26 + 8 * v):
            return True
        print("intento %d perdido, x %d de %d" % (v + 1, j.m.w(0xCCBA), j.m.w(0xCF12)), flush=True)
    return False


def tope_de_dos():
    """Entre dos personas, la decima etapa (clave IMMA) se repite; gana el primero jugando con el buscador."""
    j = en_carrera("IMMA", dos=True)
    m = j.m
    r = dict(etapa=m.b(0xCF14) + 1)
    r["gana"] = insiste(j)
    j.pon("")
    m.hasta(0x4F55, tope=6000)
    r["la siguiente"] = m.b(0xCF14) + 1
    return r


def roma():
    """La etapa 21, con la clave WATA, ganada con el buscador; devuelve tambien las teclas."""
    j = en_carrera("WATA")
    m = j.m
    r = dict(etapa=m.b(0xCF14) + 1)
    r["gana"] = insiste(j)
    j.pon("")
    ini = m.cuadro
    r["llega a"] = "%04X" % m.hasta(0xACF9, 0x4F55, tope=9000)
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "roma.json"), "w", encoding="utf-8") as f:
        json.dump(dict(teclas=j.teclas, etapas=[[20, 0, ini]], fin=m.cuadro), f)
    return r, j


def final_del_otro():
    """La pantalla del final con el segundo corredor por delante en puntos. ESCRIBE en la memoria los puntos."""
    j = en_carrera()
    m = j.m
    pausa(j)
    j.pon("CAPS+F1+F2+F3")
    m.hasta(0x4F0E)
    j.pon("")
    m.pon(0xCCE1, 0x10, 0x27)
    m.hasta(0xADB4)
    r = dict(con_mas_puntos="%04X" % m.w(0xD0B6))
    return r, j


def nueva(m, tipo, x, y):
    """Llama a b01:755B para crear una cosa, y sigue la carrera. Escribe en la memoria (y en el PC)."""
    m.hasta(0x4F85)
    m.pon(0xF100, 0x21, y, 0, 0xE5, 0x01, x & 255, x >> 8, 0x1E, 1, 0x3E, tipo, 0xCD, 0x5B, 0x75, 0xC1, 0xC3, 0x85, 0x4F)
    m.z.pc = 0xF100
    m.hasta(0x4F85)


def objetos():
    """Lo que hace cada objeto segun quien lo toque, en la etapa 1. ESCRIBE en la memoria: pone el objeto encima del corredor."""
    r = {}
    base = en_carrera()
    m = base.m
    base.pon("izquierda")
    m.corre(40)
    base.pon("")
    m.corre(130)
    ini = m.guarda()
    r["el ordenador va delante"] = m.w(0xCCDD) > m.w(0xCCBA)

    def mira(tipo, quien, cuadros, que):
        m.carga(ini)
        nueva(m, tipo, m.w(quien), m.b(quien + 8) + (0 if tipo in (0x13, 0x1D) else 8))
        v = []
        for _ in range(cuadros):
            m.corre(1)
            v.append(que())
        return v
    yo, el = 0xCCBA, 0xCCDD
    r["cohete cogido detras: despedido el primero"] = 12 in mira(0x18, yo, 400, lambda: m.b(el + 10))
    r["y al que lo coge, nada"] = 12 not in mira(0x18, yo, 400, lambda: m.b(yo + 10))
    v = mira(0x13, yo, 60, lambda: (m.b(yo + 10), m.b(yo + 14)))
    r["muelle, el de detras"] = [d for e, d in v if e == 12][:1]
    v = mira(0x13, el, 60, lambda: (m.b(el + 10), m.b(el + 14)))
    r["muelle, el primero"] = [d for e, d in v if e == 12][:1]
    r["aro: velocidad mayor del primero en los ultimos 60 cuadros"] = max(mira(0x19, el, 200, lambda: m.b(el + 17))[60:])
    r["bulto: igual"] = max(mira(0x1C, el, 200, lambda: m.b(el + 17))[60:])
    r["iman: igual"] = max(mira(0x1A, el, 200, lambda: m.b(el + 17))[60:])
    r["platano: resbala"] = 13 in mira(0x1B, yo, 600, lambda: m.b(el + 10))
    r["leche"] = max(mira(0x10, yo, 30, lambda: m.b(yo + 20)))
    r["frasco azul"] = max(mira(0x16, yo, 30, lambda: m.b(yo + 20)))
    r["blancas"] = max(mira(0x17, yo, 30, lambda: m.b(yo + 24)))
    e = m.b(yo + 26)
    r["enemigo: energia"] = (e, min(mira(0x03, yo, 60, lambda: m.b(yo + 26))))
    r["enemigo contra el ordenador: energia"] = min(mira(0x03, el, 60, lambda: m.b(el + 26)))
    return r


if __name__ == "__main__":
    for n in sys.argv[1:] or ("claves", "secretas", "sin_tiempo", "de_dos"):
        r = globals()[n]()
        print(n, r[0] if isinstance(r, tuple) else r, flush=True)

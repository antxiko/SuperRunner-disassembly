#!/usr/bin/env python3
"""Dibuja desde la ROM, con PIL: campos enteros, figuras, letras y pantallas fijas. No ejecuta nada; tools/coteja.py lo compara con la VRAM."""
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402


def letra_a_letra(px, x0, y0, d, c, P):
    """8 x 8: ocho bytes de dibujo y ocho de color (dos colores por linea)."""
    for j in range(8):
        a, b = d[j], c[j]
        for i in range(8):
            px[x0 + i, y0 + j] = P[b >> 4 if a >> (7 - i) & 1 else b & 15]


def campo(n, m=None, x0=0, x1=None, P=None, otra=False):
    """Las columnas x0 a x1 de la etapa n, 256 puntos de alto; m, otro mapa. otra: con el segundo dibujo de las casillas animadas."""
    m = m or F.mapa(n)
    pal, f = F.fondo(n)
    P = P or [F.rgb(v) for v in pal]
    d, c = (bytes(x) + bytes(2048) for x in F.casillas(n))
    cambia = dict(F.animadas(n)) if otra else {}
    x1 = len(m) // 8 if x1 is None else x1
    im = Image.new("RGB", ((x1 - x0) * 16, 256))
    px, hechas = im.load(), {}
    for x in range(x0, x1):
        for y in range(16):
            t = F.casilla(m, f, x, y)
            t = cambia.get(t, t)
            if t not in hechas:
                k = Image.new("RGB", (16, 16))
                q = k.load()
                for i in range(4):
                    v = (4 * t + i) & 255
                    letra_a_letra(q, (i & 1) * 8, (i >> 1) * 8, d[8 * v:8 * v + 8], c[8 * v:8 * v + 8], P)
                hechas[t] = k
            im.paste(hechas[t], ((x - x0) * 16, y * 16))
    return im


def pon(im, fig, x, y, P, z=1, espejo=False):
    """Una figura (filas de colores o None) encima de una imagen."""
    px = im.load()
    for j, fila in enumerate(fig):
        for i, c in enumerate(reversed(fila) if espejo else fila):
            if c is not None:
                for a in range(z):
                    for b in range(z):
                        q, r = x + i * z + a, y + j * z + b
                        if 0 <= q < im.width and 0 <= r < im.height:
                            px[q, r] = P[c]


# el dibujo de cada objeto comun, en el banco 0x0F
COMUN = {0x10: 0xB390, 0x11: 0xB3E0, 0x12: 0xB430, 0x13: 0xBC50, 0x14: 0xB570, 0x15: 0xBBB0, 0x16: 0xB520, 0x17: 0xAF80, 0x18: 0xB6B0, 0x19: 0xB750, 0x1A: 0xB660, 0x1B: 0xBB10, 0x1C: 0xBA70, 0x1D: 0xBCA0}


def figura(dec, tipo, cuadro=0):
    """La cosa `tipo` del decorado, tal como esta en la ROM (sin dar la vuelta)."""
    if tipo >= 0x10:
        return F.cosa(15, COMUN[tipo])
    k, l = F.figuras(dec)
    return F.cosa(k, l[[0, 4, 8, 12, 16, 20][tipo] + cuadro], F.b(1, 0x753B + tipo) == 2)


def campo_con_cosas(n):
    """La etapa entera con lo que hay puesto; lo escondido en un bloque, con un marco blanco."""
    m = F.mapa(n)
    im = campo(n, m)
    P = [F.rgb(v) for v in F.fondo(n)[0]]
    for x, y, t, dentro in F.cosas(m):
        if dentro:
            im.paste((255, 255, 255), (x * 16, y * 16, x * 16 + 16, y * 16 + 16))
            im.paste((60, 60, 60), (x * 16 + 1, y * 16 + 1, x * 16 + 15, y * 16 + 15))
        pon(im, figura(n % 10, t), x * 16, y * 16, P)
    return im


def texto(im, x, y, s, P, tinta=15, fondo=None, juego=(15, 0xBD40)):
    """Letras de 8 x 8 (b00:4A49)."""
    px = im.load()
    for k, c in enumerate(s):
        d = F.trozo(juego[0], juego[1] + 8 * (ord(c) - 32), 8)
        for j in range(8):
            for i in range(8):
                on = d[j] >> (7 - i) & 1
                if (on or fondo is not None) and 0 <= x + 8 * k + i < im.width and 0 <= y + j < im.height:
                    px[x + 8 * k + i, y + j] = P[tinta if on else fondo]


def trazo(cuantos=None):
    """El logotipo (b0E:A0CD y b0E:A2AD): por cada punto, un circulo de 10 lineas; devuelve indices de color, 256 x 212."""
    im = Image.new("L", (256, 212))
    px, p, col, k = im.load(), F.o(14, 0xAE43), 1, 0
    ini, n = F.trozo(14, 0xA299, 10), F.trozo(14, 0xA2A3, 10)
    while F.ROM[p] != 0xFF and (cuantos is None or k < cuantos):
        x, y = F.ROM[p], F.ROM[p + 1]
        for l in range(9, -1, -1):
            for i in range(n[l]):
                q = (x + ini[l] & 0xFF) + i
                if q < 256 and y + l < 212:
                    px[q, y + l] = col
        col = col + 1 if col + 1 < 16 else 1
        p, k = p + 2, k + 1
    return im


def puntos_del_trazo():
    return (F.ROM.index(0xFF, F.o(14, 0xAE43)) - F.o(14, 0xAE43)) // 2


def emblema(P):
    """b0E:A3C1: el emblema de Pony Canyon y su letrero, 256 x 192."""
    im = Image.new("RGB", (256, 192), P[0])
    px = im.load()
    for i in range(9):
        a = F.w(14, 0xA3A3 + 2 * i)
        for k in range(4):
            v = 4 * i + k
            letra_a_letra(px, (a % 32 + (k & 1)) * 8, (a // 32 + (k >> 1)) * 8, F.trozo(14, 0xB32B + 8 * v, 8), F.trozo(14, 0xB44B + 8 * v, 8), P)
    for i in range(11):
        letra_a_letra(px, (11 + i) * 8, 14 * 8, F.trozo(14, 0xB56B + 8 * i, 8), bytes([0xF1] * 8), P)
    return im


def reduce(im, k):
    return im.resize((max(1, im.width // k), max(1, im.height // k)), Image.BOX)

#!/usr/bin/env python3
"""Los formatos de Super Runner, leidos de la ROM: mapas, casillas, fondos, paletas, figuras y letras. Sin PIL ni numpy.

Direcciones: (banco, direccion en la ventana). Cada funcion cita la rutina que transcribe."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "superrunner.rom"), "rb") as _f:
    ROM = _f.read()


def o(banco, a):
    return banco * 0x2000 + (a & 0x1FFF)


def b(banco, a):
    return ROM[o(banco, a)]


def w(banco, a):
    return ROM[o(banco, a)] | ROM[o(banco, a) + 1] << 8


def trozo(banco, a, n):
    return ROM[o(banco, a):o(banco, a) + n]


def cadena(banco, a):
    p = o(banco, a)
    return ROM[p:ROM.index(0, p)]


def suelta(d, p, n):
    """b00:45AB. n bytes comprimidos desde p: 0x80+k, el byte siguiente k + 3 veces; k, los k siguientes tal cual."""
    fin, r = p + n, bytearray()
    while p != fin:
        k = d[p]
        if k & 0x80:
            r += bytes([d[p + 1]]) * ((k & 0x7F) + 3)
            p += 2
        else:
            r += d[p + 1:p + 1 + k]
            p += 1 + k
    return bytes(r)


ETAPAS = 21                      # 0 a 20; la entrada 21 de las tablas es la pantalla del final


def mapa(n):
    """b00:4656. Columnas de ocho casillas, de izquierda a derecha. En la pantalla del final (21) no hay mapa: solo el fondo."""
    if n == ETAPAS:
        return bytes(8 * 48)
    t = 0x4B59 + 5 * n
    return suelta(ROM, o(b(0, t), w(0, t + 1)), w(0, t + 3))


def meta(n):
    """0xCF12: la X a la que hay que llegar (b00:467E)."""
    return 2 * len(mapa(n)) - 0xB0


def casillas(n):
    """b00:479A. (dibujos, colores), 256 letras de 8 x 8 cada uno; las mismas en los tres tercios."""
    t = 0x4BEE + 3 * n
    p = o(b(0, t), w(0, t + 1))
    n1, n2 = ROM[p] | ROM[p + 1] << 8, ROM[p + 2] | ROM[p + 3] << 8
    return suelta(ROM, p + 4, n1), suelta(ROM, p + 4 + n1, n2)


def fondo(n):
    """b00:46A0. (paleta de 16 palabras, 32 columnas de 16 casillas)."""
    d = trozo(4, w(0, 0x4BC2 + 2 * n), 0x220)
    return [d[2 * i] | d[2 * i + 1] << 8 for i in range(16)], d[0x20:]


def ciclos(n):
    """b00:4508. Los colores que cambian: [(color, ocho palabras)]."""
    p, r = o(4, w(0, 0x4C30 + 2 * n)), []
    while ROM[p] != 0xFF:
        r.append((ROM[p], [ROM[p + 1 + 2 * i] | ROM[p + 2 + 2 * i] << 8 for i in range(8)]))
        p += 17
    return r


def animadas(n):
    """b00:4840. Parejas de juegos de cuatro letras: [(la que se ve, la que se turna con ella)]."""
    p, r = o(4, w(0, 0x4C5C + 2 * n)), []
    while ROM[p] != 0xFF:
        r.append((ROM[p], ROM[p + 1]))
        p += 2
    return r


def minutos(n):
    return b(0, 0x4C88 + n)


def nivel(n):
    """b03:A70C: como corre el ordenador en esa etapa, 0 a 3."""
    return b(3, 0xA6CD + n)


def nombre(n):
    return cadena(3, w(3, 0xA61A + 2 * n)).decode("ascii")


def clave(n):
    """La que sale al ganar la etapa n (b03:AC35)."""
    return cadena(3, w(3, 0xAB7B + 2 * n)).decode("ascii")


CLAVES = 20


def casilla(m, f, x, y):
    """b00:5C7E: el dibujo de la columna x, fila y, con el fondo donde no hay nada."""
    if 7 <= y < 15 and x * 8 + y - 7 < len(m):
        c = m[x * 8 + y - 7]
        if c & 0x20:
            if c & 0x80:
                return 0x80
        elif c:
            return c & 0x3F if c & 0x3F < 0x18 else (c & 0x3F) + 0x10
    return f[(x & 31) * 16 + y]


def cosas(m):
    """Lo que hay puesto en el mapa: [(columna, fila, tipo, dentro de un bloque)] (b00:5C4A y b00:5C12)."""
    return [(i // 8, i % 8 + 7, c & 0x1F, c >= 0x80) for i, c in enumerate(m) if c & 0x20 and (c & 0xE0 == 0x20 or c & 0xC0 == 0x80)]


# ---------------------------------------------------------------- las figuras
DECORADOS = 10


def figuras(dec):
    """b00:46FB. Las 28 direcciones de las cosas propias del decorado: (banco, [direcciones])."""
    t = 0x461E + 3 * dec
    k, p = b(0, t), w(0, t + 1)
    return k, [0xA000 + w(k, p + 2 * i) for i in range(28)]


def patron(d, p):
    """Un sprite de 16 x 16: [[0 o 1]]"""
    return [[d[p + y + 16 * (x >> 3)] >> (7 - (x & 7)) & 1 for x in range(16)] for y in range(16)]


def corredor(p, c1, c2=0x61):
    """b00:4452 y b00:4C9D: 128 bytes del banco 0x0F, 16 x 32. Devuelve colores, o None. El segundo hace OR (bit CC)."""
    r = []
    for h in (0, 0x40):
        a, z = patron(ROM, o(15, p + h)), patron(ROM, o(15, p + h + 0x20))
        for y in range(16):
            r.append([((c1 & 15 if a[y][x] else 0) | (c2 & 15 if z[y][x] else 0)) if a[y][x] or z[y][x] else None for x in range(16)])
    return r


def corredor2(banco, p, c1=0x22, c2=0x61):
    """Ella, en la pantalla del final (b03:B244): los mismos 128 bytes, en el banco 3 y con los colores del grupo 4."""
    r = []
    for h in (0, 0x40):
        a, z = patron(ROM, o(banco, p + h)), patron(ROM, o(banco, p + h + 0x20))
        for y in range(16):
            r.append([((c1 & 15 if a[y][x] else 0) | (c2 & 15 if z[y][x] else 0)) if a[y][x] or z[y][x] else None for x in range(16)])
    return r


def ramo(p):
    """Ramos y corazon (b03:AFE6, B224): dibujo, contorno y colores por linea, en ese orden."""
    a, z, q = patron(ROM, o(3, p)), patron(ROM, o(3, p + 0x20)), o(3, p + 0x40)
    return [[ROM[q + y] & 15 if a[y][x] else (1 if z[y][x] else None) for x in range(16)] for y in range(16)]


def media(d, p, c2=0x21):
    """b00:4313 y b00:4468: 0x50 bytes, 16 x 16: un sprite con un color por linea y otro, detras, de un color solo."""
    a, z, r = patron(d, p), patron(d, p + 0x30), []
    for y in range(16):
        c = d[p + 0x20 + y]
        r.append([c & 15 if a[y][x] else (c2 & 15 if z[y][x] else None) for x in range(16)])
    return r


def cosa(banco, p, alta=False):
    q = o(banco, p)
    return media(ROM, q) + (media(ROM, q + 0x50) if alta else [])


def letras(banco, a, n):
    return [trozo(banco, a + 8 * i, 8) for i in range(n)]


def rgb(v):
    """Una palabra de la paleta, 0x0GRB."""
    return tuple((v >> k & 7) * 255 // 7 for k in (4, 8, 0))

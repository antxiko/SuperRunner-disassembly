#!/usr/bin/env python3
"""Compara lo que dibuja tools/dibujo.py desde la ROM con lo que pinta el cartucho en la VRAM.

Los campos: con el cartucho en marcha se le hace montar cada etapa (b00:4686) y pintar el campo (b03:A9DC, cambiando en una copia la fila y la
columna por donde empieza), llevando la ventana de punta a punta. Escribe en la memoria: es una prueba, no una partida.

Uso:  coteja.py            todas las etapas"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dibujo as D  # noqa: E402
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402

SITIO = 0xF100


def llama(m, *codigo):
    """di / el codigo / jr $"""
    m.pon(SITIO, 0xF3, *codigo, 0x18, 0xFE)
    m.z.pc, m.z.sp, m.z.halt = SITIO, 0xF380, 0
    m.hasta(SITIO + 1 + len(codigo), tope=3000)


def ventana(m, k):
    """Los colores de la ventana k (0 arriba, 1 abajo) segun la VRAM, sin sprites: 88 filas de 256."""
    v, r = m.vram, []
    P = m.pal
    fila0 = 13 * k
    for y in range(88):
        f = []
        for c in range(32):
            t = fila0 + y // 8
            n = v[0x1800 + 32 * t + c]
            q = (t // 8) * 0x800 + 8 * n + y % 8
            a, b = v[q], v[0x2000 + q]
            for i in range(8):
                e = P[b >> 4 if a >> (7 - i) & 1 else b & 15]
                f.append(((e >> 3 & 7) * 255 // 7, (e >> 6 & 7) * 255 // 7, (e & 7) * 255 // 7))
        r.append(f)
    return r


def paleta(m, n):
    for i, v in enumerate(F.fondo(n)[0]):
        m.pal[i] = (v >> 8 & 7) << 6 | (v >> 4 & 7) << 3 | (v & 7)


def pinta(m, col, camx, camy):
    """b03:A9DC en una copia: desde la columna col y la fila 0."""
    c = bytearray(F.trozo(3, 0xA9DC, 0x3C))
    d = SITIO + 0x100 - 0xA9DC
    for i in range(len(c) - 2):
        if c[i] in (0xD2, 0xC3) and 0xA9DC <= (c[i + 1] | c[i + 2] << 8) <= 0xAA18:
            w = (c[i + 1] | c[i + 2] << 8) + d
            c[i + 1], c[i + 2] = w & 255, w >> 8
    c[1], c[2] = col & 255, col >> 8
    c[5], c[8] = (col + 18) & 255, (col + 18) >> 8
    c[0xA9E9 - 0xA9DC] = 0
    m.pon(SITIO + 0x100, *c, 0xC9)
    for p, x in ((0xCCBC, camx), (0xCCDF, camx)):
        m.pon(p, x & 255, x >> 8)
    m.pon(0xCCC3, camy)
    m.pon(0xCCE6, min(0xA0, camy + 88))
    llama(m, 0xCD, (SITIO + 0x100) & 255, (SITIO + 0x100) >> 8)


def etapa(m, n, paso=240):
    """(puntos comparados, puntos distintos) de la etapa n."""
    llama(m, 0x3E, n, 0xCD, 0x86, 0x46)
    llama(m, 0x3E, 3, 0xCD, 0xBF, 0x41)
    paleta(m, n)
    im = D.campo(n)
    px, ancho, tot, mal = im.load(), im.width, 0, 0
    for x in list(range(0, ancho - 256, paso)) + [ancho - 256]:
        for camy in (0, 0xA0):
            pinta(m, x // 16, x, camy)
            for k, cy in ((0, camy), (1, min(0xA0, camy + 88))):
                v = ventana(m, k)
                for j in range(88):
                    for i in range(256):
                        tot += 1
                        mal += v[j][i] != px[x + i, cy + j]
    return tot, mal


def maquina():
    m = M.en_el_menu()
    M.elige(m, 0, 0)
    m.hasta(0x4F85)
    return m


def sala():
    """La sala del final, en las dos ventanas; puntos distintos (sin los sprites)."""
    import jugador as J
    import pruebas as X
    j = X.en_carrera()
    X.pausa(j)
    j.pon("CAPS+F1+F2+F3")
    j.m.hasta(0xACF9)
    j.pon("")
    j.m.hasta(0xADBA)
    m = j.m
    assert isinstance(j, J.Jugador)
    paleta(m, 21)
    px, mal = D.campo(21, bytes(8 * 26), 0, 26).load(), 0
    for k, p in ((0, 0xCCBC), (1, 0xCCDF)):
        x, y = m.w(p), m.b(p + 7)
        v = ventana(m, k)
        mal += sum(v[b][a] != px[x + a, y + b] for a in range(256) for b in range(88) if x + a < 26 * 16)
    return mal


def mira_figuras(m, visto):
    """Compara cada cosa viva y cada corredor con lo que se ve en su ventana; apunta en visto las que salen iguales punto por punto."""
    f = m.foto().load()
    P = [((e >> 3 & 7) * 255 // 7, (e >> 6 & 7) * 255 // 7, (e & 7) * 255 // 7) for e in m.pal]
    dec = m.b(0xCF14) % 10
    k, l = F.figuras(dec)
    for v, c in ((0, 0xCCBA), (1, 0xCCDD)):
        cx, cy, l0 = m.w(c + 2), m.b(c + 9), 0x68 * v
        figs = [(("corredor", m.w(c + 0x21)), F.corredor(m.w(c + 0x21), 0x24 if v == 0 else 0x22), m.w(c), m.b(c + 8))] if m.w(c + 0x21) and not m.b(c + 0x14) else []
        for i in range(8):
            q = 0xCDF3 + 0x1D * i
            if not m.b(q) or not m.b(q + (0x0B if v == 0 else 0x10)):
                continue
            tipo, p, alta = m.b(q + 3), m.w(q + 0x15), m.b(q + 5) == 2
            if 0xC2EA <= p < 0xC5EA:
                g = [list(reversed(r)) for r in F.cosa(k, l[(p - 0xC2EA) // 0xC0], True)]
            elif 0xC5EA <= p < 0xC76A:
                g = [list(reversed(r)) for r in F.cosa(k, l[4 + (p - 0xC5EA) // 0x60])]
            elif p in (0xC76A, 0xC7CA, 0xC82A):
                g = [list(reversed(r)) for r in F.cosa(15, {0xC76A: 0xB5C0, 0xC7CA: 0xB610, 0xC82A: 0xB750}[p])]
            elif 0xA000 <= p < 0xC000:
                g = F.cosa(15 if tipo >= 0x10 or m.b(q) >= 10 else k, p, alta)
            else:
                continue
            nom = ("comun", tipo) if tipo >= 0x10 else ("nube",) if m.b(q) >= 10 else (F.nombre(dec), tipo)
            figs.append((nom, g, m.w(q + 0x17), m.b(q + 1)))
        for nom, g, x, y in figs:
            x, y, n, mal = x - cx, y - cy + l0, 0, 0
            for j, r in enumerate(g):
                for i, e in enumerate(r):
                    if e is not None and 0 <= x + i < 256 and l0 <= y + j < l0 + 88 and y + j < 192:
                        n += 1
                        mal += f[x + i, y + j] != P[e]
            if n > 40 and not mal:
                visto[nom] = visto.get(nom, 0) + 1


def figuras(cada=7):
    """La partida guardada, mirando lo que se ve cada tantos cuadros: {figura: veces igual punto por punto}."""
    import escenas as E
    m, visto = M.Maquina(), {}
    m.tecla()
    p = E.lee("partida.json")
    for n, ini, fin in p["etapas"]:
        m.pinta(False)
        E.repite(m, p["teclas"], ini, m.cuadro)
        m.pinta()
        for c in range(ini + cada, fin, cada):
            E.repite(m, p["teclas"], c, m.cuadro)
            mira_figuras(m, visto)
    return visto


if __name__ == "__main__":
    if sys.argv[1:] == ["figuras"]:
        for n, v in sorted(figuras().items(), key=str):
            print(n, v)
        sys.exit()
    if sys.argv[1:] == ["sala"]:
        print("sala del final:", sala(), "puntos distintos")
        sys.exit()
    m = maquina()
    for n in ([int(x) for x in sys.argv[1:]] or range(F.ETAPAS)):
        print("etapa %2d %-10s %9d puntos, %d distintos" % ((n + 1, F.nombre(n)) + etapa(m, n)), flush=True)

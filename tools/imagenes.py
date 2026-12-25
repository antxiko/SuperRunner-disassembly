#!/usr/bin/env python3
"""Todas las imagenes fijas y los GIF de figuras, dibujados desde la ROM. Uso: imagenes.py <carpeta>"""
import os
import sys

from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dibujo as D  # noqa: E402
import formatos as F  # noqa: E402

TICK = 1000 / 29.96                                  # un paso de la carrera: dos cuadros
CLAROS = (214, 222, 230)


def pal(n):
    return [F.rgb(v) for v in F.fondo(n)[0]]


def gif(ruta, cuadros, z=4, margen=4, fondo=CLAROS):
    """cuadros: [(figura en colores RGB o None, dx, dy, ms)]; todos en el mismo lienzo."""
    w = max(len(f[0]) + abs(dx) for f, dx, dy, _ in cuadros)
    h = max(len(f) + abs(dy) for f, dx, dy, _ in cuadros)
    ims, t, dur = [], 0.0, []
    mx = -min(0, min(dx for _, dx, _, _ in cuadros))
    my = -min(0, min(dy for _, _, dy, _ in cuadros))
    for f, dx, dy, ms in cuadros:
        im = Image.new("RGB", (w + 2 * margen, h + 2 * margen), fondo)
        px = im.load()
        for j, fila in enumerate(f):
            for i, c in enumerate(fila):
                if c is not None:
                    px[margen + mx + dx + i, margen + my + dy + j] = c
        ims.append(im.resize((im.width * z, im.height * z), Image.NEAREST))
        a = round(t / 10)
        t += ms
        dur.append(10 * (round(t / 10) - a))
    ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=dur, loop=0, disposal=1)


def tinta(fig, P, espejo=False):
    return [[None if c is None else P[c] for c in (reversed(f) if espejo else f)] for f in fig]


# las animaciones del corredor: (nombre, [(direccion, pasos)])
CORREDOR = {
    "corre_derecha": [(0xA500 + 0x80 * i, 2) for i in ()] or [(F.w(1, 0x60DC + 2 * i), 2) for i in range(4)],
    "corre_izquierda": [(F.w(1, 0x60D4 + 2 * i), 2) for i in range(4)],
    "patada": [(0xA780, 2), (0xA880, 2), (0xA700, 6)],
    "empujon": [(0xA780, 2), (0xA800, 2), (0xA700, 6)],
    "se_agacha": [(0xA700, 10), (0xAA80, 14)],
    "resbala_y_cae": [(0xA400, 6), (0xAA00, 76), (0xA700, 10)],
    "calienta": [(F.w(0, 0x5E83 + 2 * i), 8) for i in range(8)],
    "preparado_y_ya": [(0xA680, 40), (0xA700, 10)],
    "gana": [(0xAD00, 16), (0xAE80, 16)],
    "pierde": [(0xAE00, 30)],
}


def main(d):
    os.makedirs(d, exist_ok=True)
    s = lambda im, n: im.save(os.path.join(d, n), optimize=True)      # noqa: E731
    P0 = pal(0)
    # los campos, enteros
    for n in range(F.ETAPAS):
        nom = "campo_%02d_%s" % (n + 1, F.nombre(n).lower())
        im = D.campo_con_cosas(n)
        s(im, nom + ".png")
        s(D.reduce(im, 4 if im.width < 7000 else 12), nom + "_peq.png")
    for nom, b, a, k in (("campo_sin_uso_1", 12, 0xA10E, 292), ("campo_sin_uso_2", 9, 0xACC2, 393)):
        m = F.suelta(F.ROM, F.o(b, a), k)
        real = F.mapa
        F.mapa = lambda n: m                                          # noqa: B023
        try:
            im = D.campo_con_cosas(1)
        finally:
            F.mapa = real
        s(im, nom + ".png")
        s(D.reduce(im, 6), nom + "_peq.png")
    # la salida de cada decorado, para verlo de cerca
    for n in range(F.ETAPAS):
        s(D.campo(n, x0=8, x1=40), "decorado_%02d_%s.png" % (n + 1, F.nombre(n).lower()))
    # el corredor
    for quien, c1, ropa in (("jugador", 0x24, None), ("rival_nivel_0", 0x22, 0), ("rival_nivel_1", 0x22, 1), ("rival_nivel_2", 0x22, 2), ("rival_nivel_3", 0x22, 3)):
        P = list(P0)
        if ropa is not None:
            P[2] = F.rgb(F.w(3, 0xA9D4 + 2 * ropa))
        for a, l in CORREDOR.items():
            if ropa is None:
                gif(os.path.join(d, "corredor_%s.gif" % a), [(tinta(F.corredor(p, c1), P), 0, 0, t * TICK) for p, t in l])
        if ropa is not None:
            gif(os.path.join(d, "%s.gif" % quien), [(tinta(F.corredor(p, c1), P), 0, 0, t * TICK) for p, t in CORREDOR["corre_derecha"]])
    for nom, c1, c2 in (("con_leche", 0x25, 0x61), ("con_frasco_azul", 0x24, 0x6F)):
        gif(os.path.join(d, "corredor_%s.gif" % nom), [(tinta(F.corredor(p, *(((c1, c2) if k & 1 == 0 else (0x24, 0x61)))), P0), 0, 0, 2 * TICK)
                                                       for k, (p, t) in enumerate(CORREDOR["corre_derecha"] * 2)])
    im = Image.new("RGB", (8 * 40 + 8, 4 * 44 + 8), CLAROS)
    for i in range(31):
        D.pon(im, F.corredor(0xA000 + 0x80 * i, 0x24), 16 + (i % 8) * 40, 8 + (i // 8) * 44, P0)
    s(im.resize((im.width * 3, im.height * 3), Image.NEAREST), "corredor_todo.png")
    # las cosas de cada decorado
    for dec in range(F.DECORADOS):
        P = pal(dec)
        k, l = F.figuras(dec)
        z = lambda i, alta=False, e=False: tinta(F.cosa(k, l[i], alta), P, e)     # noqa: E731,B023
        nom = F.nombre(dec).lower()
        g = lambda t, c: gif(os.path.join(d, "cosa_%s_%s.gif" % (nom, t)), c)     # noqa: E731,B023
        lento = 16 * TICK if dec in (0, 1, 2, 5) else 4 * TICK if dec in (3, 9) else 8 * TICK
        cuantos = [i for i in range(4) if l[i] != 0xA000]
        g("0", [(z(i, True), 0, 0, lento) for i in cuantos])
        if dec == 5:
            g("1", [(z(4 + i), 0, 0, 4 * TICK) for i in range(2)])
        elif dec == 2:
            g("1", [(z(4), 0, 0, 56 * TICK), (z(5), 0, 0, 8 * TICK)])
        elif dec == 8:
            g("1", [(z(4 + i), 0, 0, 4 * TICK) for i in range(3)])
        else:
            g("1", [(z(4 + i), 0, 0, 4 * TICK) for i in range(4)])
        salto = [F.b(1, 0x6189 + i) for i in range(16)]
        q = [(z(10), 0, 0, 8 * TICK)]
        y = 0
        for i, v in enumerate(salto):
            y += v - 256 if v > 127 else v
            q.append((z(8 + ((8 + i) >> 2 & 1)), 0, y, TICK))
        g("2", q + [(z(10), 0, 0, 8 * TICK)])
        g("3", [(z(12 + i), 0, 0, 4 * TICK) for i in range(4)])
        if l[16] != 0xA000:
            g("4", [(z(16 + i), 0, 0, 4 * TICK) for i in range(2)])
        if dec == 1:
            q, y = [], 0
            for i in range(32):
                v = F.b(1, 0x7E48 + i)
                y += v - 256 if v > 127 else v
                q.append((z(24 if i < 4 else 20 + (i >> 1 & 3)), 0, y, TICK))
            g("5", q)
        elif dec == 3:
            g("5", [(z(20 + i), 0, 0, 4 * TICK) for i in range(3)] + [(z(23 + (i & 1)), 0, 0, 8 * TICK) for i in range(6)])
        elif dec == 6:
            g("5", [(z(20 + i), 0, 0, 2 * TICK) for i in range(4)])
        elif dec == 8:
            g("5", [(z(20 + i), 0, 0, 4 * TICK) for i in range(2)])
    # los objetos
    c = lambda a: tinta(F.cosa(15, a), P0)           # noqa: E731
    o = lambda n, l: gif(os.path.join(d, "objeto_%s.gif" % n), l)     # noqa: E731
    v = F.w
    o("pelota", [(tinta(F.cosa(15, a), P0, e), 0, 0, 4 * TICK) for a, e in ((0xB570, 0), (0xB5C0, 0), (0xB610, 1), (0xB610, 0), (0xB5C0, 1))])
    q, y = [], 0
    for i in range(32):
        t = F.b(1, 0x7E48 + i)
        y += t - 256 if t > 127 else t
        q.append((c(0xB4D0 if i < 4 else 0xB430 if i & 4 else 0xB480), 0, y, TICK))
    o("moneda", q)
    for n, l in (("leche", [0xB390]), ("oro", [0xB3E0]), ("frasco_rojo", [0xBBB0]), ("frasco_azul", [0xB520]), ("pelota_blanca", [0xAF80]), ("cohete", [0xB700, 0xB6B0]), ("iman", [0xB660]), ("platano", [0xBB10, 0xBB60]), ("bulto", [0xBA70, 0xBAC0]),
                 ("muelle", [0xBC00, 0xBC50]), ("ladrillo_falso", [0xBCA0, 0xBCF0])):
        o(n, [(c(a), 0, 0, (4 if n in ("cohete", "bulto") else 20) * TICK) for a in l])
    o("aro", [(tinta(F.cosa(15, 0xB750), P0, e), 0, 0, 4 * TICK) for e in (0, 1)])
    o("explosion", [(c(v(1, 0x775C + 2 * i)), 0, 0, 2 * TICK) for i in range(6)])
    o("explosion_alta", [(tinta(F.cosa(15, v(1, 0x7768 + 2 * i), True), P0), 0, 0, 2 * TICK) for i in range(6)])
    o("cascotes", [(tinta(F.cosa(15, 0xBA20), P0, k), 3 * i * (1 if k else -1), 0, TICK) for k in (0,) for i in range(6)])
    im = Image.new("RGB", (6 * 40, 24), CLAROS)
    for i, a in enumerate((0xB7A0, 0xB840, 0xB8E0, 0xB930, 0xB980, 0xB9D0)):
        D.pon(im, F.cosa(15, a), 12 + 40 * i, 4, P0)
    s(im.resize((im.width * 4, im.height * 4), Image.NEAREST), "letreros_puntos.png")
    im = Image.new("RGB", (3 * 40, 24), CLAROS)
    for i, (k, a, n) in enumerate(((10, 0xAF28, 2), (11, 0xAF78, 8))):
        D.pon(im, F.cosa(k, a), 12 + 40 * i, 4, pal(n))
    D.pon(im, F.cosa(15, 0xB9D0), 92, 4, P0)
    s(im.resize((im.width * 4, im.height * 4), Image.NEAREST), "figuras_sin_uso.png")
    # la escena del final
    P = pal(21)
    ella = [(tinta(F.corredor2(3, a), P), 0, 0, 4 * TICK) for a in (0xB34F, 0xB3CF)]
    gif(os.path.join(d, "final_ella.gif"), ella)
    im = Image.new("RGB", (5 * 32, 40), CLAROS)
    D.pon(im, F.corredor2(3, 0xB44F), 8, 4, P)
    D.pon(im, F.ramo(0xB4CF), 40, 12, P)
    D.pon(im, F.ramo(0xB51F), 72, 12, P)
    D.pon(im, F.ramo(0xB56F), 104, 12, P)
    D.pon(im, F.corredor(0xAC80, 0x24), 136, 4, P)
    s(im.resize((im.width * 4, im.height * 4), Image.NEAREST), "final_figuras.png")
    s(D.campo(21, bytes(8 * 26), 0, 26), "final_sala.png")
    # letras
    for nom, b, a, n in (("letras_carrera", 15, 0xBD40, 59), ("letras_titulo", 14, 0xB153, 59)):
        im = Image.new("RGB", (16 * 10, (n + 15) // 16 * 10), (0, 0, 0))
        for i in range(n):
            D.texto(im, i % 16 * 10 + 1, i // 16 * 10 + 1, chr(32 + i), [(0, 0, 0)] + [(255, 255, 255)] * 15, juego=(b, a))
        s(im.resize((im.width * 4, im.height * 4), Image.NEAREST), nom + ".png")
    # el logotipo, el emblema
    B = [F.rgb(F.w(14, 0xA02A + 2 * i)) for i in range(16)]
    im = D.trazo()
    r = Image.new("RGB", im.size)
    r.putdata([B[c] for c in im.getdata()])
    D.texto(r, 10 * 8, 22 * 8, "# PONY CANYON", B, 1, juego=(14, 0xB153))
    D.texto(r, 7 * 8, 24 * 8, "PUSH SPACE TO START", B, 1, juego=(14, 0xB153))
    s(r.resize((512, 424), Image.NEAREST), "titulo.png")
    P = [F.rgb(F.w(14, 0xB5C3 + 2 * i)) for i in range(16)]
    e = D.emblema(P)
    s(e.resize((512, 384), Image.NEAREST), "emblema.png")
    D.texto(e, 12 * 8, 17 * 8, "PRESENTS", P, juego=(14, 0xB153))
    s(e.resize((512, 384), Image.NEAREST), "presentacion_1.png")
    e = Image.new("RGB", (256, 192), P[0])
    D.texto(e, 8 * 8, 10 * 8, "MIKI & FUJIWARA", P, juego=(14, 0xB153))
    D.texto(e, 10 * 8, 12 * 8, "PRODUCTION", P, juego=(14, 0xB153))
    s(e.resize((512, 384), Image.NEAREST), "presentacion_2.png")
    # las paletas: las veintidos de las etapas
    im = Image.new("RGB", (16 * 16, 22 * 10))
    for n in range(22):
        for i, c in enumerate(pal(n)):
            im.paste(c, (i * 16, n * 10, i * 16 + 16, n * 10 + 9))
    s(im.resize((512, 440), Image.NEAREST), "paletas.png")


if __name__ == "__main__":
    main(sys.argv[1])

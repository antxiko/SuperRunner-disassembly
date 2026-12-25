#!/usr/bin/env python3
"""Las diez musicas y los dieciseis sonidos, ejecutando el motor del cartucho: se escribe el numero de la musica en 0xCF91, o el bit del
sonido en 0xCF88, y la interrupcion del juego (b00:41E8, b01:6787) toca un cuadro. Lo que escribe en el PSG va a tools/psg_sintesis.py. Las
que acaban en 0xFE (5, 6 y 9) vuelven a empezar: se oyen dos veces y se apagan.

Uso: sonidos.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maquina as M  # noqa: E402
import psg_sintesis as P  # noqa: E402

SITIO = 0xE800
MUSICAS = {1: "salida", 2: "ganador", 3: "fin_de_la_partida", 4: "titulo_y_menu", 5: "carrera_impares", 6: "carrera_pares", 7: "preparados", 8: "ya", 9: "final"}
SONIDOS = {0: "golpe", 1: "despedido", 2: "resbalon", 3: "al_suelo", 4: "patada", 5: "enemigo_muerto", 6: "bloque_roto", 7: "letras_de_los_creditos", 8: "puntos", 9: "objeto", 10: "pelota", 11: "objeto_que_vuela",
           12: "al_primero", 13: "cohete", 14: "pitido", 15: "clave_equivocada"}

def quieta():
    """En el menu, con la CPU en un bucle con las interrupciones abiertas y sin musica."""
    g = M.en_el_menu()
    g.pon(SITIO, 0xF3, 0xCD, 0x5D, 0x68, 0xFB, 0x18, 0xFE)     # di / call 685D / ei / jr $
    g.z.pc, g.z.sp = SITIO, 0xF380
    g.corre(30)
    return g


def corre(n, efecto=False, deprisa=False, tope=60 * 400):
    """(cuadros [(registro, valor)], (inicio, duracion) de la vuelta o None)."""
    g = quieta()
    g.sonidos()
    if efecto:
        g.pon(0xCF88 + (n >> 3), 1 << (n & 7))
    else:
        g.pon(0xCF91, n)
    out = []
    for k in range(tope):
        g.corre(1)
        if deprisa and k == 0:
            g.pon(0xCF85, g.b(0xCF85) - 1)
        out.append([(r, v) for _, r, v in g.sonidos() if r < 14])
        if efecto:
            if k > 2 and not g.w(0xCF8A):
                return out, None
            continue
        if k and not g.b(0xCF92):                    # 0xFE: la peticion sigue ahi y vuelve a empezar; 0xFF: se acaba
            return out, (0, k) if g.b(0xCF91) else None
    raise RuntimeError("no acaba: %d" % n)


def saca(n, efecto=False, ruta=None, deprisa=False):
    """(segundos, segundos antes de la vuelta o None)."""
    c, v = corre(n, efecto, deprisa)
    if ruta:
        if v:
            i, t = v
            q, fund = P.desarrolla(c[:i] + c[i:i + t] * 2, i, fundido=6.0)
        else:
            q, fund = c + [[(8, 0), (9, 0), (10, 0)]] * 12, 0
        P.a_mp3(P.sintetiza(q), ruta, fund)
    return (v[1] / 59.92, v[0] / 59.92) if v else (len(c) / 59.92, None)


def main(d):
    os.makedirs(d, exist_ok=True)
    lista = [(False, n, t, False) for n, t in MUSICAS.items()] + [(False, n, MUSICAS[n] + "_deprisa", True) for n in (5, 6)] + [(True, n, t, False) for n, t in SONIDOS.items()]
    for ef, n, t, dep in lista:
        nom = "%s_%02d_%s.mp3" % ("sonido" if ef else "musica", n, t)
        s, i = saca(n, ef, os.path.join(d, nom), dep)
        print("%-40s %7.2f s  %s" % (nom, s, "sin vuelta" if i is None else "da vueltas; entrada de %.2f s" % i), flush=True)


if __name__ == "__main__":
    main(sys.argv[1])

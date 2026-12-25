#!/usr/bin/env python3
"""El cartucho, ejecutado entero en tools/maquina.c: se enciende un MSX2 y la BIOS arranca el cartucho.

Hacen falta dos ROM de un MSX2 japones (BIOS con BASIC y SUB-ROM), que no se distribuyen: las rutas, en MSX2_ROMS
(separadas por ;) o las de abajo.

    m = Maquina(); m.hasta(0x4EA0)      hasta que el programa pase por esa direccion
    m.tecla("derecha", "A")             esas teclas apretadas, y ninguna mas
    m.foto().save("x.png")              lo que se ve, 256 x 192
"""
import ctypes as ct
import hashlib
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402

FUENTE = os.path.join(AQUI, "maquina.c")
with open(FUENTE, "rb") as _f:                       # una por version: puede haber otra en marcha
    DLL = os.path.join(RAIZ, "work", "maquina_%s.dll" % hashlib.md5(_f.read()).hexdigest()[:8])
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
ROMS = ["hb-f900_basic-bios2.rom", "hb-f900_msx2sub.rom"]
# fila y bit de la matriz del teclado: A es el espacio y B, GRAPH (b00:421D)
TECLAS = {"A": (8, 0), "B": (6, 2), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7), "ESC": (7, 2), "RETURN": (7, 7),
          "SHIFT": (6, 0), "CTRL": (6, 1), "CAPS": (6, 3), "KANA": (6, 4), "F1": (6, 5), "F2": (6, 6), "F3": (6, 7), "F4": (7, 0), "F5": (7, 1)}
# el mando 2, el del segundo jugador, con un 2 detras
MANDO = {"arriba": 0, "abajo": 1, "izquierda": 2, "derecha": 3, "A": 4, "B": 5}
CUADRO = 228 * 262                                   # ciclos del Z80


def roms():
    v = os.environ.get("MSX2_ROMS")
    if v:
        return v.split(";")
    for c in (os.path.expanduser("~/Documents"), os.path.join(RAIZ, "..", "..", "..")):
        d = os.path.join(c, "openMSX", "share", "systemroms")
        if os.path.exists(os.path.join(d, ROMS[0])):
            return [os.path.join(d, r) for r in ROMS]
    raise RuntimeError("hacen falta la BIOS y la SUB-ROM de un MSX2 japones (variable MSX2_ROMS)")


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]


class Maquina:
    def __init__(self, ciega=True):
        if not os.path.exists(DLL):
            subprocess.check_call([GCC, "-O2", "-shared", "-static", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)                    # una maquina por proceso
        v = lambda n, t: t.in_dll(d, n)              # noqa: E731
        self.ram, self.vram, self.vr = v("ram", ct.c_uint8 * 0x20000), v("vram", ct.c_uint8 * 0x20000), v("vr", ct.c_uint8 * 64)
        self.teclas, self.mando, self.pal, self.z = v("teclas", ct.c_uint8 * 16), v("mando", ct.c_uint8 * 2), v("pal", ct.c_uint16 * 16), v("z", Z)
        self.px, self.mapa, self.banco = v("cuadro_px", ct.c_uint16 * (212 * 512)), v("mapa", ct.c_uint8 * 4), v("banco", ct.c_uint8 * 4)
        self.hecho, self.leido, self.psg = v("hecho", ct.c_uint8 * 0x20000), v("leido", ct.c_uint8 * 0x20000), v("psg", ct.c_uint8 * 16)
        self._paradas, self._np, self._parado, self._mal = v("paradas", ct.c_int * 64), v("n_paradas", ct.c_int), v("parado", ct.c_int), v("desconocida", ct.c_int)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._ciega, self._cuadro, self._reloj = v("ciega", ct.c_int), v("cuadro", ct.c_int64), v("reloj", ct.c_int64)
        for n, r, t in zip(("bios", "subrom"), roms(), (0x8000, 0x4000)):
            with open(r, "rb") as f:
                b = f.read()
            ct.memmove(v(n, ct.c_uint8 * t), b[:t], min(t, len(b)))
        ct.memmove(v("rom", ct.c_uint8 * 0x20000), F.ROM, 0x20000)
        d.prepara()
        self._ciega.value = int(ciega)
        self._tam = d.estado(None, 0)
        self._hasta_ciclo = v("hasta_ciclo", ct.c_int64)
        self._hasta_ciclo.value = -1
        self._vig, self._escrito, self._ne = v("vig", ct.c_uint8 * 65536), v("escrito", ct.c_uint32 * 65536), v("n_escrito", ct.c_int)
        self.cada = None                             # lo que se hace al acabar cada cuadro

    cuadro = property(lambda s: s._cuadro.value)
    reloj = property(lambda s: s._reloj.value)

    def pinta(self, si=True):
        self._ciega.value = int(not si)

    # ------------------------------------------------------------ la memoria
    def _donde(self, a):
        return (self.mapa[a >> 14 & 3] & 7) << 14 | (a & 0x3FFF)

    def b(self, a):
        return self.ram[self._donde(a)]

    def w(self, a):
        return self.b(a) | self.b(a + 1) << 8

    def trozo(self, a, n):
        d = self._donde(a)
        return bytes(self.ram[d:d + n])

    def pon(self, a, *v):
        """Escribe en la RAM. La partida completa no lo usa nunca."""
        for i, b in enumerate(v):
            self.ram[self._donde(a + i)] = b

    # ------------------------------------------------------------ andar
    def _anda(self, n):
        k = self.d.corre(n)
        if self._mal.value >= 0:
            raise RuntimeError("desconocido %X en %04X" % (self._mal.value, self.z.pc))
        return k

    def corre(self, n=1):
        self._np.value = 0
        if not self.cada:
            return self._anda(n)
        for _ in range(n):
            self._anda(1)
            self.cada(self)

    def repite(self, teclas, fin=None):
        """Aprieta lo apuntado, [ciclo, [teclas]], cada cosa en su ciclo del reloj: la misma partida, sin mirar la memoria."""
        for t, q in list(teclas) + ([[fin, []]] if fin else []):
            self._hasta_ciclo.value = t
            while self.reloj < t:
                self.corre(1)
            self._hasta_ciclo.value = -1
            self.tecla(*(q.split("+") if isinstance(q, str) and q else q))

    def hasta(self, *dirs, tope=6000):
        """Corre hasta que el programa vaya a ejecutar una de esas direcciones; devuelve cual."""
        for i, a in enumerate(dirs):
            self._paradas[i] = a
        fin = self.cuadro + tope
        try:
            while self.cuadro < fin:
                self._np.value = len(dirs)
                c = self.cuadro
                self._anda(1 if self.cada else min(600, fin - c))
                if self.cada and self.cuadro != c:
                    self.cada(self)
                if self._parado.value > 0:
                    return self._parado.value
        finally:
            self._np.value = 0
        raise RuntimeError("no llega a %s en %d cuadros; pc %04X" % (["%04X" % a for a in dirs], tope, self.z.pc))

    def tecla(self, *que):
        for i in range(16):
            self.teclas[i] = 0xFF
        self.mando[1] = 0x3F
        for q in que:
            if q[-1] == "2" and q != "F2":
                self.mando[1] &= ~(1 << MANDO[q[:-1]]) & 0xFF
                continue
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def pulsa(self, *que, cuadros=4, despues=4):
        self.tecla(*que)
        self.corre(cuadros)
        self.tecla()
        self.corre(despues)

    def guarda(self):
        b = ct.create_string_buffer(self._tam)
        self.d.estado(b, 0)
        return b

    def carga(self, b):
        self.d.estado(b, 1)
        self._mal.value = -1

    # ------------------------------------------------------------ lo que se ve y lo que suena
    def foto(self):
        """256 x 192, en RGB."""
        from PIL import Image
        import numpy as np
        a = np.frombuffer(self.px, dtype=np.uint16).reshape(212, 512)[10:202, ::2].astype(int)
        e = lambda k: (a >> k & 7) * 255 // 7        # noqa: E731
        return Image.fromarray(np.dstack([e(3), e(6), e(0)]).astype(np.uint8))

    def puntos(self, pagina=0):
        """Los 256 x 256 indices de color de una pagina de la VRAM."""
        o = bytearray()
        for v in self.vram[pagina * 0x8000:(pagina + 1) * 0x8000]:
            o += bytes((v >> 4, v & 15))
        return bytes(o)

    def sonidos(self):
        """[(ciclo, registro, valor)] escritos en el PSG desde la ultima vez."""
        n = self._ns.value
        r = [(self._sont[i], self._son[i] >> 8, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return r


def en_el_menu():
    """Encendido, el titulo (espacio) y el menu PLAYER1 VS COMPUTER / PLAYER1 VS PLAYER2 (b03:A333)."""
    m = Maquina()
    m.tecla()
    m.hasta(0x4ECA)
    m.corre(60)
    m.tecla("A")
    m.hasta(0x4EE5)
    m.tecla()
    m.hasta(0xA345)
    return m


def elige(m, *abajo):
    """En cada menu, tantas veces abajo y espacio."""
    for n in abajo:
        for _ in range(n):
            m.tecla("abajo")
            m.corre(4)
            m.tecla()
            m.corre(4)
        m.tecla("A")
        m.corre(4)
        m.tecla()
        m.corre(100)

#!/usr/bin/env python3
"""Anota lo que ya esta identificado, en todas las instrucciones donde aparece:

- RUTINAS: cada `call`/`jp` a una rutina con nombre lleva el nombre y la primera frase de lo que hace, con el banco si es de otro.
- PARAMETROS: el `ld` del registro que se le pasa a una rutina conocida (PARAMS), en las ocho instrucciones de antes.
- CAMPOS: `ld hl,n / add hl,de`, que es como el compilador de C llega al campo n de una ficha (RANGOS dice de cual).
- RAM y TABLAS: cada direccion de VARIABLES, o de un bloque de datos con nombre, que aparece como operando.
- SONIDOS: el bit que se enciende en 0xCF88.
- MODISMOS: secuencias que se repiten igual y hacen siempre lo mismo.

Lo escrito a mano va en src/bNN.mano; --escribe compone src/bNN.notes = src/bNN.mano + una seccion con los automaticos. Donde ya hay un
comentario a mano (una C en el .mano) no pone nada.

Uso:  anota.py           cuenta los que pondria en cada banco
      anota.py --escribe  y los escribe
"""
import os
import re
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import bancos as B  # noqa: E402
import cartucho as C  # noqa: E402
import variables as V  # noqa: E402
import ver  # noqa: E402

INI = "# --- AUTO (tools/anota.py): no tocar a mano, se reescribe ---"
RE_DIR = re.compile(r"\b0?([0-9a-f]{4})h\b")
RE_SALTO = re.compile(r"^(call|jp|jr|djnz)\s+(?:(?:n?z|n?c|p[oe]?|m),)?(\w+)$")
RE_LD = re.compile(r"^ld (a|b|c|d|e|h|l|hl|de|bc),0?([0-9a-f]{1,4})h$")


def notas(b):
    with open(os.path.join(RAIZ, "src", "b%02X.mano" % b), encoding="utf-8") as f:
        return os.path.join(RAIZ, "src", "b%02X.notes" % b), f.read().splitlines()


def nombres():
    """({(banco, dir): (nombre, primera frase)} de las L, lo mismo de las D)."""
    rut, dat = {}, {}
    for b in C.BANCOS:
        for ln in notas(b)[1]:
            p = ln.split(None, 3)
            if len(p) >= 3 and p[0] == "L":
                rut[(b, int(p[1], 0))] = (p[2], re.split(r"[:;(.]", p[3] if len(p) > 3 else "")[0].strip()[:70])
            elif p and p[0] == "D":
                q = ln.split(None, 4)
                dat[(b, int(q[1], 0))] = (q[3], re.split(r"[:;(.]", q[4])[0].strip()[:60])
    return rut, dat


def campos(b, ad):
    r = None
    for bb, desde, hasta, d in V.RANGOS:
        if bb == b and desde <= ad < hasta:
            r = d
    return r


def propuestas(b, rut, dat, ventana):
    por_nombre = {n: k for k, (n, _) in rut.items()}
    ruta, lineas = notas(b)
    hechos = {int(p[1], 0) for p in (ln.split(None, 2) for ln in lineas) if len(p) >= 2 and p[0] == "C"}
    lin = [x for x in ver.lineas(b) if x[0] is not None]
    out = {}

    def pon(a, t):
        if a not in hechos and a not in out and t:
            out[a] = t

    def destino(ad, t):
        if t in por_nombre:
            return por_nombre[t]
        m = re.match(r"^(?:L_)?0?([0-9A-Fa-f]{4})h?$", t)
        if not m:
            return None, None
        dst = int(m.group(1), 16)
        if dst & 0xE000 == C.ORG[b]:
            return b, dst
        if 0x4000 <= dst < 0x6000:
            return 0, dst
        if 0x6000 <= dst < 0xC000:
            return ventana.get((b, ad), C.CASA["b%02X" % b].get(dst & 0xE000)), dst
        return None, dst

    for i, (ad, ins, _c) in enumerate(lin):
        m = RE_SALTO.match(ins)
        if m:
            bd, dst = destino(ad, m.group(2))
            if dst is not None and dst < 0x4000 and dst in V.BIOS:
                pon(ad, V.BIOS[dst])
            nm = rut.get((bd, dst))
            if nm:
                pon(ad, ("" if bd in (0, b) else "b%02X " % bd) + nm[0] + (": " + nm[1] if nm[1] else ""))
                if m.group(1) == "call":
                    for reg, fmt in V.PARAMS.get(nm[0], ()):
                        for k in range(i - 1, max(-1, i - 9), -1):
                            a2, i2, _ = lin[k]
                            if re.match(r"^(call|jp|jr|ret|djnz)", i2):
                                break
                            g = RE_LD.match(i2)
                            if g and g.group(1) == reg:
                                v, n = int(g.group(2), 16), fmt.count("%")
                                pon(a2, fmt % (v >> 8, v & 0xFF) if n == 2 else fmt % v if n else fmt)
                                break
                            if i2 == "xor a" and reg == "a":
                                pon(a2, fmt % 0 if "%" in fmt else fmt)
                                break
                            if re.match(r"^(ld|pop|inc|dec|add) %s\b" % reg, i2):
                                break
            continue
        g = re.match(r"^ld (hl|bc),0?([0-9a-f]{4})h$", ins)
        if g and i + 1 < len(lin):
            n = int(g.group(2), 16)
            k = i + 1
            while k < min(len(lin), i + 3) and lin[k][1].startswith("push"):
                k += 1
            if n < 0x40 and re.match(r"^add hl,(de|bc)$", lin[k][1]):
                f = campos(b, ad)
                if f and n in f:
                    pon(ad, "+0x%02X %s" % (n, f[n]))
                    val = V.VALORES.get(id(f), {}).get(n, {})
                    for a2, i2, _ in lin[k + 1:k + 4]:
                        h = re.match(r"^ld \(hl\),0?([0-9a-f]+)h$", i2)
                        if h:
                            x = int(h.group(1), 16)
                            pon(a2, "%s = %s" % (f[n], val.get(x, "0x%02X" % x)))
                            break
                        h = re.match(r"^cp 0?([0-9a-f]+)h$", i2)
                        if h and int(h.group(1), 16) in val:
                            pon(a2, val[int(h.group(1), 16)])
                            break
                        if i2 == "ld (hl),a" or i2 == "ld (hl),e" or i2 == "ld (hl),c":
                            pon(a2, "a " + f[n])
                            break
                        if i2 in ("sub (hl)", "add a,(hl)", "inc (hl)", "dec (hl)", "cp (hl)"):
                            pon(a2, {"s": "menos ", "a": "mas ", "i": "uno mas: ", "d": "uno menos: ", "c": "igual que "}[i2[0]] + f[n])
                            break
                        if i2 == "ld a,(hl)" and lin[k + 1][0] == a2 and i + 3 < len(lin):
                            continue
                        if re.match(r"^(ld (hl|a|b|c),|jp|call|add|sub)", i2):
                            break
        g = re.match(r"^or 0?([0-9a-f]+)h$", ins)
        if g and i + 2 < len(lin) and lin[i + 2][1] == "ld (0cf88h),hl":
            n = int(g.group(1), 16) << (8 if lin[i + 1][1] == "ld h,a" else 0)
            pon(ad, "sonido: " + V.SONIDOS.get(n, "0x%04X" % n))
        g = re.match(r"^ld a,\(0([0-9a-f]{4})h\)$", ins)
        if g and i + 1 < len(lin):
            h = re.match(r"^cp 0?([0-9a-f]+)h$", lin[i + 1][1])
            x = V.RAM_VALORES.get(int(g.group(1), 16), {}).get(int(h.group(1), 16)) if h else None
            if x:
                pon(lin[i + 1][0], x)
        g = re.match(r"^(cp|sub) 0?([0-9a-f]{2})h$", ins)
        if g and i + 1 < len(lin):
            x, s = int(g.group(2), 16), lin[i + 1][1]
            y = V.LEIDO.get(lin[i - 1][1][7:-2]) if lin[i - 1][1].startswith("ld a,(0") else None
            pon(ad, y.get(x) if y and x in y else ("menos de %d?" if re.match(r"^(jp|jr|ret) n?c", s) else "es %d?" if g.group(1) == "cp" and re.match(r"^(jp|jr|ret) n?z", s) else "%s") % x if re.match(r"^(jp|jr|ret) n?[cz]", s) and (g.group(1) == "cp" or " c" in s or " nc" in s) else None)
        g = re.match(r"^ld \(0cf91h\),a$", ins)
        if g:
            h = re.match(r"^ld a,0?([0-9a-f]+)h$", lin[i - 1][1])
            if h:
                pon(lin[i - 1][0], "musica %d" % int(h.group(1), 16))
        for g in RE_DIR.finditer(ins):
            v = int(g.group(1), 16)
            t = V.VARIABLES.get(v)
            if t:
                pon(ad, "0x%04X %s" % (v, t))
            elif 0x4000 <= v < 0xC000 and ins.startswith("ld "):
                bd = b if v & 0xE000 == C.ORG[b] else 0 if v < 0x6000 else 1 if v < 0x8000 else 2 if v < 0xA000 else None
                nm = dat.get((bd, v)) or (dat.get((15, v)) if bd is None else None)
                if nm:
                    pon(ad, "%s: %s" % nm)
                elif (bd, v) in rut:
                    pon(ad, "la rutina %s" % rut[(bd, v)][0])
    i = 0
    while i < len(lin):
        for pat in V.MODISMOS:
            if i + len(pat) > len(lin):
                continue
            ms = [re.fullmatch(rx, lin[i + k][1]) for k, (rx, _) in enumerate(pat)]
            if all(ms):
                gs = [x for m in ms for x in m.groups()]
                for k, (_, com) in enumerate(pat):
                    if com:
                        pon(lin[i + k][0], com.format(*gs))
                i += len(pat) - 1
                break
        i += 1
    return ruta, lineas, out


def main(argv):
    d, ts, extra, datos = B.todo()
    ventana = {}
    for m in C.ORDEN:
        for pc, dst in ts[m].externos:
            if 0x6000 <= dst < 0xC000:
                ventana[(int(m[1:], 16), pc)] = B.banco_de(m, ts[m], pc, dst)[0]
    rut, dat = nombres()
    total = 0
    for b in C.BANCOS:
        ruta, lineas, out = propuestas(b, rut, dat, ventana)
        total += len(out)
        if "--escribe" in argv:
            with open(ruta, "w", encoding="utf-8", newline="\n") as f:
                f.write("\n".join(lineas + [INI] + ["C %#06x %s" % (a, t) for a, t in sorted(out.items())]) + "\n")
    print("%d comentarios automaticos" % total)


if __name__ == "__main__":
    main(sys.argv)

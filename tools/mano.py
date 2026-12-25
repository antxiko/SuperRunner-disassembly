#!/usr/bin/env python3
"""Compila las notas a mano, work/mNN.txt (con `4014 texto` como abreviatura de `C 0x4014 texto`), a src/bNN.mano y
comprueba que cada direccion sea una instruccion del listado y que no haya nombres repetidos."""
import glob, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ver
mal, visto = 0, {}
for f in sorted(glob.glob("work/m0?.txt")):
    b = int(f[-6:-4], 16)
    ins = {a for a, _, _ in ver.lineas(b) if a is not None}
    out, hechos = [], set()
    for ln in open(f, encoding="utf-8"):
        ln = ln.rstrip("\n")
        if re.match(r"^[0-9a-f]{4} ", ln):
            ln = "C 0x" + ln[:4].upper() + ln[4:]
        p = ln.split(None, 3)
        if len(p) > 1 and p[0] in "LC":
            a = int(p[1], 16)
            if a not in ins:
                print("b%02X: no es instruccion: %s" % (b, ln[:80])); mal += 1
            if (p[0], a) in hechos:
                print("b%02X: repetido: %s" % (b, ln[:80])); mal += 1
            hechos.add((p[0], a))
            if p[0] == "L":
                if p[2] in visto:
                    print("b%02X: nombre repetido (%s): %s" % (b, visto[p[2]], p[2])); mal += 1
                visto[p[2]] = "b%02X" % b
        out.append(ln)
    open("src/b%02X.mano" % b, "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
sys.exit(1 if mal else 0)

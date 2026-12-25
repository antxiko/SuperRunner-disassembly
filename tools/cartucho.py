"""Lo que la maquinaria (tools/bancos.py) necesita saber de ESTE cartucho, medido en los bytes de la ROM.

MegaROM ASCII de 8 KB, 128 KB, 16 bancos. Registros: 0x6800 -> ventana 0x6000 (banco 1, b00:4057, para siempre),
0x7000 -> 0x8000 (banco 2, para siempre: las dos rutinas que lo cambiarian, b00:41C6 y b00:41D0, no las llama nadie) y
0x7800 -> 0xA000 (banco 3 de casa; b00:41BF pone los demas, y queda apuntado en 0xC88A). El banco 0 vive en 0x4000 y no lo cambia nadie: el juego no escribe nunca en 0x6000.
"""
TAM = 0x2000
BANCOS = list(range(16))
ORG = {b: 0xA000 for b in BANCOS}
ORG.update({0: 0x4000, 1: 0x6000, 2: 0x8000})


def nombre(b):
    return "b%02X" % b


# Modulos: nombre -> (desplazamiento en la ROM, bytes, org)
MODULOS = {nombre(b): (b * TAM, TAM, ORG[b]) for b in BANCOS}
ORDEN = [nombre(b) for b in BANCOS]
REGISTRO = {0x6800: 0x6000, 0x7000: 0x8000, 0x7800: 0xA000}

# El banco que hay en cada ventana si la rutina que salta no lo pone ella: modulo -> {ventana: banco}.
CASA = {nombre(b): {0x6000: 1, 0x8000: 2, 0xA000: 3} for b in BANCOS}
CASA["b0E"][0xA000] = 14

# (modulo, pc de la llamada) -> banco, donde la busqueda hacia atras no vale.
BANCO_A_MANO = {}

# Rutinas que ponen un banco y vuelven con el puesto: (modulo, destino) -> {ventana: banco}
PONEN = {(nombre(b), 0x41BD): {0xA000: 3} for b in BANCOS}
PON_BANCO = 0x41BF        # A = banco, a la ventana 0xA000

# Tablas de saltos: (modulo, tabla, entradas)
TABLAS = [
    ("b00", 0x55BD, 18),   # b00:5674, el estado del corredor (+0x0A) menos 1
    ("b01", 0x760B, 5),    # b01:7709, el estado de la cosa menos 0x0A
    ("b03", 0xAC55, 14),   # copiada a 0xC286 en b00:46F5: las cosas 0x10 a 0x1D, b01:7656
    ("b03", 0xAC71, 60),   # diez juegos de seis, copiados a 0xC266 en b00:4705: las cosas 0 a 5 de cada decorado
    ("b0E", 0xA024, 3),    # b0E:A00F, segun A: 0 el arranque, 1 el final, 2 el titulo
]

DESPACHA = {}
CIEGOS_SIN_DESTINO = {}


if __name__ == "__main__":
    import sys
    if len(sys.argv) == 3 and sys.argv[1] == "org":
        print("%#06x" % MODULOS["b" + sys.argv[2].upper()][2])

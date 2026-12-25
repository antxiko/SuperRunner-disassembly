# Super Runner - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Super Runner** (Pony Canyon, 1987) para MSX, un cartucho MSX2 de 128 KB.

- **100 %** del binario explicado: 29.092 bytes de código y 101.980 de datos con nombre; ni un byte sin asignar.
- **44,9 %** de las instrucciones comentadas, 1.301 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las veintiuna etapas, enteras y con lo que hay en cada una: [LAS ETAPAS](docs/es/LAS-ETAPAS.md). Las veinte claves: [LAS CLAVES](docs/es/LAS-CLAVES.md).
- La etapa que solo se juega con clave, las teclas de los programadores y a quién le dan el beso: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX2 emulado por nosotros.

La web: <https://antxiko.github.io/SuperRunner-disassembly/es/>
(en inglés: <https://antxiko.github.io/SuperRunner-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `superrunner.rom` (sha1 `3202af11...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).

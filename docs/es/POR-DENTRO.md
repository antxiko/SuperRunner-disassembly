# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `superrunner.rom` (131.072 bytes, sha1 `3202af113265e67e130a0b948dc167a9f9e9cc79`):

    make comprueba    # el sha256 del volcado
    make              # los listados, el reensamblado byte a byte y las comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y las ROM de un MSX2 japonés)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes | 131.072 |
| de ellos, código | 29.092 |
| y datos, con nombre | 101.980 |
| bytes sin identificar | 0 |
| instrucciones | 16.568 |
| instrucciones comentadas | 7.432 (44,9 %) |
| rutinas y etiquetas | 1.301 |

**Comparado con el cartucho ejecutado**, y sale igual: los 21 campos enteros, todos los enemigos y objetos que salen en ellos, y la sala del final. Del corredor, 24 de sus 31 dibujos; los otros siete no salieron mientras mirábamos. Todo está medido en nuestro emulador, no en un MSX2.

## Dos listas de figuras

Con dos corredores en dos ventanas hay muchas figuras a la vez. El juego guarda **dos listas** y las alterna en cada imagen: así caben más, y solo parpadea lo que no entra en ninguna.

## Quién lo firma

© Pony Canyon, y «MIKI & FUJIWARA PRODUCTION». El cartucho **no lleva año**: el de 1987 sale de la [base de datos de openMSX](https://github.com/openMSX/openMSX/blob/master/share/softwaredb.xml).

| | |
|---|---|
| Producer | Masaichiro Hirano, Shiro Ohta |
| Director | Junichi Ishii, Kazuhiko Arimoto |
| Programmer | Hiroyuki Fujiwara, Satoru Miki |
| Music | Kazuyoshi Yamane, Satoru Miki |
| Photo designer | Shigeru Iwabuchi |
| Package designer | Yoshitake Tsuchida |
| Promoter | Mutsuko Arata |
| Assistant | Yasuhiro Takashima, Akiko Momose |
| Special thanks to | Kunihiko Kagawa, Matsuhiro Jinno |

Fujiwara y Miki programaron también [Project A2](https://antxiko.github.io/ProjectA2-disassembly/es/).

## Los otros volcados

- Hay otro que solo cambia 16 bytes, para otro tipo de cartucho. **El original es este**: el arranque está dos veces en la ROM, una de ellas olvidada, y las versiones en disco conservan la olvidada tal como está aquí.
- Las que circulan en disco son el cartucho, con otro cargador.

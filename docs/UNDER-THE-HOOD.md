# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `superrunner.rom` (131,072 bytes, sha1 `3202af113265e67e130a0b948dc167a9f9e9cc79`):

    make comprueba    # the sha256 of the dump
    make              # the listings, the byte for byte rebuild and the checks
    make test         # the tests (the ones on the game need gcc and the ROMs of a Japanese MSX2)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes | 131,072 |
| of them, code | 29,092 |
| and data, with a name | 101,980 |
| unidentified bytes | 0 |
| instructions | 16,568 |
| commented instructions | 7,432 (44.9%) |
| routines and labels | 1,301 |

**Compared with the cartridge running**, and the same: the 21 whole fields, every enemy and thing that appears in them, and the hall of the ending. Of the runner, 24 of his 31 drawings; the other seven did not appear while we were watching. Everything is measured on our emulator, not on an MSX2.

## Two lists of figures

With two runners in two windows there are many figures at once. The game keeps **two lists** and alternates them on each picture: that way more fit, and only what is in neither flickers.

## Who signs it

© Pony Canyon, and "MIKI & FUJIWARA PRODUCTION". The cartridge **carries no year**: 1987 comes from the [openMSX database](https://github.com/openMSX/openMSX/blob/master/share/softwaredb.xml).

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

Fujiwara and Miki also programmed [Project A2](https://antxiko.github.io/ProjectA2-disassembly/).

## The other dumps

- There is another that only changes 16 bytes, for another type of cartridge. **The original is this one**: the start-up is in the ROM twice, one of them forgotten, and the disk versions keep the forgotten one just as it is here.
- Those that go around on disk are the cartridge, with another loader.

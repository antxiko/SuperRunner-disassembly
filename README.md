# Super Runner - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Super Runner** (Pony Canyon, 1987) for the MSX, a 128 KB MSX2 cartridge.

- **100 %** of the binary explained: 29,092 bytes of code and 101,980 of named data; not one byte unassigned.
- **44.9 %** of the instructions commented, 1,301 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The twenty-one stages, whole and with what there is in each: [THE STAGES](docs/THE-STAGES.md). The twenty passwords: [THE PASSWORDS](docs/THE-PASSWORDS.md).
- The stage you can only play with a password, the programmers' keys and who gets the kiss: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX2 emulated by us.

The site: <https://antxiko.github.io/SuperRunner-disassembly/>
(in Spanish: <https://antxiko.github.io/SuperRunner-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `superrunner.rom` (sha1 `3202af11...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).

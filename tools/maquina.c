/* Un MSX2 para ejecutar el cartucho entero, con la BIOS y la SUB-ROM de un ordenador de verdad (no se distribuyen).
   Z80 por ciclos; ranuras: 0 BIOS y BASIC; 1 el cartucho, MegaROM ASCII de 8 KB; 3-0 RAM (128 KB, mapeador), 3-1 SUB-ROM. El V9938 se pinta
   linea a linea. Se puede parar en una direccion, y apuntar que instrucciones se han ejecutado y que bytes de la ROM se han leido como datos.
   Lo usa tools/maquina.py con ctypes. */
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
typedef uint8_t u8; typedef uint16_t u16; typedef uint32_t u32; typedef int64_t i64;
#define EXP __declspec(dllexport)
#define CICLOS_LINEA 228
#define LINEAS 262
EXP u8 bios[0x8000], subrom[0x4000], rom[0x20000], ram[0x20000], banco[4];
EXP u8 vram[0x20000], vr[64], psg[16], teclas[16], mando[2], mapa[4], a8, ff;
EXP u16 pal[16];                                    /* 0GGG0RRR0BBB, como los guarda el VDP: G<<6 | R<<3 | B */
EXP u16 cuadro_px[212 * 512];                       /* lo ultimo pintado, en el mismo formato */
EXP i64 reloj, cuadro;
EXP int paradas[64], n_paradas, parado, desconocida = -1;
EXP int ciega;                                      /* no pintar (va mas deprisa) */
EXP u8 hecho[0x20000], leido[0x20000];              /* cada byte de la ROM: ejecutado (principio de instruccion) o leido */
EXP u32 sonido[1 << 20], sonido_t[1 << 20]; EXP int n_sonido;
EXP u8 vig[65536]; EXP u32 escrito[65536]; EXP int n_escrito;   /* escrituras vigiladas en RAM: direccion << 16 | pc */
EXP struct { u16 pc, sp, ix, iy; u8 a, f, b, c, d, e, h, l; u8 a2, f2, b2, c2, d2, e2, h2, l2; u8 iff, im, halt, r; } z;
static u8 fila_t, psgr, med, hay_med, palm, hay_palm, s0, fh, rtcr, rtcm, rtc[4][16]; static u32 vdir; static i64 libre;
static int hm, hx, hy, hnx, hny, hi_, hix, hiy, sx_, sy_, borde_x; static u8 s7; static int linea = 0; static i64 fin_linea;
static u16 pc_ins;

static int pag(u16 d) { return a8 >> (d >> 14) * 2 & 3; }
static int sub(u16 d) { return ff >> (d >> 14) * 2 & 3; }
static u8 *en_ram(u16 d) { return &ram[(mapa[d >> 14] & 7) << 14 | (d & 0x3FFF)]; }
static u8 rd(u16 d) {
    int p = pag(d);
    if (p == 0) return d < 0x8000 ? bios[d] : 0xFF;
    if (p == 1) { if (d < 0x4000 || d >= 0xC000) return 0xFF; u32 a = (banco[(d - 0x4000) >> 13] & 15) << 13 | (d & 0x1FFF); if ((u16)(d - pc_ins) > 3) leido[a] = 1; return rom[a]; }
    if (p != 3) return 0xFF;
    if (d == 0xFFFF) return ~ff;
    switch (sub(d)) { case 0: return *en_ram(d); case 1: return d < 0x4000 ? subrom[d] : 0xFF; }
    return 0xFF;
}
static void wr(u16 d, u8 v) {
    if (pag(d) == 1 && d >= 0x6000 && d < 0x8000) { banco[(d - 0x6000) >> 11] = v; return; }
    if (pag(d) != 3) return;
    if (d == 0xFFFF) { ff = v; return; }
    if (sub(d) == 0) { *en_ram(d) = v; if (vig[d] && n_escrito < 65536) escrito[n_escrito++] = (u32)d << 16 | pc_ins; }
}
static u16 rd16(u16 d) { return rd(d) | rd(d + 1) << 8; }
static void wr16(u16 d, u16 v) { wr(d, v); wr(d + 1, v >> 8); }

/* ---------------------------------------------------------------- V9938 */
static int modo(void) { return (vr[0] >> 1 & 7) << 2 | (vr[1] >> 4 & 1) | (vr[1] >> 2 & 2); }   /* M5 M4 M3 | M2 M1 */
enum { T1 = 1, T2 = 9, G1 = 0, G2 = 4, MC = 2, G3 = 8, G4 = 12, G5 = 16, G6 = 20, G7 = 28 };
static int ancho(int m) { return m == G5 || m == G6 ? 512 : 256; }
static int R2(int a) { return vr[a] | vr[a + 1] << 8; }
static u8 *celda(int m, int x, int y, int *des, int *mas) {
    x &= ancho(m) - 1;
    switch (m) {
    case G5: *des = 6 - (x & 3) * 2; *mas = 3; return &vram[(y << 7 | x >> 2) & 0x1FFFF];
    case G6: *des = x & 1 ? 0 : 4; *mas = 15; return &vram[(y << 8 | x >> 1) & 0x1FFFF];
    case G7: *des = 0; *mas = 255; return &vram[(y << 8 | x) & 0x1FFFF];
    default: *des = x & 1 ? 0 : 4; *mas = 15; return &vram[(y << 7 | x >> 1) & 0x1FFFF]; }
}
static u8 punto(int x, int y) { int d, k; u8 *p = celda(modo(), x, y & 1023, &d, &k); return *p >> d & k; }
static void ponp(int x, int y, u8 c, int op) {
    int d, k; u8 *p = celda(modo(), x, y & 1023, &d, &k), v = *p >> d & k; c &= k;
    if ((op & 8) && !c) return;
    switch (op & 7) { case 1: c &= v; break; case 2: c |= v; break; case 3: c ^= v; break; case 4: c = ~c & k; }
    *p = (*p & ~(k << d)) | c << d;
}
static int porbyte(void) { int m = modo(); return m == G5 ? 4 : m == G7 ? 1 : 2; }
static void hbyte(u8 v) {
    int pb = hm == 0xF ? porbyte() : 1, pf = (hnx + pb - 1) / pb, j = hi_ / pf, k = hi_ % pf;
    if (hm == 0xF) { int d, m; *celda(modo(), hx + hix * pb * k, hy + hiy * j & 1023, &d, &m) = v; }
    else ponp(hx + hix * k, hy + hiy * j, v, vr[46] & 15);
    if (++hi_ >= pf * hny) hm = 0;
}
static void lbyte(void) { s7 = punto(sx_ + hix * (hi_ % hnx), sy_ + hiy * (hi_ / hnx)); if (++hi_ >= hnx * hny) hm = 0; }
static void orden(u8 v) {
    int an = ancho(modo()), cmd = v >> 4, op = v & 15, sx = R2(32) & 511, sy = R2(34) & 1023, dx = R2(36) & 511, dy = R2(38) & 1023;
    int nx = R2(40) & 1023, ny = R2(42) & 1023, ix = vr[45] & 4 ? -1 : 1, iy = vr[45] & 8 ? -1 : 1, i, j, pb = porbyte(), d, k; double t = 0;
    int NX = nx, NY = ny; if (!nx) nx = 512; if (!ny) ny = 1024;
    int td = ix > 0 ? an - (dx & (an - 1)) : (dx & (an - 1)) + 1, ts = ix > 0 ? an - (sx & (an - 1)) : (sx & (an - 1)) + 1;
    if (cmd >= 8 && cmd != 10 && nx > td) nx = td;
    if ((cmd == 9 || cmd == 13 || cmd == 10) && nx > ts) nx = ts;
    hm = 0;
#define B(x, y) (*celda(modo(), (x), (y) & 1023, &d, &k))
    switch (cmd) {
    case 13: for (j = 0; j < ny; j++) for (i = 0; i < nx; i += pb) B(dx + ix * i, dy + iy * j) = B(sx + ix * i, sy + iy * j); t = nx / pb * ny * 14.0; break;
    case 12: for (j = 0; j < ny; j++) for (i = 0; i < nx; i += pb) B(dx + ix * i, dy + iy * j) = vr[44]; t = nx / pb * ny * 8.5; break;
    case 14: for (j = 0; j < ny; j++) for (i = 0; i < td; i += pb) B(dx + ix * i, dy + iy * j) = B(dx + ix * i, sy + iy * j); t = td / pb * ny * 12.0; break;
    case 9: for (j = 0; j < ny; j++) for (i = 0; i < nx; i++) ponp(dx + ix * i, dy + iy * j, punto(sx + ix * i, sy + iy * j), op); t = nx * ny * 20.0; break;
    case 8: for (j = 0; j < ny; j++) for (i = 0; i < nx; i++) ponp(dx + ix * i, dy + iy * j, vr[44], op); t = nx * ny * 15.0; break;
    case 15: case 11: hm = cmd; hx = dx; hy = dy; hnx = nx; hny = ny; hi_ = 0; hix = ix; hiy = iy; hbyte(vr[44]); break;
    case 10: hm = cmd; sx_ = sx; sy_ = sy; hnx = nx; hny = ny; hi_ = 0; hix = ix; hiy = iy; lbyte(); break;
    case 7: { int e = (NX - 1) >> 1, x = dx, y = dy, n; for (n = 0; n <= NX; n++) { ponp(x, y, vr[44], op);      /* LINE */
              if (vr[45] & 1) { y += iy; if (e < NY) { e += NX; x += ix; } e -= NY; } else { x += ix; if (e < NY) { e += NX; y += iy; } e -= NY; }
              if (x < 0 || x >= an) break; } t = NX * 32.0; } break;
    case 6: { int x = sx; s0 |= 0; borde_x = -1; while (x >= 0 && x < an) { if ((punto(x, sy) == (vr[44] & (modo() == G7 ? 255 : modo() == G5 ? 3 : 15))) != ((vr[45] >> 1) & 1)) { borde_x = x; break; } x += ix; } t = abs(x - sx) * 15.0; } break;
    case 5: ponp(dx, dy, vr[44], op); t = 15; break;
    case 4: s7 = punto(sx, sy); t = 15; break;
    case 0: break;
    default: desconocida = 0x10000 | v; }
    libre = reloj + (i64)t;
}
static void vreg(int n, u8 v) { vr[n] = v; if (n == 44 && hm >= 11) hbyte(v); else if (n == 46) orden(v); }
static u8 *vacc(void) {
    u32 a = modo() >= G3 || 1 ? (vr[14] & 7) << 14 | (vdir & 0x3FFF) : vdir; vdir = (vdir + 1) & 0x3FFF;
    if (!vdir && modo() >= G3 && modo() != T2) vr[14] = (vr[14] + 1) & 7; return &vram[a & 0x1FFFF];
}
static u8 leev, ant;
static void sale(u8 p, u8 v) {
    switch (p) {
    case 0x98: hay_med = 0; *vacc() = v; ant = v; break;
    case 0x99: if (!hay_med) { med = v; hay_med = 1; break; } hay_med = 0;
               if (v & 0x80) vreg(v & 63, med); else { vdir = (v & 63) << 8 | med; if (!(v & 64)) ant = *vacc(); } break;
    case 0x9A: if (!hay_palm) { palm = v; hay_palm = 1; break; } hay_palm = 0;
               pal[vr[16] & 15] = (v & 7) << 6 | (palm >> 4 & 7) << 3 | (palm & 7); vr[16] = (vr[16] + 1) & 15; break;
    case 0x9B: { int n = vr[17] & 63; if (!(vr[17] & 0x80)) vr[17] = (vr[17] & 0xC0) | ((n + 1) & 63); if (n != 17) vreg(n, v); } break;
    case 0xA0: psgr = v & 15; break;
    case 0xA1: psg[psgr] = v; if (n_sonido < (1 << 20)) { sonido_t[n_sonido] = (u32)reloj; sonido[n_sonido++] = psgr << 8 | v; } break;
    case 0xA8: a8 = v; break;
    case 0xAA: fila_t = v; break;
    case 0xAB: if (!(v & 0x80)) { int b = v >> 1 & 7; fila_t = (fila_t & ~(1 << b)) | (v & 1) << b; } break;
    case 0xB4: rtcr = v & 15; break;
    case 0xB5: if (rtcr == 13) rtcm = v & 15; else if (rtcr < 13) rtc[rtcm & 3][rtcr] = v & 15; break;
    case 0xFC: case 0xFD: case 0xFE: case 0xFF: mapa[p & 3] = v; break;
    }
}
static u8 entra(u8 p) {
    u8 v;
    switch (p) {
    case 0x98: hay_med = 0; v = ant; ant = *vacc(); return v;
    case 0x99: hay_med = 0; switch (vr[15] & 15) {
        case 0: v = s0; s0 &= 0x1F; return v;
        case 1: v = fh; fh = 0; return v;
        case 2: { int h = CICLOS_LINEA - (int)(fin_linea - reloj), al = vr[9] & 0x80 ? 212 : 192, of = al == 212 ? 0 : 10;
                  return 0x0C | (hm ? 0x80 : 0) | (linea < of || linea >= of + al ? 0x40 : 0) | (h > 170 ? 0x20 : 0) | (borde_x >= 0 ? 0x10 : 0) | (hm || reloj < libre ? 1 : 0); }
        case 7: v = s7; if (hm == 10) lbyte(); return v;
        case 8: return borde_x; case 9: return 0xFE | (borde_x >> 8 & 1);
        default: return 0; }
    case 0xA2: if (psgr == 14) return mando[psg[15] >> 6 & 1] | 0x40; return psg[psgr];
    case 0xA8: return a8;
    case 0xA9: return teclas[fila_t & 15];
    case 0xAA: return fila_t;
    case 0xB5: return 0xF0 | (rtcr == 13 ? rtcm : rtcr < 13 ? rtc[rtcm & 3][rtcr] : 15);
    case 0xFC: case 0xFD: case 0xFE: case 0xFF: return mapa[p & 3] | 0xF8;
    }
    return 0xFF;
}
static void sprites(int y, int m2, u8 *sp) {                    /* la linea y de la pagina, sp[x] = color + 1, o 0 */
    u32 at = (vr[11] & 3) << 15 | vr[5] << 7, pt = (vr[6] & 63) << 11, col; int i, x, n = 0, alto = vr[1] & 2 ? 16 : 8, amp = vr[1] & 1, max = m2 ? 8 : 4, tope = m2 ? 216 : 208;
    static u8 g[256], cc[256], hay[256]; int ng = -1; u8 tap[256]; memset(tap, 0, 256); memset(g, 0, 256); memset(cc, 0, 256); memset(hay, 0, 256); memset(sp, 0, 256);
    if (m2) { at &= 0x1FC00; col = at; at |= 0x200; } else col = 0;
    for (i = 0; i < 32; i++) {
        u8 *a = &vram[(at + 4 * i) & 0x1FFFF]; if (a[0] == tope) break;
        int f = (y - a[0] - 1) & 255; if (amp) f >>= 1; if (f >= alto) continue;
        if (n++ >= max) { if (!(s0 & 0x40)) s0 = (s0 & 0xE0) | 0x40 | i; break; }
        u8 c = m2 ? vram[(col + 16 * i + f) & 0x1FFFF] : a[3]; int px = a[1] - (c & 0x80 ? 32 : 0), d = a[2]; if (alto == 16) d &= 0xFC;
        if (m2 && (c & 0x40)) { if (ng < 0) continue; }
        else { if (m2) { for (x = 0; x < 256; x++) if (hay[x] && !tap[x]) { sp[x] = g[x] + 1; tap[x] = 1; } memset(g, 0, 256); memset(hay, 0, 256); ng = i; } }
        for (x = 0; x < alto << amp; x++) { int k = x >> amp, q = px + x; u8 b = vram[(pt + 8 * d + (k >> 3) * 16 + f) & 0x1FFFF];
            if (!(b >> (7 - (k & 7)) & 1) || q < 0 || q > 255) continue;
            if (!m2) { if (cc[q]) s0 |= 0x20; cc[q] = 1; if ((c & 15) && !sp[q]) sp[q] = (c & 15) + 1; }
            else { if (!(c & 0x60)) { if (cc[q]) s0 |= 0x20; cc[q] = 1; } if ((c & 15) || (vr[8] & 0x20)) { g[q] |= c & 15; hay[q] = 1; } } }
    }
    if (m2) for (x = 0; x < 256; x++) if (hay[x] && !tap[x]) sp[x] = g[x] + 1;
}
static u16 g7(u8 v) { static const u8 b[4] = {0, 2, 4, 7}; return (v >> 5) << 6 | (v >> 2 & 7) << 3 | b[v & 3]; }
static void pinta(int L) {
    int m = modo(), al = vr[9] & 0x80 ? 212 : 192, of = al == 212 ? 0 : 10, x, y = L - of; u16 *o = cuadro_px + L * 512, fondo = m == G7 ? g7(vr[7]) : pal[vr[7] & 15]; u8 sp[256]; u8 *V = vram;
    for (x = 0; x < 512; x++) o[x] = fondo;
    if (y < 0 || y >= al || !(vr[1] & 0x40)) return;
    int s = (y + vr[23]) & 255; u32 nt = vr[2] << 10; u32 ct = vr[10] << 14 | vr[3] << 6, pt = vr[4] << 11;
#define COL(c) ((c) || (vr[8] & 0x20) ? pal[c] : pal[vr[7] & 15])
    if (m == T1) { for (x = 0; x < 240; x++) { u8 b = V[(pt + 8 * V[(nt + s / 8 * 40 + x / 6) & 0x1FFFF] + (s & 7)) & 0x1FFFF]; int c = b >> (7 - x % 6) & 1 ? vr[7] >> 4 : vr[7] & 15; o[16 + 2 * x] = o[17 + 2 * x] = COL(c); } return; }
    if (m == T2) { nt = (vr[2] & 0x7C) << 10; ct = vr[10] << 14 | (vr[3] & 0xF8) << 6; for (x = 0; x < 480; x++) { int q = s / 8 * 80 + x / 6; u8 b = V[(pt + 8 * V[(nt + q) & 0x1FFFF] + (s & 7)) & 0x1FFFF];
        int c = b >> (7 - x % 6) & 1 ? vr[7] >> 4 : vr[7] & 15; o[16 + x] = COL(c); } return; }
    if (m == G1 || m == MC || m == G2 || m == G3) for (x = 0; x < 256; x++) {
        int n = V[(nt + s / 8 * 32 + x / 8) & 0x1FFFF], c; u8 b, k;
        if (m == MC) { b = V[(pt + 8 * n + (s >> 2 & 7)) & 0x1FFFF]; c = x & 4 ? b & 15 : b >> 4; }
        else if (m == G1) { b = V[(pt + 8 * n + (s & 7)) & 0x1FFFF]; k = V[(ct + n / 8) & 0x1FFFF]; c = b >> (7 - (x & 7)) & 1 ? k >> 4 : k & 15; }
        else { u32 q = (s / 64 << 8 | n) << 3 | (s & 7); b = V[((pt & 0x1E000) | (q & ((vr[4] & 3) << 11 | 0x7FF))) & 0x1FFFF]; k = V[((ct & 0x1E000) | (q & ((vr[3] & 0x7F) << 6 | 0x3F))) & 0x1FFFF]; c = b >> (7 - (x & 7)) & 1 ? k >> 4 : k & 15; }
        o[2 * x] = o[2 * x + 1] = COL(c); }
    else { int pg = m == G6 || m == G7 ? vr[2] >> 5 & 1 : vr[2] >> 5 & 3, d, k;
        for (x = 0; x < 512; x++) { int q = ancho(m) == 512 ? x : x >> 1; u8 c = *celda(m, q, pg * 256 + s, &d, &k) >> d & k; o[x] = m == G7 ? g7(c) : COL(c); } }
    if (m == T1 || m == T2 || (vr[8] & 2)) return;
    sprites(s, m >= G3, sp);
    for (x = 0; x < 256; x++) if (sp[x]) { int c = sp[x] - 1; if (m == G5) { o[2 * x] = pal[c >> 2]; o[2 * x + 1] = pal[c & 3]; } else o[2 * x] = o[2 * x + 1] = pal[c]; }
}

/* ---------------------------------------------------------------- Z80 */
#define SF 128
#define ZF 64
#define YF 32
#define HF 16
#define XF 8
#define PF 4
#define NF 2
#define CF 1
static u8 szp[256], sz[256];
#define BC (z.b << 8 | z.c)
#define DE (z.d << 8 | z.e)
#define HL (z.h << 8 | z.l)
static void sBC(u16 v) { z.b = v >> 8; z.c = v; }
static void sDE(u16 v) { z.d = v >> 8; z.e = v; }
static void sHL(u16 v) { z.h = v >> 8; z.l = v; }
static u8 sig(void) { return rd(z.pc++); }
static u16 sig16(void) { u16 v = rd16(z.pc); z.pc += 2; return v; }
static void push(u16 v) { z.sp -= 2; wr16(z.sp, v); }
static u16 pop(void) { u16 v = rd16(z.sp); z.sp += 2; return v; }
static void add8(u8 v, int c) { int r = z.a + v + c; z.f = sz[r & 255] | (r >> 8 & 1) | ((z.a ^ v ^ r) & HF) | (((z.a ^ ~v) & (z.a ^ r) & 0x80) >> 5); z.a = r; }
static u8 sub8(u8 v, int c) { int r = z.a - v - c; z.f = sz[r & 255] | NF | (r >> 8 & 1) | ((z.a ^ v ^ r) & HF) | (((z.a ^ v) & (z.a ^ r) & 0x80) >> 5); return r; }
static u8 inc8(u8 v) { v++; z.f = (z.f & CF) | sz[v] | (v == 0x80 ? PF : 0) | ((v & 15) ? 0 : HF); return v; }
static u8 dec8(u8 v) { v--; z.f = (z.f & CF) | NF | sz[v] | (v == 0x7F ? PF : 0) | ((v & 15) == 15 ? HF : 0); return v; }
static u16 add16(u16 a, u16 b) { u32 r = a + b; z.f = (z.f & (SF | ZF | PF)) | (r >> 16 & 1) | ((a ^ b ^ r) >> 8 & HF) | (r >> 8 & (XF | YF)); return r; }
static void adc16(u16 b) { u32 a = HL, r = a + b + (z.f & 1); z.f = (r >> 16 & 1) | ((a ^ b ^ r) >> 8 & HF) | (r >> 8 & (SF | XF | YF)) | ((r & 0xFFFF) ? 0 : ZF) | (((a ^ ~b) & (a ^ r) & 0x8000) >> 13); sHL(r); }
static void sbc16(u16 b) { u32 a = HL, r = a - b - (z.f & 1); z.f = NF | (r >> 16 & 1) | ((a ^ b ^ r) >> 8 & HF) | (r >> 8 & (SF | XF | YF)) | ((r & 0xFFFF) ? 0 : ZF) | (((a ^ b) & (a ^ r) & 0x8000) >> 13); sHL(r); }
static void alu(int o, u8 v) {
    switch (o) {
    case 0: add8(v, 0); break; case 1: add8(v, z.f & 1); break; case 2: z.a = sub8(v, 0); break; case 3: z.a = sub8(v, z.f & 1); break;
    case 4: z.a &= v; z.f = szp[z.a] | HF; break; case 5: z.a ^= v; z.f = szp[z.a]; break; case 6: z.a |= v; z.f = szp[z.a]; break;
    case 7: sub8(v, 0); z.f = (z.f & ~(XF | YF)) | (v & (XF | YF)); }
}
static u8 rota(int o, u8 v) {
    u8 c, r;
    switch (o) {
    case 0: c = v >> 7; r = v << 1 | c; break; case 1: c = v & 1; r = v >> 1 | c << 7; break;
    case 2: c = v >> 7; r = v << 1 | (z.f & 1); break; case 3: c = v & 1; r = v >> 1 | (z.f & 1) << 7; break;
    case 4: c = v >> 7; r = v << 1; break; case 5: c = v & 1; r = v >> 1 | (v & 0x80); break;
    case 6: c = v >> 7; r = v << 1 | 1; break; default: c = v & 1; r = v >> 1; }
    z.f = szp[r] | c; return r;
}
static int cond(int n) { static const u8 m[4] = {ZF, CF, PF, SF}; int s = (z.f & m[n >> 1]) != 0; return n & 1 ? s : !s; }
static u8 *reg8(int n) { switch (n) { case 0: return &z.b; case 1: return &z.c; case 2: return &z.d; case 3: return &z.e; case 4: return &z.h; case 5: return &z.l; case 7: return &z.a; } return 0; }
static u16 rp(int n, u16 *ii) { return n == 0 ? BC : n == 1 ? DE : n == 2 ? (ii ? *ii : HL) : z.sp; }
static void srp(int n, u16 *ii, u16 v) { if (n == 0) sBC(v); else if (n == 1) sDE(v); else if (n == 2) { if (ii) *ii = v; else sHL(v); } else z.sp = v; }

static u8 ri;
static int ed(void) {
    u8 op = sig(); z.r++; int x = op >> 6, y = op >> 3 & 7, zz = op & 7, p = y >> 1, q = y & 1; u16 a; u8 v;
    if (x == 1) switch (zz) {
        case 0: v = entra(z.c); if (y != 6) *reg8(y) = v; z.f = (z.f & CF) | szp[v]; return 12;
        case 1: sale(z.c, y == 6 ? 0 : *reg8(y)); return 12;
        case 2: if (q) adc16(rp(p, 0)); else sbc16(rp(p, 0)); return 15;
        case 3: a = sig16(); if (q) srp(p, 0, rd16(a)); else wr16(a, rp(p, 0)); return 20;
        case 4: v = z.a; z.a = 0; z.a = sub8(v, 0); return 8;
        case 5: z.pc = pop(); return 14;
        case 6: z.im = y > 2 ? y - 1 : y > 1 ? 1 : 0; if (op == 0x5E) z.im = 2; if (op == 0x56) z.im = 1; return 8;
        case 7: switch (y) {
            case 0: ri = z.a; return 9; case 1: z.r = z.a; return 9;
            case 2: z.a = ri; z.f = (z.f & CF) | sz[z.a] | (z.iff ? PF : 0); return 9;    /* P/V = IFF2: lo mira EXTROM para volver a abrir las interrupciones */ case 3: z.a = z.r & 127; z.f = (z.f & CF) | sz[z.a] | (z.iff ? PF : 0); return 9;
            case 4: v = rd(HL); wr(HL, z.a << 4 | v >> 4); z.a = (z.a & 0xF0) | (v & 15); z.f = (z.f & CF) | szp[z.a]; return 18;
            case 5: v = rd(HL); wr(HL, v << 4 | (z.a & 15)); z.a = (z.a & 0xF0) | v >> 4; z.f = (z.f & CF) | szp[z.a]; return 18; } return 8; }
    if (x == 2 && y >= 4 && zz < 4) {
        int d = y & 1 ? -1 : 1, rep = y >= 6, r = 0;
        switch (zz) {
        case 0: v = rd(HL); wr(DE, v); sHL(HL + d); sDE(DE + d); sBC(BC - 1); z.f = (z.f & (SF | ZF | CF)) | (BC ? PF : 0); r = BC != 0; break;
        case 1: v = rd(HL); { u8 c = z.f & CF, k = z.a - v; sHL(HL + d); sBC(BC - 1); z.f = c | NF | (sz[k] & (SF | ZF)) | ((z.a ^ v ^ k) & HF) | (BC ? PF : 0); r = BC && k; } break;
        case 2: v = entra(z.c); wr(HL, v); sHL(HL + d); z.b--; z.f = sz[z.b] | NF; r = z.b != 0; break;
        case 3: v = rd(HL); z.b--; sale(z.c, v); sHL(HL + d); z.f = sz[z.b] | NF; r = z.b != 0; break; }
        if (rep && r) { z.pc -= 2; return 21; } return 16;
    }
    desconocida = 0xED00 | op; return 8;
}
static int cb(u16 *ii) {
    u16 a = HL; int t = 8; if (ii) { a = *ii + (int8_t)sig(); t = 23; }
    u8 op = sig(); int x = op >> 6, y = op >> 3 & 7, n = op & 7; int m = ii || n == 6; u8 v = m ? rd(a) : *reg8(n);
    if (m && !ii) t = 15;
    if (x == 1) { u8 k = v & 1 << y; z.f = (z.f & CF) | HF | (k ? k & SF : ZF | PF) | (v & (XF | YF)); return ii ? 20 : m ? 12 : 8; }
    v = x == 0 ? rota(y, v) : x == 2 ? v & ~(1 << y) : v | 1 << y;
    if (m) wr(a, v); if (!ii || n != 6) if (n != 6) *reg8(n) = v;
    return t;
}
static int una(u16 *ii) {
    u8 op = sig(); z.r++; int x = op >> 6, y = op >> 3 & 7, n = op & 7, p = y >> 1, q = y & 1, t; u16 a, w; u8 v;
#define M() (ii ? (u16)(*ii + (int8_t)sig()) : (u16)HL)
#define TI (ii ? 12 : 0)
    if (op == 0xCB) return cb(ii); if (op == 0xED) return ed();
    if (op == 0xDD) return 4 + una(&z.ix); if (op == 0xFD) return 4 + una(&z.iy);
#define IH ((u8 *)ii + 1)
#define IL ((u8 *)ii)
#define RG(k) (ii && (k) == 4 ? IH : ii && (k) == 5 ? IL : reg8(k))
    if (x == 1) {
        if (op == 0x76) { z.halt = 1; z.pc--; return 4; }
        if (n == 6) { a = M(); *reg8(y) = rd(a); return 7 + (ii ? 8 : 0); }
        if (y == 6) { a = M(); wr(a, *reg8(n)); return 7 + (ii ? 8 : 0); }
        *RG(y) = *RG(n); return 4;
    }
    if (x == 2) { if (n == 6) { alu(y, rd(M())); return 7 + (ii ? 8 : 0); } alu(y, *RG(n)); return 4; }
    if (x == 0) switch (n) {
        case 0: if (y == 0) return 4;
                if (y == 1) { v = z.a; z.a = z.a2; z.a2 = v; v = z.f; z.f = z.f2; z.f2 = v; return 4; }
                v = sig(); if (y == 2) { if (--z.b) { z.pc += (int8_t)v; return 13; } return 8; }
                if (y == 3 || cond(y - 4)) { z.pc += (int8_t)v; return 12; } return 7;
        case 1: if (!q) { srp(p, ii, sig16()); return 10; } if (ii) *ii = add16(*ii, rp(p, ii)); else sHL(add16(HL, rp(p, 0))); return 11;
        case 2: switch (y) {
            case 0: wr(BC, z.a); return 7; case 1: z.a = rd(BC); return 7; case 2: wr(DE, z.a); return 7; case 3: z.a = rd(DE); return 7;
            case 4: a = sig16(); wr16(a, rp(2, ii)); return 16; case 5: a = sig16(); srp(2, ii, rd16(a)); return 16;
            case 6: a = sig16(); wr(a, z.a); return 13; default: a = sig16(); z.a = rd(a); return 13; }
        case 3: srp(p, ii, rp(p, ii) + (q ? -1 : 1)); return 6;
        case 4: if (y == 6) { a = M(); wr(a, inc8(rd(a))); return 11 + (ii ? 8 : 0); } *RG(y) = inc8(*RG(y)); return 4;
        case 5: if (y == 6) { a = M(); wr(a, dec8(rd(a))); return 11 + (ii ? 8 : 0); } *RG(y) = dec8(*RG(y)); return 4;
        case 6: if (y == 6) { a = M(); v = sig(); wr(a, v); return 10 + (ii ? 5 : 0); } *RG(y) = sig(); return 7;
        case 7: switch (y) {
            case 0: case 1: case 2: case 3: { u8 k = z.f & (SF | ZF | PF); z.a = rota(y, z.a); z.f = k | (z.f & CF) | (z.a & (XF | YF)); return 4; }
            case 4: { int c = z.f & CF, d = 0; if ((z.a & 15) > 9 || (z.f & HF)) d = 6; if (z.a > 0x99 || c) { d |= 0x60; c = 1; }
                      if (z.f & NF) z.a -= d; else z.a += d; z.f = (z.f & NF) | szp[z.a] | c; return 4; }
            case 5: z.a = ~z.a; z.f |= HF | NF; return 4;
            case 6: z.f = (z.f & (SF | ZF | PF)) | CF; return 4; default: z.f = (z.f & (SF | ZF | PF)) | (z.f & CF ? HF : CF); return 4; } }
    switch (n) {
    case 0: if (cond(y)) { z.pc = pop(); return 11; } return 5;
    case 1: if (!q) { w = pop(); if (p == 3) { z.a = w >> 8; z.f = w; } else srp(p, ii, w); return 10; }
            if (p == 0) { z.pc = pop(); return 10; }
            if (p == 1) { u8 k[6] = {z.b, z.c, z.d, z.e, z.h, z.l}; z.b = z.b2; z.c = z.c2; z.d = z.d2; z.e = z.e2; z.h = z.h2; z.l = z.l2;
                          z.b2 = k[0]; z.c2 = k[1]; z.d2 = k[2]; z.e2 = k[3]; z.h2 = k[4]; z.l2 = k[5]; return 4; }
            if (p == 2) { z.pc = rp(2, ii); return 4; } z.sp = rp(2, ii); return 6;
    case 2: a = sig16(); if (cond(y)) z.pc = a; return 10;
    case 3: switch (y) {
        case 0: z.pc = sig16(); return 10; case 2: sale(sig(), z.a); return 11; case 3: z.a = entra(sig()); return 11;
        case 4: w = rd16(z.sp); wr16(z.sp, rp(2, ii)); srp(2, ii, w); return 19;
        case 5: w = DE; sDE(HL); sHL(w); return 4; case 6: z.iff = 0; return 4; default: z.iff = 2; return 4; }
    case 4: a = sig16(); if (cond(y)) { push(z.pc); z.pc = a; return 17; } return 10;
    case 5: if (!q) { if (p == 3) push(z.a << 8 | z.f); else push(rp(p, ii)); return 11; } a = sig16(); push(z.pc); z.pc = a; return 17;
    case 6: alu(y, sig()); return 7;
    default: push(z.pc); z.pc = y * 8; return 11; }
}

/* ---------------------------------------------------------------- el bucle */
static i64 aqui_ya = -1;
static void sobran(int L) {                          /* sin pintar, solo el aviso de mas de ocho sprites en la linea */
    int al = vr[9] & 0x80 ? 212 : 192, of = al == 212 ? 0 : 10, y = L - of, i, n = 0; u8 *a = &vram[(((vr[11] & 3) << 15 | vr[5] << 7) & 0x1FC00) | 0x200];
    if (y < 0 || y >= al || !(vr[1] & 0x40) || (vr[8] & 2) || modo() < G3 || (s0 & 0x40)) return;
    y = (y + vr[23]) & 255;
    for (i = 0; i < 32; i++, a += 4) { if (a[0] == 216) break; if (((y - a[0] - 1) & 255) < (vr[1] & 2 ? 16 : 8) && n++ >= 8) { s0 = (s0 & 0xE0) | 0x40 | i; break; } }
}
EXP void prepara(void) {
    int i, j; for (i = 0; i < 256; i++) { int p = 0; for (j = 0; j < 8; j++) p ^= i >> j & 1; sz[i] = (i & (SF | XF | YF)) | (i ? 0 : ZF); szp[i] = sz[i] | (p ? 0 : PF); }
    static const u16 p0[16] = {0, 0, 0611, 0733, 0117, 0327, 0151, 0627, 0171, 0373, 0661, 0664, 0411, 0265, 0555, 0777};
    memset(&z, 0, sizeof z); memset(ram, 0, sizeof ram); memset(vram, 0, sizeof vram); memset(vr, 0, sizeof vr); memset(psg, 0, sizeof psg); memset(teclas, 255, sizeof teclas); mando[0] = mando[1] = 0x3F; ciega = 0; memset(hecho, 0, sizeof hecho); memset(leido, 0, sizeof leido); memset(banco, 0, sizeof banco);
    memcpy(pal, p0, sizeof pal); memset(vig, 0, sizeof vig); n_escrito = 0; memset(rtc, 0, sizeof rtc); rtcm = rtcr = 0; for (i = 0; i < 4; i++) mapa[i] = 3 - i;
    a8 = ff = 0; reloj = cuadro = 0; n_sonido = 0; hm = 0; libre = 0; s0 = fh = 0; hay_med = hay_palm = 0; aqui_ya = -1; desconocida = -1; n_paradas = 0; linea = 0; fin_linea = CICLOS_LINEA; vdir = 0; borde_x = -1; ant = 0;
}
EXP i64 hasta_ciclo = -1;                          /* si no es -1, corre() para tambien al llegar a ese ciclo */
EXP int corre(int n) {
    i64 fin = cuadro + n; int hechos = 0; parado = 0;
    while (cuadro < fin && desconocida < 0) {
        if (hasta_ciclo >= 0 && reloj >= hasta_ciclo) break;
        int t;
        {
            if (n_paradas) { int i; for (i = 0; i < n_paradas; i++) if (paradas[i] == z.pc) parado = z.pc;
                if (parado && reloj != aqui_ya) { aqui_ya = reloj; return hechos; } parado = 0; }
            if (z.pc >= 0x4000 && z.pc < 0xC000 && pag(z.pc) == 1) hecho[(banco[(z.pc - 0x4000) >> 13] & 15) << 13 | (z.pc & 0x1FFF)] = 1;
            pc_ins = z.pc; int ei = z.iff; t = una(0) + 1;
            if (ei == 0 && z.iff == 2) { z.iff = 1; reloj += t; goto lin; }
            if (z.iff) z.iff = 2;
        }
        reloj += t;
        if (z.iff == 2 && (((s0 & 0x80) && (vr[1] & 0x20)) || (fh && (vr[0] & 0x10)))) { z.iff = 0; if (z.halt) { z.halt = 0; z.pc++; } push(z.pc); z.pc = 0x38; reloj += 13; }
lin:
        while (reloj >= fin_linea) {
            int al = vr[9] & 0x80 ? 212 : 192, of = al == 212 ? 0 : 10;
            if (linea < 212) { if (ciega) sobran(linea); else pinta(linea); }
            if (((linea - of + vr[23]) & 255) == vr[19] && linea >= of && linea < 235) fh = 1; else if (!(vr[0] & 0x10)) fh = 0;
            fin_linea += CICLOS_LINEA;
            if (++linea == of + al) s0 |= 0x80;
            if (linea == LINEAS) { linea = 0; cuadro++; hechos++; }
        }
    }
    return hechos;
}
/* guardar y recuperar la maquina entera */
EXP int estado(u8 *b, int pone) {
    int n = 0;
#define E(v) { if (b) { if (pone) memcpy(&v, b + n, sizeof v); else memcpy(b + n, &v, sizeof v); } n += sizeof v; }
    E(ram) E(vram) E(vr) E(pal) E(psg) E(teclas) E(mando) E(mapa) E(a8) E(ff) E(reloj) E(cuadro) E(z) E(fila_t) E(psgr) E(med) E(hay_med) E(palm) E(hay_palm) E(s0) E(fh) E(rtcr) E(rtcm) E(rtc)
    E(vdir) E(libre) E(hm) E(hx) E(hy) E(hnx) E(hny) E(hi_) E(hix) E(hiy) E(sx_) E(sy_) E(borde_x) E(s7) E(linea) E(fin_linea) E(ant) E(cuadro_px) E(banco) E(ri) E(n_sonido)
    if (pone) aqui_ya = reloj;                       /* si estaba parada en una direccion, no se vuelve a parar en ella */
    return n;
}

; ==========================================================================
; Super Runner - Pony Canyon - MSX2 - MegaROM de 128 KB (ASCII 8 KB) - banco 0E
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0a000


; ======================================================================
; CODIGO 0xa000..0xa024  (36 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS TRES ESCENAS =====
; ----------------------------------------------------------------------
escena:		; Segun A: 0 la presentacion, 1 los creditos, 2 el titulo. DE, el contador de cuadros; BC, 0xCF91, la musica pedida; en la pila, 0xCF88, los sonidos pedidos
	ld hl,escena_vuelta		;a000   ; la vuelta
	push hl			;a003
	ld l,a			;a004   ; A, a 16 bits
	ld h,000h		;a005
	add hl,hl			;a007   ; por 2
	push hl			;a008
	ld l,c			;a009
	ld h,b			;a00a
	ld (0d200h),hl		;a00b   ; 0xD200 la musica
	pop hl			;a00e
	ld bc,0a024h		;a00f   ; la tabla
	add hl,bc			;a012
	ld c,(hl)			;a013   ; la palabra a la que apunta
	inc hl			;a014
	ld b,(hl)			;a015
	push bc			;a016
	push de			;a017   ; se guarda el segundo parametro
	call de_la_pila_10		;a018   ; el quinto parametro
	ld c,l			;a01b
	ld b,h			;a01c
	ld hl,(0d200h)		;a01d   ; 0xD200 la musica
	ex de,hl			;a020
	pop hl			;a021
	ret			;a022
escena_vuelta:		; Un `ret`
	ret			;a023

; ----------------------------------------------------------------------
; DATOS escenas_t: Las tres
;   0xa024..0xa02a  (6 bytes)
DATA_escenas_t:
	defw 0a326h,0a69ch,0a0a5h	; a024  -> presentacion creditos titulo

; ----------------------------------------------------------------------
; DATOS blancos: La paleta del titulo: negro y quince blancos
;   0xa02a..0xa04a  (32 bytes)
DATA_blancos:
	defw 00000h,00777h,00777h,00777h,00777h,00777h,00777h,00777h	; a02a
	defw 00777h,00777h,00777h,00777h,00777h,00777h,00777h,00777h	; a03a

; ----------------------------------------------------------------------
; DATOS rampa_fuerte: Una rampa de 15 pasos: 7 siete veces y baja
;   0xa04a..0xa059  (15 bytes)
DATA_rampa_fuerte:
	defb 007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h,007h	; a04a  ...............

; ----------------------------------------------------------------------
; DATOS rampa_floja: Otra, que sube y baja
;   0xa059..0xa068  (15 bytes)
DATA_rampa_floja:
	defb 007h,007h,006h,006h,005h,005h,004h,004h,003h,003h,002h,002h,001h,001h,000h	; a059  ...............

; ----------------------------------------------------------------------
; DATOS rampa_apagada: Y otra, casi todo cero
;   0xa068..0xa077  (15 bytes)
DATA_rampa_apagada:
	defb 007h,006h,006h,005h,005h,004h,004h,003h,003h,002h,002h,001h,001h,000h,000h	; a068  ...............

; ----------------------------------------------------------------------
; DATOS colores_logo_t: Colores de un golpe para el logotipo, y 0xFFFF
;   0xa077..0xa083  (12 bytes)
DATA_colores_logo_t:
	defw 00777h,00070h,00770h,00007h,00700h,0ffffh	; a077

; ----------------------------------------------------------------------
; DATOS pony_txt: "# PONY CANYON" (el # se dibuja como la C de copyright)
;   0xa083..0xa091  (14 bytes)
DATA_pony_txt:
	defb 023h,020h,050h,04fh,04eh,059h,020h,043h,041h,04eh,059h,04fh,04eh,000h	; a083  # PONY CANYON.

; ----------------------------------------------------------------------
; DATOS push_txt: "PUSH SPACE TO START"
;   0xa091..0xa0a5  (20 bytes)
DATA_push_txt:
	defb 050h,055h,053h,048h,020h,053h,050h,041h,043h,045h,020h,054h,04fh,020h,053h,054h	; a091  PUSH SPACE TO ST
	defb 041h,052h,054h,000h	; a0a1

; ======================================================================
; CODIGO 0xa0a5..0xa299  (500 bytes)
; ======================================================================


titulo:		; El trazo del logotipo, los dos letreros y los colores que corren por el; devuelve 0 si pulsan y 1 si se cansa
	push hl			;a0a5
	push de			;a0a6   ; se guarda el segundo parametro
	call pantalla_titulo		;a0a7   ; SCREEN 5
	xor a			;a0aa
	pop de			;a0ab
	ld (de),a			;a0ac
	ld bc,00020h		;a0ad   ; la paleta
	ex de,hl			;a0b0
	ld (0d244h),hl		;a0b1   ; 0xD244 la musica
	ld de,0d202h		;a0b4   ; 0xD202 la paleta
	ld hl,0a02ah		;a0b7   ; blancos: La paleta del titulo
	call copia_2		;a0ba   ; copia_2: `ldir`
	pop de			;a0bd
	ld a,001h		;a0be   ; 1: 0 se apaga, 1 aparece
	ex de,hl			;a0c0
	ld (0d242h),hl		;a0c1   ; 0xD242 el contador de cuadros
	ex de,hl			;a0c4
	call funde_escena		;a0c5   ; funde_escena: Como b02
	ld a,001h		;a0c8
	ld hl,0ae43h		;a0ca   ; la lista de puntos del trazo: X e Y
L_A0CD:
	ld c,a			;a0cd
	ld a,(hl)			;a0ce
	inc hl			;a0cf
	ld (0d246h),hl		;a0d0   ; 0xD246 por donde va el trazo
	ld (0d248h),a		;a0d3   ; 0xD248 X
	inc a			;a0d6
	jp z,L_A105		;a0d7   ; 0xFF: el trazo entero
	push bc			;a0da
	call boton_2b		;a0db   ; boton_2b: Como b00
	pop bc			;a0de
	or a			;a0df   ; 0?
	jp z,L_A0E8		;a0e0
	ld a,001h		;a0e3   ; han pulsado
	jp L_A197		;a0e5
L_A0E8:
	ld hl,(0d246h)		;a0e8   ; la Y
	ld a,(hl)			;a0eb
	inc hl			;a0ec
	ld e,a			;a0ed
	push hl			;a0ee
	ld a,(0d248h)		;a0ef   ; 0xD248 X
	push bc			;a0f2
	call pincel		;a0f3   ; un punto del trazo
	dec sp			;a0f6   ; recupera A de la pila
	pop af			;a0f7
	inc sp			;a0f8
	inc a			;a0f9
	cp 010h		;a0fa   ; los colores del 1 al 15, uno por punto
	jp c,L_A101		;a0fc
	ld a,001h		;a0ff   ; vuelve al color 1
L_A101:
	pop hl			;a101
	jp L_A0CD		;a102
L_A105:
	ld c,001h		;a105
	push bc			;a107
	ld c,016h		;a108   ; linea 22
	ld e,00ah		;a10a   ; columna 10
	ld hl,0a083h		;a10c   ; pony_txt: "# PONY CANYON"
	call texto_5		;a10f   ; texto_5: Letras en SCREEN 5
	pop bc			;a112
	ld c,001h		;a113
	push bc			;a115
	ld c,018h		;a116   ; linea 24
	ld e,007h		;a118   ; columna 7
	ld hl,0a091h		;a11a   ; push_txt: "PUSH SPACE TO START"
	call texto_5		;a11d   ; texto_5: Letras en SCREEN 5
	pop bc			;a120
	ld a,004h		;a121
	ld hl,(0d244h)		;a123   ; musica 4
	ld (hl),a			;a126
	ld hl,0a075h		;a127
L_A12A:
	inc hl			;a12a   ; dos bytes mas alla
	inc hl			;a12b
	ld a,(hl)			;a12c
	inc a			;a12d   ; ya no hay mas colores de golpe
	jp z,titulo_colores		;a12e   ; titulo_colores: Tres rampas que se persiguen
	push hl			;a131
	push hl			;a132
	ld hl,(0d242h)		;a133   ; 0xD242 el contador de cuadros
	ex de,hl			;a136
	pop hl			;a137
	ld a,(hl)			;a138   ; la palabra a la que apunta
	inc hl			;a139
	ld h,(hl)			;a13a
	ld l,a			;a13b
	call un_color		;a13c   ; un golpe de color
	pop hl			;a13f
	or a			;a140   ; 0?
	jp z,L_A12A		;a141   ; nadie ha pulsado
	jp L_A197		;a144
titulo_colores:		; Tres rampas que se persiguen: rojo, verde y azul se cambian el papel
	ld hl,(0d244h)		;a147   ; 0xD244 la musica
	push hl			;a14a
	push hl			;a14b
	ld hl,(0d242h)		;a14c   ; 0xD242 el contador de cuadros
	push hl			;a14f
	ld bc,0a068h		;a150   ; rampa_apagada: Y otra, casi todo cero
	ld de,0a059h		;a153   ; rampa_floja: Otra, que sube y baja
	ld (0d242h),hl		;a156   ; 0xD242 el contador de cuadros
	ld hl,0a04ah		;a159   ; rampa_fuerte: Una rampa de 15 pasos
	call rampas		;a15c   ; un orden de los colores
	pop bc			;a15f   ; quita los parametros de la pila
	pop bc			;a160
	pop hl			;a161
	ex de,hl			;a162
	ld hl,(0d242h)		;a163   ; 0xD242 el contador de cuadros
	ex de,hl			;a166
	or a			;a167   ; 0?
	jp nz,L_A197		;a168
	push de			;a16b   ; se guarda el segundo parametro
	push hl			;a16c
	push hl			;a16d
	push de			;a16e   ; se guarda el segundo parametro
	ld bc,0a059h		;a16f   ; rampa_floja: Otra, que sube y baja
	ld de,0a04ah		;a172   ; rampa_fuerte: Una rampa de 15 pasos
	ld hl,0a068h		;a175   ; rampa_apagada: Y otra, casi todo cero
	call rampas		;a178   ; otro
	pop bc			;a17b   ; quita los parametros de la pila
	pop bc			;a17c
	pop hl			;a17d
	pop de			;a17e
	or a			;a17f   ; 0?
	jp nz,L_A197		;a180
	push hl			;a183
	push de			;a184   ; se guarda el segundo parametro
	ld bc,0a04ah		;a185   ; rampa_fuerte: Una rampa de 15 pasos
	ld de,0a068h		;a188   ; rampa_apagada: Y otra, casi todo cero
	ld hl,0a059h		;a18b   ; rampa_floja: Otra, que sube y baja
	call rampas		;a18e   ; y el tercero
	pop bc			;a191   ; quita los parametros de la pila
	pop bc			;a192
	or a			;a193   ; 0?
	jp z,titulo_colores		;a194   ; titulo_colores: Tres rampas que se persiguen
L_A197:
	push af			;a197
	xor a			;a198
	ld hl,(0d244h)		;a199   ; 0xD244 la musica
	ld (hl),a			;a19c
	ld hl,(0d242h)		;a19d   ; 0xD242 el contador de cuadros
	ex de,hl			;a1a0
	xor a			;a1a1   ; 0: 0 se apaga, 1 aparece
	call funde_escena		;a1a2   ; se apaga
	pop af			;a1a5
	dec a			;a1a6   ; 1 pasa a 0 y 2 a 1
	ret			;a1a7
rampas:		; Junta tres rampas en 15 colores y las hace correr 105 veces por la paleta
	push hl			;a1a8
	ld l,c			;a1a9
	ld h,b			;a1aa
	ld (0d24bh),hl		;a1ab   ; 0xD24B rampa roja
	pop hl			;a1ae
	ex de,hl			;a1af
	ld (0d249h),hl		;a1b0   ; 0xD249 rampa verde
	ex de,hl			;a1b3
	ld a,001h		;a1b4
L_A1B6:
	cp 010h		;a1b6   ; menos de 16?
	jp nc,L_A1F6		;a1b8
	ld (0d24dh),a		;a1bb   ; 0xD24D paso
	ld a,(hl)			;a1be
	inc hl			;a1bf   ; la primera, al rojo
	add a,a			;a1c0   ; por 16
	add a,a			;a1c1
	add a,a			;a1c2
	add a,a			;a1c3
	push hl			;a1c4
	ld hl,(0d24bh)		;a1c5   ; 0xD24B rampa roja
	inc hl			;a1c8
	ld (0d24bh),hl		;a1c9   ; 0xD24B rampa roja
	dec hl			;a1cc
	ld d,(hl)			;a1cd
	ld e,a			;a1ce
	ld hl,(0d249h)		;a1cf   ; 0xD249 rampa verde
	ld a,(hl)			;a1d2
	inc hl			;a1d3   ; la segunda, al verde
	ld (0d249h),hl		;a1d4   ; 0xD249 rampa verde
	ld l,a			;a1d7   ; A, a 16 bits
	ld h,000h		;a1d8
	ld a,l			;a1da   ; la tercera, al azul
	or e			;a1db   ; verde y azul no se pisan
	ld e,a			;a1dc
	ld a,h			;a1dd
	or d			;a1de
	ld d,a			;a1df
	ld a,(0d24dh)		;a1e0   ; 0xD24D paso
	inc a			;a1e3
	push af			;a1e4
	dec a			;a1e5
	ld l,a			;a1e6   ; A, a 16 bits
	ld h,000h		;a1e7
	add hl,hl			;a1e9   ; por 2: la tabla es de palabras
	ld bc,0d202h		;a1ea   ; 0xD202 la paleta
	add hl,bc			;a1ed
	ld (hl),e			;a1ee   ; guarda la palabra
	inc hl			;a1ef
	ld (hl),d			;a1f0
	pop af			;a1f1
	pop hl			;a1f2
	jp L_A1B6		;a1f3
L_A1F6:
	xor a			;a1f6
	ld (0d24dh),a		;a1f7   ; 0xD24D paso
L_A1FA:
	cp 069h		;a1fa   ; 105 pasos
	jp nc,L_A252		;a1fc
	call de_la_pila_4b		;a1ff   ; el contador, a cero
	ld (hl),000h		;a202
L_A204:
	call de_la_pila_4b		;a204   ; el siguiente cuadro
	ld a,(hl)			;a207
	or a			;a208   ; 0?
	jp z,L_A204		;a209
	ld c,010h		;a20c
	ld e,000h		;a20e
	ld hl,0d202h		;a210   ; 0xD202 la paleta
	call colores_c_2		;a213   ; los quince de golpe
	ld hl,(0d220h)		;a216   ; 0xD220 el color 15
	ld bc,0001ch		;a219
	push hl			;a21c
	ld de,0d221h		;a21d   ; 0xD221 la paleta
	ld hl,0d21fh		;a220   ; 0xD21F la paleta
	call copia_atras_2		;a223   ; el ultimo color pasa al primero
	pop hl			;a226
	ld (0d204h),hl		;a227   ; 0xD204 el color 1
L_A22A:
	call de_la_pila_4b		;a22a   ; de_la_pila_4b: El de 4
	ld a,(hl)			;a22d
	cp 003h		;a22e   ; tres cuadros por paso
	jp nc,L_A248		;a230   ; aun no
	call boton_2b		;a233   ; boton_2b: Como b00
	or a			;a236   ; han pulsado
	jp z,L_A23D		;a237
	ld a,001h		;a23a   ; 1: han pulsado
	ret			;a23c
L_A23D:
	call de_la_pila_6b		;a23d   ; de_la_pila_6b: El de 6
	ld a,(hl)			;a240
	or a			;a241   ; 0?
	jp nz,L_A22A		;a242   ; la musica sigue
	ld a,002h		;a245   ; 2: ha acabado la musica
	ret			;a247
L_A248:
	ld a,(0d24dh)		;a248   ; 0xD24D paso
	inc a			;a24b
	ld (0d24dh),a		;a24c   ; 0xD24D paso
	jp L_A1FA		;a24f   ; otro paso
L_A252:
	xor a			;a252   ; devuelve 0
	ret			;a253
un_color:		; Los 15 colores iguales durante 60 cuadros
	ld a,001h		;a254
	push de			;a256   ; se guarda el segundo parametro
	ex de,hl			;a257
L_A258:
	cp 010h		;a258   ; menos de 16?
	jp nc,L_A26F		;a25a   ; los quince
	inc a			;a25d
	push af			;a25e
	dec a			;a25f
	ld l,a			;a260   ; A, a 16 bits
	ld h,000h		;a261
	add hl,hl			;a263   ; por 2: la tabla es de palabras
	ld bc,0d202h		;a264   ; 0xD202 la paleta
	add hl,bc			;a267
	ld (hl),e			;a268   ; guarda la palabra
	inc hl			;a269
	ld (hl),d			;a26a
	pop af			;a26b
	jp L_A258		;a26c
L_A26F:
	xor a			;a26f
	pop de			;a270
	ld (de),a			;a271
L_A272:
	ld a,(de)			;a272   ; que empiece el cuadro
	or a			;a273   ; 0?
	jp z,L_A272		;a274
	ld c,010h		;a277
	push de			;a279   ; se guarda el segundo parametro
	ld e,000h		;a27a
	ld hl,0d202h		;a27c   ; 0xD202 la paleta
	call colores_c_2		;a27f   ; los quince de golpe
	xor a			;a282
	pop de			;a283
	ld (de),a			;a284
L_A285:
	ld a,(de)			;a285
	cp 03ch		;a286   ; menos de 60?
	jp nc,L_A297		;a288   ; ha pasado un segundo
	push de			;a28b   ; se guarda el segundo parametro
	call boton_2b		;a28c   ; boton_2b: Como b00
	pop de			;a28f
	or a			;a290   ; 0?
	jp z,L_A285		;a291   ; nadie ha pulsado
	ld a,001h		;a294   ; devuelve 0x1
	ret			;a296
L_A297:
	xor a			;a297   ; devuelve 0
	ret			;a298

; ----------------------------------------------------------------------
; DATOS circulo_x: El pincel redondo: donde empieza cada linea
;   0xa299..0xa2a3  (10 bytes)
DATA_circulo_x:
	defb 004h,002h,001h,001h,000h,000h,001h,001h,002h,004h	; a299  ..........

; ----------------------------------------------------------------------
; DATOS circulo_n: Y cuantos puntos mide
;   0xa2a3..0xa2ad  (10 bytes)
DATA_circulo_n:
	defb 002h,006h,008h,008h,00ah,00ah,008h,008h,006h,002h	; a2a3  ..........

; ======================================================================
; CODIGO 0xa2ad..0xa302  (85 bytes)
; ======================================================================


pincel:		; Un circulo de 10 lineas en (A, E), punto a punto, del color C
	ld hl,0d250h		;a2ad   ; 0xD250 color
	ld (hl),c			;a2b0
	ld hl,0d24fh		;a2b1   ; 0xD24F Y
	ld (hl),e			;a2b4
	ld (0d24eh),a		;a2b5   ; 0xD24E X
	ld l,00ah		;a2b8
L_A2BA:
	dec l			;a2ba   ; de abajo arriba
	ld a,l			;a2bb
	ld (0d251h),a		;a2bc   ; 0xD251 linea del pincel
	ld a,l			;a2bf
	inc a			;a2c0
	ret z			;a2c1   ; hechas las diez
	ld h,000h		;a2c2
	push hl			;a2c4
	ld bc,0a299h		;a2c5   ; circulo_x: El pincel redondo
	add hl,bc			;a2c8
	ld a,(0d24eh)		;a2c9   ; 0xD24E X
	add a,(hl)			;a2cc   ; donde empieza la linea
	ld (0d252h),a		;a2cd   ; 0xD252 X
	pop hl			;a2d0
	ld h,000h		;a2d1
	push hl			;a2d3
	ld bc,0a2a3h		;a2d4   ; circulo_n: Y cuantos puntos mide
	add hl,bc			;a2d7
	ld a,(hl)			;a2d8
L_A2D9:
	push af			;a2d9
	ld a,(0d250h)		;a2da   ; 0xD250 color
	ld c,a			;a2dd   ; A, a 16 bits
	ld b,000h		;a2de
	ld a,(0d24fh)		;a2e0   ; 0xD24F Y
	ld hl,0d251h		;a2e3   ; 0xD251 linea del pincel
	ld e,(hl)			;a2e6
	add a,e			;a2e7
	ld e,a			;a2e8
	ld d,000h		;a2e9
	ld a,(0d252h)		;a2eb   ; 0xD252 X
	inc a			;a2ee
	ld (0d252h),a		;a2ef   ; 0xD252 X
	dec a			;a2f2
	ld l,a			;a2f3   ; A, a 16 bits
	ld h,000h		;a2f4
	call punto_vdp		;a2f6   ; un punto
	pop af			;a2f9
	dec a			;a2fa   ; 1?
	jp nz,L_A2D9		;a2fb   ; otro
	pop hl			;a2fe
	jp L_A2BA		;a2ff

; ----------------------------------------------------------------------
; DATOS presents_txt: "PRESENTS"
;   0xa302..0xa30b  (9 bytes)
DATA_presents_txt:
	defb 050h,052h,045h,053h,045h,04eh,054h,053h,000h	; a302  PRESENTS.

; ----------------------------------------------------------------------
; DATOS miki_txt: "MIKI & FUJIWARA"
;   0xa30b..0xa31b  (16 bytes)
DATA_miki_txt:
	defb 04dh,049h,04bh,049h,020h,026h,020h,046h,055h,04ah,049h,057h,041h,052h,041h,000h	; a30b  MIKI & FUJIWARA.

; ----------------------------------------------------------------------
; DATOS production_txt: "PRODUCTION"
;   0xa31b..0xa326  (11 bytes)
DATA_production_txt:
	defb 050h,052h,04fh,044h,055h,043h,054h,049h,04fh,04eh,000h	; a31b  PRODUCTION.

; ======================================================================
; CODIGO 0xa326..0xa3a3  (125 bytes)
; ======================================================================


presentacion:		; El emblema de Pony Canyon con PRESENTS, y MIKI & FUJIWARA PRODUCTION: cada una aparece, se queda 255 cuadros y se apaga
	push hl			;a326
	call pantalla_letras		;a327   ; SCREEN 4
	ld bc,00020h		;a32a
	ld de,0d202h		;a32d   ; 0xD202 la paleta
	ld hl,0b5c3h		;a330   ; paleta_letras: La paleta de las pantallas de letras
	call copia_2		;a333   ; la paleta
	pop de			;a336
	xor a			;a337   ; 0: 0 se apaga, 1 aparece
	push de			;a338   ; se guarda el segundo parametro
	call funde_escena		;a339   ; apagada
	call emblema		;a33c   ; emblema: El emblema
	ld c,0f1h		;a33f   ; blanco sobre negro
	push bc			;a341
	ld c,011h		;a342   ; linea 17
	ld e,00ch		;a344   ; columna 12
	ld hl,0a302h		;a346   ; presents_txt: "PRESENTS"
	call texto_4		;a349   ; PRESENTS
	pop bc			;a34c
	pop de			;a34d
	ld a,001h		;a34e   ; 1: 0 se apaga, 1 aparece
	push de			;a350   ; se guarda el segundo parametro
	call funde_escena		;a351   ; aparece
	pop de			;a354
	ld a,0ffh		;a355   ; 255 cuadros
	push de			;a357   ; se guarda el segundo parametro
	call espera_a		;a358   ; 255 cuadros
	pop de			;a35b
	xor a			;a35c   ; 0: 0 se apaga, 1 aparece
	push de			;a35d   ; se guarda el segundo parametro
	call funde_escena		;a35e   ; y se apaga
	pop de			;a361
	ld a,03ch		;a362   ; 60 cuadros
	push de			;a364   ; se guarda el segundo parametro
	call espera_a		;a365   ; un segundo
	ld c,000h		;a368   ; con 0x00
	ld de,02000h		;a36a   ; 0x2000 bytes
	ld hl,00000h		;a36d   ; en 0x0000
	call llena_2		;a370   ; borra los dibujos
	ld c,0f1h		;a373   ; blanco sobre negro
	push bc			;a375
	ld c,00ah		;a376   ; linea 10
	ld e,008h		;a378   ; columna 8
	ld hl,0a30bh		;a37a   ; miki_txt: "MIKI & FUJIWARA"
	call texto_4		;a37d   ; MIKI & FUJIWARA
	pop bc			;a380
	ld c,0f1h		;a381   ; blanco sobre negro
	push bc			;a383
	ld c,00ch		;a384   ; linea 12
	ld e,00ah		;a386   ; columna 10
	ld hl,0a31bh		;a388   ; production_txt: "PRODUCTION"
	call texto_4		;a38b   ; PRODUCTION
	pop bc			;a38e
	pop de			;a38f
	ld a,001h		;a390   ; 1: 0 se apaga, 1 aparece
	push de			;a392   ; se guarda el segundo parametro
	call funde_escena		;a393   ; aparece
	pop de			;a396
	ld a,0ffh		;a397   ; 255 cuadros
	push de			;a399   ; se guarda el segundo parametro
	call espera_a		;a39a   ; espera_a: Hasta que el contador llegue a A
	pop de			;a39d
	xor a			;a39e   ; 0: 0 se apaga, 1 aparece
	call funde_escena		;a39f   ; y se apaga
	ret			;a3a2

; ----------------------------------------------------------------------
; DATOS emblema_t: Donde va cada una de las nueve casillas del emblema
;   0xa3a3..0xa3b5  (18 bytes)
DATA_emblema_t:
	defw 0010dh,0010fh,00111h	; a3a3
	defw 0014dh,0014fh,00151h	; a3a9
	defw 0018dh,0018fh,00191h	; a3af

; ----------------------------------------------------------------------
; DATOS hueco_txt: Once espacios: debajo va el letrero de Pony Canyon
;   0xa3b5..0xa3c1  (12 bytes)
DATA_hueco_txt:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,000h	; a3b5             .

; ======================================================================
; CODIGO 0xa3c1..0xa8ce  (1293 bytes)
; ======================================================================


emblema:		; El emblema: nueve casillas y, debajo, once letras dibujadas
	ld c,000h		;a3c1   ; con 0x00
	ld de,00300h		;a3c3   ; 0x0300 bytes
	ld hl,01800h		;a3c6   ; en 0x1800
	call llena_2		;a3c9   ; sin nombres
	ld bc,00120h		;a3cc   ; 0x0120 bytes
	ld de,00a00h		;a3cf   ; a la VRAM 0x0A00
	ld hl,0b32bh		;a3d2   ; emblema_dib: Los dibujos del emblema
	call pon_bc_2		;a3d5   ; el emblema, al segundo tercio
	ld bc,00120h		;a3d8   ; 0x0120 bytes
	ld de,01200h		;a3db   ; a la VRAM 0x1200
	ld hl,0b32bh		;a3de   ; y al tercero
	call pon_bc_2		;a3e1   ; pon_bc_2: Como b00
	ld bc,00120h		;a3e4   ; 0x0120 bytes
	ld de,02a00h		;a3e7   ; los colores
	ld hl,0b44bh		;a3ea   ; emblema_col: Sus colores
	call pon_bc_2		;a3ed   ; pon_bc_2: Como b00
	ld bc,00120h		;a3f0   ; 0x0120 bytes
	ld de,03200h		;a3f3   ; a la VRAM 0x3200
	ld hl,0b44bh		;a3f6   ; emblema_col: Sus colores
	call pon_bc_2		;a3f9   ; pon_bc_2: Como b00
	xor a			;a3fc
L_A3FD:
	cp 009h		;a3fd   ; menos de 9?
	jp nc,L_A421		;a3ff   ; nueve casillas
	ld l,a			;a402   ; A, a 16 bits
	ld h,000h		;a403
	add hl,hl			;a405   ; por 2: la tabla es de palabras
	ld bc,0a3a3h		;a406   ; emblema_t: Donde va cada una de las nueve casillas del emblema
	add hl,bc			;a409
	ld c,(hl)			;a40a   ; la palabra a la que apunta
	inc hl			;a40b
	ld b,(hl)			;a40c
	ld hl,01800h		;a40d
	add hl,bc			;a410
	push af			;a411
	add a,010h		;a412
	add a,a			;a414   ; por 4
	add a,a			;a415
	ld c,a			;a416
	ld e,00fh		;a417
	call pon_casilla_2		;a419   ; cuatro letras cada una
	pop af			;a41c
	inc a			;a41d
	jp L_A3FD		;a41e
L_A421:
	ld c,0f1h		;a421   ; blanco sobre negro
	push bc			;a423
	ld c,00eh		;a424   ; linea 14
	ld e,00bh		;a426   ; columna 11
	ld hl,0a3b5h		;a428   ; hueco_txt: Once espacios
	call texto_4		;a42b   ; el sitio del letrero
	pop bc			;a42e
	ld bc,00058h		;a42f   ; 0x0058 bytes
	ld de,00e58h		;a432   ; a la VRAM 0x0E58
	ld hl,0b56bh		;a435   ; rotulo_dib: PONY CANYON, dibujado en once letras
	call pon_bc_2		;a438   ; y sus dibujos, encima
	ret			;a43b
funde_escena:		; Como b02:9EF0: A = 1, aparece; 0, se apaga
	ld l,a			;a43c
	ex de,hl			;a43d
	ld (0d254h),hl		;a43e   ; 0xD254 el contador de cuadros
	ex de,hl			;a441
	push hl			;a442
	inc l			;a443   ; L es 0?
	dec l			;a444
	jp z,L_A44E		;a445
	ld hl,00000h		;a448   ; si se cumple, 0x0000
	jp L_A451		;a44b
L_A44E:
	ld hl,0000fh		;a44e   ; si no, 0x000f
L_A451:
	ld a,l			;a451
	ld (0d256h),a		;a452   ; 0xD256 tope de cada color
	ld a,010h		;a455
	pop hl			;a457
L_A458:
	push af			;a458
	ld a,l			;a459
	ld (0d253h),a		;a45a   ; 0xD253 aparece o se apaga
	pop af			;a45d
	push af			;a45e
L_A45F:
	ld hl,(0d254h)		;a45f   ; 0xD254 el contador de cuadros
	ld a,(hl)			;a462
	cp 003h		;a463   ; menos de 3?
	jp c,L_A45F		;a465   ; tres cuadros por paso
	xor a			;a468
	ld (hl),a			;a469
	xor a			;a46a
L_A46B:
	cp 010h		;a46b   ; menos de 16?
	jp nc,L_A4C3		;a46d   ; los dieciseis
	ld l,a			;a470   ; A, a 16 bits
	ld h,000h		;a471
	add hl,hl			;a473   ; por 2: la tabla es de palabras
	ld bc,0d202h		;a474   ; 0xD202 la paleta
	add hl,bc			;a477
	push af			;a478
	ld a,(hl)			;a479   ; la palabra a la que apunta
	inc hl			;a47a
	ld h,(hl)			;a47b
	ld l,a			;a47c
	ld c,h			;a47d
	ld e,c			;a47e
	ld a,(0d256h)		;a47f   ; 0xD256 tope de cada color
	cp e			;a482
	jp nc,L_A487		;a483
	ld e,a			;a486
L_A487:
	push de			;a487   ; se guarda el segundo parametro
	push af			;a488
	ld a,l			;a489
	and 00fh		;a48a
	ld b,a			;a48c
	pop af			;a48d
	push af			;a48e
	cp b			;a48f
	jp nc,L_A499		;a490
	ld e,a			;a493
	ld a,l			;a494
	and 0f0h		;a495
	or e			;a497
	ld l,a			;a498
L_A499:
	ld a,l			;a499
	rrca			;a49a   ; entre 16
	rrca			;a49b
	rrca			;a49c
	rrca			;a49d
	and 00fh		;a49e
	and 00fh		;a4a0
	ld b,a			;a4a2
	pop de			;a4a3
	ld e,d			;a4a4
	ld a,e			;a4a5
	cp b			;a4a6
	jp nc,L_A4B5		;a4a7
	ld a,e			;a4aa
	add a,a			;a4ab   ; por 16
	add a,a			;a4ac
	add a,a			;a4ad
	add a,a			;a4ae
	ld b,a			;a4af
	ld a,l			;a4b0
	and 00fh		;a4b1
	or b			;a4b3
	ld l,a			;a4b4
L_A4B5:
	ld a,l			;a4b5
	pop de			;a4b6
	ld d,e			;a4b7
	ld e,a			;a4b8
	pop af			;a4b9
	push af			;a4ba
	call color_2		;a4bb   ; el color rebajado
	pop af			;a4be
	inc a			;a4bf
	jp L_A46B		;a4c0
L_A4C3:
	ld hl,(0d253h)		;a4c3   ; 0xD253 aparece o se apaga
	inc l			;a4c6   ; L es 0?
	dec l			;a4c7
	jp z,L_A4D5		;a4c8   ; apagandose
	ld a,(0d256h)		;a4cb   ; 0xD256 tope de cada color
	inc a			;a4ce
	ld (0d256h),a		;a4cf   ; 0xD256 tope de cada color
	jp L_A4DC		;a4d2
L_A4D5:
	ld a,(0d256h)		;a4d5   ; 0xD256 tope de cada color
	dec a			;a4d8
	ld (0d256h),a		;a4d9   ; 0xD256 tope de cada color
L_A4DC:
	pop af			;a4dc
	dec a			;a4dd   ; 1?
	jp nz,L_A458		;a4de   ; faltan pasos
	ret			;a4e1
pantalla_titulo:		; SCREEN 5 en blanco
	ld c,001h		;a4e2
	ld e,001h		;a4e4
	ld a,00fh		;a4e6
	call pon_colores_2		;a4e8   ; blanco sobre negro
	ld a,002h		;a4eb
	call vacia_pantalla_2		;a4ed   ; vacia_pantalla_2: Como b00
	ld a,004h		;a4f0   ; SCREEN 4
	call pon_modo_2		;a4f2   ; pon_modo_2: CHGMOD
	ld e,000h		;a4f5   ; R#0
	ld a,004h		;a4f7   ; = 0x04
	call registro_vdp_2		;a4f9   ; R#4
	ld e,001h		;a4fc   ; R#1
	ld a,0e2h		;a4fe   ; = 0xE2
	call registro_vdp_2		;a500   ; pantalla encendida
	ld e,00eh		;a503   ; R#14
	xor a			;a505   ; = 0x00
	call registro_vdp_2		;a506   ; registro_vdp_2: Como b00
	ld c,000h		;a509   ; con 0x00
	ld de,08000h		;a50b   ; la rutina pelota_2
	ld hl,00000h		;a50e   ; en 0x0000
	call llena_2		;a511   ; 32 KB a cero
	ld c,000h		;a514
	ld e,000h		;a516
	xor a			;a518
	call pon_colores_2		;a519   ; y todo negro
	ld a,005h		;a51c   ; SCREEN 5
	call pon_modo_2		;a51e   ; pon_modo_2: CHGMOD
	ret			;a521
pantalla_letras:		; SCREEN 4 en blanco
	ld e,00eh		;a522   ; R#14
	xor a			;a524   ; = 0x00
	call registro_vdp_2		;a525   ; registro_vdp_2: Como b00
	ld c,000h		;a528   ; con 0x00
	ld de,08000h		;a52a   ; la rutina pelota_2
	ld hl,00000h		;a52d   ; en 0x0000
	call llena_2		;a530   ; 32 KB a cero
	ld c,001h		;a533
	ld e,001h		;a535
	ld a,00fh		;a537
	call pon_colores_2		;a539   ; blanco sobre negro
	ld a,002h		;a53c
	call vacia_pantalla_2		;a53e   ; vacia_pantalla_2: Como b00
	ld a,004h		;a541   ; SCREEN 4
	call pon_modo_2		;a543   ; pon_modo_2: CHGMOD
	ld e,000h		;a546   ; R#0
	ld a,004h		;a548   ; = 0x04
	call registro_vdp_2		;a54a   ; R#4
	ld e,001h		;a54d   ; R#1
	ld a,0e2h		;a54f   ; = 0xE2
	call registro_vdp_2		;a551   ; pantalla encendida
	ret			;a554
espera_a:		; Hasta que el contador llegue a A
	ld l,a			;a555
L_A556:
	ld a,(de)			;a556
	cp l			;a557
	jp c,L_A556		;a558   ; aun no
	ret			;a55b
texto_4:		; Como b00:4A49, en SCREEN 4
	ld a,e			;a55c
	ld e,c			;a55d
	ld (0d257h),hl		;a55e   ; 0xD257 texto
	push af			;a561
	add a,a			;a562   ; por 8
	add a,a			;a563
	add a,a			;a564
	ld c,a			;a565   ; A, a 16 bits
	ld b,000h		;a566
	ld h,e			;a568
	ld l,000h		;a569
	add hl,bc			;a56b
	ld a,e			;a56c
	ex de,hl			;a56d
	pop bc			;a56e
	ld c,b			;a56f
	ld b,000h		;a570
	ld l,a			;a572   ; A, a 16 bits
	ld h,000h		;a573
	add hl,hl			;a575   ; por 32
	add hl,hl			;a576
	add hl,hl			;a577
	add hl,hl			;a578
	add hl,hl			;a579
	add hl,bc			;a57a
	ld bc,01800h		;a57b   ; la tabla de nombres
	add hl,bc			;a57e
	ld (0d25bh),hl		;a57f   ; 0xD25B su nombre
L_A582:
	ld hl,(0d257h)		;a582   ; 0xD257 texto
	ld a,(hl)			;a585
	inc hl			;a586
	ld (0d257h),hl		;a587   ; 0xD257 texto
	or a			;a58a
	ret z			;a58b   ; fin
	sub 020h		;a58c
	ld l,a			;a58e   ; A, a 16 bits
	ld h,000h		;a58f
	add hl,hl			;a591   ; por 8
	add hl,hl			;a592
	add hl,hl			;a593
	ld bc,0b153h		;a594   ; letras: El juego de letras, del espacio a la Z
	add hl,bc			;a597
	ld c,008h		;a598
	ex de,hl			;a59a
	ld (0d259h),hl		;a59b   ; 0xD259 letra en la VRAM
	ex de,hl			;a59e
	push de			;a59f   ; se guarda el segundo parametro
	call pon_c_2		;a5a0   ; la letra
	ld hl,00004h		;a5a3   ; el parametro de la pila, 0x0004
	add hl,sp			;a5a6
	ld c,(hl)			;a5a7
	ld hl,(0d259h)		;a5a8   ; 0xD259 letra en la VRAM
	ex de,hl			;a5ab
	ld hl,02000h		;a5ac
	add hl,de			;a5af
	ld de,00008h		;a5b0   ; 0x0008 bytes
	call llena_2		;a5b3   ; sus colores
	ld hl,(0d25bh)		;a5b6   ; 0xD25B su nombre
	ld e,l			;a5b9
	push hl			;a5ba
	call pon_byte_2		;a5bb   ; su nombre
	pop hl			;a5be
	inc hl			;a5bf
	ld (0d25bh),hl		;a5c0   ; 0xD25B su nombre
	pop de			;a5c3
	ld hl,00008h		;a5c4
	add hl,de			;a5c7
	ex de,hl			;a5c8
	jp L_A582		;a5c9
texto_5:		; Letras en SCREEN 5: cada punto, dos bytes del color de la linea
	ld (0d25dh),hl		;a5cc   ; 0xD25D texto
	push bc			;a5cf
	push bc			;a5d0
	ld a,e			;a5d1
	ld e,c			;a5d2
	ld hl,(0d25dh)		;a5d3   ; 0xD25D texto
	ld (0d25dh),hl		;a5d6   ; 0xD25D texto
	add a,a			;a5d9   ; por 4
	add a,a			;a5da
	ld c,a			;a5db   ; A, a 16 bits
	ld b,000h		;a5dc
	ld l,e			;a5de
	ld h,000h		;a5df
	ld h,l			;a5e1
	ld l,000h		;a5e2
	add hl,hl			;a5e4   ; 128 bytes por linea
	add hl,hl			;a5e5
	add hl,bc			;a5e6
	ld b,00eh		;a5e7
	push hl			;a5e9
	call entre_hl_2		;a5ea   ; entre_hl_2: Como b02
	ld a,l			;a5ed
	ld e,00eh		;a5ee   ; R#14
	call registro_vdp_2		;a5f0   ; los tres bits altos de la direccion
	pop hl			;a5f3
	ld c,l			;a5f4
	ld a,h			;a5f5
	and 03fh		;a5f6
	ld b,a			;a5f8
	ld e,c			;a5f9
	ld d,b			;a5fa
L_A5FB:
	ld hl,(0d25dh)		;a5fb   ; 0xD25D texto
	ld a,(hl)			;a5fe
	inc hl			;a5ff
	ld (0d25dh),hl		;a600   ; 0xD25D texto
	or a			;a603   ; 0?
	jp z,L_A693		;a604   ; fin
	ld l,e			;a607
	ld h,d			;a608
	ld (0d262h),hl		;a609   ; 0xD262 en la VRAM
	sub 020h		;a60c
	ld l,a			;a60e   ; A, a 16 bits
	ld h,000h		;a60f
	add hl,hl			;a611   ; por 8
	add hl,hl			;a612
	add hl,hl			;a613
	ld bc,0b153h		;a614   ; letras: El juego de letras, del espacio a la Z
	add hl,bc			;a617
	xor a			;a618
	push de			;a619   ; se guarda el segundo parametro
L_A61A:
	cp 008h		;a61a   ; menos de 8?
	jp nc,L_A68B		;a61c   ; ocho lineas
	push af			;a61f
	add a,a			;a620   ; por 2
	ld (0d260h),hl		;a621   ; 0xD260 letra
	ld hl,0000ah		;a624   ; el parametro de la pila, 0x000a
	add hl,sp			;a627
	add a,(hl)			;a628
	ld (0d25fh),a		;a629   ; cada linea, un color mas
	ld hl,00007h		;a62c   ; el parametro de la pila, 0x0007
	add hl,sp			;a62f
	ld c,l			;a630
	ld b,h			;a631
	ld l,001h		;a632
L_A634:
	inc l			;a634   ; L es 0?
	dec l			;a635
	jp z,L_A66B		;a636
	push hl			;a639
	ld hl,(0d260h)		;a63a   ; 0xD260 letra
	ld a,(hl)			;a63d
	ld (0d260h),hl		;a63e   ; 0xD260 letra
	pop hl			;a641
	and l			;a642
	jp z,L_A64C		;a643   ; el punto par, apagado
	ld a,(0d25fh)		;a646   ; 0xD25F color de la linea
	jp L_A64D		;a649
L_A64C:
	xor a			;a64c
L_A64D:
	ld (bc),a			;a64d
	ld a,l			;a64e
	add a,a			;a64f   ; por 2
	ld e,a			;a650
	ld hl,(0d260h)		;a651   ; 0xD260 letra
	ld a,(hl)			;a654
	and e			;a655
	jp z,L_A664		;a656   ; el impar, apagado
	ld l,c			;a659
	ld h,b			;a65a
	ld a,(0d25fh)		;a65b   ; 0xD25F color de la linea
	add a,a			;a65e   ; por 16
	add a,a			;a65f   ; el color, en el nibble alto
	add a,a			;a660
	add a,a			;a661
	or (hl)			;a662
	ld (hl),a			;a663
L_A664:
	ld a,e			;a664
	add a,a			;a665   ; por 2
	ld l,a			;a666
	dec bc			;a667
	jp L_A634		;a668
L_A66B:
	ld hl,(0d262h)		;a66b   ; 0xD262 en la VRAM
	ld e,l			;a66e
	ld d,h			;a66f
	push hl			;a670
	ld c,004h		;a671
	ld hl,00006h		;a673   ; el parametro de la pila, 0x0006
	add hl,sp			;a676
	call pon_c_2		;a677   ; cuatro bytes: ocho puntos
	pop hl			;a67a
	ld bc,00080h		;a67b   ; la linea siguiente
	add hl,bc			;a67e
	ld (0d262h),hl		;a67f   ; 0xD262 en la VRAM
	pop af			;a682
	inc a			;a683
	ld hl,(0d260h)		;a684   ; 0xD260 letra
	inc hl			;a687
	jp L_A61A		;a688
L_A68B:
	pop de			;a68b
	inc de			;a68c
	inc de			;a68d
	inc de			;a68e
	inc de			;a68f
	jp L_A5FB		;a690
L_A693:
	ld e,00eh		;a693   ; R#14
	xor a			;a695   ; = 0x00
	call registro_vdp_2		;a696   ; registro_vdp_2: Como b00
	pop bc			;a699   ; quita los parametros de la pila
	pop bc			;a69a
	ret			;a69b

; ----------------------------------------------------------------------
; ===== LOS CREDITOS =====
; ----------------------------------------------------------------------
creditos:		; Diez pantallas de tres lineas; las letras se deforman al entrar y al salir. Al final se queda el emblema, para siempre
	push hl			;a69c
	ld l,c			;a69d
	ld h,b			;a69e
	ld (0ec4ah),hl		;a69f   ; 0xEC4A los sonidos pedidos, 0xCF88
	pop hl			;a6a2
	ld (0ec48h),hl		;a6a3   ; 0xEC48 el contador de cuadros
	ld bc,00020h		;a6a6
	push de			;a6a9   ; la paleta
	ld de,0d202h		;a6aa   ; 0xD202 la paleta
	ld hl,0b5c3h		;a6ad   ; 32 bytes
	call copia_2		;a6b0   ; copia_2: `ldir`
	call prepara_deforma		;a6b3   ; las tablas de la deformacion
	xor a			;a6b6
	ld (0ec4eh),a		;a6b7   ; 0xEC4E siempre 0
	pop hl			;a6ba
	push hl			;a6bb
	ld e,00eh		;a6bc   ; R#14
	xor a			;a6be   ; = 0x00
	call registro_vdp_2		;a6bf   ; registro_vdp_2: Como b00
	ld c,000h		;a6c2   ; con 0x00
	ld de,04000h		;a6c4   ; cabecera: Cabecera del cartucho
	ld hl,00000h		;a6c7   ; en 0x0000
	call llena_2		;a6ca   ; 16 KB a cero
	ld e,00eh		;a6cd   ; R#14
	xor a			;a6cf   ; = 0x00
	call registro_vdp_2		;a6d0   ; registro_vdp_2: Como b00
	ld a,002h		;a6d3
	call vacia_pantalla_2		;a6d5   ; y SCREEN 2
	ld a,004h		;a6d8   ; SCREEN 4
	call pon_modo_2		;a6da   ; pon_modo_2: CHGMOD
	ld c,0f1h		;a6dd   ; con 0xF1
	ld de,01800h		;a6df   ; 0x1800 bytes
	ld hl,02000h		;a6e2   ; en 0x2000
	call llena_2		;a6e5   ; blanco sobre negro
	ld c,010h		;a6e8
	ld e,000h		;a6ea
	ld hl,0b5c3h		;a6ec   ; paleta_letras: La paleta de las pantallas de letras
	call colores_c_2		;a6ef   ; colores_c_2: C colores seguidos desde el E
	ld a,009h		;a6f2
	pop hl			;a6f4
	ld (hl),a			;a6f5   ; musica 9
	xor a			;a6f6
	ld (0ec4dh),a		;a6f7   ; 0xEC4D pantalla
L_A6FA:
	cp 00ah		;a6fa   ; diez pantallas
	jp nc,L_A7E5		;a6fc   ; hechas las diez
	ld c,000h		;a6ff
	ld de,00300h		;a701
	ld hl,0d264h		;a704   ; 0xD264 la primera linea, a puntos
	push af			;a707
	call llena_ram_2		;a708   ; llena_ram_2: Como b01
	pop af			;a70b
	push af			;a70c
	ld b,a			;a70d   ; 96 bytes por pantalla
	add a,a			;a70e   ; por 2
	add a,b			;a70f
	ld l,a			;a710   ; A, a 16 bits
	ld h,000h		;a711
	add hl,hl			;a713   ; por 32
	add hl,hl			;a714
	add hl,hl			;a715
	add hl,hl			;a716
	add hl,hl			;a717
	ld bc,0aa83h		;a718   ; creditos_txt: Las diez pantallas
	add hl,bc			;a71b
	ld de,0d264h		;a71c   ; 0xD264 la primera linea, a puntos
	call linea_a_puntos		;a71f   ; la primera linea
	pop af			;a722
	push af			;a723
	ld b,a			;a724
	add a,a			;a725   ; por 2
	add a,b			;a726
	inc a			;a727
	ld l,a			;a728   ; A, a 16 bits
	ld h,000h		;a729
	add hl,hl			;a72b   ; por 32
	add hl,hl			;a72c
	add hl,hl			;a72d
	add hl,hl			;a72e
	add hl,hl			;a72f
	ld bc,0aa83h		;a730   ; creditos_txt: Las diez pantallas
	add hl,bc			;a733
	ld de,0d364h		;a734   ; 0xD364 la segunda
	call linea_a_puntos		;a737   ; la segunda
	pop af			;a73a
	ld b,a			;a73b
	add a,a			;a73c   ; por 2
	add a,b			;a73d
	inc a			;a73e
	inc a			;a73f
	ld l,a			;a740   ; A, a 16 bits
	ld h,000h		;a741
	add hl,hl			;a743   ; por 32
	add hl,hl			;a744
	add hl,hl			;a745
	add hl,hl			;a746
	add hl,hl			;a747
	ld bc,0aa83h		;a748   ; creditos_txt: Las diez pantallas
	add hl,bc			;a74b
	ld de,0d464h		;a74c   ; 0xD464 la tercera
	call linea_a_puntos		;a74f   ; la tercera
	ld a,080h		;a752   ; el sonido del bit 7: las letras llegan
	ld hl,(0ec4ah)		;a754   ; 0xEC4A los sonidos pedidos, 0xCF88
	ld (hl),a			;a757   ; lo pide
	xor a			;a758
	ld (0ec4ch),a		;a759   ; 0xEC4C paso
L_A75C:
	cp 026h		;a75c   ; 38 pasos cada una
	jp nc,L_A7DB		;a75e   ; hechos los 38 pasos
	push af			;a761
	xor a			;a762
	ld hl,(0ec48h)		;a763   ; 0xEC48 el contador de cuadros
	ld (hl),a			;a766
	ld c,000h		;a767
	ld de,00300h		;a769
	ld (0ec48h),hl		;a76c   ; 0xEC48 el contador de cuadros
	ld hl,0d564h		;a76f   ; 0xD564 la linea deformada
	call llena_ram_2		;a772   ; las tres lineas, en blanco
	pop af			;a775
	ld de,0d264h		;a776   ; 0xD264 la primera linea, a puntos
	ld bc,0d564h		;a779   ; 0xD564 la linea deformada
	push af			;a77c
	call deforma		;a77d   ; el paso
	ld bc,00100h		;a780   ; 0x0100 bytes
	ld de,00800h		;a783   ; a la VRAM 0x0800
	ld hl,0d564h		;a786   ; 0xD564 la linea deformada
	call pon_bc_2		;a789   ; la primera, a la VRAM
	ld bc,00100h		;a78c   ; 0x0100 bytes
	ld de,00a00h		;a78f   ; a la VRAM 0x0A00
	ld hl,0d664h		;a792   ; 0xD664 la segunda
	call pon_bc_2		;a795   ; la segunda
	ld bc,00100h		;a798   ; 0x0100 bytes
	ld de,00c00h		;a79b   ; a la VRAM 0x0C00
	ld hl,0d764h		;a79e   ; 0xD764 la tercera
	call pon_bc_2		;a7a1   ; y la tercera
	ld hl,(0ec48h)		;a7a4   ; 0xEC48 el contador de cuadros
L_A7A7:
	ld a,(hl)			;a7a7
	cp 003h		;a7a8   ; menos de 3?
	jp c,L_A7A7		;a7aa   ; tres cuadros por paso
	pop af			;a7ad
	cp 012h		;a7ae   ; en la mitad se queda quieta
	jp nz,L_A7D1		;a7b0
L_A7B3:
	ld hl,(0ec48h)		;a7b3   ; 0xEC48 el contador de cuadros
	ld a,(hl)			;a7b6
	cp 0ffh		;a7b7   ; menos de 255?
	jp nc,L_A7CB		;a7b9   ; hasta 255 cuadros
	call boton_2b		;a7bc   ; boton_2b: Como b00
	or a			;a7bf   ; 0?
	jp z,L_A7B3		;a7c0   ; nadie ha pulsado
	ld a,(0ec4eh)		;a7c3   ; 0xEC4E vale siempre 0: el boton no la adelanta
	or a			;a7c6   ; 0?
	jp z,L_A7B3		;a7c7
	ret			;a7ca
L_A7CB:
	ld a,080h		;a7cb   ; el mismo sonido: las letras se van
	ld hl,(0ec4ah)		;a7cd   ; 0xEC4A los sonidos pedidos, 0xCF88
	ld (hl),a			;a7d0
L_A7D1:
	ld a,(0ec4ch)		;a7d1   ; el paso siguiente
	inc a			;a7d4
	ld (0ec4ch),a		;a7d5   ; 0xEC4C paso
	jp L_A75C		;a7d8
L_A7DB:
	ld a,(0ec4dh)		;a7db   ; la pantalla siguiente
	inc a			;a7de
	ld (0ec4dh),a		;a7df   ; 0xEC4D pantalla
	jp L_A6FA		;a7e2
L_A7E5:
	ld hl,(0ec48h)		;a7e5   ; 0xEC48 el contador de cuadros
	ld e,l			;a7e8
	ld d,h			;a7e9
	ld a,01eh		;a7ea   ; 30 cuadros
	push hl			;a7ec
	call espera_a		;a7ed   ; medio segundo
	pop de			;a7f0
	xor a			;a7f1   ; 0: 0 se apaga, 1 aparece
	push de			;a7f2   ; se guarda el segundo parametro
	call funde_escena		;a7f3   ; se apaga
	pop de			;a7f6
	ld a,01eh		;a7f7   ; 30 cuadros
	push de			;a7f9   ; se guarda el segundo parametro
	call espera_a		;a7fa   ; espera_a: Hasta que el contador llegue a A
	call emblema		;a7fd   ; el emblema
	pop de			;a800
	ld a,001h		;a801   ; 1: 0 se apaga, 1 aparece
	call funde_escena		;a803   ; y aparece
fin:		; Se queda aqui: para volver a jugar hay que apagar
	jp fin		;a806   ; fin: Se queda aqui
deforma:		; Pinta las tres lineas del paso A: cada columna de puntos sale de donde dice la tabla
	ld l,a			;a809
	ld a,l			;a80a
	ld (0ec4fh),a		;a80b   ; 0xEC4F paso
	push hl			;a80e
	ld l,c			;a80f
	ld h,b			;a810
	ld (0ec52h),hl		;a811   ; 0xEC52 a donde
	pop hl			;a814
	ld a,l			;a815
	cp 013h		;a816   ; menos de 19?
	jp c,L_A822		;a818   ; la segunda mitad, al reves
	ld a,026h		;a81b
	sub l			;a81d
	dec a			;a81e
	jp L_A823		;a81f
L_A822:
	ld a,l			;a822
L_A823:
	ld (0ec54h),a		;a823   ; 0xEC54 tabla
	xor a			;a826
	ex de,hl			;a827
L_A828:
	cp 003h		;a828   ; menos de 3?
	ret nc			;a82a   ; las tres
	ld (0ec50h),hl		;a82b   ; 0xEC50 linea a puntos
	ld l,a			;a82e   ; A, a 16 bits
	ld h,000h		;a82f
	add hl,hl			;a831   ; por 4
	add hl,hl			;a832
	ld c,l			;a833
	ld b,h			;a834
	add hl,hl			;a835   ; por 2
	ld e,l			;a836
	ld d,h			;a837
	add hl,hl			;a838   ; por 8
	add hl,hl			;a839
	add hl,hl			;a83a
	add hl,bc			;a83b
	add hl,de			;a83c
	ld bc,0eb64h		;a83d   ; 0xEB64 los desplazamientos
	add hl,bc			;a840
	push af			;a841
	ex de,hl			;a842
	ld hl,(0ec4fh)		;a843   ; 0xEC4F paso
	ld h,000h		;a846
	add hl,hl			;a848   ; por 2
	add hl,de			;a849
	ld a,(hl)			;a84a   ; la palabra a la que apunta
	inc hl			;a84b
	ld h,(hl)			;a84c
	ld l,a			;a84d
	ex de,hl			;a84e
	ld hl,(0ec52h)		;a84f   ; 0xEC52 a donde
	ex de,hl			;a852
	add hl,de			;a853
	ex de,hl			;a854
	ld (0ec52h),hl		;a855   ; 0xEC52 a donde
	ex de,hl			;a858
	ld e,l			;a859
	ld d,h			;a85a
	push hl			;a85b
	push de			;a85c   ; se guarda el segundo parametro
	ld hl,0ec54h		;a85d   ; 0xEC54 tabla
	ld e,(hl)			;a860
	ld b,e			;a861
	ld c,000h		;a862
	ld hl,0d864h		;a864   ; 0xD864 las 19 tablas
	add hl,bc			;a867
	ld c,l			;a868
	ld b,h			;a869
	ld hl,(0ec50h)		;a86a   ; 0xEC50 linea a puntos
	pop de			;a86d
	ld (0ec50h),hl		;a86e   ; 0xEC50 linea a puntos
	call reparte_puntos		;a871   ; los puntos, a su columna
	ld c,l			;a874
	ld b,h			;a875
	pop de			;a876
	dec de			;a877
	ld hl,00001h		;a878
	add hl,de			;a87b
	ld a,l			;a87c   ; son la misma ficha?
	cp c			;a87d
	jp nz,L_A883		;a87e
	ld a,h			;a881
	cp b			;a882
L_A883:
	jp z,L_A8BC		;a883   ; no hay ninguno
L_A886:
	inc de			;a886
	ld a,(de)			;a887
	or a			;a888   ; 0?
	jp z,L_A886		;a889   ; busca el primero encendido
	ld hl,(0ec52h)		;a88c   ; 0xEC52 a donde
	push bc			;a88f
	ld a,e			;a890   ; resta de 16 bits
	sub l			;a891
	ld c,a			;a892
	ld a,d			;a893
	sbc a,h			;a894
	ld b,a			;a895
	ld a,c			;a896
	and 0f8h		;a897
	push hl			;a899
	ld l,a			;a89a
	ld e,l			;a89b
	ld d,000h		;a89c
	ld a,l			;a89e
	ld (0ec55h),a		;a89f   ; 0xEC55 resto
	pop hl			;a8a2
	pop bc			;a8a3
	ld a,c			;a8a4   ; resta de 16 bits
	sub l			;a8a5
	ld c,a			;a8a6
	ld a,b			;a8a7
	sbc a,h			;a8a8
	ld b,a			;a8a9
	ld a,c			;a8aa   ; resta de 16 bits
	sub e			;a8ab
	ld e,a			;a8ac
	ld a,b			;a8ad
	sbc a,d			;a8ae
	ld d,a			;a8af
	push de			;a8b0   ; se guarda el segundo parametro
	ex de,hl			;a8b1
	ld hl,(0ec55h)		;a8b2   ; 0xEC55 resto
	ld h,000h		;a8b5
	add hl,de			;a8b7
	pop de			;a8b8
	call junta_puntos		;a8b9   ; solo la parte con letras
L_A8BC:
	pop af			;a8bc
	inc a			;a8bd
	ld hl,(0ec52h)		;a8be   ; 0xEC52 a donde
	ex de,hl			;a8c1
	inc d			;a8c2
	ex de,hl			;a8c3
	ld (0ec52h),hl		;a8c4   ; 0xEC52 a donde
	ld hl,(0ec50h)		;a8c7   ; 0xEC50 linea a puntos
	inc h			;a8ca
	jp L_A828		;a8cb

; ----------------------------------------------------------------------
; DATOS seno_t: 19 anchos, de 100 a 0
;   0xa8ce..0xa8f4  (38 bytes)
DATA_seno_t:
	defw 00064h,00063h,00062h,00061h,0005eh,0005bh,00057h,00052h,0004dh,00047h	; a8ce
	defw 00040h,00039h,00032h,0002ah,00022h,0001ah,00011h,00009h,00000h	; a8e2

; ----------------------------------------------------------------------
; DATOS tramo_t: En que paso empieza cada linea
;   0xa8f4..0xa8f7  (3 bytes)
DATA_tramo_t:
	defb 00dh,00bh,00ch	; a8f4

; ----------------------------------------------------------------------
; DATOS largo_t: Lo que se desplaza cada una
;   0xa8f7..0xa8fd  (6 bytes)
DATA_largo_t:
	defw 0008dh,0009ch,00093h	; a8f7

; ----------------------------------------------------------------------
; DATOS orden_t: El orden de los anchos: de fuera adentro y vuelta
;   0xa8fd..0xa930  (51 bytes)
DATA_orden_t:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh,010h,011h,012h	; a8fd  ...................
	defb 011h,010h,00fh,00eh,00dh,00ch,00bh,00ah,009h,008h,007h,006h,005h,004h,003h,002h,001h,000h,001h	; a910  ...................
	defb 002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh	; a923  .............

; ======================================================================
; CODIGO 0xa930..0xaa83  (339 bytes)
; ======================================================================


prepara_deforma:		; Calcula las 19 tablas de 256 columnas y los desplazamientos de las tres lineas
	xor a			;a930
L_A931:
	cp 013h		;a931   ; menos de 19?
	jp nc,L_A980		;a933   ; diecinueve
	ld de,00000h		;a936
	push af			;a939
	push de			;a93a   ; se guarda el segundo parametro
	ld b,a			;a93b
	ld c,000h		;a93c
	ld hl,0d864h		;a93e   ; 0xD864 las 19 tablas
	add hl,bc			;a941
	ld (0ec57h),hl		;a942   ; 0xEC57 la tabla
	ld e,a			;a945
	ld a,013h		;a946
	sub e			;a948
	dec a			;a949
	ld l,a			;a94a   ; A, a 16 bits
	ld h,000h		;a94b
	add hl,hl			;a94d   ; por 2: la tabla es de palabras
	ld bc,0a8ceh		;a94e   ; seno_t: 19 anchos, de 100 a 0
	add hl,bc			;a951
	ld a,(hl)			;a952   ; la palabra a la que apunta
	inc hl			;a953
	ld h,(hl)			;a954
	ld l,a			;a955
	pop de			;a956
L_A957:
	ld a,d			;a957
	cp 001h		;a958   ; menos de 1?
	jp nc,L_A97B		;a95a   ; 256 columnas
	push hl			;a95d
	push de			;a95e   ; se guarda el segundo parametro
	call multiplica_2		;a95f   ; la columna, por el ancho
	ld bc,00032h		;a962
	add hl,bc			;a965
	ld de,00064h		;a966   ; entre cien, redondeando
	call divide_2		;a969   ; a la tabla
	ld a,l			;a96c
	ld hl,(0ec57h)		;a96d   ; 0xEC57 la tabla
	ld (hl),a			;a970
	inc hl			;a971
	ld (0ec57h),hl		;a972   ; 0xEC57 la tabla
	pop de			;a975
	inc de			;a976
	pop hl			;a977
	jp L_A957		;a978
L_A97B:
	pop af			;a97b
	inc a			;a97c
	jp L_A931		;a97d
L_A980:
	ld l,000h		;a980
L_A982:
	ld a,l			;a982
	cp 003h		;a983   ; menos de 3?
	ret nc			;a985   ; las tres
	ld h,000h		;a986
	ld a,l			;a988
	ld (0ec56h),a		;a989   ; 0xEC56 linea
	push hl			;a98c
	ld bc,0a8f4h		;a98d   ; tramo_t: En que paso empieza cada linea
	add hl,bc			;a990
	ld a,(hl)			;a991
	ld (0ec59h),a		;a992   ; 0xEC59 primer paso
	push af			;a995
	ld hl,(0ec56h)		;a996   ; 0xEC56 linea
	ld h,000h		;a999
	push hl			;a99b
	add hl,hl			;a99c   ; por 2: la tabla es de palabras
	ld bc,0a8f7h		;a99d   ; largo_t: Lo que se desplaza cada una
	add hl,bc			;a9a0
	ld a,(hl)			;a9a1   ; la palabra a la que apunta
	inc hl			;a9a2
	ld h,(hl)			;a9a3
	ld l,a			;a9a4
	ld (0ec5ah),hl		;a9a5   ; 0xEC5A largo
	pop hl			;a9a8
	ld h,000h		;a9a9
	add hl,hl			;a9ab   ; por 4
	add hl,hl			;a9ac
	ld c,l			;a9ad
	ld b,h			;a9ae
	add hl,hl			;a9af   ; por 2
	ld e,l			;a9b0
	ld d,h			;a9b1
	add hl,hl			;a9b2   ; por 8
	add hl,hl			;a9b3
	add hl,hl			;a9b4
	add hl,bc			;a9b5
	add hl,de			;a9b6
	ld bc,0eb64h		;a9b7   ; 0xEB64 los desplazamientos
	add hl,bc			;a9ba
	pop af			;a9bb
L_A9BC:
	push af			;a9bc
	ld a,(0ec59h)		;a9bd   ; 0xEC59 primer paso
	add a,026h		;a9c0
	ld b,a			;a9c2
	pop af			;a9c3
	cp b			;a9c4
	jp nc,L_AA11		;a9c5   ; 26 pasos cada una
	ld (0ec5ch),hl		;a9c8   ; 0xEC5C los desplazamientos
	ld l,a			;a9cb   ; A, a 16 bits
	ld h,000h		;a9cc
	ld bc,0a8fdh		;a9ce   ; orden_t: El orden de los anchos
	add hl,bc			;a9d1
	ld l,(hl)			;a9d2
	ld h,000h		;a9d3
	add hl,hl			;a9d5   ; por 2: la tabla es de palabras
	ld bc,0a8ceh		;a9d6   ; seno_t: 19 anchos, de 100 a 0
	add hl,bc			;a9d9
	ld e,(hl)			;a9da   ; la palabra a la que apunta
	inc hl			;a9db
	ld d,(hl)			;a9dc
	push af			;a9dd
	cp 013h		;a9de   ; menos de 19?
	jp c,L_A9F0		;a9e0
	ld hl,(0ec5ah)		;a9e3   ; 0xEC5A largo
	ld a,l			;a9e6   ; cambia de signo
	cpl			;a9e7
	ld l,a			;a9e8
	ld a,h			;a9e9
	cpl			;a9ea
	ld h,a			;a9eb
	inc hl			;a9ec
	jp L_A9F3		;a9ed
L_A9F0:
	ld hl,(0ec5ah)		;a9f0   ; 0xEC5A largo
L_A9F3:
	call multiplica_2		;a9f3   ; lo que se corre
	ld bc,00032h		;a9f6
	add hl,bc			;a9f9
	ld de,00064h		;a9fa
	call divide_signo		;a9fd   ; entre cien, con signo
	ld bc,00080h		;aa00   ; mas la mitad de la pantalla
	add hl,bc			;aa03
	ex de,hl			;aa04
	ld hl,(0ec5ch)		;aa05   ; 0xEC5C los desplazamientos
	ld (hl),e			;aa08   ; guarda la palabra
	inc hl			;aa09
	ld (hl),d			;aa0a
	inc hl			;aa0b
	pop af			;aa0c
	inc a			;aa0d
	jp L_A9BC		;aa0e
L_AA11:
	pop hl			;aa11
	inc l			;aa12
	jp L_A982		;aa13
linea_a_puntos:		; Una linea de texto, a un byte por punto
	ld (0ec5eh),hl		;aa16   ; 0xEC5E texto
	ld hl,00001h		;aa19
	add hl,de			;aa1c
	ld (0ec60h),hl		;aa1d   ; 0xEC60 puntos
	push de			;aa20   ; se guarda el segundo parametro
L_AA21:
	push hl			;aa21
	ld hl,(0ec5eh)		;aa22   ; 0xEC5E texto
	ld a,(hl)			;aa25
	inc hl			;aa26
	ld (0ec5eh),hl		;aa27   ; 0xEC5E texto
	pop hl			;aa2a
	or a			;aa2b   ; 0?
	jp z,L_AA78		;aa2c   ; fin
	push hl			;aa2f
	sub 020h		;aa30
	ld l,a			;aa32   ; A, a 16 bits
	ld h,000h		;aa33
	add hl,hl			;aa35   ; por 8
	add hl,hl			;aa36
	add hl,hl			;aa37
	ld bc,0b153h		;aa38   ; letras: El juego de letras, del espacio a la Z
	add hl,bc			;aa3b
	ld c,080h		;aa3c
L_AA3E:
	push hl			;aa3e
	ld e,080h		;aa3f
	ld hl,(0ec60h)		;aa41   ; los ocho puntos de la linea
	ld (0ec62h),hl		;aa44   ; 0xEC62 puntos
	pop hl			;aa47
	ld a,(hl)			;aa48
	inc hl			;aa49
	push hl			;aa4a
	ld hl,(0ec62h)		;aa4b   ; 0xEC62 puntos
L_AA4E:
	push af			;aa4e
	and e			;aa4f
	jp z,L_AA56		;aa50   ; apagado
	ld a,(hl)			;aa53
	or c			;aa54   ; encendido, en el bit de su linea
	ld (hl),a			;aa55
L_AA56:
	inc hl			;aa56
	ld a,e			;aa57
	rrca			;aa58   ; entre 2
	and 07fh		;aa59
	ld e,a			;aa5b
	pop af			;aa5c
	inc e			;aa5d   ; e es 0?
	dec e			;aa5e
	jp nz,L_AA4E		;aa5f
	ld a,c			;aa62
	rrca			;aa63   ; entre 2
	and 07fh		;aa64
	ld c,a			;aa66
	pop hl			;aa67
	inc c			;aa68   ; c es 0?
	dec c			;aa69
	jp nz,L_AA3E		;aa6a   ; otra linea
	pop hl			;aa6d
	ld bc,00008h		;aa6e   ; la letra siguiente
	add hl,bc			;aa71
	ld (0ec60h),hl		;aa72   ; 0xEC60 puntos
	jp L_AA21		;aa75
L_AA78:
	pop de			;aa78
	ld a,l			;aa79   ; resta de 16 bits
	sub e			;aa7a
	ld c,a			;aa7b
	ld a,h			;aa7c
	sbc a,d			;aa7d
	ld b,a			;aa7e
	dec c			;aa7f
	ld a,c			;aa80
	ld (de),a			;aa81
	ret			;aa82

; ----------------------------------------------------------------------
; DATOS creditos_txt: Las diez pantallas: 30 lineas de 32 letras
;   0xaa83..0xae43  (960 bytes)
DATA_creditos_txt:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa83  ................................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,053h,054h,041h,046h,046h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aaa3                STAFF.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aac3  ................................
	defb 020h,020h,020h,020h,020h,020h,050h,052h,04fh,044h,055h,043h,045h,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aae3        PRODUCER..................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,04dh,041h,053h,041h,049h,043h,048h,049h,052h,04fh,020h,048h,049h,052h,041h,04eh,04fh,000h,000h,000h,000h,000h,000h,000h	; ab03          MASAICHIRO HIRANO.......
	defb 020h,020h,020h,020h,020h,020h,020h,020h,053h,048h,049h,052h,04fh,020h,04fh,048h,054h,041h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab23          SHIRO OHTA..............
	defb 020h,020h,020h,020h,020h,020h,044h,049h,052h,045h,043h,054h,04fh,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab43        DIRECTOR..................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,04ah,055h,04eh,049h,043h,048h,049h,020h,049h,053h,048h,049h,049h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab63          JUNICHI ISHII...........
	defb 020h,020h,020h,020h,020h,020h,020h,020h,04bh,041h,05ah,055h,048h,049h,04bh,04fh,020h,041h,052h,049h,04dh,04fh,054h,04fh,000h,000h,000h,000h,000h,000h,000h,000h	; ab83          KAZUHIKO ARIMOTO........
	defb 020h,020h,020h,020h,020h,020h,050h,052h,04fh,047h,052h,041h,04dh,04dh,045h,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aba3        PROGRAMMER................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,048h,049h,052h,04fh,059h,055h,04bh,049h,020h,046h,055h,04ah,049h,057h,041h,052h,041h,000h,000h,000h,000h,000h,000h,000h	; abc3          HIROYUKI FUJIWARA.......
	defb 020h,020h,020h,020h,020h,020h,020h,020h,053h,041h,054h,04fh,052h,055h,020h,04dh,049h,04bh,049h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abe3          SATORU MIKI.............
	defb 020h,020h,020h,020h,020h,020h,04dh,055h,053h,049h,043h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac03        MUSIC.....................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,04bh,041h,05ah,055h,059h,04fh,053h,048h,049h,020h,059h,041h,04dh,041h,04eh,045h,000h,000h,000h,000h,000h,000h,000h,000h	; ac23          KAZUYOSHI YAMANE........
	defb 020h,020h,020h,020h,020h,020h,020h,020h,053h,041h,054h,04fh,052h,055h,020h,04dh,049h,04bh,049h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac43          SATORU MIKI.............
	defb 020h,020h,020h,020h,020h,020h,050h,048h,04fh,054h,04fh,020h,044h,045h,053h,049h,047h,04eh,045h,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac63        PHOTO DESIGNER............
	defb 020h,020h,020h,020h,020h,020h,020h,020h,053h,048h,049h,047h,045h,052h,055h,020h,049h,057h,041h,042h,055h,043h,048h,049h,000h,000h,000h,000h,000h,000h,000h,000h	; ac83          SHIGERU IWABUCHI........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aca3  ................................
	defb 020h,020h,020h,020h,020h,020h,050h,041h,043h,04bh,041h,047h,045h,020h,044h,045h,053h,049h,047h,04eh,045h,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acc3        PACKAGE DESIGNER..........
	defb 020h,020h,020h,020h,020h,020h,020h,020h,059h,04fh,053h,048h,049h,054h,041h,04bh,045h,020h,054h,053h,055h,043h,048h,049h,044h,041h,000h,000h,000h,000h,000h,000h	; ace3          YOSHITAKE TSUCHIDA......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad03  ................................
	defb 020h,020h,020h,020h,020h,020h,050h,052h,04fh,04dh,04fh,054h,045h,052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad23        PROMOTER..................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,04dh,055h,054h,053h,055h,04bh,04fh,020h,041h,052h,041h,054h,041h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad43          MUTSUKO ARATA...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad63  ................................
	defb 020h,020h,020h,020h,020h,020h,041h,053h,053h,049h,053h,054h,041h,04eh,054h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad83        ASSISTANT.................
	defb 020h,020h,020h,020h,020h,020h,020h,020h,059h,041h,053h,055h,048h,049h,052h,04fh,020h,054h,041h,04bh,041h,053h,048h,049h,04dh,041h,000h,000h,000h,000h,000h,000h	; ada3          YASUHIRO TAKASHIMA......
	defb 020h,020h,020h,020h,020h,020h,020h,020h,041h,04bh,049h,04bh,04fh,020h,04dh,04fh,04dh,04fh,053h,045h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adc3          AKIKO MOMOSE............
	defb 020h,020h,020h,020h,020h,020h,053h,050h,045h,043h,049h,041h,04ch,020h,054h,048h,041h,04eh,04bh,053h,020h,054h,04fh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ade3        SPECIAL THANKS TO.........
	defb 020h,020h,020h,020h,020h,020h,020h,020h,04bh,055h,04eh,049h,048h,049h,04bh,04fh,020h,04bh,041h,047h,041h,057h,041h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae03          KUNIHIKO KAGAWA.........
	defb 020h,020h,020h,020h,020h,020h,020h,020h,04dh,041h,054h,053h,055h,048h,049h,052h,04fh,020h,04ah,049h,04eh,04eh,04fh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae23          MATSUHIRO JINNO.........

; ----------------------------------------------------------------------
; DATOS trazo: El trazo de "Super Runner": 293 parejas X, Y y un 0xFF
;   0xae43..0xb08f  (588 bytes)
DATA_trazo:
	defb 052h,01bh,04eh,01ah,049h,019h,045h,019h,042h,019h,03eh,01ah,03bh,01bh,036h,01ch	; ae43  R.N.I.E.B.>...6.
	defb 033h,01eh,030h,020h,02ch,023h,028h,026h,026h,02ch,027h,030h,02ah,033h,02fh,034h	; ae53  3.0 ,#(&&,'0*3/4
	defb 033h,033h,038h,032h,03ch,032h,041h,031h,046h,031h,04bh,033h,04ch,036h,04ch,03bh	; ae63  3382<2A1F1K3L6L.
	defb 04bh,040h,048h,044h,044h,048h,03eh,04bh,038h,04fh,032h,052h,02dh,054h,028h,056h	; ae73  K@HDDH>K8O2R-T(V
	defb 023h,057h,01eh,058h,019h,059h,014h,059h,00fh,058h,05ah,030h,05ah,034h,05ah,038h	; ae83  #W.X.Y.Y.XZ0Z4Z8
	defb 05ah,03ch,05ah,040h,05ch,044h,060h,044h,063h,042h,066h,03eh,067h,03ah,068h,037h	; ae93  Z<Z@\D`DcBf>g:h7
	defb 069h,034h,069h,030h,069h,02ch,069h,030h,069h,034h,069h,038h,06ah,03dh,06ch,03eh	; aea3  i4i0i,i0i4i8j=l>
	defb 070h,03eh,073h,03ch,075h,036h,075h,032h,075h,030h,076h,02ch,076h,027h,076h,02ch	; aeb3  p>s<u6u2u0v,v'v,
	defb 075h,030h,075h,032h,075h,036h,075h,039h,075h,03eh,074h,042h,074h,046h,074h,04ah	; aec3  u0u2u6u9u>tBtFtJ
	defb 074h,04eh,073h,053h,073h,055h,073h,053h,074h,04eh,074h,04ah,074h,046h,074h,042h	; aed3  tNsSsUsStNtJtFtB
	defb 075h,03eh,075h,039h,075h,036h,078h,02bh,07bh,027h,07eh,025h,080h,023h,085h,023h	; aee3  u>u9u6x+{'~%.#.#
	defb 089h,024h,08ah,028h,08bh,02ch,08ah,030h,087h,034h,084h,037h,07fh,03ah,07ch,039h	; aef3  .$.(.,.0.4.7.:|9
	defb 07fh,03ah,084h,039h,087h,037h,08ch,036h,091h,034h,096h,031h,099h,02dh,09bh,02bh	; af03  .:.9.7.6.4.1.-.+
	defb 09dh,028h,09fh,025h,0a0h,022h,0a1h,020h,09fh,01ch,09dh,01bh,098h,01eh,095h,022h	; af13  .(.%.". ......."
	defb 094h,026h,095h,02ah,099h,02dh,09dh,02fh,0a2h,02eh,0a5h,02ch,0a8h,02ah,0abh,026h	; af23  .&.*.-./...,.*.&
	defb 0adh,022h,0adh,01eh,0adh,01ah,0adh,018h,0adh,01ah,0adh,01eh,0adh,022h,0adh,026h	; af33  ."...........".&
	defb 0ach,02ah,0ach,02dh,0ach,02ah,0adh,026h,0adh,022h,0b0h,01fh,0b1h,01ch,0b3h,018h	; af43  .*.-.*.&."......
	defb 0b6h,016h,0bah,015h,0bch,014h,0beh,016h,046h,06eh,046h,073h,046h,078h,046h,07dh	; af53  ........FnFsFxF}
	defb 045h,082h,044h,087h,043h,08ch,042h,091h,040h,096h,03ch,09bh,039h,09bh,037h,096h	; af63  E.D.C.B.@.<.9.7.
	defb 036h,091h,036h,08ch,036h,087h,036h,082h,037h,07dh,038h,078h,039h,073h,03ch,06eh	; af73  6.6.6.6.7}8x9s<n
	defb 03eh,069h,041h,065h,046h,060h,04bh,05ch,050h,059h,055h,058h,05ah,059h,05fh,05ch	; af83  >iAeF`K\PYUXZY_\
	defb 060h,05fh,061h,064h,060h,069h,05eh,06eh,05ah,073h,055h,076h,050h,07ah,04ah,07bh	; af93  `_ad`i^nZsUvPzJ{
	defb 04dh,07ah,052h,07dh,055h,080h,058h,083h,05ch,085h,062h,087h,066h,085h,069h,083h	; afa3  MzR}U.X.\.b.f.i.
	defb 06ch,07fh,06dh,07bh,06eh,075h,06fh,06fh,070h,06ch,06fh,06fh,06eh,075h,070h,07dh	; afb3  l.m{nuooploonup}
	defb 073h,080h,078h,07fh,07bh,07ch,07dh,078h,07dh,073h,07eh,06eh,07fh,069h,07fh,064h	; afc3  s.x.{|}x}s~n.i.d
	defb 07fh,069h,07eh,06eh,07dh,073h,07fh,078h,082h,07bh,085h,078h,088h,074h,089h,06eh	; afd3  .i~n}s.x.{.x.t.n
	defb 08ch,069h,08dh,065h,08fh,061h,093h,061h,095h,064h,096h,069h,096h,06eh,096h,073h	; afe3  .i.e.a.a.d.i.n.s
	defb 096h,06eh,096h,069h,096h,064h,098h,060h,099h,05dh,09eh,05ch,0a0h,05fh,0a0h,064h	; aff3  .n.i.d.`.].\._.d
	defb 0a1h,069h,0a3h,06ch,0a7h,06bh,0a8h,069h,0aah,064h,0ach,05fh,0adh,05ah,0afh,056h	; b003  .i.l.k.i.d._.Z.V
	defb 0b2h,054h,0b6h,056h,0b8h,05ah,0b9h,05fh,0b9h,05fh,0b9h,062h,0b9h,066h,0b9h,062h	; b013  .T.V.Z._._.b.f.b
	defb 0b9h,05fh,0bah,05ah,0bbh,056h,0bdh,052h,0c0h,04fh,0c2h,04eh,0c5h,050h,0c6h,055h	; b023  ._.Z.V.R.O.N.P.U
	defb 0c7h,059h,0c9h,05dh,0cdh,05eh,0d0h,05dh,0d4h,05ah,0d6h,058h,0d8h,055h,0d9h,052h	; b033  .Y.].^.].Z.X.U.R
	defb 0dah,04eh,0dbh,04bh,0dah,048h,0d8h,047h,0d6h,046h,0d2h,048h,0d0h,04bh,0cfh,04eh	; b043  .N.K.H.G.F.H.K.N
	defb 0cfh,053h,0d1h,057h,0d3h,059h,0d6h,05ah,0dah,059h,0dfh,057h,0e1h,054h,0e3h,051h	; b053  .S.W.Y.Z.Y.W.T.Q
	defb 0e4h,04dh,0e5h,048h,0e5h,043h,0e5h,046h,0e5h,049h,0e5h,04ch,0e4h,050h,0e4h,054h	; b063  .M.H.C.F.I.L.P.T
	defb 0e4h,057h,0e4h,05ah,0e4h,057h,0e4h,054h,0e4h,050h,0e5h,04dh,0e8h,049h,0e9h,046h	; b073  .W.Z.W.T.P.M.I.F
	defb 0ebh,044h,0edh,042h,0f0h,041h,0f3h,040h,0f6h,041h,0ffh,0ffh	; b083  .D.B.A.@.A..

; ======================================================================
; CODIGO 0xb08f..0xb153  (196 bytes)
; ======================================================================


reparte_puntos:		; Copia los puntos de una linea a las columnas de la tabla
	push de			;b08f   ; la tabla en BC' y los puntos en DE'
	push bc			;b090
	exx			;b091
	pop bc			;b092
	pop de			;b093
	exx			;b094
	ld b,(hl)			;b095
	inc b			;b096   ; ninguno
	dec b			;b097
	jr nz,L_B09D		;b098
	ld h,d			;b09a
	ld l,e			;b09b
	ret			;b09c
L_B09D:
	inc hl			;b09d
	ld a,(hl)			;b09e
	exx			;b09f
	or a			;b0a0   ; 0?
	jp z,L_B0AC		;b0a1   ; apagada
	ld h,b			;b0a4
	ld l,c			;b0a5
	ld l,(hl)			;b0a6
	ld h,000h		;b0a7
	add hl,de			;b0a9   ; su columna nueva
	or (hl)			;b0aa   ; junto a lo que ya haya
	ld (hl),a			;b0ab
L_B0AC:
	inc bc			;b0ac
	exx			;b0ad
	djnz L_B09D		;b0ae   ; otra columna
	exx			;b0b0
	inc hl			;b0b1
	push hl			;b0b2
	exx			;b0b3
	pop hl			;b0b4
	ret			;b0b5
junta_puntos:		; De un byte por punto a letras de 8 x 8
	ld a,e			;b0b6
	exx			;b0b7
	add a,007h		;b0b8   ; redondea a letras enteras
	srl a		;b0ba
	srl a		;b0bc
	srl a		;b0be
	ld b,a			;b0c0
L_B0C1:
	ld e,001h		;b0c1   ; un 1 que avisa cuando han entrado ocho
	exx			;b0c3
	push hl			;b0c4
	pop ix		;b0c5
L_B0C7:
	ld a,(hl)			;b0c7
	inc hl			;b0c8
	rla			;b0c9   ; cada bit, a su linea
	rl b		;b0ca
	rla			;b0cc   ; y al otro
	rl c		;b0cd
	rla			;b0cf   ; y al otro
	rl d		;b0d0
	rla			;b0d2   ; y al otro
	rl e		;b0d3
	exx			;b0d5
	rla			;b0d6   ; y al otro
	rl h		;b0d7
	rla			;b0d9   ; y al otro
	rl l		;b0da
	rla			;b0dc   ; y al otro
	rl d		;b0dd
	rla			;b0df   ; y al otro
	rl e		;b0e0
	exx			;b0e2
	jp nc,L_B0C7		;b0e3   ; aun no van ocho
	ld (ix+000h),b		;b0e6   ; las ocho lineas de la letra
	ld (ix+001h),c		;b0e9
	ld (ix+002h),d		;b0ec
	ld (ix+003h),e		;b0ef
	exx			;b0f2
	ld (ix+004h),h		;b0f3
	ld (ix+005h),l		;b0f6
	ld (ix+006h),d		;b0f9
	ld (ix+007h),e		;b0fc
	djnz L_B0C1		;b0ff   ; otra letra
	exx			;b101
	ret			;b102
punto_vdp:		; Un punto en SCREEN 5 con la orden PSET del V9938: X en HL, Y en DE, color en C
	di			;b103
	call espera_vdp_2		;b104   ; que acabe la orden de antes
	push bc			;b107
	ld c,098h		;b108   ; el puerto de datos
	inc c			;b10a
	ld a,024h		;b10b   ; R#36
	out (c),a		;b10d   ; al VDP
	ld a,091h		;b10f   ; R#17: a partir del 36, seguidos
	out (c),a		;b111   ; al VDP
	ld a,c			;b113
	inc c			;b114
	inc c			;b115
	out (c),l		;b116   ; R#36 y R#37: X
	out (c),h		;b118   ; al VDP
	out (c),e		;b11a   ; R#38 y R#39: Y
	out (c),d		;b11c   ; al VDP
	ld c,a			;b11e
	pop de			;b11f
	ld a,02ch		;b120   ; R#44
	out (c),a		;b122   ; al VDP
	ld a,091h		;b124
	out (c),a		;b126   ; al VDP
	inc c			;b128
	inc c			;b129
	out (c),e		;b12a   ; el color
	xor a			;b12c
	out (c),a		;b12d   ; al VDP
	ld a,050h		;b12f   ; PSET
	or d			;b131
	out (c),a		;b132   ; y a pintar
	ei			;b134
	ret			;b135
espera_vdp_2:		; Espera a que el VDP acabe la orden
	ld a,002h		;b136
	call estado_vdp_2		;b138   ; estado_vdp_2: Lee el registro de estado A
	and 001h		;b13b   ; bit 0 del registro de estado 2
	jp nz,espera_vdp_2		;b13d   ; sigue ocupado
	xor a			;b140
	call estado_vdp_2		;b141   ; vuelve al registro de estado 0
	ret			;b144
estado_vdp_2:		; Lee el registro de estado A
	push bc			;b145
	ld c,098h		;b146   ; el puerto de datos
	inc c			;b148
	out (c),a		;b149   ; al VDP
	ld a,08fh		;b14b   ; R#15: que registro se lee
	out (c),a		;b14d   ; al VDP
	in a,(c)		;b14f
	pop bc			;b151
	ret			;b152

; ----------------------------------------------------------------------
; DATOS letras: El juego de letras, del espacio a la Z
;   0xb153..0xb32b  (472 bytes)
DATA_letras:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b153  ........
	defb 030h,030h,030h,030h,000h,030h,030h,000h	; b15b  0000.00.
	defb 050h,050h,000h,000h,000h,000h,000h,000h	; b163  PP......
	defb 038h,044h,0bah,0a2h,0bah,044h,038h,000h	; b16b  8D...D8.
	defb 010h,07eh,0d0h,07ch,016h,0fch,010h,000h	; b173  .~.|....
	defb 0c4h,0cch,018h,030h,060h,0cch,08ch,000h	; b17b  ...0`...
	defb 070h,0d8h,070h,0dah,08ch,0deh,070h,000h	; b183  p.p...p.
	defb 018h,030h,060h,000h,000h,000h,000h,000h	; b18b  .0`.....
	defb 018h,030h,060h,060h,060h,030h,018h,000h	; b193  .0```0..
	defb 060h,030h,018h,018h,018h,030h,060h,000h	; b19b  `0...0`.
	defb 010h,0d6h,07ch,038h,07ch,0d6h,010h,000h	; b1a3  ..|8|...
	defb 000h,030h,030h,0fch,030h,030h,000h,000h	; b1ab  .00.00..
	defb 000h,000h,000h,000h,000h,030h,030h,040h	; b1b3  .....00@
	defb 000h,000h,000h,078h,000h,000h,000h,000h	; b1bb  ...x....
	defb 000h,000h,000h,000h,000h,060h,060h,000h	; b1c3  .....``.
	defb 000h,000h,00ch,018h,030h,060h,0c0h,000h	; b1cb  ....0`..
	defb 078h,0cch,0cch,0cch,0cch,0cch,078h,000h	; b1d3  x.....x.
	defb 030h,070h,030h,030h,030h,030h,078h,000h	; b1db  0p0000x.
	defb 078h,0cch,0cch,018h,030h,064h,0fch,000h	; b1e3  x...0d..
	defb 078h,0cch,00ch,038h,00ch,0cch,078h,000h	; b1eb  x..8..x.
	defb 018h,038h,078h,0d8h,0fch,018h,03ch,000h	; b1f3  .8x...<.
	defb 0f8h,0c0h,0f0h,098h,018h,098h,070h,000h	; b1fb  ......p.
	defb 078h,0cch,0c0h,0f8h,0cch,0cch,078h,000h	; b203  x.....x.
	defb 0f8h,098h,030h,030h,060h,060h,060h,000h	; b20b  ..00```.
	defb 078h,0cch,0cch,078h,0cch,0cch,078h,000h	; b213  x..x..x.
	defb 078h,0cch,0cch,07ch,00ch,0cch,078h,000h	; b21b  x..|..x.
	defb 000h,030h,030h,000h,000h,030h,030h,000h	; b223  .00..00.
	defb 000h,030h,030h,000h,000h,030h,030h,040h	; b22b  .00..00@
	defb 010h,030h,07eh,0feh,07eh,030h,010h,000h	; b233  .0~.~0..
	defb 000h,000h,0f8h,000h,0f8h,000h,000h,000h	; b23b  ........
	defb 010h,018h,0fch,0feh,0fch,018h,010h,000h	; b243  ........
	defb 078h,0cch,00ch,018h,030h,000h,030h,000h	; b24b  x...0.0.
	defb 07ch,0c6h,006h,0f6h,0d6h,0d6h,07ch,000h	; b253  |.....|.
	defb 038h,038h,06ch,06ch,07ch,044h,0eeh,000h	; b25b  88ll|D..
	defb 0fch,066h,066h,07ch,066h,066h,0fch,000h	; b263  .ff|ff..
	defb 03ah,066h,0c2h,0c0h,0c2h,066h,03ch,000h	; b26b  :f...f<.
	defb 0f8h,064h,066h,066h,066h,064h,0f8h,000h	; b273  .dfffd..
	defb 0feh,062h,068h,078h,068h,062h,0feh,000h	; b27b  .bhxhb..
	defb 0feh,062h,068h,078h,068h,060h,0f0h,000h	; b283  .bhxh`..
	defb 03ah,066h,0c0h,0ceh,0c6h,066h,03ch,000h	; b28b  :f...f<.
	defb 0eeh,044h,044h,07ch,044h,044h,0eeh,000h	; b293  .DD|DD..
	defb 078h,030h,030h,030h,030h,030h,078h,000h	; b29b  x00000x.
	defb 03ch,018h,018h,018h,0d8h,0d8h,070h,000h	; b2a3  <.....p.
	defb 0f6h,064h,068h,078h,06ch,066h,0f7h,000h	; b2ab  .dhxlf..
	defb 0f0h,060h,060h,060h,060h,062h,0feh,000h	; b2b3  .````b..
	defb 0c7h,06eh,07eh,056h,046h,046h,0efh,000h	; b2bb  .n~VFF..
	defb 0cfh,066h,076h,05eh,04eh,046h,0e2h,000h	; b2c3  .fv^NF..
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; b2cb  |.....|.
	defb 0fch,066h,066h,07ch,060h,060h,0f0h,000h	; b2d3  .ff|``..
	defb 07ch,0c6h,0c6h,0c6h,0f6h,0dch,076h,000h	; b2db  |.....v.
	defb 0fch,066h,066h,07ch,06ch,066h,0f3h,000h	; b2e3  .ff|lf..
	defb 07ah,0c6h,0c0h,07ch,006h,0c6h,0bch,000h	; b2eb  z..|....
	defb 0fch,0b4h,030h,030h,030h,030h,078h,000h	; b2f3  ..0000x.
	defb 0efh,046h,046h,046h,046h,046h,03ch,000h	; b2fb  .FFFFF<.
	defb 0f7h,062h,062h,034h,03ch,018h,018h,000h	; b303  .bb4<...
	defb 0f7h,062h,06ah,06ah,03ch,03ch,034h,000h	; b30b  .bjj<<4.
	defb 0f6h,064h,038h,018h,02ch,046h,0efh,000h	; b313  .d8.,F..
	defb 0f7h,062h,034h,018h,018h,018h,03ch,000h	; b31b  .b4...<.
	defb 0feh,086h,00ch,018h,030h,062h,0feh,000h	; b323  ....0b..

; ----------------------------------------------------------------------
; DATOS emblema_dib: Los dibujos del emblema: 36 letras
;   0xb32b..0xb44b  (288 bytes)
DATA_emblema_dib:
	defb 000h,000h,001h,003h,007h,00fh,00fh,00fh	; b32b  ........
	defb 000h,060h,0f0h,0f0h,0f0h,0c0h,080h,000h	; b333  .`......
	defb 00fh,007h,007h,003h,003h,001h,001h,000h	; b33b  ........
	defb 080h,080h,0c0h,0c0h,0e0h,0e0h,0f1h,0f7h	; b343  ........
	defb 000h,001h,001h,001h,003h,003h,003h,003h	; b34b  ........
	defb 0e0h,0f0h,0f0h,0e0h,0c0h,0c0h,0c0h,080h	; b353  ........
	defb 007h,007h,007h,007h,007h,03fh,0ffh,0ffh	; b35b  .....?..
	defb 080h,080h,080h,000h,000h,0f0h,0ffh,0ffh	; b363  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b36b  ........
	defb 000h,000h,000h,000h,000h,000h,00ch,03eh	; b373  .......>
	defb 000h,001h,003h,007h,00fh,01fh,03eh,0fch	; b37b  ......>.
	defb 0ffh,0fch,0f0h,0c0h,080h,000h,000h,000h	; b383  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b38b  ........
	defb 07fh,07fh,03fh,03fh,03fh,07fh,07fh,07bh	; b393  ..???..{
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b39b  ........
	defb 0f8h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,078h	; b3a3  .......x
	defb 0ffh,0c7h,00fh,08fh,0cfh,0c7h,0c0h,080h	; b3ab  ........
	defb 0ffh,003h,080h,080h,081h,001h,003h,003h	; b3b3  ........
	defb 000h,000h,007h,01fh,03fh,03fh,03fh,03fh	; b3bb  ....????
	defb 007h,007h,003h,0c0h,0e0h,0e0h,0e0h,0e0h	; b3c3  ........
	defb 0f8h,0fch,0fch,0feh,0feh,0ffh,0efh,0cfh	; b3cb  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3d3  ........
	defb 0c7h,087h,087h,007h,007h,007h,00fh,00fh	; b3db  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; b3e3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3eb  ........
	defb 078h,078h,03ch,03ch,01eh,01fh,00fh,007h	; b3f3  xx<<....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b3fb  ........
	defb 003h,001h,000h,000h,000h,000h,000h,000h	; b403  ........
	defb 03fh,01fh,01fh,007h,040h,060h,0f0h,0fch	; b40b  ?...@`..
	defb 0e0h,0e0h,0c0h,000h,000h,000h,003h,01fh	; b413  ........
	defb 0ffh,0ffh,07fh,00fh,000h,000h,000h,000h	; b41b  ........
	defb 0ffh,0ffh,0feh,0f0h,000h,000h,000h,000h	; b423  ........
	defb 00fh,01fh,01fh,03eh,07eh,0fch,0f8h,0f0h	; b42b  ...>~...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b433  ........
	defb 0e0h,080h,000h,000h,000h,000h,000h,000h	; b43b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b443  ........

; ----------------------------------------------------------------------
; DATOS emblema_col: Sus colores
;   0xb44b..0xb56b  (288 bytes)
DATA_emblema_col:
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b44b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b453  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b45b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b463  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b46b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b473  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b47b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b483  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b48b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b493  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b49b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4a3  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4ab  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4b3  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4bb  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4c3  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4cb  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4d3  ........
	defb 0f1h,0f1h,081h,081h,081h,081h,081h,081h	; b4db  ........
	defb 0f1h,0f1h,0f1h,081h,081h,081h,081h,081h	; b4e3  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4eb  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4f3  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b4fb  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b503  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b50b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b513  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b51b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b523  ........
	defb 081h,081h,081h,081h,0f1h,0f1h,0f1h,0f1h	; b52b  ........
	defb 081h,081h,081h,081h,0f1h,0f1h,0f1h,0f1h	; b533  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b53b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b543  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b54b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b553  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b55b  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; b563  ........

; ----------------------------------------------------------------------
; DATOS rotulo_dib: PONY CANYON, dibujado en once letras
;   0xb56b..0xb5c3  (88 bytes)
DATA_rotulo_dib:
	defb 0fch,0c6h,0c6h,0fch,0c0h,0c0h,0c0h,000h	; b56b  ........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; b573  |.....|.
	defb 0c6h,0e6h,0f6h,0deh,0ceh,0c6h,0c6h,000h	; b57b  ........
	defb 0c3h,066h,03ch,018h,018h,018h,018h,000h	; b583  .f<.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b58b  ........
	defb 07eh,0e0h,0c0h,0c0h,0c0h,0e0h,07fh,000h	; b593  ~.......
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; b59b  8l......
	defb 0c6h,0e6h,0f6h,0deh,0ceh,0c6h,0c6h,000h	; b5a3  ........
	defb 0c3h,066h,03ch,018h,018h,018h,018h,000h	; b5ab  .f<.....
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; b5b3  |.....|.
	defb 0c6h,0e6h,0f6h,0deh,0ceh,0c6h,0c6h,000h	; b5bb  ........

; ----------------------------------------------------------------------
; DATOS paleta_letras: La paleta de las pantallas de letras; detras, sin uso
;   0xb5c3..0xb692  (207 bytes)
DATA_paleta_letras:
	defw 00000h,00000h,00611h,00733h,00117h,00327h,00151h,00627h	; b5c3
	defw 00171h,00373h,00661h,00663h,00411h,00265h,00555h,00777h	; b5d3
	defw 07df3h,099d3h,0c67ch,0d340h,0e399h,07be3h,098d3h,000c6h	; b5e3
	defw 0d37ah,0c698h,07900h,098d3h,000c6h,0d3afh,0c698h,07b00h	; b5f3
	defw 098d3h,000c6h,0d37ah,07998h,004c6h,098d3h,000c6h,0d3afh	; b603
	defw 07b98h,010c6h,098d3h,000c6h,0d37ah,07998h,008c6h,098d3h	; b613
	defw 000c6h,0d3afh,07b98h,010c6h,098d3h,000c6h,0d37ah,07998h	; b623
	defw 00cc6h,098d3h,0c9fbh,07df3h,099d3h,0c67ch,0d340h,0e399h	; b633
	defw 07be3h,098d3h,000c6h,0d37ah,0c698h,07900h,098d3h,000c6h	; b643
	defw 0d3afh,0c698h,07b00h,098d3h,000c6h,0d37ah,07998h,004c6h	; b653
	defw 098d3h,0c9fbh,07df3h,099d3h,0d37ch,0e399h,0ebe3h,00e41h	; b663
	defw 0ed98h,006b2h,0edffh,0fbb2h,0f3c9h,0d37bh,07a99h,040c6h	; b673
	defw 099d3h,0e3e3h,00e41h,0ed98h,006b3h,0edffh,0fbb3h	; b683
	defb 0c9h	; b691

; ======================================================================
; CODIGO 0xb692..0xb7e6  (340 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA BIBLIOTECA, OTRA VEZ =====
; ----------------------------------------------------------------------
pon_c_2:		; Como b00:4D4C
	di			;b692
	ld a,e			;b693   ; la direccion, al VDP
	out (099h),a		;b694
	ld a,d			;b696
	add a,040h		;b697   ; bit 6: para escribir
	out (099h),a		;b699
	ex (sp),hl			;b69b   ; tiempo para el VDP
	ex (sp),hl			;b69c
	ld b,c			;b69d
	ld c,098h		;b69e   ; el puerto de datos
	otir		;b6a0   ; todos de golpe
	ei			;b6a2
	ret			;b6a3
pon_bc_2:		; Como b00:4D5E
	di			;b6a4
	ld a,e			;b6a5   ; la direccion, al VDP
	out (099h),a		;b6a6
	ld a,d			;b6a8
	add a,040h		;b6a9   ; bit 6: para escribir
	out (099h),a		;b6ab
	ex (sp),hl			;b6ad   ; tiempo para el VDP
	ex (sp),hl			;b6ae
	ld a,b			;b6af
	ld b,c			;b6b0
	ld c,098h		;b6b1   ; el puerto de datos
	inc b			;b6b3   ; b es 0?
	dec b			;b6b4
	jr z,L_B6BC		;b6b5
	otir		;b6b7   ; todos de golpe
	or a			;b6b9
	jr z,L_B6C1		;b6ba
L_B6BC:
	otir		;b6bc   ; todos de golpe
	dec a			;b6be
	jr nz,L_B6BC		;b6bf
L_B6C1:
	ei			;b6c1
	ret			;b6c2
colores_4_2:		; Como b00:4D7D (nadie la llama)
	di			;b6c3
	ld a,l			;b6c4   ; la direccion, al VDP
	out (099h),a		;b6c5
	ld a,h			;b6c7
	add a,040h		;b6c8   ; bit 6: para escribir
	out (099h),a		;b6ca
	ex (sp),hl			;b6cc   ; tiempo para el VDP
	ex (sp),hl			;b6cd
	ld b,010h		;b6ce
	ld a,e			;b6d0
L_B6D1:
	out (098h),a		;b6d1   ; a la VRAM
	djnz L_B6D1		;b6d3
	ld b,010h		;b6d5
	ld a,c			;b6d7
L_B6D8:
	out (098h),a		;b6d8   ; a la VRAM
	djnz L_B6D8		;b6da
	ld b,010h		;b6dc
	ld a,e			;b6de
L_B6DF:
	out (098h),a		;b6df   ; a la VRAM
	djnz L_B6DF		;b6e1
	ld b,010h		;b6e3
	ld a,c			;b6e5
L_B6E6:
	out (098h),a		;b6e6   ; a la VRAM
	djnz L_B6E6		;b6e8
	ei			;b6ea
	ret			;b6eb
pon_casilla_2:		; Como b00:4DA6
	ld a,h			;b6ec
	add a,040h		;b6ed   ; bit 6: para escribir
	ld h,a			;b6ef
	ld a,e			;b6f0
	ld d,c			;b6f1
	rra			;b6f2
	jr nc,L_B703		;b6f3
	di			;b6f5
	ld c,099h		;b6f6   ; el puerto de control
	out (c),l		;b6f8   ; al VDP
	out (c),h		;b6fa   ; al VDP
	ex (sp),hl			;b6fc   ; tiempo para el VDP
	ex (sp),hl			;b6fd
	ld c,098h		;b6fe   ; el puerto de datos
	out (c),d		;b700   ; al VDP
	ei			;b702
L_B703:
	inc d			;b703
	inc hl			;b704
	rra			;b705
	jr nc,L_B716		;b706
	di			;b708
	ld c,099h		;b709   ; el puerto de control
	out (c),l		;b70b   ; al VDP
	out (c),h		;b70d   ; al VDP
	ex (sp),hl			;b70f   ; tiempo para el VDP
	ex (sp),hl			;b710
	ld c,098h		;b711   ; el puerto de datos
	out (c),d		;b713   ; al VDP
	ei			;b715
L_B716:
	inc d			;b716
	ld bc,0001fh		;b717
	add hl,bc			;b71a
	rra			;b71b
	jr nc,L_B72C		;b71c
	di			;b71e
	ld c,099h		;b71f   ; el puerto de control
	out (c),l		;b721   ; al VDP
	out (c),h		;b723   ; al VDP
	ex (sp),hl			;b725   ; tiempo para el VDP
	ex (sp),hl			;b726
	ld c,098h		;b727   ; el puerto de datos
	out (c),d		;b729   ; al VDP
	ei			;b72b
L_B72C:
	rra			;b72c
	ret nc			;b72d
	inc hl			;b72e
	inc d			;b72f
	di			;b730
	ld c,099h		;b731   ; el puerto de control
	out (c),l		;b733   ; al VDP
	out (c),h		;b735   ; al VDP
	ex (sp),hl			;b737   ; tiempo para el VDP
	ex (sp),hl			;b738
	ld c,098h		;b739   ; el puerto de datos
	out (c),d		;b73b   ; al VDP
	ei			;b73d
	ret			;b73e
colores_c_2:		; C colores seguidos desde el E
	di			;b73f
	ld a,c			;b740
	ld c,099h		;b741   ; el puerto de control
	out (c),e		;b743   ; al VDP
	ld e,090h		;b745
	out (c),e		;b747   ; al VDP
	ld c,09ah		;b749   ; el de la paleta
	add a,a			;b74b   ; por 2
	ld b,a			;b74c
	otir		;b74d   ; todos de golpe
	ei			;b74f
	ret			;b750
color_2:		; Como b00:4E0B
	di			;b751
	ld c,099h		;b752   ; el puerto de control
	out (c),a		;b754   ; al VDP
	ld a,090h		;b756
	out (c),a		;b758   ; al VDP
	ld c,09ah		;b75a   ; el de la paleta
	out (c),e		;b75c   ; al VDP
	out (c),d		;b75e   ; al VDP
	ei			;b760
	ret			;b761
letras_tercios_2:		; Como b00:4E1C (nadie la llama)
	di			;b762
	ld a,e			;b763   ; la direccion, al VDP
	out (099h),a		;b764
	ld a,d			;b766
	add a,040h		;b767   ; bit 6: para escribir
	out (099h),a		;b769
	ex (sp),hl			;b76b   ; tiempo para el VDP
	ex (sp),hl			;b76c
	ld b,020h		;b76d   ; 32 bytes
	ld c,098h		;b76f   ; el puerto de datos
	push hl			;b771
	otir		;b772   ; todos de golpe
	pop hl			;b774
	ld a,d			;b775
	add a,008h		;b776
	ld d,a			;b778
	ld a,e			;b779   ; la direccion, al VDP
	out (099h),a		;b77a
	ld a,d			;b77c
	add a,040h		;b77d   ; bit 6: para escribir
	out (099h),a		;b77f
	ex (sp),hl			;b781   ; tiempo para el VDP
	ex (sp),hl			;b782
	ld b,020h		;b783   ; 32 bytes
	push hl			;b785
	otir		;b786   ; todos de golpe
	pop hl			;b788
	ld a,d			;b789
	add a,008h		;b78a
	ld d,a			;b78c
	ld a,e			;b78d   ; la direccion, al VDP
	out (099h),a		;b78e
	ld a,d			;b790
	add a,040h		;b791   ; bit 6: para escribir
	out (099h),a		;b793
	ex (sp),hl			;b795   ; tiempo para el VDP
	ex (sp),hl			;b796
	ld b,020h		;b797   ; 32 bytes
	otir		;b799   ; todos de golpe
	ei			;b79b
	ret			;b79c
descomprime_vram_2:		; Como b00:4E57 (nadie la llama)
	di			;b79d
	ld a,e			;b79e   ; la direccion, al VDP
	out (099h),a		;b79f
	ld a,d			;b7a1
	add a,040h		;b7a2   ; bit 6: para escribir
	out (099h),a		;b7a4
	ex (sp),hl			;b7a6   ; tiempo para el VDP
	ex (sp),hl			;b7a7
	ld d,b			;b7a8
	ld e,c			;b7a9
	ld c,098h		;b7aa   ; el puerto de datos
L_B7AC:
	ld a,d			;b7ac
	or e			;b7ad
	jr z,L_B7CD		;b7ae
	ld b,(hl)			;b7b0
	inc hl			;b7b1
	dec de			;b7b2
	ld a,b			;b7b3
	rlca			;b7b4
	jr nc,L_B7C4		;b7b5
	rra			;b7b7
	add a,083h		;b7b8
	ld b,a			;b7ba
	ld a,(hl)			;b7bb
	inc hl			;b7bc
	dec de			;b7bd
L_B7BE:
	out (c),a		;b7be   ; al VDP
	djnz L_B7BE		;b7c0
	jr L_B7AC		;b7c2
L_B7C4:
	ld a,(hl)			;b7c4
	inc hl			;b7c5
	dec de			;b7c6
	out (c),a		;b7c7   ; al VDP
	djnz L_B7C4		;b7c9
	jr L_B7AC		;b7cb
L_B7CD:
	ei			;b7cd
	ret			;b7ce
al_reves_2:		; Como b00:4E89 (nadie la llama)
	ld c,a			;b7cf
	ld a,001h		;b7d0
L_B7D2:
	rr c		;b7d2
	rla			;b7d4   ; y al otro
	jp nc,L_B7D2		;b7d5
	ret			;b7d8
copia_2:		; `ldir`
	ldir		;b7d9
	ret			;b7db
copia_atras_2:		; `lddr`
	lddr		;b7dc
	ret			;b7de
dos_2:		; Como b00:4E99 (nadie la llama)
	ld h,b			;b7df
	ld l,c			;b7e0
	ld c,a			;b7e1
	call 00005h		;b7e2   ; la entrada del DOS
	ret			;b7e5

; ----------------------------------------------------------------------
; DATOS cabecera_2: Otra cabecera "AB" de cartucho, con INIT = 0xB7F6: la del
;   modulo comun, que aqui no pinta nada
;   0xb7e6..0xb7f6  (16 bytes)
DATA_cabecera_2:
	defb 041h,042h	; b7e6
	defw 0b7f6h,00000h,00000h,00000h	; b7e8  -> arranque_2 0x0000 0x0000 0x0000
	defb 000h,000h,000h,000h,000h,000h	; b7f0

; ======================================================================
; CODIGO 0xb7f6..0xb97c  (390 bytes)
; ======================================================================


arranque_2:		; El arranque enlazado otra vez; al acabar saltaria a 0x0000 (nadie la llama)
	di			;b7f6
	ld sp,0f380h		;b7f7   ; la pila
	jp arranque_2c		;b7fa   ; arranque_2c: Sigue
arranque_2c:		; Sigue
	call prepara_2		;b7fd   ; prepara_2: Como b00
	jp 00000h		;b800   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
prepara_2:		; Como b00:401D, con los registros 0x6800, 0x7000 y 0x7800 del mapper (nadie la llama)
	di			;b803
	call 00138h		;b804   ; BIOS RSLREG - Reads the primary slot register | RSLREG: ranuras primarias
	rrca			;b807
	rrca			;b808
	and 003h		;b809
	ld c,a			;b80b   ; A, a 16 bits
	ld b,000h		;b80c
	ld hl,0fcc1h		;b80e   ; 0xFCC1 EXPTBL
	add hl,bc			;b811
	or (hl)			;b812
	jp p,L_B81F		;b813
	ld c,a			;b816
	inc hl			;b817   ; dos bytes mas alla
	inc hl			;b818
	inc hl			;b819   ; dos bytes mas alla
	inc hl			;b81a
	ld a,(hl)			;b81b
	and 00ch		;b81c
	or c			;b81e
L_B81F:
	push af			;b81f
	ld hl,08000h		;b820   ; la rutina pelota_2
	call 00024h		;b823   ; BIOS ENASLT - Switches to specified slot and page definitively | la pagina 2, a la ranura del cartucho
	ld hl,0fd9fh		;b826   ; 0xFD9F H.TIMI
	ld a,0f7h		;b829
	di			;b82b
	ld (hl),a			;b82c
	pop af			;b82d
	inc hl			;b82e
	ld (hl),a			;b82f
	ld de,0b97eh		;b830   ; la rutina gancho_2
	inc hl			;b833
	ld (hl),e			;b834   ; guarda la palabra
	inc hl			;b835
	ld (hl),d			;b836
	inc hl			;b837
	ld a,0c9h		;b838
	ld (hl),a			;b83a
	ld a,001h		;b83b
	ld (06800h),a		;b83d   ; el mismo codigo que b00:4057: aqui tambien ASCII de 8 KB
	inc a			;b840
	ld (07000h),a		;b841
	inc a			;b844
	ld (07800h),a		;b845
	ei			;b848
	ret			;b849
espera_vdp_3:		; Como b00:4064
	ex (sp),hl			;b84a   ; tiempo para el VDP
	ex (sp),hl			;b84b
	ret			;b84c
pon_colores_2:		; Como b00:4067
	ld hl,0f3e9h		;b84d   ; 0xF3E9 FORCLR
	ld (hl),a			;b850
	ld a,e			;b851
	ld hl,0f3eah		;b852   ; 0xF3EA BAKCLR
	ld (hl),a			;b855
	ld a,c			;b856
	ld hl,0f3ebh		;b857   ; 0xF3EB BDRCLR
	ld (hl),a			;b85a
	ld a,002h		;b85b
	call 00062h		;b85d   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone los colores
	call vacia_pantalla_2		;b860   ; vacia_pantalla_2: Como b00
	ret			;b863
pon_colores_solo_2:		; Como b00:407E (nadie la llama)
	ld hl,0f3e9h		;b864   ; 0xF3E9 FORCLR
	ld (hl),a			;b867
	ld a,e			;b868
	ld hl,0f3eah		;b869   ; 0xF3EA BAKCLR
	ld (hl),a			;b86c
	ld a,c			;b86d
	ld hl,0f3ebh		;b86e   ; 0xF3EB BDRCLR
	ld (hl),a			;b871
	ld a,008h		;b872
	call 00062h		;b874   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone los colores
	ret			;b877
vacia_pantalla_2:		; Como b00:4092
	ld hl,00000h		;b878   ; en 0x0000
	ld de,04000h		;b87b   ; cabecera: Cabecera del cartucho
	ld c,000h		;b87e   ; con 0x00
	call llena_2		;b880   ; llena_2: Como b00
	call 0003bh		;b883   ; BIOS INITIO - Initialises the device | INITIO
	ld hl,0fcafh		;b886   ; 0xFCAF SCRMOD
	ld a,002h		;b889
	ld (hl),a			;b88b
	call 00069h		;b88c   ; BIOS CLRSPR - Initialises all sprites | CLRSPR: borra los sprites
	ld a,002h		;b88f
	call 0005fh		;b891   ; BIOS CHGMOD - Switches to given screen mode | CHGMOD: cambia de SCREEN
	call 00072h		;b894   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | INIGRP: SCREEN 2
	call 0007eh		;b897   ; BIOS SETGRP - Switches VDP to SCREEN 2 mode | SETGRP: el VDP en SCREEN 2
	call 000c3h		;b89a   ; BIOS CLS - Clears the screen | CLS
	ret			;b89d
lee_byte_2:		; Como b00:40B8 (nadie la llama)
	di			;b89e
	ld a,l			;b89f   ; la direccion, al VDP
	out (099h),a		;b8a0
	ld a,h			;b8a2
	out (099h),a		;b8a3
	call espera_vdp_3		;b8a5   ; espera_vdp_3: Como b00
	in a,(098h)		;b8a8   ; de la VRAM
	ei			;b8aa
	ret			;b8ab
pon_byte_2:		; Como b00:40C6
	di			;b8ac
	ld a,l			;b8ad   ; la direccion, al VDP
	out (099h),a		;b8ae
	ld a,h			;b8b0
	add a,040h		;b8b1   ; bit 6: para escribir
	out (099h),a		;b8b3
	call espera_vdp_3		;b8b5   ; espera_vdp_3: Como b00
	ld a,e			;b8b8
	out (098h),a		;b8b9   ; a la VRAM
	ei			;b8bb
	ret			;b8bc
llena_2:		; Como b00:40D7
	di			;b8bd
	ld a,l			;b8be   ; la direccion, al VDP
	out (099h),a		;b8bf
	ld a,h			;b8c1
	add a,040h		;b8c2   ; bit 6: para escribir
	out (099h),a		;b8c4
	call espera_vdp_3		;b8c6   ; espera_vdp_3: Como b00
L_B8C9:
	ld a,c			;b8c9
	out (098h),a		;b8ca   ; a la VRAM
	dec de			;b8cc
	ld a,d			;b8cd
	or e			;b8ce
	jp nz,L_B8C9		;b8cf
	ei			;b8d2
	ret			;b8d3
copia_a_vram_2:		; Como b00:40EE (nadie la llama)
	di			;b8d4
	ld a,e			;b8d5   ; la direccion, al VDP
	out (099h),a		;b8d6
	ld a,d			;b8d8
	add a,040h		;b8d9   ; bit 6: para escribir
	out (099h),a		;b8db
	call espera_vdp_3		;b8dd   ; espera_vdp_3: Como b00
L_B8E0:
	ld a,(hl)			;b8e0
	out (098h),a		;b8e1   ; a la VRAM
	inc hl			;b8e3
	dec bc			;b8e4
	ld a,b			;b8e5
	or c			;b8e6
	jp nz,L_B8E0		;b8e7
	ei			;b8ea
	ret			;b8eb
copia_de_vram_2:		; Como b00:4106 (nadie la llama)
	di			;b8ec
	ld a,l			;b8ed   ; la direccion, al VDP
	out (099h),a		;b8ee
	ld a,h			;b8f0
	out (099h),a		;b8f1
	call espera_vdp_3		;b8f3   ; espera_vdp_3: Como b00
L_B8F6:
	in a,(098h)		;b8f6   ; de la VRAM
	ld (de),a			;b8f8
	inc de			;b8f9
	dec bc			;b8fa
	ld a,b			;b8fb
	or c			;b8fc
	jp nz,L_B8F6		;b8fd
	ei			;b900
	ret			;b901
mando_2:		; Como b00:411C (nadie la llama)
	ld a,002h		;b902
	call 000d5h		;b904   ; BIOS GTSTCK - Returns the joystick status | GTSTCK: cursores o mando
	or a			;b907
	ret nz			;b908
	ld a,001h		;b909
	call 000d5h		;b90b   ; BIOS GTSTCK - Returns the joystick status | GTSTCK: cursores o mando
	or a			;b90e
	ret nz			;b90f
	ld a,000h		;b910
	call 000d5h		;b912   ; BIOS GTSTCK - Returns the joystick status | GTSTCK: cursores o mando
	ret			;b915
mando_cualquiera_2:		; Como b00:4130 (nadie la llama)
	ld b,002h		;b916
L_B918:
	ld a,b			;b918
	push bc			;b919
	call 000d5h		;b91a   ; BIOS GTSTCK - Returns the joystick status | GTSTCK: cursores o mando
	pop bc			;b91d
	or a			;b91e
	ret nz			;b91f
	dec b			;b920
	ret c			;b921
	jr L_B918		;b922
boton_2b:		; Como b00:413E
	ld a,002h		;b924
	call 000d8h		;b926   ; BIOS GTTRIG - Returns current trigger status | GTTRIG: boton
	or a			;b929
	ret nz			;b92a
	ld a,001h		;b92b
	call 000d8h		;b92d   ; BIOS GTTRIG - Returns current trigger status | GTTRIG: boton
	or a			;b930
	ret nz			;b931
	ld a,000h		;b932
	call 000d8h		;b934   ; BIOS GTTRIG - Returns current trigger status | GTTRIG: boton
	ret			;b937
boton_cualquiera_2:		; Como b00:4152 (nadie la llama)
	ld b,002h		;b938
L_B93A:
	ld a,b			;b93a
	push bc			;b93b
	call 000d8h		;b93c   ; BIOS GTTRIG - Returns current trigger status | GTTRIG: boton
	pop bc			;b93f
	or a			;b940
	ret nz			;b941
	dec b			;b942
	ret c			;b943
	jr L_B93A		;b944
calla_psg_2:		; Como b00:4160 (nadie la llama)
	call 00090h		;b946   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | GICINI: inicia el PSG
	di			;b949
	ld a,007h		;b94a
	ld e,0b8h		;b94c
	call 00093h		;b94e   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG: registro A = E
	di			;b951
	ret			;b952
inicia_psg_2:		; Como b00:416D (nadie la llama)
	call 00090h		;b953   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | GICINI: inicia el PSG
	ret			;b956
psg_2:		; Como b00:4171 (nadie la llama)
	call 00093h		;b957   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG: registro A = E
	ret			;b95a
lee_psg_2:		; Como b00:4175 (nadie la llama)
	call 00096h		;b95b   ; BIOS RDPSG - Reads value from PSG-register | RDPSG: lee el registro A
	ret			;b95e
psg_pon_y_lee_2:		; Como b00:4179 (nadie la llama)
	di			;b95f
	push bc			;b960
	call 00093h		;b961   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG: registro A = E
	di			;b964
	pop bc			;b965
	ld a,c			;b966
	call 00096h		;b967   ; BIOS RDPSG - Reads value from PSG-register | RDPSG: lee el registro A
	ei			;b96a
	ret			;b96b
fila_teclas_2:		; Como b00:4186 (nadie la llama)
	call 00141h		;b96c   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT: una fila del teclado
	ret			;b96f
tecla_pulsada_2:		; Como b00:418A (nadie la llama)
	xor a			;b970
L_B971:
	ld e,a			;b971
	call 0009ch		;b972   ; BIOS CHSNS - Tests the status of the keyboard buffer | CHSNS: hay tecla?
	ld a,e			;b975
	ret z			;b976
	call 0009fh		;b977   ; BIOS CHGET - One character input (waiting) | CHGET: la tecla
	jr L_B971		;b97a

; ----------------------------------------------------------------------
; DATOS nada_3: Un `ret` detras de un salto
;   0xb97c..0xb97d  (1 bytes)
DATA_nada_3:
	defb 0c9h	; b97c

; ======================================================================
; CODIGO 0xb97d..0xba55  (216 bytes)
; ======================================================================


nada_4:		; Otro
	ret			;b97d
gancho_2:		; Como b00:4198, con la llamada sin enlazar: a 0x0000 (nadie la llama)
	call 00000h		;b97e   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
	ret			;b981
abre_int_2:		; `ei` (nadie la llama)
	ei			;b982
	ret			;b983
cierra_int_2:		; `di` (nadie la llama)
	di			;b984
	ret			;b985
color_suelto_2:		; Como b00:41A0 (nadie la llama)
	di			;b986
	out (099h),a		;b987
	ld a,090h		;b989
	out (099h),a		;b98b
	ld a,e			;b98d
	out (09ah),a		;b98e
	ld a,c			;b990
	out (09ah),a		;b991
	ei			;b993
	ret			;b994
registro_vdp_2:		; Como b00:41AF
	di			;b995
	out (099h),a		;b996
	ld a,e			;b998
	add a,080h		;b999
	out (099h),a		;b99b
	ei			;b99d
	ret			;b99e
pon_modo_2:		; CHGMOD
	call 0005fh		;b99f   ; BIOS CHGMOD - Switches to given screen mode | CHGMOD: cambia de SCREEN
	ret			;b9a2
banco_casa_2:		; Como b00:41BD (nadie la llama)
	ld a,003h		;b9a3
	ld (07800h),a		;b9a5
	ld (00000h),a		;b9a8
	ret			;b9ab
bancos_14_15_2:		; Como b00:41C6 (nadie la llama)
	ld a,00eh		;b9ac
	ld (07000h),a		;b9ae
	inc a			;b9b1
	ld (07800h),a		;b9b2
	ret			;b9b5
banco_y_casa_2:		; Como b00:41D0 (nadie la llama)
	ld (07800h),a		;b9b6
	ld a,002h		;b9b9
	ld (07000h),a		;b9bb
	ret			;b9be
llena_ram_2:		; Como b01:6C50
	ld a,e			;b9bf
	or d			;b9c0
	ret z			;b9c1
	ld a,c			;b9c2
	ld (hl),a			;b9c3
	inc hl			;b9c4
	dec de			;b9c5
	jp llena_ram_2		;b9c6   ; llena_ram_2: Como b01
entre_hl_2:		; Como b02:9DF6
	inc b			;b9c9   ; b es 0?
L_B9CA:
	dec b			;b9ca
	ret z			;b9cb
	and a			;b9cc
	ld a,h			;b9cd
	rra			;b9ce
	ld h,a			;b9cf
	ld a,l			;b9d0
	rra			;b9d1
	ld l,a			;b9d2
	jp L_B9CA		;b9d3
divide_signo:		; HL entre DE, con signo
	ld a,h			;b9d6
	or a			;b9d7
	push af			;b9d8
	xor d			;b9d9
	push af			;b9da
	call sin_signo		;b9db   ; sin_signo: HL en positivo
	ex de,hl			;b9de
	call sin_signo		;b9df   ; sin_signo: HL en positivo
	ex de,hl			;b9e2
	call divide_2		;b9e3   ; divide en positivo
	pop af			;b9e6
	call m,cambia_signo		;b9e7   ; el signo del resultado
	pop af			;b9ea
	ex de,hl			;b9eb
	call m,cambia_signo		;b9ec   ; y el del resto
	ex de,hl			;b9ef
	ret			;b9f0
sin_signo:		; HL en positivo
	ld a,h			;b9f1
	or a			;b9f2
	ret p			;b9f3
cambia_signo:		; HL cambiado de signo
	dec hl			;b9f4
	ld a,l			;b9f5   ; cambia de signo
	cpl			;b9f6
	ld l,a			;b9f7
	ld a,h			;b9f8
	cpl			;b9f9
	ld h,a			;b9fa
	ret			;b9fb
divide_2:		; Como b02:9E22
	ld b,d			;b9fc
	ld c,e			;b9fd
	ld de,00000h		;b9fe
	ld a,010h		;ba01
L_BA03:
	push af			;ba03
	add hl,hl			;ba04   ; por 2
	ld a,e			;ba05
	rla			;ba06   ; y al otro
	ld e,a			;ba07
	ld a,d			;ba08
	rla			;ba09   ; y al otro
	ld d,a			;ba0a
	jp c,L_BA15		;ba0b   ; cabe
	ld a,e			;ba0e   ; compara dos numeros de 16 bits
	sub c			;ba0f
	ld a,d			;ba10
	sbc a,b			;ba11
	jp c,L_BA1C		;ba12
L_BA15:
	ld a,e			;ba15   ; resta de 16 bits
	sub c			;ba16
	ld e,a			;ba17
	ld a,d			;ba18
	sbc a,b			;ba19
	ld d,a			;ba1a
	inc l			;ba1b
L_BA1C:
	pop af			;ba1c
	dec a			;ba1d   ; 1?
	jp nz,L_BA03		;ba1e   ; otro bit
	ret			;ba21
multiplica_2:		; Como b02:9E48
	ld b,h			;ba22
	ld c,l			;ba23
	ld hl,00000h		;ba24
	ld a,010h		;ba27
L_BA29:
	add hl,hl			;ba29   ; por 2
	ex de,hl			;ba2a
	add hl,hl			;ba2b   ; por 2
	ex de,hl			;ba2c
	jp nc,L_BA31		;ba2d   ; este bit no suma
	add hl,bc			;ba30
L_BA31:
	dec a			;ba31   ; 1?
	jp nz,L_BA29		;ba32
	ret			;ba35
de_la_pila_10:		; El parametro de 10 bytes mas arriba
	ld hl,0000ah		;ba36   ; si se cumple, 0x000a
	jp L_BA4F		;ba39
de_la_pila_6b:		; El de 6
	ld hl,00006h		;ba3c   ; si no, 0x0006
	jp L_BA4F		;ba3f
de_la_pila_4b:		; El de 4
	ld hl,00004h		;ba42
	jp L_BA4F		;ba45
de_la_pila_nb:		; Como b02:9E6E (nadie la llama)
	pop hl			;ba48
	ld e,(hl)			;ba49   ; la palabra a la que apunta
	inc hl			;ba4a
	ld d,(hl)			;ba4b
	inc hl			;ba4c
	push hl			;ba4d
	ex de,hl			;ba4e
L_BA4F:
	add hl,sp			;ba4f
	ld e,(hl)			;ba50   ; la palabra a la que apunta
	inc hl			;ba51
	ld d,(hl)			;ba52
	ex de,hl			;ba53
	ret			;ba54

; ----------------------------------------------------------------------
; DATOS vacio_b0E: Ceros: sin uso
;   0xba55..0xc000  (1451 bytes)
DATA_vacio_b0E:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba55  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba65  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba75  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba85  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba95  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; baa5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bab5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bac5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bad5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bae5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; baf5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb05  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb15  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb25  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb35  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb45  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb55  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb65  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb75  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb85  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb95  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bba5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbb5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbc5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbd5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbe5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbf5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc05  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc15  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc25  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc35  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc45  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc55  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc65  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc75  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc85  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc95  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bca5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcb5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcc5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcd5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bce5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcf5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd05  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd15  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd25  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd35  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd45  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd55  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd65  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd75  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd85  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd95  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bda5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdb5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdc5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdd5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bde5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdf5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be05  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be15  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be25  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be35  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be45  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be55  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be65  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be75  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be85  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be95  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bea5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; beb5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bec5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bed5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bee5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bef5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf05  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf15  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf25  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf35  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf45  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf55  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf65  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf75  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf85  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf95  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfa5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfb5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfc5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfd5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bfe5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bff5  ...........

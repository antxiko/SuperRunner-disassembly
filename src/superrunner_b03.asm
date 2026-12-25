; ==========================================================================
; Super Runner - Pony Canyon - MSX2 - MegaROM de 128 KB (ASCII 8 KB) - banco 03
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0a000


; ----------------------------------------------------------------------
; DATOS comillas_fin: El 0 que cierra las comillas del banco 2
;   0xa000..0xa001  (1 bytes)
DATA_comillas_fin:
	defb 000h	; a000

; ----------------------------------------------------------------------
; DATOS abecedario_txt: "ABC...XYZ<>": las letras de la clave y las flechas de
;   adelante y atras
;   0xa001..0xa01e  (29 bytes)
DATA_abecedario_txt:
	defb 041h,042h,043h,044h,045h,046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h	; a001  ABCDEFGHIJKLMNOP
	defb 051h,052h,053h,054h,055h,056h,057h,058h,059h,05ah,03ch,03eh,000h	; a011  QRSTUVWXYZ<>.

; ----------------------------------------------------------------------
; DATOS limpia_txt: Doce espacios: borra el SELECT MODE
;   0xa01e..0xa02b  (13 bytes)
DATA_limpia_txt:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,000h	; a01e              .

; ======================================================================
; CODIGO 0xa02b..0xa48c  (1121 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MENU =====
; ----------------------------------------------------------------------
menu:		; Dos menus: contra quien, y empezar, seguir o clave
	ld e,a			;a02b
	xor a			;a02c
	ld (0c88ch),a		;a02d   ; 0xC88C cuadros pasados
	ld hl,00300h		;a030   ; el fondo, verde
	ld (0c047h),hl		;a033   ; 0xC047 color 1
	ld a,004h		;a036   ; musica 4
	ld (0cf91h),a		;a038   ; 0xCF91 musica pedida
L_A03B:
	ld a,e			;a03b
	or a			;a03c   ; 0?
	jp z,L_A047		;a03d   ; primer menu
	dec a			;a040   ; 1?
	jp z,L_A085		;a041   ; segundo menu
	jp L_A03B		;a044
L_A047:
	ld bc,09feeh		;a047   ; elige_txt: "SELECT MODE"
	ld de,09f92h		;a04a   ; modos_t: Las dos lineas del primer menu
	ld a,002h		;a04d   ; dos lineas
	call elige		;a04f   ; elige: Un menu de A lineas
	ld (0d08eh),a		;a052   ; 0 o 1
	inc a			;a055
	jp z,L_A05E		;a056
	ld a,001h		;a059   ; cualquiera menos el boton 2
	jp L_A05F		;a05b
L_A05E:
	xor a			;a05e   ; 0 si no
L_A05F:
	ld e,a			;a05f
	inc e			;a060   ; e es 0?
	dec e			;a061
	jp z,L_A03B		;a062
	ld a,(0d08eh)		;a065   ; 0xD08E lo elegido
	or a			;a068   ; 0?
	jp nz,L_A071		;a069   ; contra el ordenador, el segundo corredor lo es
	ld a,001h		;a06c   ; 1 si se cumple
	jp L_A072		;a06e
L_A071:
	xor a			;a071   ; 0 si no
L_A072:
	ld l,a			;a072
	ld a,(0ccf9h)		;a073   ; 0xCCF9 corredor 2: es del ordenador
	cp l			;a076
	jp z,L_A03B		;a077   ; sigue en el mismo modo
	ld a,l			;a07a
	ld (0ccf9h),a		;a07b   ; 0xCCF9 corredor 2: es del ordenador
	xor a			;a07e
	ld (0cf14h),a		;a07f   ; cambiar de modo vuelve a la primera etapa
	jp L_A03B		;a082
L_A085:
	ld c,0f1h		;a085   ; blanco sobre negro
	push bc			;a087
	ld c,010h		;a088   ; linea 16
	ld e,00dh		;a08a   ; columna 13
	ld hl,09ffah		;a08c   ; comillas_txt: Las comillas donde se escribe la clave
	call 04a49h		;a08f   ; el titulo, borrado
	pop bc			;a092
	ld c,0f1h		;a093   ; blanco sobre negro
	push bc			;a095
	ld c,013h		;a096   ; linea 19
	ld e,002h		;a098   ; columna 2
	ld hl,0a001h		;a09a   ; abecedario_txt: "ABC
	call 04a49h		;a09d   ; las comillas de la clave
	pop bc			;a0a0
	ld bc,0a01eh		;a0a1   ; limpia_txt: Doce espacios
	ld de,09fbdh		;a0a4   ; empezar_t: Las tres del segundo
	ld a,003h		;a0a7   ; tres lineas
	call elige		;a0a9   ; elige: Un menu de A lineas
	cp 0ffh		;a0ac   ; el boton 2 vuelve atras
	jp z,L_A0BD		;a0ae   ; atras
	or a			;a0b1   ; 0?
	jp nz,L_A0B9		;a0b2
	xor a			;a0b5   ; START: etapa 1. CONTINUE deja la que habia
	ld (0cf14h),a		;a0b6   ; 0xCF14 etapa, desde 0
L_A0B9:
	call 0685dh		;a0b9   ; calla la musica del menu
	ret			;a0bc
L_A0BD:
	ld e,000h		;a0bd
	jp L_A03B		;a0bf   ; otra vez el primero
pide_clave:		; PASSWORD: cuatro letras con los cursores y el boton 1
	call 0413eh		;a0c2   ; boton: El boton del mando 2, del 1 o el espacio
	or a			;a0c5   ; 0?
	jp nz,pide_clave		;a0c6   ; hasta que suelte el boton
	ld c,020h		;a0c9   ; en blanco
	ld de,00004h		;a0cb   ; 0x0004 bytes
	ld hl,0d08fh		;a0ce   ; 0xD08F la clave
	call 06c50h		;a0d1   ; b01 llena_ram: DE bytes desde HL, con C
	xor a			;a0d4
	ld (0d093h),a		;a0d5   ; 0xD093 el 0 del final
	xor a			;a0d8
	ld (0d095h),a		;a0d9   ; 0xD095 letra elegida
	ld e,091h		;a0dc
	call letra_tabla		;a0de   ; la A, en rojo
	xor a			;a0e1
	ld (0d094h),a		;a0e2   ; 0xD094 letras puestas
L_A0E5:
	call 0424bh		;a0e5   ; algun_boton_b: GRAPH o el B de cualquiera de los dos mandos
	or a			;a0e8   ; 0?
	jp z,L_A111		;a0e9   ; no han pulsado el boton 2
	ld a,(0d095h)		;a0ec   ; 0xD095 letra elegida
	ld e,0f1h		;a0ef   ; la letra elegida, a blanco
	call letra_tabla		;a0f1   ; letra_tabla: Pinta la letra A de la tabla en el color E
	ld c,0f1h		;a0f4   ; blanco sobre negro
	push bc			;a0f6
	ld c,010h		;a0f7   ; linea 16
	ld e,00eh		;a0f9   ; columna 14
	ld hl,0d08fh		;a0fb   ; 0xD08F la clave
	call 04a49h		;a0fe   ; lo que lleve escrito
	pop bc			;a101
	xor a			;a102
	ld (0c88ch),a		;a103   ; 0xC88C cuadros pasados
L_A106:
	ld a,(0c88ch)		;a106   ; 0xC88C cuadros pasados
	cp 014h		;a109   ; menos de 20?
	jp c,L_A106		;a10b   ; el boton 2 lo deja
	ld a,0ffh		;a10e   ; 0xFF: sin clave
	ret			;a110
L_A111:
	ld a,(0c88ch)		;a111   ; 0xC88C cuadros pasados
	cp 00dh		;a114   ; menos de 13?
	jp c,L_A1C5		;a116   ; 13 cuadros entre pulsaciones
	call 0413eh		;a119   ; boton: El boton del mando 2, del 1 o el espacio
	or a			;a11c   ; 0?
	jp z,L_A1C5		;a11d   ; no han pulsado
	ld a,(0d095h)		;a120   ; 0xD095 letra elegida
	cp 01ah		;a123   ; menos de 26?
	jp nc,L_A190		;a125   ; las 26 letras
	ld (0d095h),a		;a128   ; 0xD095 letra elegida
	ld a,(0d094h)		;a12b   ; 0xD094 letras puestas
	inc a			;a12e
	ld (0d094h),a		;a12f   ; 0xD094 letras puestas
	push af			;a132
	dec a			;a133
	ld l,a			;a134   ; A, a 16 bits
	ld h,000h		;a135
	ld bc,0d08fh		;a137   ; 0xD08F la clave
	add hl,bc			;a13a
	ld a,(0d095h)		;a13b   ; 0xD095 letra elegida
	add a,041h		;a13e   ; el numero, a letra
	ld (hl),a			;a140
	pop af			;a141
	cp 004h		;a142   ; la cuarta
	jp nz,L_A1B0		;a144
	ld hl,0d08fh		;a147   ; 0xD08F la clave
	call busca_clave		;a14a   ; la busca
	ld l,a			;a14d
	ld a,l			;a14e
	inc a			;a14f
	jp z,L_A174		;a150   ; no la conoce
	ld a,(0ccf9h)		;a153   ; 0xCCF9 corredor 2: es del ordenador
	or a			;a156   ; 0?
	jp z,L_A15F		;a157
	ld a,l			;a15a   ; contra el ordenador, la clave de una etapa lleva a la siguiente; entre dos, a esa misma
	inc a			;a15b
	jp L_A160		;a15c
L_A15F:
	ld a,l			;a15f
L_A160:
	ld (0cf14h),a		;a160   ; 0xCF14 etapa, desde 0
	ld c,0f1h		;a163   ; blanco sobre negro
	push bc			;a165
	ld c,010h		;a166   ; linea 16
	ld e,00eh		;a168   ; columna 14
	ld hl,0d08fh		;a16a   ; 0xD08F la clave
	call 04a49h		;a16d   ; la clave, fija
	pop bc			;a170
	ld a,001h		;a171   ; 1: hay clave
	ret			;a173
L_A174:
	ld hl,(0cf88h)		;a174   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,h			;a177
	or 080h		;a178   ; el sonido de clave equivocada
	ld h,a			;a17a
	ld (0cf88h),hl		;a17b   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld c,020h		;a17e   ; con 0x20
	ld de,00004h		;a180   ; 0x0004 bytes
	ld hl,0d08fh		;a183   ; 0xD08F la clave
	call 06c50h		;a186   ; borra lo escrito
	xor a			;a189
	ld (0d094h),a		;a18a   ; 0xD094 letras puestas
	jp L_A1B0		;a18d
L_A190:
	cp 01bh		;a190   ; es 27?
	jp nz,L_A1A4		;a192   ; adelante
	ld a,(0d094h)		;a195   ; 0xD094 letras puestas
	cp 003h		;a198   ; menos de 3?
	jp nc,L_A1B0		;a19a   ; en la cuarta no
	inc a			;a19d
	ld (0d094h),a		;a19e   ; 0xD094 letras puestas
	jp L_A1B0		;a1a1
L_A1A4:
	ld a,(0d094h)		;a1a4   ; atras
	cp 001h		;a1a7   ; menos de 1?
	jp c,L_A1B0		;a1a9   ; en la primera no
	dec a			;a1ac
	ld (0d094h),a		;a1ad   ; 0xD094 letras puestas
L_A1B0:
	ld c,0f1h		;a1b0   ; blanco sobre negro
	push bc			;a1b2
	ld c,010h		;a1b3   ; linea 16
	ld e,00eh		;a1b5   ; columna 14
	ld hl,0d08fh		;a1b7   ; 0xD08F la clave
	call 04a49h		;a1ba   ; lo repinta
	pop bc			;a1bd
	xor a			;a1be
	ld (0c88ch),a		;a1bf   ; 0xC88C cuadros pasados
	jp L_A0E5		;a1c2
L_A1C5:
	ld a,(0c88ch)		;a1c5   ; 0xC88C cuadros pasados
	cp 00ah		;a1c8   ; menos de 10?
	jp c,L_A219		;a1ca   ; diez cuadros entre pasos
	call 0411ch		;a1cd   ; mando: La direccion del mando 2, el 1 o los cursores
	cp 003h		;a1d0   ; derecha
	jp z,L_A1DA		;a1d2
	cp 007h		;a1d5   ; izquierda
	jp nz,L_A219		;a1d7
L_A1DA:
	push af			;a1da
	ld a,(0d095h)		;a1db   ; 0xD095 letra elegida
	ld e,0f1h		;a1de
	call letra_tabla		;a1e0   ; la de antes, a blanco
	pop af			;a1e3
	cp 003h		;a1e4   ; es 3?
	jp nz,L_A1FC		;a1e6
	ld a,(0d095h)		;a1e9   ; 0xD095 letra elegida
	inc a			;a1ec
	ld (0d095h),a		;a1ed   ; 0xD095 letra elegida
	cp 01ch		;a1f0   ; son 28
	jp c,L_A20D		;a1f2
	xor a			;a1f5   ; de la ultima a la primera
	ld (0d095h),a		;a1f6   ; 0xD095 letra elegida
	jp L_A20D		;a1f9
L_A1FC:
	ld a,(0d095h)		;a1fc   ; 0xD095 letra elegida
	dec a			;a1ff
	ld (0d095h),a		;a200   ; 0xD095 letra elegida
	cp 0ffh		;a203   ; es 255?
	jp nz,L_A20D		;a205
	ld a,01bh		;a208   ; de la primera a la ultima
	ld (0d095h),a		;a20a   ; 0xD095 letra elegida
L_A20D:
	ld e,091h		;a20d
	call letra_tabla		;a20f   ; la nueva, en rojo
	xor a			;a212
	ld (0c88ch),a		;a213   ; 0xC88C cuadros pasados
	jp L_A0E5		;a216
L_A219:
	ld a,(0c88ch)		;a219   ; 0xC88C cuadros pasados
	cp 080h		;a21c   ; es 128?
	jp nz,L_A226		;a21e
	ld a,040h		;a221   ; para que no se pase la cuenta
	ld (0c88ch),a		;a223   ; 0xC88C cuadros pasados
L_A226:
	ld a,(0d095h)		;a226   ; 0xD095 letra elegida
	ld e,a			;a229
	ld a,(0c88ch)		;a22a   ; 0xC88C cuadros pasados
	and 010h		;a22d   ; la letra parpadea
	jp z,L_A238		;a22f
	ld hl,000f1h		;a232   ; si se cumple, 0x00f1
	jp L_A23B		;a235
L_A238:
	ld hl,0001fh		;a238   ; si no, 0x001f
L_A23B:
	ld c,l			;a23b
	ld a,(0d094h)		;a23c   ; 0xD094 letras puestas
	call letra_clave		;a23f   ; parpadea donde va a caer
	jp L_A0E5		;a242
letra_tabla:		; Pinta la letra A de la tabla en el color E
	push bc			;a245
	ld (0d096h),a		;a246   ; 0xD096 letra
	cp 01ah		;a249   ; menos de 26?
	jp nc,L_A253		;a24b   ; las flechas tienen otro codigo
	add a,041h		;a24e
	jp L_A258		;a250
L_A253:
	sub 01ah		;a253
	add a,a			;a255   ; por 2
	add a,03ch		;a256   ; una casilla si y otra no
L_A258:
	ld hl,00000h		;a258   ; el parametro de la pila, 0x0000
	add hl,sp			;a25b
	ld (hl),a			;a25c
	ld hl,00001h		;a25d   ; el parametro de la pila, 0x0001
	add hl,sp			;a260
	ld (hl),000h		;a261
	ld c,e			;a263
	push bc			;a264
	ld a,(0d096h)		;a265   ; 0xD096 letra
	inc a			;a268   ; dos columnas mas a la derecha
	inc a			;a269
	ld e,a			;a26a
	ld c,013h		;a26b   ; linea 19
	ld hl,00002h		;a26d   ; el parametro de la pila, 0x0002
	add hl,sp			;a270
	call 04a49h		;a271   ; texto: Escribe HL
	pop bc			;a274   ; quita los parametros de la pila
	pop bc			;a275
	ret			;a276
letra_clave:		; Pinta la letra A de la clave
	push bc			;a277
	push bc			;a278
	ld l,a			;a279   ; A, a 16 bits
	ld h,000h		;a27a
	ld bc,0d08fh		;a27c   ; 0xD08F la clave
	add hl,bc			;a27f
	ld (0d097h),a		;a280   ; 0xD097 sitio
	ld a,(hl)			;a283
	ld (0d098h),a		;a284   ; 0xD098 la que habia
	cp 020h		;a287   ; es 32?
	jp nz,L_A298		;a289   ; en blanco: ensena la elegida
	ld a,e			;a28c
	cp 01ah		;a28d   ; menos de 26?
	jp nc,L_A298		;a28f
	ld a,e			;a292
	add a,041h		;a293
	jp L_A29B		;a295
L_A298:
	ld a,(0d098h)		;a298   ; 0xD098 la que habia
L_A29B:
	ld hl,00002h		;a29b   ; el parametro de la pila, 0x0002
	add hl,sp			;a29e
	ld (hl),a			;a29f
	ld hl,00003h		;a2a0   ; el parametro de la pila, 0x0003
	add hl,sp			;a2a3
	ld (hl),000h		;a2a4
	pop bc			;a2a6
	push bc			;a2a7
	ld a,(0d097h)		;a2a8   ; 0xD097 sitio
	add a,00eh		;a2ab
	ld e,a			;a2ad
	ld c,010h		;a2ae   ; linea 16
	ld hl,00002h		;a2b0   ; el parametro de la pila, 0x0002
	add hl,sp			;a2b3
	call 04a49h		;a2b4   ; en su sitio
	pop bc			;a2b7   ; quita los parametros de la pila
	pop bc			;a2b8
	ret			;a2b9
busca_clave:		; El numero de etapa de la clave HL, o 0xFF
	ld (0d099h),hl		;a2ba   ; 0xD099 la clave
	xor a			;a2bd
	ld (0d09bh),a		;a2be   ; 0xD09B etapa
L_A2C1:
	cp 015h		;a2c1   ; mira 21 y hay 20: la ultima apunta a codigo y no puede salir
	jp nc,L_A2F3		;a2c3
	ld hl,(0d099h)		;a2c6   ; 0xD099 la clave
	ex de,hl			;a2c9
	ld l,a			;a2ca   ; A, a 16 bits
	ld h,000h		;a2cb
	add hl,hl			;a2cd   ; por 2: la tabla es de palabras
	ld bc,0ab7bh		;a2ce   ; claves_t: Las 20 claves
	add hl,bc			;a2d1
	ld a,(hl)			;a2d2   ; la palabra a la que apunta
	inc hl			;a2d3
	ld h,(hl)			;a2d4
	ld l,a			;a2d5
L_A2D6:
	ld a,(de)			;a2d6
	cp (hl)			;a2d7
	jp nz,L_A2E9		;a2d8   ; no es esta
	inc hl			;a2db
	ld a,(hl)			;a2dc
	or a			;a2dd   ; 0?
	jp nz,L_A2E5		;a2de   ; sigue igual
	ld a,(0d09bh)		;a2e1   ; 0xD09B etapa
	ret			;a2e4
L_A2E5:
	inc de			;a2e5
	jp L_A2D6		;a2e6
L_A2E9:
	ld a,(0d09bh)		;a2e9   ; 0xD09B etapa
	inc a			;a2ec
	ld (0d09bh),a		;a2ed   ; 0xD09B etapa
	jp L_A2C1		;a2f0
L_A2F3:
	ld a,0ffh		;a2f3   ; 0xFF: ninguna
	ret			;a2f5
elige:		; Un menu de A lineas: devuelve la elegida, o 0xFF con el boton 2
	ld l,c			;a2f6
	ld h,b			;a2f7
	ld (0d09ch),a		;a2f8   ; 0xD09C lineas del menu
	ex de,hl			;a2fb
	ld (0d09dh),hl		;a2fc   ; 0xD09D las lineas
	ex de,hl			;a2ff
	ld c,0f1h		;a300   ; blanco sobre negro
	push bc			;a302
	ld e,009h		;a303   ; columna 9
	ld c,007h		;a305   ; linea 7
	call 04a49h		;a307   ; el titulo
	pop bc			;a30a
	ld e,000h		;a30b
L_A30D:
	ld a,e			;a30d
	ld hl,(0d09ch)		;a30e   ; 0xD09C lineas del menu
	cp l			;a311
	jp nc,L_A32E		;a312   ; pintadas todas
	inc e			;a315   ; e es 0?
	dec e			;a316
	jp z,L_A31F		;a317
	ld a,0f1h		;a31a   ; blanco
	jp L_A321		;a31c
L_A31F:
	ld a,091h		;a31f   ; rojo, la elegida
L_A321:
	ld c,a			;a321
	ld hl,(0d09dh)		;a322   ; 0xD09D las lineas
	push de			;a325   ; se guarda el segundo parametro
	call linea_menu		;a326   ; una linea
	pop de			;a329
	inc e			;a32a
	jp L_A30D		;a32b
L_A32E:
	ld a,001h		;a32e   ; 1: 0 se apaga, 1 aparece
	call 09ef0h		;a330   ; aparece
L_A333:
	call 0413eh		;a333   ; boton: El boton del mando 2, del 1 o el espacio
	or a			;a336   ; 0?
	jp nz,L_A333		;a337   ; que suelte el boton 1
	call 0424bh		;a33a   ; algun_boton_b: GRAPH o el B de cualquiera de los dos mandos
	or a			;a33d   ; 0?
	jp nz,L_A333		;a33e   ; y el 2
	xor a			;a341
	ld (0d0a0h),a		;a342   ; 0xD0A0 linea elegida
L_A345:
	call 0424bh		;a345   ; algun_boton_b: GRAPH o el B de cualquiera de los dos mandos
	ld (0d09fh),a		;a348   ; 0xD09F boton 2
	or a			;a34b   ; 0?
	jp nz,L_A356		;a34c   ; atras
	call 0413eh		;a34f   ; boton: El boton del mando 2, del 1 o el espacio
	or a			;a352   ; 0?
	jp z,L_A38A		;a353   ; nada: a los cursores
L_A356:
	ld a,(0d09fh)		;a356   ; 0xD09F boton 2
	or a			;a359   ; 0?
	jp nz,L_A36C		;a35a
	ld a,(0d0a0h)		;a35d   ; 0xD0A0 linea elegida
	cp 002h		;a360   ; en PASSWORD, a pedirla
	jp c,L_A36C		;a362   ; en las dos primeras no hay nada que escribir
	call pide_clave		;a365   ; pide_clave: PASSWORD
	inc a			;a368
	jp z,L_A3E4		;a369   ; ha dejado la clave
L_A36C:
	xor a			;a36c   ; 0: 0 se apaga, 1 aparece
	call 09ef0h		;a36d   ; se apaga
	ld c,000h		;a370   ; con 0x00
	ld de,00d00h		;a372   ; 0x0D00 bytes
	ld hl,00700h		;a375
	call 040d7h		;a378   ; y borra las lineas
	ld hl,(0d09fh)		;a37b   ; 0xD09F boton 2
	inc l			;a37e   ; L es 0?
	dec l			;a37f
	jp z,L_A386		;a380
	ld a,0ffh		;a383   ; 0xFF: atras
	ret			;a385
L_A386:
	ld a,(0d0a0h)		;a386   ; 0xD0A0 linea elegida
	ret			;a389
L_A38A:
	call 0411ch		;a38a   ; mando: La direccion del mando 2, el 1 o los cursores
	cp 005h		;a38d   ; abajo
	jp nz,L_A3BD		;a38f
	ld a,(0d09ch)		;a392   ; 0xD09C lineas del menu
	dec a			;a395
	ld b,a			;a396
	ld a,(0d0a0h)		;a397   ; 0xD0A0 linea elegida
	cp b			;a39a
	jp nc,L_A3E4		;a39b   ; ya es la ultima
	ld e,a			;a39e
	push af			;a39f
	ld hl,(0d09dh)		;a3a0   ; 0xD09D las lineas
	ld c,0f1h		;a3a3
	ld (0d09dh),hl		;a3a5   ; 0xD09D las lineas
	call linea_menu		;a3a8   ; la de antes, a blanco
	pop de			;a3ab
	ld e,d			;a3ac
	inc e			;a3ad
	ld hl,0d0a0h		;a3ae   ; 0xD0A0 linea elegida
	ld (hl),e			;a3b1
	ld hl,(0d09dh)		;a3b2   ; 0xD09D las lineas
	ld c,091h		;a3b5
	call linea_menu		;a3b7   ; la nueva, en rojo
	jp L_A3E4		;a3ba
L_A3BD:
	dec a			;a3bd   ; arriba
	jp nz,L_A345		;a3be
	ld a,(0d0a0h)		;a3c1   ; 0xD0A0 linea elegida
	or a			;a3c4   ; 0?
	jp z,L_A345		;a3c5   ; ya es la primera
	ld e,a			;a3c8
	push af			;a3c9
	ld hl,(0d09dh)		;a3ca   ; 0xD09D las lineas
	ld c,0f1h		;a3cd
	ld (0d09dh),hl		;a3cf   ; 0xD09D las lineas
	call linea_menu		;a3d2   ; la de antes, a blanco
	pop de			;a3d5
	ld e,d			;a3d6
	dec e			;a3d7
	ld hl,0d0a0h		;a3d8   ; 0xD0A0 linea elegida
	ld (hl),e			;a3db
	ld hl,(0d09dh)		;a3dc   ; 0xD09D las lineas
	ld c,091h		;a3df
	call linea_menu		;a3e1   ; la nueva, en rojo
L_A3E4:
	call 0411ch		;a3e4   ; mando: La direccion del mando 2, el 1 o los cursores
	or a			;a3e7   ; 0?
	jp z,L_A345		;a3e8   ; hasta que suelten los cursores
	jp L_A3E4		;a3eb
linea_menu:		; La linea E del menu, con el color C
	push de			;a3ee   ; se guarda el segundo parametro
	ex de,hl			;a3ef
	pop hl			;a3f0
	push bc			;a3f1
	ld a,l			;a3f2
	add a,a			;a3f3   ; por 2
	add a,00ah		;a3f4
	ld c,a			;a3f6
	ld h,000h		;a3f7
	add hl,hl			;a3f9   ; por 2
	add hl,de			;a3fa
	ld a,(hl)			;a3fb   ; la palabra a la que apunta
	inc hl			;a3fc
	ld h,(hl)			;a3fd
	ld l,a			;a3fe
	ld e,006h		;a3ff   ; la columna 6
	call 04a49h		;a401   ; texto: Escribe HL
	pop bc			;a404
	ret			;a405
pantalla_carrera:		; VRAM a cero y SCREEN 4, sprites de 16 x 16 y pantalla encendida
	ld e,00eh		;a406   ; R#14
	xor a			;a408   ; = 0x00
	call 041afh		;a409   ; registro_vdp: R#E = A
	ld c,000h		;a40c   ; con 0x00
	ld de,08000h		;a40e   ; la rutina pelota_2
	ld hl,00000h		;a411
	call 040d7h		;a414   ; 32 KB
	ld c,001h		;a417
	ld e,001h		;a419
	ld a,00fh		;a41b
	call 04067h		;a41d   ; letras blancas
	ld a,002h		;a420
	call 04092h		;a422   ; y la pantalla a cero
	ld a,004h		;a425   ; SCREEN 4
	call 041b9h		;a427   ; pon_modo: CHGMOD
	ld e,000h		;a42a   ; R#4: dibujos en 0
	ld a,004h		;a42c   ; = 0x04
	call 041afh		;a42e   ; registro_vdp: R#E = A
	ld e,001h		;a431   ; R#1
	ld a,0e2h		;a433   ; = 0xE2
	call 041afh		;a435   ; 0xE2: encendida, con interrupcion y sprites de 16 x 16
	ret			;a438
menu_o_demo:		; La paleta y los datos de los dos corredores; el menu o la etapa de la demostracion
	ld a,001h		;a439
	ld (0cf1dh),a		;a43b   ; 0xCF1D a uno en el menu; no se mira
	call pantalla_carrera		;a43e   ; pantalla_carrera: VRAM a cero y SCREEN 4, sprites de 16 x 16 y pantalla encendida
	ld bc,00020h		;a441   ; 0x0020 bytes
	ld de,0c045h		;a444   ; 0xC045 la paleta en uso
	ld hl,0b32fh		;a447   ; paleta: Los 16 colores de los menus
	call 04e93h		;a44a   ; la paleta de los menus
	xor a			;a44d
	ld (0ccd1h),a		;a44e   ; 0xCCD1 corredor 1: numero
	ld l,a			;a451   ; A, a 16 bits
	ld h,000h		;a452
	ld (0ccbeh),hl		;a454   ; 0xCCBE corredor 1: puntos
	xor a			;a457
	ld (0cccch),a		;a458   ; 0xCCCC corredor 1: primera linea de su ventana
	ld hl,00000h		;a45b
	ld (0cce1h),hl		;a45e   ; 0xCCE1 corredor 2: puntos
	ld a,001h		;a461
	ld (0ccf4h),a		;a463   ; 0xCCF4 corredor 2: numero
	ld a,068h		;a466
	ld (0ccefh),a		;a468   ; la segunda ventana empieza en la linea 0x68
	ld a,(0cf21h)		;a46b   ; 0xCF21 es una demostracion
	or a			;a46e   ; 0?
	jp z,L_A480		;a46f   ; no es una demostracion
	ld a,001h		;a472   ; en la demostracion los dos son del ordenador
	ld (0ccf9h),a		;a474   ; 0xCCF9 corredor 2: es del ordenador
	call etapa_demo		;a477   ; la etapa
	ld (0cf14h),a		;a47a   ; 0xCF14 etapa, desde 0
	jp L_A486		;a47d
L_A480:
	ld a,(0cf25h)		;a480   ; 0xCF25 ya se ha jugado
	call menu		;a483   ; el menu
L_A486:
	ld a,001h		;a486
	ld (0cf25h),a		;a488   ; 0xCF25 ya se ha jugado
	ret			;a48b

; ----------------------------------------------------------------------
; DATOS demos_t: Las demostraciones: etapas 1, 3 y 5
;   0xa48c..0xa490  (4 bytes)
DATA_demos_t:
	defb 000h,002h,004h,0ffh	; a48c

; ======================================================================
; CODIGO 0xa490..0xa61a  (394 bytes)
; ======================================================================


etapa_demo:		; La siguiente de la lista
	ld hl,0d0a1h		;a490   ; 0xD0A1 demostracion que toca
	ld c,(hl)			;a493
	ld b,000h		;a494
	ld hl,0a48ch		;a496   ; demos_t: Las demostraciones
	add hl,bc			;a499
	ld a,(hl)			;a49a
	inc a			;a49b
	jp nz,L_A4A3		;a49c   ; 0xFF: se acabaron
	xor a			;a49f
	ld (0d0a1h),a		;a4a0   ; 0xD0A1 demostracion que toca
L_A4A3:
	ld hl,0d0a1h		;a4a3   ; 0xD0A1 demostracion que toca
	inc (hl)			;a4a6   ; la siguiente, para otra vez
	ld a,(hl)			;a4a7
	dec a			;a4a8
	ld l,a			;a4a9   ; A, a 16 bits
	ld h,000h		;a4aa
	ld bc,0a48ch		;a4ac   ; demos_t: Las demostraciones
	add hl,bc			;a4af
	ld a,(hl)			;a4b0
	ret			;a4b1

; ----------------------------------------------------------------------
; ===== LA SALIDA =====
; ----------------------------------------------------------------------
a_la_salida:		; Los dos corredores, los bloques, las cosas, el reloj y las variables, a su sitio
	ld hl,0ccbah		;a4b2   ; 0xCCBA corredor 1
	ld (0cd00h),hl		;a4b5   ; 0xCD00 el corredor que se mueve
	call corredor_a_la_salida		;a4b8   ; el primero
	ld hl,0ccddh		;a4bb   ; 0xCCDD corredor 2
	ld (0cd02h),hl		;a4be   ; 0xCD02 el otro
	call corredor_a_la_salida		;a4c1   ; y el segundo
	ld a,(0cf21h)		;a4c4   ; 0xCF21 es una demostracion
	ld (0ccd6h),a		;a4c7   ; 0xCCD6 corredor 1: es del ordenador
	ld a,00ch		;a4ca
	ld (0cdf2h),a		;a4cc   ; 0xCDF2 bloques que se pueden mover aun
	ld a,008h		;a4cf   ; ocho mitades de cosa para toda la etapa
	ld (0ceffh),a		;a4d1   ; 0xCEFF mitades de cosa libres
	xor a			;a4d4
L_A4D5:
	cp 00ch		;a4d5   ; doce bloques
	jp nc,L_A4F1		;a4d7
	inc a			;a4da
	push af			;a4db
	dec a			;a4dc
	ld l,a			;a4dd   ; A, a 16 bits
	ld h,000h		;a4de
	add hl,hl			;a4e0   ; por 2
	ld c,l			;a4e1
	ld b,h			;a4e2
	add hl,hl			;a4e3   ; por 8
	add hl,hl			;a4e4
	add hl,hl			;a4e5
	add hl,bc			;a4e6
	ld bc,0cd08h		;a4e7   ; 0xCD08 los doce bloques
	add hl,bc			;a4ea
	ld (hl),000h		;a4eb   ; libre
	pop af			;a4ed
	jp L_A4D5		;a4ee
L_A4F1:
	ld a,0ffh		;a4f1   ; marca el fin de la lista
	ld (0cde0h),a		;a4f3   ; 0xCDE0 fin de los bloques
	xor a			;a4f6
L_A4F7:
	cp 008h		;a4f7   ; ocho cosas
	jp nc,L_A542		;a4f9
	ld l,a			;a4fc   ; A, a 16 bits
	ld h,000h		;a4fd
	ld de,0001dh		;a4ff   ; por 0x001D
	push af			;a502
	call 09e48h		;a503   ; b02 multiplica: HL por DE
	ld bc,0cdf3h		;a506   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	add hl,bc			;a509
	xor a			;a50a
	ld (hl),a			;a50b   ; sin estado
	ld d,a			;a50c
	pop af			;a50d
	push af			;a50e
	add a,008h		;a50f
	ld l,a			;a511   ; A, a 16 bits
	ld h,000h		;a512
	ld bc,0cf00h		;a514   ; 0xCF00 sprites en uso: ocho de una tabla y ocho de la otra
	add hl,bc			;a517
	ld (hl),d			;a518   ; y sin sprites
	pop af			;a519
	ld l,a			;a51a   ; A, a 16 bits
	ld h,000h		;a51b
	ld bc,0cf00h		;a51d   ; 0xCF00 sprites en uso: ocho de una tabla y ocho de la otra
	add hl,bc			;a520
	ld (hl),d			;a521
	ld l,a			;a522   ; A, a 16 bits
	ld h,000h		;a523
	ld de,0001dh		;a525   ; por 0x001D
	ld (0d0a2h),a		;a528   ; 0xD0A2 cosa
	push af			;a52b
	call 09e48h		;a52c   ; b02 multiplica: HL por DE
	ld bc,0cdfah		;a52f   ; 0xCDFA las cosas: grupo de patrones
	add hl,bc			;a532
	ld a,(0d0a2h)		;a533   ; 0xD0A2 cosa
	add a,a			;a536   ; por 16
	add a,a			;a537
	add a,a			;a538
	add a,a			;a539
	add a,020h		;a53a   ; cada una, 32 patrones a partir del 0x20
	ld (hl),a			;a53c
	pop af			;a53d
	inc a			;a53e
	jp L_A4F7		;a53f
L_A542:
	ld a,0ffh		;a542   ; marca el fin de la lista
	ld (0cedbh),a		;a544   ; 0xCEDB fin de las cosas
	xor a			;a547
	ld (0cf17h),a		;a548   ; 0xCF17 cuenta de pasos
	ld (0cf15h),a		;a54b   ; 0xCF15 a que corredor le toca
	ld (0cf1fh),a		;a54e   ; 0xCF1F 1 alguien ha ganado, 2 se acabo el letrero
	ld l,a			;a551   ; A, a 16 bits
	ld h,000h		;a552
	ld (0ce0ah),hl		;a554   ; la pelota, fuera de juego
	ld a,l			;a557
	ld (0cf20h),a		;a558   ; 0xCF20 se esta corriendo
	ld a,(0ccd6h)		;a55b   ; 0xCCD6 corredor 1: es del ordenador
	or a			;a55e   ; 0?
	jp nz,L_A56F		;a55f   ; dos personas
	ld a,(0ccf9h)		;a562   ; 0xCCF9 corredor 2: es del ordenador
	or a			;a565   ; 0?
	jp z,L_A56F		;a566
	ld hl,00001h		;a569   ; contra el ordenador solo cuenta el jugador 1
	jp L_A572		;a56c
L_A56F:
	ld hl,00003h		;a56f   ; los dos en pie
L_A572:
	ld a,l			;a572
	ld (0cf1eh),a		;a573   ; 0xCF1E corredores en pie, un bit cada uno
	ld hl,0cf14h		;a576   ; 0xCF14 etapa, desde 0
	ld c,(hl)			;a579
	ld b,000h		;a57a
	ld hl,04c88h		;a57c   ; los minutos de la etapa
	add hl,bc			;a57f
	ld a,(hl)			;a580
	ld (0cf22h),a		;a581   ; 0xCF22 minutos
	xor a			;a584
	ld (0cf23h),a		;a585   ; 0xCF23 segundos
	ld hl,00000h		;a588
	ld (0cd04h),hl		;a58b   ; 0xCD04 el que va el primero
	call 051e5h		;a58e   ; el recuadro, sin puntos
	ret			;a591
corredor_a_la_salida:		; Un corredor en X 64, Y 208, calentando y con 32 de energia
	ex de,hl			;a592
	ld hl,00002h		;a593   ; +0x02 X de su ventana
	add hl,de			;a596
	ld (hl),000h		;a597   ; X de su ventana = 0x00
	inc hl			;a599
	ld (hl),000h		;a59a
	ld hl,00016h		;a59c   ; +0x16 X en la pantalla
	add hl,de			;a59f
	ld (hl),040h		;a5a0   ; X en la pantalla = 0x40
	ld l,e			;a5a2
	ld h,d			;a5a3
	ld (hl),040h		;a5a4
	inc hl			;a5a6
	ld (hl),000h		;a5a7
	ld hl,0000ah		;a5a9   ; +0x0A estado
	add hl,de			;a5ac
	ld (hl),00fh		;a5ad   ; el estado 0x0F
	ld hl,00008h		;a5af   ; +0x08 Y
	add hl,de			;a5b2
	ld (hl),0d0h		;a5b3   ; Y = 0xD0
	ld hl,00009h		;a5b5   ; +0x09 Y de su ventana
	add hl,de			;a5b8
	ld (hl),0a0h		;a5b9   ; Y de su ventana = 0xA0
	ld hl,0000fh		;a5bb   ; +0x0F pasos con el brazo o el pie fuera
	add hl,de			;a5be
	xor a			;a5bf
	ld (hl),a			;a5c0   ; a pasos con el brazo o el pie fuera
	ld hl,00011h		;a5c1   ; +0x11 velocidad
	add hl,de			;a5c4
	ld (hl),a			;a5c5   ; a velocidad
	ld hl,00015h		;a5c6   ; +0x15 lo que le queda al poder
	add hl,de			;a5c9
	ld (hl),a			;a5ca   ; a lo que le queda al poder
	ld hl,00014h		;a5cb   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;a5ce
	ld (hl),a			;a5cf   ; a poder: 1 a salvo, 2 leche, 3 frasco azul
	ld hl,00018h		;a5d0   ; +0x18 pelotas blancas
	add hl,de			;a5d3
	ld (hl),a			;a5d4   ; a pelotas blancas
	ld hl,00019h		;a5d5   ; +0x19 tiene una en el aire
	add hl,de			;a5d8
	ld (hl),a			;a5d9   ; a tiene una en el aire
	ld hl,0000bh		;a5da   ; +0x0B colores puestos
	add hl,de			;a5dd
	ld (hl),a			;a5de   ; a colores puestos
	ld hl,00010h		;a5df   ; +0x10 cuenta del estado
	add hl,de			;a5e2
	ld (hl),a			;a5e3   ; a cuenta del estado
	ld hl,00013h		;a5e4   ; +0x13 lleva la pelota
	add hl,de			;a5e7
	ld (hl),a			;a5e8   ; a lleva la pelota
	ld hl,00020h		;a5e9   ; +0x20 boton 2 del ordenador
	add hl,de			;a5ec
	xor a			;a5ed
	ld (hl),a			;a5ee   ; a boton 2 del ordenador
	ld hl,0001fh		;a5ef   ; +0x1F boton 1 del ordenador
	add hl,de			;a5f2
	ld (hl),a			;a5f3   ; a boton 1 del ordenador
	ld hl,0001eh		;a5f4   ; +0x1E mando del ordenador
	add hl,de			;a5f7
	ld (hl),a			;a5f8   ; a mando del ordenador
	ld hl,0001dh		;a5f9   ; +0x1D torpeza: siempre 0
	add hl,de			;a5fc
	ld (hl),a			;a5fd   ; a torpeza: siempre 0
	ld hl,0001ah		;a5fe   ; +0x1A energia
	add hl,de			;a601
	ld (hl),020h		;a602   ; energia = 0x20
	ld hl,00021h		;a604   ; +0x21 dibujo puesto
	add hl,de			;a607
	ld (hl),000h		;a608   ; dibujo puesto = 0x00
	inc hl			;a60a
	ld (hl),000h		;a60b
	ld hl,0000eh		;a60d   ; +0x0E hacia donde mira
	add hl,de			;a610
	ld (hl),001h		;a611   ; hacia donde mira = 0x01
	ld hl,0001bh		;a613   ; +0x1B ha chocado
	add hl,de			;a616
	ld (hl),001h		;a617   ; ha chocado = 0x01
	ret			;a619

; ----------------------------------------------------------------------
; DATOS nombres_t: Los nombres de las 21 etapas
;   0xa61a..0xa644  (42 bytes)
DATA_nombres_t:
	defw 0a644h,0a649h,0a64fh,0a655h,0a65ch,0a661h,0a667h	; a61a
	defw 0a66dh,0a673h,0a678h,0a67fh,0a686h,0a68eh,0a696h	; a628
	defw 0a69ch,0a6a2h,0a6ach,0a6b2h,0a6bah,0a6c2h,0a6c8h	; a636

; ----------------------------------------------------------------------
; DATOS nombres_txt: SIND, MOSUL, SHABA... hasta ROMA
;   0xa644..0xa6cd  (137 bytes)
DATA_nombres_txt:
	defb 053h,049h,04eh,044h,000h,04dh,04fh,053h,055h,04ch,000h,053h,048h,041h,042h,041h	; a644  SIND.MOSUL.SHABA
	defb 000h,041h,04ch,04dh,041h,054h,041h,000h,04bh,041h,04eh,04fh,000h,055h,054h,054h	; a654  .ALMATA.KANO.UTT
	defb 041h,052h,000h,041h,042h,045h,042h,041h,000h,050h,041h,044h,041h,04eh,000h,047h	; a664  AR.ABEBA.PADAN.G
	defb 04fh,042h,059h,000h,04bh,049h,04eh,053h,048h,041h,000h,054h,041h,053h,04dh,041h	; a674  OBY.KINSHA.TASMA
	defb 04eh,000h,047h,055h,04ah,041h,052h,041h,054h,000h,059h,041h,04fh,055h,04eh,044h	; a684  N.GUJARAT.YAOUND
	defb 045h,000h,042h,045h,049h,052h,041h,000h,04dh,049h,046h,055h,041h,000h,052h,041h	; a694  E.BEIRA.MIFUA.RA
	defb 04ah,041h,053h,054h,048h,041h,04eh,000h,04ch,041h,047h,04fh,053h,000h,042h,045h	; a6a4  JASTHAN.LAGOS.BE
	defb 04eh,047h,045h,04ch,041h,000h,048h,041h,052h,054h,04fh,04fh,04eh,000h,053h,04fh	; a6b4  NGELA.HARTOON.SO
	defb 046h,049h,041h,000h,052h,04fh,04dh,041h,000h	; a6c4  FIA.ROMA.

; ----------------------------------------------------------------------
; DATOS niveles_t: Como corre el ordenador en cada etapa: 0 a 3
;   0xa6cd..0xa6e2  (21 bytes)
DATA_niveles_t:
	defb 000h,001h,000h,003h,002h,000h,002h,001h,000h,002h,003h,003h,000h,001h,002h,000h,003h,000h,001h,002h,002h	; a6cd  .....................

; ----------------------------------------------------------------------
; DATOS stage_txt: "STAGE"
;   0xa6e2..0xa6e8  (6 bytes)
DATA_stage_txt:
	defb 053h,054h,041h,047h,045h,000h	; a6e2

; ----------------------------------------------------------------------
; DATOS uft_txt: "UFT"
;   0xa6e8..0xa6ec  (4 bytes)
DATA_uft_txt:
	defb 055h,046h,054h,000h	; a6e8

; ----------------------------------------------------------------------
; DATOS min_txt: "IN  MIN."
;   0xa6ec..0xa6f5  (9 bytes)
DATA_min_txt:
	defb 049h,04eh,020h,020h,04dh,049h,04eh,02eh,000h	; a6ec  IN  MIN..

; ======================================================================
; CODIGO 0xa6f5..0xa886  (401 bytes)
; ======================================================================


letrero_etapa:		; Pantalla negra con el numero, el nombre, la distancia y los minutos de la etapa A
	ld l,a			;a6f5
	ld a,(0ccf9h)		;a6f6   ; 0xCCF9 corredor 2: es del ordenador
	push af			;a6f9
	ld a,l			;a6fa
	ld (0d0a3h),a		;a6fb   ; 0xD0A3 etapa
	pop af			;a6fe
	or a			;a6ff   ; 0?
	jp z,L_A714		;a700   ; entre dos, siempre 0
	ld a,(0cf21h)		;a703   ; 0xCF21 es una demostracion
	or a			;a706   ; 0?
	jp nz,L_A714		;a707   ; en la demostracion, tambien
	ld h,000h		;a70a
	ld bc,0a6cdh		;a70c   ; niveles_t: Como corre el ordenador en cada etapa
	add hl,bc			;a70f
	ld a,(hl)			;a710   ; el de la etapa
	jp L_A715		;a711
L_A714:
	xor a			;a714   ; entre dos jugadores, nivel 0
L_A715:
	ld (0cf24h),a		;a715   ; 0xCF24 nivel del ordenador
	call colores_de_casa		;a718   ; los sprites, fuera
	ld e,00eh		;a71b   ; R#14
	xor a			;a71d   ; = 0x00
	call 041afh		;a71e   ; registro_vdp: R#E = A
	ld c,000h		;a721   ; con 0x00
	ld de,01800h		;a723   ; 0x1800 bytes
	ld hl,00000h		;a726
	call 040d7h		;a729   ; los dibujos, en blanco
	ld c,000h		;a72c   ; con 0x00
	ld de,01800h		;a72e   ; 0x1800 bytes
	ld hl,02000h		;a731
	call 040d7h		;a734   ; y los colores
	ld bc,00020h		;a737   ; 0x0020 bytes
	ld de,0c045h		;a73a   ; 0xC045 la paleta en uso
	ld hl,0b32fh		;a73d   ; paleta: Los 16 colores de los menus
	call 04e93h		;a740   ; la paleta de los menus
	call nombres_en_orden		;a743   ; cada casilla, su letra
	ld c,0f1h		;a746   ; blanco sobre negro
	push bc			;a748
	ld c,00ah		;a749   ; linea 10
	ld e,00ch		;a74b   ; columna 12
	ld hl,0a6e2h		;a74d   ; stage_txt: "STAGE"
	call 04a49h		;a750   ; STAGE
	pop bc			;a753
	ld c,0f1h		;a754   ; blanco sobre negro
	push bc			;a756
	ld c,00ah		;a757
	push bc			;a759
	ld a,(0d0a3h)		;a75a   ; 0xD0A3 etapa
	ld (0d0a3h),a		;a75d   ; 0xD0A3 etapa
	cp 014h		;a760   ; menos de 20?
	jp c,L_A769		;a762
	xor a			;a765   ; ROMA sale como STAGE 00
	jp L_A76A		;a766
L_A769:
	inc a			;a769   ; cuenta desde 1
L_A76A:
	ld l,a			;a76a   ; A, a 16 bits
	ld h,000h		;a76b
	ld e,002h		;a76d   ; 2 cifras
	ld c,012h		;a76f   ; columna 18
	call 04ad3h		;a771   ; dos cifras
	pop bc			;a774   ; quita los parametros de la pila
	pop bc			;a775
	ld c,0f1h		;a776   ; blanco sobre negro
	push bc			;a778
	ld hl,(0d0a3h)		;a779   ; 0xD0A3 etapa
	ld h,000h		;a77c
	ld a,l			;a77e
	ld (0d0a3h),a		;a77f   ; 0xD0A3 etapa
	add hl,hl			;a782   ; por 2: la tabla es de palabras
	ld bc,0a61ah		;a783   ; nombres_t: Los nombres de las 21 etapas
	add hl,bc			;a786
	ld a,(hl)			;a787   ; la palabra a la que apunta
	inc hl			;a788
	ld h,(hl)			;a789
	ld l,a			;a78a
	ld e,00ch		;a78b   ; columna 12
	ld c,00ch		;a78d   ; linea 12
	call 04a49h		;a78f   ; el nombre
	pop bc			;a792
	ld c,0f1h		;a793   ; blanco sobre negro
	push bc			;a795
	ld c,00eh		;a796
	push bc			;a798
	ld hl,(0cf12h)		;a799   ; 0xCF12 X de la meta
	ld b,004h		;a79c   ; la meta entre 16
	call 09df6h		;a79e   ; b02 entre_hl: HL dividido por dos, B veces
	ld e,004h		;a7a1   ; 4 cifras
	ld c,00ch		;a7a3   ; columna 12
	call 04ad3h		;a7a5   ; la distancia
	pop bc			;a7a8   ; quita los parametros de la pila
	pop bc			;a7a9
	ld c,0f1h		;a7aa   ; blanco sobre negro
	push bc			;a7ac
	ld c,00eh		;a7ad   ; linea 14
	ld e,010h		;a7af   ; columna 16
	ld hl,0a6e8h		;a7b1   ; uft_txt: "UFT"
	call 04a49h		;a7b4   ; texto: Escribe HL
	pop bc			;a7b7
	ld c,0f1h		;a7b8   ; blanco sobre negro
	push bc			;a7ba
	ld c,010h		;a7bb   ; linea 16
	ld e,00ch		;a7bd   ; columna 12
	ld hl,0a6ech		;a7bf   ; min_txt: "IN  MIN
	call 04a49h		;a7c2   ; texto: Escribe HL
	pop bc			;a7c5
	ld c,0f1h		;a7c6   ; blanco sobre negro
	push bc			;a7c8
	ld c,010h		;a7c9
	push bc			;a7cb
	ld hl,(0d0a3h)		;a7cc   ; 0xD0A3 etapa
	ld h,000h		;a7cf
	ld bc,04c88h		;a7d1   ; minutos_t: Minutos de cada etapa
	add hl,bc			;a7d4
	ld l,(hl)			;a7d5
	ld h,000h		;a7d6
	ld e,001h		;a7d8   ; 1 cifras
	ld c,00fh		;a7da   ; columna 15
	call 04ad3h		;a7dc   ; numero: HL en decimal con E cifras, en la columna C, linea y colores en la pil
	pop bc			;a7df   ; quita los parametros de la pila
	pop bc			;a7e0
	ld a,001h		;a7e1   ; 1: 0 se apaga, 1 aparece
	call 09ef0h		;a7e3   ; aparece
	xor a			;a7e6
	ld (0c88ch),a		;a7e7   ; 0xC88C cuadros pasados
L_A7EA:
	ld a,(0c88ch)		;a7ea   ; 0xC88C cuadros pasados
	cp 046h		;a7ed   ; 70 cuadros
	jp c,L_A7EA		;a7ef
	xor a			;a7f2   ; 0: 0 se apaga, 1 aparece
	call 09ef0h		;a7f3   ; y se apaga
	ret			;a7f6
nombres_en_orden:		; Las 768 casillas de la tabla de nombres, de 0 a 255 tres veces
	ld hl,00000h		;a7f7
L_A7FA:
	ld a,h			;a7fa
	cp 003h		;a7fb   ; menos de 3?
	ret nc			;a7fd   ; tres tercios
	ld e,l			;a7fe
	push hl			;a7ff
	ld bc,01800h		;a800
	add hl,bc			;a803
	call 040c6h		;a804   ; el nombre es el byte bajo
	pop hl			;a807
	inc hl			;a808
	jp L_A7FA		;a809
colores_de_casa:		; El primer color de cada corredor, y los sprites fuera
	ld c,061h		;a80c   ; segundo 0x61
	ld e,024h		;a80e   ; primer color 0x24
	xor a			;a810   ; corredor o grupo 0
	call 043e1h		;a811   ; el corredor 1
	ld c,061h		;a814   ; segundo 0x61
	ld e,022h		;a816   ; primer color 0x22
	ld a,001h		;a818   ; corredor o grupo 1
	call 043e1h		;a81a   ; y el 2
	ld a,002h		;a81d
	call esconde_todos		;a81f   ; una tabla
	xor a			;a822
	call esconde_todos		;a823   ; y la otra
	ret			;a826
esconde_todos:		; Los 32 sprites de una tabla fuera de la vista, y los colores del contorno
	ld e,00eh		;a827   ; R#14
	call 041afh		;a829   ; registro_vdp: R#E = A
	xor a			;a82c
L_A82D:
	cp 010h		;a82d   ; menos de 16?
	jp nc,L_A84B		;a82f   ; los dieciseis primeros
	push af			;a832
	and 007h		;a833
	add a,a			;a835   ; por 4
	add a,a			;a836
	ld e,a			;a837
	pop af			;a838
	push af			;a839
	call esconde_sprite		;a83a   ; uno de los corredores
	pop af			;a83d
	push af			;a83e
	add a,010h		;a83f
	ld e,000h		;a841
	call esconde_sprite		;a843   ; y uno de las cosas
	pop af			;a846
	inc a			;a847
	jp L_A82D		;a848
L_A84B:
	ld c,021h		;a84b   ; con 0x21
	ld de,00100h		;a84d   ; 0x0100 bytes
	ld hl,01d00h		;a850
	call 040d7h		;a853   ; el contorno: negro, sin contar en los choques
	ret			;a856
esconde_sprite:		; Uno
	add a,a			;a857   ; por 4
	add a,a			;a858
	ld c,a			;a859   ; A, a 16 bits
	ld b,000h		;a85a
	ld a,b			;a85c
	or 01eh		;a85d   ; la tabla de atributos, 0x1E00
	ld b,a			;a85f
	inc bc			;a860
	ld hl,0ffffh		;a861
	add hl,bc			;a864
	push de			;a865   ; se guarda el segundo parametro
	ld e,0bfh		;a866
	push bc			;a868
	call 040c6h		;a869   ; debajo de la pantalla
	pop bc			;a86c
	inc bc			;a86d
	ld hl,0ffffh		;a86e
	add hl,bc			;a871
	ld e,000h		;a872
	push hl			;a874
	ld l,c			;a875
	ld h,b			;a876
	ld (0d0a4h),hl		;a877   ; 0xD0A4 atributos
	pop hl			;a87a
	call 040c6h		;a87b   ; y su X
	pop de			;a87e
	ld hl,(0d0a4h)		;a87f   ; 0xD0A4 atributos
	call 040c6h		;a882   ; el patron
	ret			;a885

; ----------------------------------------------------------------------
; DATOS marcador_1_txt: " STAGE   PL1"
;   0xa886..0xa8a7  (33 bytes)
DATA_marcador_1_txt:
	defb 020h,053h,054h,041h,047h,045h,020h,020h,020h,050h,04ch,031h,020h,020h,020h,020h	; a886   STAGE   PL1
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; a896
	defb 000h	; a8a6

; ----------------------------------------------------------------------
; DATOS marcador_2_txt: "   00:00 PL2"
;   0xa8a7..0xa8c8  (33 bytes)
DATA_marcador_2_txt:
	defb 020h,020h,020h,030h,030h,03ah,030h,030h,020h,050h,04ch,032h,020h,020h,020h,020h	; a8a7     00:00 PL2
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; a8b7
	defb 000h	; a8c7

; ----------------------------------------------------------------------
; DATOS cero_txt: Los dos ceros fijos de la derecha de los puntos
;   0xa8c8..0xa8cc  (4 bytes)
DATA_cero_txt:
	defb 030h,000h,030h,000h	; a8c8

; ======================================================================
; CODIGO 0xa8cc..0xa95f  (147 bytes)
; ======================================================================


marcador:		; Las dos lineas de en medio: etapa, reloj, energia, puntos y recuadro
	ld c,0f1h		;a8cc   ; blanco sobre negro
	push bc			;a8ce
	ld c,00bh		;a8cf   ; linea 11
	ld e,000h		;a8d1   ; columna 0
	ld hl,0a886h		;a8d3   ; marcador_1_txt: " STAGE   PL1"
	call 04a49h		;a8d6   ; la primera linea
	pop bc			;a8d9
	ld c,0f1h		;a8da   ; blanco sobre negro
	push bc			;a8dc
	ld c,00ch		;a8dd   ; linea 12
	ld e,000h		;a8df   ; columna 0
	ld hl,0a8a7h		;a8e1   ; marcador_2_txt: "   00
	call 04a49h		;a8e4   ; y la segunda
	pop bc			;a8e7
	ld c,0b1h		;a8e8   ; gris sobre negro: color 0x0B
	push bc			;a8ea
	ld c,00bh		;a8eb
	push bc			;a8ed
	ld c,006h		;a8ee
	ld e,002h		;a8f0
	ld a,(0cf14h)		;a8f2   ; 0xCF14 etapa, desde 0
	cp 014h		;a8f5   ; ROMA
	jp c,L_A8FE		;a8f7
	xor a			;a8fa   ; ROMA es la 00
	jp L_A902		;a8fb
L_A8FE:
	ld a,(0cf14h)		;a8fe   ; 0xCF14 etapa, desde 0
	inc a			;a901
L_A902:
	ld l,a			;a902   ; A, a 16 bits
	ld h,000h		;a903
	call 04ad3h		;a905   ; el numero
	pop bc			;a908   ; quita los parametros de la pila
	pop bc			;a909
	ld c,0f1h		;a90a   ; blanco sobre negro
	push bc			;a90c
	ld c,00ch		;a90d
	push bc			;a90f
	ld c,003h		;a910   ; columna 3
	ld e,002h		;a912   ; 2 cifras
	ld hl,0cf22h		;a914   ; 0xCF22 minutos
	ld l,(hl)			;a917
	ld h,000h		;a918
	call 04ad3h		;a91a   ; los minutos
	pop bc			;a91d   ; quita los parametros de la pila
	pop bc			;a91e
	ld c,0b1h		;a91f   ; gris sobre negro: color 0x0B
	push bc			;a921
	ld c,00bh		;a922   ; linea 11
	ld e,015h		;a924   ; columna 21
	ld hl,0a8c8h		;a926   ; cero_txt: Los dos ceros fijos de la derecha de los puntos
	call 04a49h		;a929   ; los ceros de la derecha
	pop bc			;a92c
	ld c,0b1h		;a92d   ; gris sobre negro: color 0x0B
	push bc			;a92f
	ld c,00ch		;a930   ; linea 12
	ld e,015h		;a932   ; columna 21
	ld hl,0a8cah		;a934
	call 04a49h		;a937   ; texto: Escribe HL
	pop bc			;a93a
	call marco		;a93b   ; el recuadro
	ld de,0ccbah		;a93e   ; 0xCCBA corredor 1
	ld hl,00000h		;a941   ; suma 0x0000
	call 0558eh		;a944   ; los puntos del 1
	ld de,0ccddh		;a947   ; 0xCCDD corredor 2
	ld hl,00000h		;a94a   ; suma 0x0000
	call 0558eh		;a94d   ; los del 2
	ld de,0ccbah		;a950   ; 0xCCBA corredor 1
	xor a			;a953   ; suma 0x00, con signo
	call 05472h		;a954   ; y las barras
	ld de,0ccddh		;a957   ; 0xCCDD corredor 2
	xor a			;a95a   ; suma 0x00, con signo
	call 05472h		;a95b   ; energia: Suma A
	ret			;a95e

; ----------------------------------------------------------------------
; DATOS regla_t: Una marca del recuadro
;   0xa95f..0xa963  (4 bytes)
DATA_regla_t:
	defb 0ffh,011h,001h,001h	; a95f

; ======================================================================
; CODIGO 0xa963..0xa9d4  (113 bytes)
; ======================================================================


marco:		; El recuadro del recorrido, con sus ocho marcas
	ld c,001h		;a963   ; con 0x01
	ld de,00008h		;a965   ; 0x0008 bytes
	ld hl,00bb0h		;a968
	call 040d7h		;a96b   ; el borde izquierdo
	ld c,001h		;a96e   ; con 0x01
	ld de,00008h		;a970   ; 0x0008 bytes
	ld hl,00cb0h		;a973
	call 040d7h		;a976   ; llena: DE bytes de VRAM desde HL, con C
	ld c,080h		;a979   ; con 0x80
	ld de,00008h		;a97b   ; 0x0008 bytes
	ld hl,00bf8h		;a97e
	call 040d7h		;a981   ; llena: DE bytes de VRAM desde HL, con C
	ld c,080h		;a984   ; con 0x80
	ld de,00008h		;a986   ; 0x0008 bytes
	ld hl,00cf8h		;a989
	call 040d7h		;a98c   ; y el derecho
	xor a			;a98f
L_A990:
	cp 008h		;a990   ; menos de 8?
	ret nc			;a992   ; ocho marcas
	push af			;a993
	add a,a			;a994   ; por 8
	add a,a			;a995
	add a,a			;a996
	ld c,a			;a997   ; A, a 16 bits
	ld b,000h		;a998
	ld hl,00bb8h		;a99a
	add hl,bc			;a99d
	ex de,hl			;a99e
	ld c,004h		;a99f   ; 4 bytes
	ld hl,0a95fh		;a9a1   ; regla_t: Una marca del recuadro
	call 04d4ch		;a9a4   ; pon_c: C bytes de HL a VRAM
	pop af			;a9a7
	push af			;a9a8
	add a,a			;a9a9   ; por 8
	add a,a			;a9aa
	add a,a			;a9ab
	ld c,a			;a9ac   ; A, a 16 bits
	ld b,000h		;a9ad
	ld hl,02bbdh		;a9af
	add hl,bc			;a9b2
	ld de,00003h		;a9b3   ; 0x0003 bytes
	ld c,041h		;a9b6   ; con 0x41
	call 040d7h		;a9b8   ; rojo: el corredor 1
	pop af			;a9bb
	push af			;a9bc
	add a,a			;a9bd   ; por 8
	add a,a			;a9be
	add a,a			;a9bf
	ld c,a			;a9c0   ; A, a 16 bits
	ld b,000h		;a9c1
	ld hl,02cbdh		;a9c3
	add hl,bc			;a9c6
	ld de,00003h		;a9c7   ; 0x0003 bytes
	ld c,021h		;a9ca   ; con 0x21
	call 040d7h		;a9cc   ; verde: el corredor 2
	pop af			;a9cf
	inc a			;a9d0
	jp L_A990		;a9d1

; ----------------------------------------------------------------------
; DATOS ropa_t: El color del segundo corredor segun el nivel: azul, celeste,
;   verde y lila
;   0xa9d4..0xa9dc  (8 bytes)
DATA_ropa_t:
	defw 00327h,00727h,00733h,00557h	; a9d4

; ======================================================================
; CODIGO 0xa9dc..0xaa8d  (177 bytes)
; ======================================================================


pinta_campo:		; Las 24 primeras columnas, la ropa del rival y a encender
	ld hl,00000h		;a9dc
L_A9DF:
	ld a,l			;a9df   ; compara HL con 0x0018
	sub 018h		;a9e0   ; 24 columnas
	ld a,h			;a9e2
	sbc a,000h		;a9e3
	jp nc,L_AA18		;a9e5
	ld a,00ah		;a9e8   ; desde la fila 10
L_A9EA:
	cp 010h		;a9ea   ; menos de 16?
	jp nc,L_AA14		;a9ec   ; hasta la 15
	ld e,a			;a9ef
	push af			;a9f0
	ld (0d0a8h),a		;a9f1   ; 0xD0A8 fila
	push hl			;a9f4
	call 05c7eh		;a9f5   ; dibujo_casilla: El dibujo que toca
	ld c,a			;a9f8
	ld a,(0d0a8h)		;a9f9   ; 0xD0A8 fila
	add a,a			;a9fc   ; por 16
	add a,a			;a9fd
	add a,a			;a9fe
	add a,a			;a9ff
	ld e,a			;aa00
	pop hl			;aa01
	ld (0d0a6h),hl		;aa02   ; 0xD0A6 columna
	add hl,hl			;aa05   ; por 16
	add hl,hl			;aa06
	add hl,hl			;aa07
	add hl,hl			;aa08
	call 064e9h		;aa09   ; en las dos ventanas
	pop af			;aa0c
	inc a			;aa0d
	ld hl,(0d0a6h)		;aa0e   ; 0xD0A6 columna
	jp L_A9EA		;aa11
L_AA14:
	inc hl			;aa14
	jp L_A9DF		;aa15
L_AA18:
	ld hl,0cf24h		;aa18   ; 0xCF24 nivel del ordenador
	ld l,(hl)			;aa1b
	ld h,000h		;aa1c
	add hl,hl			;aa1e   ; por 2: la tabla es de palabras
	ld bc,0a9d4h		;aa1f   ; ropa_t: El color del segundo corredor segun el nivel
	add hl,bc			;aa22
	ld a,(hl)			;aa23   ; la palabra a la que apunta
	inc hl			;aa24
	ld h,(hl)			;aa25
	ld l,a			;aa26
	ld (0c049h),hl		;aa27   ; la paleta aun esta apagada
	ld a,001h		;aa2a   ; 1: 0 se apaga, 1 aparece
	call 09ef0h		;aa2c   ; aparece
	ld a,001h		;aa2f   ; musica 1: la salida
	ld (0cf91h),a		;aa31   ; 0xCF91 musica pedida
	ret			;aa34

; ----------------------------------------------------------------------
; ===== EL FIN DE LA ETAPA =====
; ----------------------------------------------------------------------
llega:		; El corredor HL llega a la meta con la pelota
	ld (0cd06h),hl		;aa35   ; 0xCD06 el que ha ganado
	ex de,hl			;aa38
	ld hl,001f4h		;aa39   ; 5000 puntos
	push de			;aa3c   ; se guarda el segundo parametro
	call 0558eh		;aa3d   ; al marcador
	pop hl			;aa40
	push hl			;aa41
	call letrero_ganador		;aa42   ; y su letrero
	ld a,002h		;aa45   ; musica 2
	ld (0cf91h),a		;aa47   ; 0xCF91 musica pedida
	pop de			;aa4a
	ld hl,0000ah		;aa4b   ; +0x0A estado
	add hl,de			;aa4e
	ld (hl),012h		;aa4f   ; el que gana
	ld hl,00010h		;aa51   ; +0x10 cuenta del estado
	add hl,de			;aa54
	xor a			;aa55
	ld (hl),a			;aa56   ; a cuenta del estado
	ld (0cf20h),a		;aa57   ; y ya no se corre
	ld hl,00008h		;aa5a   ; +0x08 Y
	add hl,de			;aa5d
	ld (hl),0d5h		;aa5e   ; en lo alto
	ld hl,(0cd02h)		;aa60   ; 0xCD02 el otro
	ld bc,0000ah		;aa63   ; +0x0A estado
	add hl,bc			;aa66
	ld (hl),011h		;aa67   ; el que pierde
	ld a,001h		;aa69
	ld (0cf1fh),a		;aa6b   ; esperando el letrero
	ret			;aa6e
pasa_de_etapa:		; Si ha ganado una persona, la siguiente; entre dos jugadores, no pasa de la 10
	ld a,(0cf21h)		;aa6f   ; 0xCF21 es una demostracion
	or a			;aa72
	ret nz			;aa73   ; en la demostracion no se pasa
	ld bc,0001ch		;aa74   ; +0x1C es del ordenador
	add hl,bc			;aa77
	ld a,(hl)			;aa78
	or a			;aa79
	ret nz			;aa7a   ; ha ganado el ordenador: se repite
	ld a,(0cf14h)		;aa7b   ; 0xCF14 etapa, desde 0
	cp 009h		;aa7e   ; la decima
	jp c,L_AA88		;aa80
	ld a,(0ccf9h)		;aa83   ; 0xCCF9 corredor 2: es del ordenador
	or a			;aa86
	ret z			;aa87   ; y a partir de ahi se repite la decima
L_AA88:
	ld hl,0cf14h		;aa88   ; 0xCF14 etapa, desde 0
	inc (hl)			;aa8b
	ret			;aa8c

; ----------------------------------------------------------------------
; DATOS limpia_2_txt: Diez espacios
;   0xaa8d..0xaa98  (11 bytes)
DATA_limpia_2_txt:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,000h	; aa8d            .

; ======================================================================
; CODIGO 0xaa98..0xab7b  (227 bytes)
; ======================================================================


letrero_ganador:		; Borra el lado del que pierde y da la clave
	ld c,041h		;aa98
	push hl			;aa9a
	push bc			;aa9b
	ld bc,00017h		;aa9c   ; +0x17 numero
	add hl,bc			;aa9f
	ld a,00ch		;aaa0
	sub (hl)			;aaa2
	ld c,a			;aaa3
	ld e,016h		;aaa4   ; columna 22
	ld hl,0aa8dh		;aaa6   ; limpia_2_txt: Diez espacios
	ld (0d0a9h),a		;aaa9   ; 0xD0A9 linea del texto
	call 04a49h		;aaac   ; borra lo del otro
	pop bc			;aaaf
	ld a,(0cf14h)		;aab0   ; 0xCF14 etapa, desde 0
	ld hl,0d0a9h		;aab3   ; 0xD0A9 linea del texto
	ld e,(hl)			;aab6
	pop hl			;aab7
	cp 014h		;aab8   ; menos de 20?
	ret nc			;aaba   ; en ROMA no hay
	ld bc,0001ch		;aabb   ; +0x1C es del ordenador
	add hl,bc			;aabe
	ld a,(hl)			;aabf
	or a			;aac0   ; 0?
	jp nz,L_AAD8		;aac1   ; ha ganado el ordenador
	ld a,(0cf14h)		;aac4   ; 0xCF14 etapa, desde 0
	cp 00ah		;aac7   ; entre dos jugadores, claves solo hasta la 10
	jp c,L_AAD3		;aac9
	ld a,(0ccf9h)		;aacc   ; 0xCCF9 corredor 2: es del ordenador
	or a			;aacf   ; 0?
	jp z,L_AAD8		;aad0   ; contra el ordenador, siempre
L_AAD3:
	ld a,001h		;aad3   ; 1 si se cumple
	jp L_AAD9		;aad5
L_AAD8:
	xor a			;aad8   ; 0 si no
L_AAD9:
	call letrero_clave		;aad9   ; la clave
	ret			;aadc
dos_marcadores:		; Los puntos de los dos
	ld c,0b1h		;aadd   ; gris sobre negro: color 0x0B
	push bc			;aadf
	ld c,00bh		;aae0
	push bc			;aae2
	ld c,010h		;aae3   ; columna 16
	ld e,005h		;aae5   ; 5 cifras
	ld hl,(0ccbeh)		;aae7   ; 0xCCBE corredor 1: puntos
	call 04ad3h		;aaea   ; el del 1
	pop bc			;aaed   ; quita los parametros de la pila
	pop bc			;aaee
	ld c,0b1h		;aaef   ; gris sobre negro: color 0x0B
	push bc			;aaf1
	ld c,00ch		;aaf2
	push bc			;aaf4
	ld c,010h		;aaf5   ; columna 16
	ld e,005h		;aaf7   ; 5 cifras
	ld hl,(0cce1h)		;aaf9   ; 0xCCE1 corredor 2: puntos
	call 04ad3h		;aafc   ; y el del 2
	pop bc			;aaff   ; quita los parametros de la pila
	pop bc			;ab00
	ret			;ab01
premio:		; Diez puntos por cada segundo que sobra
	ld (0d0aah),hl		;ab02   ; 0xD0AA el que ha ganado
L_AB05:
	xor a			;ab05
	ld (0c88ch),a		;ab06   ; 0xC88C cuadros pasados
	ld a,(0cf23h)		;ab09   ; 0xCF23 segundos
	dec a			;ab0c
	ld (0cf23h),a		;ab0d   ; 0xCF23 segundos
	inc a			;ab10
	jp nz,L_AB37		;ab11
	ld a,(0cf22h)		;ab14   ; 0xCF22 minutos
	dec a			;ab17
	ld (0cf22h),a		;ab18   ; 0xCF22 minutos
	inc a			;ab1b
	ret z			;ab1c   ; no queda tiempo
	ld a,03bh		;ab1d
	ld (0cf23h),a		;ab1f   ; 0xCF23 segundos
	ld c,0f1h		;ab22   ; blanco sobre negro
	push bc			;ab24
	ld c,00ch		;ab25
	push bc			;ab27
	ld c,003h		;ab28   ; columna 3
	ld e,002h		;ab2a   ; 2 cifras
	ld hl,0cf22h		;ab2c   ; 0xCF22 minutos
	ld l,(hl)			;ab2f
	ld h,000h		;ab30
	call 04ad3h		;ab32   ; los minutos
	pop bc			;ab35   ; quita los parametros de la pila
	pop bc			;ab36
L_AB37:
	ld hl,(0d0aah)		;ab37   ; 0xD0AA el que ha ganado
	inc hl			;ab3a   ; dos bytes mas alla
	inc hl			;ab3b
	inc hl			;ab3c   ; dos bytes mas alla
	inc hl			;ab3d
	ld e,(hl)			;ab3e   ; la palabra a la que apunta
	inc hl			;ab3f
	ld d,(hl)			;ab40
	inc de			;ab41   ; diez puntos mas
	ld (hl),d			;ab42   ; guarda la palabra
	dec hl			;ab43
	ld (hl),e			;ab44
	dec de			;ab45
	ld a,e			;ab46
	and 001h		;ab47
	jp z,L_AB52		;ab49
	ld hl,04000h		;ab4c   ; un pitido de cada dos
	jp L_AB55		;ab4f
L_AB52:
	ld hl,00000h		;ab52   ; si no, 0x0000
L_AB55:
	ld (0cf88h),hl		;ab55   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld c,0f1h		;ab58   ; blanco sobre negro
	push bc			;ab5a
	ld c,00ch		;ab5b
	push bc			;ab5d
	ld c,006h		;ab5e   ; columna 6
	ld e,002h		;ab60   ; 2 cifras
	ld hl,0cf23h		;ab62   ; 0xCF23 segundos
	ld l,(hl)			;ab65
	ld h,000h		;ab66
	call 04ad3h		;ab68   ; los segundos
	pop bc			;ab6b   ; quita los parametros de la pila
	pop bc			;ab6c
	call dos_marcadores		;ab6d   ; los dos marcadores
L_AB70:
	ld a,(0c88ch)		;ab70   ; 0xC88C cuadros pasados
	cp 004h		;ab73   ; cuatro cuadros por segundo de reloj
	jp nc,L_AB05		;ab75
	jp L_AB70		;ab78

; ----------------------------------------------------------------------
; DATOS claves_t: Las 20 claves
;   0xab7b..0xaba3  (40 bytes)
DATA_claves_t:
	defw 0aba3h,0aba8h,0abadh,0abb2h,0abb7h	; ab7b
	defw 0abbch,0abc1h,0abc6h,0abcbh,0abd0h	; ab85
	defw 0abd5h,0abdah,0abdfh,0abe4h,0abe9h	; ab8f
	defw 0abeeh,0abf3h,0abf8h,0abfdh,0ac02h	; ab99

; ----------------------------------------------------------------------
; DATOS claves_txt: TAKE, MOTO, KANE...
;   0xaba3..0xac07  (100 bytes)
DATA_claves_txt:
	defb 054h,041h,04bh,045h,000h	; aba3
	defb 04dh,04fh,054h,04fh,000h	; aba8
	defb 04bh,041h,04eh,045h,000h	; abad
	defb 04dh,041h,054h,053h,000h	; abb2
	defb 055h,049h,059h,04fh,000h	; abb7
	defb 042h,045h,054h,053h,000h	; abbc
	defb 055h,04eh,04fh,044h,000h	; abc1
	defb 041h,04dh,049h,059h,000h	; abc6
	defb 041h,054h,041h,04ah,000h	; abcb
	defb 049h,04dh,04dh,041h,000h	; abd0
	defb 052h,059h,04dh,04fh,000h	; abd5
	defb 052h,049h,04fh,055h,000h	; abda
	defb 045h,044h,041h,04fh,000h	; abdf
	defb 04eh,04fh,04eh,041h,000h	; abe4
	defb 052h,055h,053h,045h,000h	; abe9
	defb 04dh,041h,043h,048h,000h	; abee
	defb 049h,044h,041h,04dh,000h	; abf3
	defb 049h,059h,041h,05ah,000h	; abf8
	defb 041h,04bh,049h,049h,000h	; abfd
	defb 057h,041h,054h,041h,000h	; ac02

; ----------------------------------------------------------------------
; DATOS pw_txt: " PW:"
;   0xac07..0xac12  (11 bytes)
DATA_pw_txt:
	defb 020h,050h,057h,03ah,020h,020h,020h,020h,020h,020h,000h	; ac07   PW:      .

; ----------------------------------------------------------------------
; DATOS interroga_txt: "????"
;   0xac12..0xac17  (5 bytes)
DATA_interroga_txt:
	defb 03fh,03fh,03fh,03fh,000h	; ac12

; ======================================================================
; CODIGO 0xac17..0xac55  (62 bytes)
; ======================================================================


letrero_clave:		; "PW:" y la clave (o ???? si gana el ordenador)
	ld c,0f1h		;ac17   ; blanco sobre negro
	push bc			;ac19
	ld c,e			;ac1a
	ld hl,0d0adh		;ac1b   ; 0xD0AD linea del texto
	ld (hl),e			;ac1e
	ld e,016h		;ac1f   ; columna 22
	ld hl,0ac07h		;ac21   ; pw_txt: " PW
	ld (0d0ach),a		;ac24   ; 0xD0AC hay clave
	call 04a49h		;ac27   ; PW:
	pop bc			;ac2a
	ld c,041h		;ac2b   ; rojo sobre negro: color 4
	push bc			;ac2d
	ld a,(0d0ach)		;ac2e   ; 0xD0AC hay clave
	or a			;ac31   ; 0?
	jp z,L_AC47		;ac32   ; sin clave
	ld hl,0cf14h		;ac35   ; 0xCF14 etapa, desde 0
	ld l,(hl)			;ac38
	ld h,000h		;ac39
	add hl,hl			;ac3b   ; por 2: la tabla es de palabras
	ld bc,0ab7bh		;ac3c   ; claves_t: Las 20 claves
	add hl,bc			;ac3f
	ld a,(hl)			;ac40   ; la palabra a la que apunta
	inc hl			;ac41
	ld h,(hl)			;ac42
	ld l,a			;ac43
	jp L_AC4A		;ac44
L_AC47:
	ld hl,0ac12h		;ac47   ; interroga_txt: "????"
L_AC4A:
	ld a,(0d0adh)		;ac4a   ; 0xD0AD linea del texto
	ld c,a			;ac4d
	ld e,01ah		;ac4e   ; columna 26
	call 04a49h		;ac50   ; en rojo
	pop bc			;ac53
	ret			;ac54

; ----------------------------------------------------------------------
; DATOS comunes_16_t: Las rutinas de las cosas 0x10 a 0x1D
;   0xac55..0xac71  (28 bytes)
DATA_comunes_16_t:
	defw 07dd6h,07dfah,07e68h,07f0eh,07ffdh,07e2ch,07ee3h	; ac55
	defw 080edh,082e5h,083e2h,08427h,08468h,084dbh,07f0eh	; ac63

; ----------------------------------------------------------------------
; DATOS propias_t: Las de las cosas 0 a 5 de cada decorado
;   0xac71..0xace9  (120 bytes)
DATA_propias_t:
	defw 089f3h,08b04h,0855bh,08622h,08660h,00000h	; ac71
	defw 08bc3h,08b04h,0855bh,08622h,08660h,08ca8h	; ac7d
	defw 08d04h,08d71h,0855bh,08622h,08660h,00000h	; ac89
	defw 08de1h,08b04h,0855bh,08622h,08660h,08effh	; ac95
	defw 08f87h,08b04h,0855bh,08622h,08660h,00000h	; aca1
	defw 08bc3h,09013h,0855bh,08622h,08660h,0929fh	; acad
	defw 09079h,08b04h,0855bh,08622h,08660h,09137h	; acb9
	defw 091dch,08b04h,0855bh,08622h,08660h,00000h	; acc5
	defw 089f3h,0929fh,0855bh,08622h,08660h,093d9h	; acd1
	defw 08de1h,08b04h,0855bh,08622h,08660h,00000h	; acdd

; ----------------------------------------------------------------------
; DATOS aleteo_t: Lo que se mueve a los lados el corazon en cada paso
;   0xace9..0xacf9  (16 bytes)
DATA_aleteo_t:
	defw 00000h,00001h,00001h,00001h,00000h,0ffffh,0ffffh,0ffffh	; ace9

; ======================================================================
; CODIGO 0xacf9..0xaf87  (654 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PANTALLA DEL FINAL =====
; ----------------------------------------------------------------------
final:		; 1.800 pasos: el que tiene mas puntos espera, ella llega corriendo y le da un beso; corazon y ramos
	call a_la_salida		;acf9   ; como si fuera otra etapa
	ld c,000h		;acfc   ; con 0x00
	ld de,01000h		;acfe   ; 0x1000 bytes
	ld hl,0d0ceh		;ad01   ; sin mapa: solo el fondo
	call 06c50h		;ad04   ; el mapa, vacio
	ld a,002h		;ad07
	call esconde_todos		;ad09   ; esconde_todos: Los 32 sprites de una tabla fuera de la vista, y los colores del conto
	xor a			;ad0c
	call esconde_todos		;ad0d   ; esconde_todos: Los 32 sprites de una tabla fuera de la vista, y los colores del conto
	ld c,061h		;ad10   ; segundo 0x61
	ld e,024h		;ad12   ; primer color 0x24
	xor a			;ad14   ; corredor o grupo 0
	call 043e1h		;ad15   ; colores_corredor: Los dos colores del corredor A en sus cuatro sprites, en las dos tabla
	ld c,061h		;ad18   ; segundo 0x61
	ld e,022h		;ad1a   ; primer color 0x22
	ld a,001h		;ad1c   ; corredor o grupo 1
	call 043e1h		;ad1e   ; colores_corredor: Los dos colores del corredor A en sus cuatro sprites, en las dos tabla
	ld c,061h		;ad21   ; segundo 0x61
	ld e,022h		;ad23   ; primer color 0x22
	ld a,004h		;ad25   ; corredor o grupo 4
	call 043e1h		;ad27   ; y ella, con los mismos colores
	call prepara_corazon		;ad2a   ; el corazon
	xor a			;ad2d
	ld (0d0b2h),a		;ad2e   ; los ramos no han salido
	ld hl,(0ccbeh)		;ad31   ; 0xCCBE corredor 1: puntos
	ex de,hl			;ad34
	ld hl,(0cce1h)		;ad35   ; 0xCCE1 corredor 2: puntos
	ld a,e			;ad38   ; compara dos numeros de 16 bits
	sub l			;ad39
	ld a,d			;ad3a
	sbc a,h			;ad3b
	jp nc,L_AD44		;ad3c   ; mas puntos el segundo: se cambian
	ld a,001h		;ad3f   ; 1 si se cumple
	jp L_AD45		;ad41
L_AD44:
	xor a			;ad44   ; 0 si no
L_AD45:
	ld l,a			;ad45   ; A, a 16 bits
	ld h,000h		;ad46
	ld c,l			;ad48
	ld b,h			;ad49
	add hl,hl			;ad4a   ; por 2
	ld e,l			;ad4b
	ld d,h			;ad4c
	add hl,hl			;ad4d   ; por 16
	add hl,hl			;ad4e
	add hl,hl			;ad4f
	add hl,hl			;ad50
	add hl,bc			;ad51
	add hl,de			;ad52
	ld bc,0ccbah		;ad53   ; 0xCCBA corredor 1
	add hl,bc			;ad56
	ld (0d0b6h),hl		;ad57   ; 0xD0B6 el que tiene mas puntos
	push hl			;ad5a
	xor 001h		;ad5b
	ld l,a			;ad5d   ; A, a 16 bits
	ld h,000h		;ad5e
	ld c,l			;ad60
	ld b,h			;ad61
	add hl,hl			;ad62   ; por 2
	ld e,l			;ad63
	ld d,h			;ad64
	add hl,hl			;ad65   ; por 16
	add hl,hl			;ad66
	add hl,hl			;ad67
	add hl,hl			;ad68
	add hl,bc			;ad69
	add hl,de			;ad6a
	ld bc,0ccbah		;ad6b   ; 0xCCBA corredor 1
	add hl,bc			;ad6e
	ld (0d0b8h),hl		;ad6f   ; el otro
	pop de			;ad72
	push hl			;ad73
	ld l,e			;ad74
	ld h,d			;ad75
	ld (hl),070h		;ad76   ; el ganador, en la X 112
	inc hl			;ad78
	ld (hl),000h		;ad79
	ld hl,00016h		;ad7b   ; +0x16 X en la pantalla
	add hl,de			;ad7e
	ld (hl),070h		;ad7f   ; X en la pantalla = 0x70
	ex de,hl			;ad81
	ld c,(hl)			;ad82   ; la palabra a la que apunta
	inc hl			;ad83
	ld b,(hl)			;ad84
	inc bc			;ad85
	inc bc			;ad86
	inc bc			;ad87
	inc bc			;ad88
	ld l,c			;ad89
	ld h,b			;ad8a
	ld (0d0c0h),hl		;ad8b   ; 0xD0C0 corazon: X
	ld a,0d0h		;ad8e   ; el corazon, abajo
	ld (0d0bbh),a		;ad90   ; 0xD0BB corazon: Y
	pop de			;ad93
	ld hl,00002h		;ad94   ; +0x02 X de su ventana
	add hl,de			;ad97
	ld (hl),060h		;ad98   ; X de su ventana = 0x60
	inc hl			;ad9a
	ld (hl),000h		;ad9b
	ld hl,00016h		;ad9d   ; +0x16 X en la pantalla
	add hl,de			;ada0
	ld (hl),070h		;ada1   ; X en la pantalla = 0x70
	ex de,hl			;ada3
	ld (hl),0d0h		;ada4   ; el otro, en la 208
	inc hl			;ada6
	ld (hl),000h		;ada7
	ld hl,00160h		;ada9   ; ella, en la 352
	ld (0d0beh),hl		;adac   ; 0xD0BE ella: X
	ld a,0d0h		;adaf
	ld (0d0bah),a		;adb1   ; 0xD0BA ella: Y
	call texto_final		;adb4   ; el texto
	call pinta_campo		;adb7   ; la sala
	ld a,009h		;adba   ; musica 9
	ld (0cf91h),a		;adbc   ; 0xCF91 musica pedida
	ld hl,00000h		;adbf
	ld (0d0bch),hl		;adc2   ; 0xD0BC ella: dibujo
	ld hl,00708h		;adc5   ; 1.800 pasos
L_ADC8:
	dec hl			;adc8
	ld a,l			;adc9   ; HL es 0?
	or h			;adca
	jp z,L_AF27		;adcb   ; se acabo
	ld a,(0cf15h)		;adce   ; 0xCF15 a que corredor le toca
	xor 001h		;add1
	ld (0cf15h),a		;add3   ; 0xCF15 a que corredor le toca
	push hl			;add6
	ld hl,(0cd02h)		;add7   ; 0xCD02 el otro
	push hl			;adda
	ld hl,(0cd00h)		;addb   ; los dos corredores se turnan
	ld (0cd02h),hl		;adde   ; 0xCD02 el otro
	pop hl			;ade1
	ld (0cd00h),hl		;ade2   ; 0xCD00 el corredor que se mueve
	ex de,hl			;ade5
	ld hl,(0d0b6h)		;ade6   ; 0xD0B6 el que tiene mas puntos
	ex de,hl			;ade9
	push de			;adea   ; se guarda el segundo parametro
	ld a,l			;adeb
	cp e			;adec
	jp nz,L_ADF2		;aded
	ld a,h			;adf0
	cp d			;adf1
L_ADF2:
	jp nz,L_AE20		;adf2
	ld a,(0cf17h)		;adf5   ; 0xCF17 cuenta de pasos
	and 010h		;adf8
	jp nz,L_AE11		;adfa   ; cada 16 pasos cambia
	ex de,hl			;adfd
	ld c,(hl)			;adfe   ; la palabra a la que apunta
	inc hl			;adff
	ld b,(hl)			;ae00
	ld hl,00050h		;ae01
	add hl,bc			;ae04
	ex de,hl			;ae05
	ld hl,(0d0beh)		;ae06   ; 0xD0BE ella: X
	ex de,hl			;ae09
	ld a,e			;ae0a   ; compara dos numeros de 16 bits
	sub l			;ae0b
	ld a,d			;ae0c
	sbc a,h			;ae0d
	jp nc,L_AE17		;ae0e   ; aun esta lejos
L_AE11:
	ld hl,0af00h		;ae11   ; el ganador salta cuando ella esta a 80 puntos
	jp L_AE1A		;ae14
L_AE17:
	ld hl,0ad80h		;ae17   ; y si no, la espera de pie
L_AE1A:
	ld (0cf28h),hl		;ae1a   ; 0xCF28 dibujo del corredor
	jp L_AE52		;ae1d
L_AE20:
	ld bc,0b44fh		;ae20   ; ella_beso: Ella, dando el beso
	ld hl,(0d0bch)		;ae23   ; 0xD0BC ella: dibujo
	ld a,l			;ae26   ; son la misma ficha?
	cp c			;ae27
	jp nz,L_AE2D		;ae28
	ld a,h			;ae2b
	cp b			;ae2c
L_AE2D:
	jp nz,L_AE36		;ae2d   ; le esta besando
	ld hl,0ac80h		;ae30   ; 0xAC80: se inclina
	jp L_AE4F		;ae33
L_AE36:
	ld hl,(0d0b8h)		;ae36   ; 0xD0B8 el que tiene menos
	ex de,hl			;ae39
	ld hl,(0d0beh)		;ae3a   ; 0xD0BE ella: X
	ex de,hl			;ae3d
	ld a,(hl)			;ae3e
	sub e			;ae3f
	inc hl			;ae40
	ld a,(hl)			;ae41
	sbc a,d			;ae42
	jp nc,L_AE4C		;ae43   ; ella ya ha pasado
	ld hl,0a700h		;ae46   ; el otro la mira pasar
	jp L_AE4F		;ae49
L_AE4C:
	ld hl,0a180h		;ae4c   ; si no, 0xa180
L_AE4F:
	ld (0cf28h),hl		;ae4f   ; 0xCF28 dibujo del corredor
L_AE52:
	ld e,000h		;ae52
	ld hl,(0cd00h)		;ae54   ; 0xCD00 el corredor que se mueve
	call 065d3h		;ae57   ; lo pinta
	pop hl			;ae5a
	ld c,(hl)			;ae5b   ; la palabra a la que apunta
	inc hl			;ae5c
	ld b,(hl)			;ae5d
	ld hl,0000eh		;ae5e
	add hl,bc			;ae61
	ex de,hl			;ae62
	ld hl,(0d0beh)		;ae63   ; 0xD0BE ella: X
	ex de,hl			;ae66
	ld a,l			;ae67   ; compara dos numeros de 16 bits
	sub e			;ae68
	ld a,h			;ae69
	sbc a,d			;ae6a
	jp nc,L_AE8B		;ae6b   ; ya esta con el
	dec de			;ae6e   ; ella, dos puntos por paso
	dec de			;ae6f
	ex de,hl			;ae70
	ld (0d0beh),hl		;ae71   ; 0xD0BE ella: X
	ld a,(0cf17h)		;ae74   ; 0xCF17 cuenta de pasos
	and 004h		;ae77
	jp z,L_AE82		;ae79
	ld hl,0b34fh		;ae7c   ; los dos dibujos de correr
	jp L_AE85		;ae7f
L_AE82:
	ld hl,0b3cfh		;ae82   ; ella_2: El otro paso
L_AE85:
	ld (0d0bch),hl		;ae85   ; 0xD0BC ella: dibujo
	jp L_AEDC		;ae88
L_AE8B:
	ld hl,(0d0bbh)		;ae8b   ; 0xD0BB corazon: Y
	ld a,l			;ae8e
	cp 091h		;ae8f   ; el corazon sube hasta la linea 0x90
	jp c,L_AEC9		;ae91   ; el corazon ha acabado
	ld a,(0cf17h)		;ae94   ; 0xCF17 cuenta de pasos
	and 001h		;ae97
	jp z,L_AED6		;ae99   ; uno si y otro no
	dec l			;ae9c
	ld a,l			;ae9d
	ld (0d0bbh),a		;ae9e   ; 0xD0BB corazon: Y
	ld a,l			;aea1
	inc a			;aea2
	ld e,a			;aea3
	push de			;aea4   ; se guarda el segundo parametro
	ld a,(0cf17h)		;aea5   ; 0xCF17 cuenta de pasos
	rrca			;aea8   ; entre 2
	and 07fh		;aea9
	and 007h		;aeab
	ld l,a			;aead   ; A, a 16 bits
	ld h,000h		;aeae
	add hl,hl			;aeb0   ; por 2: la tabla es de palabras
	ld bc,0ace9h		;aeb1   ; aleteo_t: Lo que se mueve a los lados el corazon en cada paso
	add hl,bc			;aeb4
	ld a,(hl)			;aeb5   ; la palabra a la que apunta
	inc hl			;aeb6
	ld h,(hl)			;aeb7
	ld l,a			;aeb8
	ex de,hl			;aeb9
	ld hl,(0d0c0h)		;aeba   ; 0xD0C0 corazon: X
	ex de,hl			;aebd
	add hl,de			;aebe
	ld (0d0c0h),hl		;aebf   ; 0xD0C0 corazon: X
	pop de			;aec2
	call pinta_corazon		;aec3   ; lo pinta
	jp L_AED6		;aec6
L_AEC9:
	ld a,(0d0b2h)		;aec9   ; 0xD0B2 ramos: Y
	or a			;aecc   ; 0?
	jp nz,L_AED3		;aecd   ; ya estan los ramos
	call prepara_ramos		;aed0   ; los prepara
L_AED3:
	call mueve_ramos		;aed3   ; y los mueve
L_AED6:
	ld hl,0b44fh		;aed6   ; el dibujo del beso
	ld (0d0bch),hl		;aed9   ; 0xD0BC ella: dibujo
L_AEDC:
	push hl			;aedc
	ld a,(0d0bah)		;aedd   ; 0xD0BA ella: Y
	ld c,a			;aee0
	ld hl,(0d0beh)		;aee1   ; 0xD0BE ella: X
	ex de,hl			;aee4
	pop hl			;aee5
	call pinta_ella		;aee6   ; la pinta a ella
	ld a,(0cf17h)		;aee9   ; 0xCF17 cuenta de pasos
	and 03fh		;aeec
	cp 001h		;aeee   ; cuatro veces cada 64 pasos, un destello
	jp z,L_AF02		;aef0   ; el primero
	cp 023h		;aef3   ; es 35?
	jp z,L_AF02		;aef5
	cp 028h		;aef8   ; es 40?
	jp z,L_AF02		;aefa
	cp 035h		;aefd   ; es 53?
	jp nz,L_AF08		;aeff   ; y el cuarto
L_AF02:
	call destello		;af02   ; destello: Cuatro colores en blanco un cuadro, como el flas de una camara
	jp L_AF1F		;af05
L_AF08:
	push af			;af08
	call 044fbh		;af09   ; dos cuadros por paso, como en la carrera
	pop af			;af0c
	and 007h		;af0d
	jp nz,L_AF1F		;af0f
	ld a,(0cf17h)		;af12   ; 0xCF17 cuenta de pasos
	rrca			;af15   ; entre 8
	rrca			;af16
	rrca			;af17
	and 01fh		;af18
	and 00fh		;af1a
	call 04508h		;af1c   ; los colores de la sala
L_AF1F:
	ld hl,0cf17h		;af1f   ; 0xCF17 cuenta de pasos
	inc (hl)			;af22
	pop hl			;af23
	jp L_ADC8		;af24
L_AF27:
	call 0685dh		;af27   ; b01 apaga_sonido: Todo a cero, y a tocar la musica 0x0A, que es silencio
	xor a			;af2a   ; 0: 0 se apaga, 1 aparece
	call 09ef0h		;af2b   ; se apaga
	ret			;af2e
destello:		; Cuatro colores en blanco un cuadro, como el flas de una camara
	xor a			;af2f
	ld (0c88ch),a		;af30   ; 0xC88C cuadros pasados
L_AF33:
	ld a,(0c88ch)		;af33   ; 0xC88C cuadros pasados
	or a			;af36   ; 0?
	jp z,L_AF33		;af37   ; que empiece el cuadro
	ld de,00777h		;af3a   ; 0x0777
	ld a,001h		;af3d   ; color 1
	call 04e0bh		;af3f   ; color: Color A de la paleta = DE
	ld de,00777h		;af42   ; 0x0777
	ld a,002h		;af45   ; color 2
	call 04e0bh		;af47   ; color: Color A de la paleta = DE
	ld de,00777h		;af4a   ; 0x0777
	ld a,004h		;af4d   ; color 4
	call 04e0bh		;af4f   ; color: Color A de la paleta = DE
	ld de,00777h		;af52   ; 0x0777
	ld a,00eh		;af55   ; color 14
	call 04e0bh		;af57   ; color: Color A de la paleta = DE
L_AF5A:
	ld a,(0c88ch)		;af5a   ; 0xC88C cuadros pasados
	cp 002h		;af5d   ; menos de 2?
	jp c,L_AF5A		;af5f   ; dos cuadros
	ld hl,(0c047h)		;af62   ; 0xC047 color 1
	ex de,hl			;af65
	ld a,001h		;af66   ; color 1
	call 04e0bh		;af68   ; y como estaban
	ld hl,(0c049h)		;af6b   ; 0xC049 color 2: la ropa del segundo corredor
	ex de,hl			;af6e
	ld a,002h		;af6f   ; color 2
	call 04e0bh		;af71   ; color: Color A de la paleta = DE
	ld hl,(0c04dh)		;af74   ; 0xC04D color 4
	ex de,hl			;af77
	ld a,004h		;af78   ; color 4
	call 04e0bh		;af7a   ; color: Color A de la paleta = DE
	ld hl,(0c061h)		;af7d   ; 0xC061 color 14
	ex de,hl			;af80
	ld a,00eh		;af81   ; color 14
	call 04e0bh		;af83   ; color: Color A de la paleta = DE
	ret			;af86

; ----------------------------------------------------------------------
; DATOS final_1_txt: " CONGRATURATIONS!!!" (con R, asi en la ROM)
;   0xaf87..0xafa8  (33 bytes)
DATA_final_1_txt:
	defb 020h,043h,04fh,04eh,047h,052h,041h,054h,055h,052h,041h,054h,049h,04fh,04eh,053h	; af87   CONGRATURATIONS
	defb 021h,021h,021h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h	; af97  !!!
	defb 000h	; afa7

; ----------------------------------------------------------------------
; DATOS final_2_txt: " YOU ARE A REAL SUPER RUNNER!!"
;   0xafa8..0xafc9  (33 bytes)
DATA_final_2_txt:
	defb 020h,059h,04fh,055h,020h,041h,052h,045h,020h,041h,020h,052h,045h,041h,04ch,020h	; afa8   YOU ARE A REAL
	defb 053h,055h,050h,045h,052h,020h,052h,055h,04eh,04eh,045h,052h,021h,021h,020h,020h	; afb8  SUPER RUNNER!!
	defb 000h	; afc8

; ======================================================================
; CODIGO 0xafc9..0xb32f  (870 bytes)
; ======================================================================


texto_final:		; Las dos lineas
	ld c,0f1h		;afc9   ; blanco sobre negro
	push bc			;afcb
	ld c,00bh		;afcc   ; linea 11
	ld e,000h		;afce   ; columna 0
	ld hl,0af87h		;afd0   ; final_1_txt: " CONGRATURATIONS!!!"
	call 04a49h		;afd3   ; una linea
	pop bc			;afd6
	ld c,0f1h		;afd7   ; blanco sobre negro
	push bc			;afd9
	ld c,00ch		;afda   ; linea 12
	ld e,000h		;afdc   ; columna 0
	ld hl,0afa8h		;afde   ; final_2_txt: " YOU ARE A REAL SUPER RUNNER!!"
	call 04a49h		;afe1   ; y la otra
	pop bc			;afe4
	ret			;afe5
prepara_ramos:		; Los dos ramos de flores
	ld a,014h		;afe6
	ld (0d0b4h),a		;afe8   ; 0xD0B4 ramos: cuenta
	ld a,010h		;afeb
	ld (0d0b5h),a		;afed   ; 0xD0B5 ramo 2: cuenta
	ld a,0c0h		;aff0
	ld (0d0b3h),a		;aff2   ; 0xD0B3 ramo 2: Y
	ld (0d0b2h),a		;aff5   ; 0xD0B2 ramos: Y
	ld c,040h		;aff8   ; 64 bytes
	ld de,03a80h		;affa   ; a la VRAM 0x3A80
	ld hl,0b4cfh		;affd   ; ramo_1: Un ramo
	call 04d4ch		;b000   ; los dibujos del primero
	ld c,040h		;b003   ; 64 bytes
	ld de,03ac0h		;b005   ; a la VRAM 0x3AC0
	ld hl,0b51fh		;b008   ; ramo_2: El otro
	call 04d4ch		;b00b   ; y los del segundo
	ld c,001h		;b00e   ; tablas 1
	ld de,0b4efh		;b010
	ld a,014h		;b013   ; sprite 20
	call 04313h		;b015   ; sus colores, en los dos sprites de cada tabla
	ld c,002h		;b018   ; tablas 2
	ld de,0b4efh		;b01a
	ld a,016h		;b01d   ; sprite 22
	call 04313h		;b01f   ; colores_figura: Los 16 colores por linea de un sprite
	ld c,001h		;b022   ; tablas 1
	ld de,0b53fh		;b024
	ld a,016h		;b027   ; sprite 22
	call 04313h		;b029   ; colores_figura: Los 16 colores por linea de un sprite
	ld c,002h		;b02c   ; tablas 2
	ld de,0b53fh		;b02e
	ld a,014h		;b031   ; sprite 20
	call 04313h		;b033   ; colores_figura: Los 16 colores por linea de un sprite
	ld c,001h		;b036   ; tablas 1
	ld de,0b4efh		;b038
	ld a,01ch		;b03b   ; sprite 28
	call 04313h		;b03d   ; colores_figura: Los 16 colores por linea de un sprite
	ld c,002h		;b040   ; tablas 2
	ld de,0b4efh		;b042
	ld a,01eh		;b045   ; sprite 30
	call 04313h		;b047   ; colores_figura: Los 16 colores por linea de un sprite
	ld c,001h		;b04a   ; tablas 1
	ld de,0b53fh		;b04c
	ld a,01eh		;b04f   ; sprite 30
	call 04313h		;b051   ; colores_figura: Los 16 colores por linea de un sprite
	ld c,002h		;b054   ; tablas 2
	ld de,0b53fh		;b056
	ld a,01ch		;b059   ; sprite 28
	call 04313h		;b05b   ; colores_figura: Los 16 colores por linea de un sprite
	ret			;b05e
mueve_ramos:		; Vuelan de lado a lado con la tabla del salto
	ld e,000h		;b05f
L_B061:
	ld a,e			;b061
	cp 002h		;b062   ; menos de 2?
	ret nc			;b064   ; los dos
	ld l,e			;b065
	ld h,000h		;b066
	ld bc,0d0b4h		;b068   ; 0xD0B4 ramos: cuenta
	add hl,bc			;b06b
	ld a,(hl)			;b06c
	push de			;b06d   ; se guarda el segundo parametro
	cp 014h		;b06e   ; 20 pasos
	jp nz,L_B0A3		;b070
	ld l,e			;b073
	ld h,000h		;b074
	ld bc,0d0b4h		;b076   ; 0xD0B4 ramos: cuenta
	add hl,bc			;b079
	ld (hl),0ffh		;b07a   ; y vuelve a empezar
	ld l,e			;b07c
	ld h,000h		;b07d
	ld bc,0d0b2h		;b07f   ; 0xD0B2 ramos: Y
	add hl,bc			;b082
	ld (hl),0e0h		;b083   ; desde abajo
	inc e			;b085   ; e es 0?
	dec e			;b086
	jp z,L_B090		;b087
	ld hl,000b0h		;b08a   ; el segundo, por la derecha
	jp L_B093		;b08d
L_B090:
	ld hl,00030h		;b090   ; el primero, por la izquierda
L_B093:
	push hl			;b093
	ld l,e			;b094
	ld h,000h		;b095
	add hl,hl			;b097   ; por 2: la tabla es de palabras
	ld bc,0d0aeh		;b098   ; 0xD0AE ramos: X
	add hl,bc			;b09b
	pop de			;b09c
	ld (hl),e			;b09d   ; guarda la palabra
	inc hl			;b09e
	ld (hl),d			;b09f
	jp L_B0E3		;b0a0
L_B0A3:
	cp 010h		;b0a3   ; menos de 16?
	jp nc,L_B0BD		;b0a5   ; los 16 primeros, sube y baja
	ld l,e			;b0a8
	ld h,000h		;b0a9
	ld bc,0d0b2h		;b0ab   ; 0xD0B2 ramos: Y
	add hl,bc			;b0ae
	push hl			;b0af
	push af			;b0b0
	ld a,(hl)			;b0b1
	pop hl			;b0b2
	ld l,h			;b0b3
	ld h,000h		;b0b4
	ld bc,06189h		;b0b6   ; salto_t: El salto
	add hl,bc			;b0b9
	add a,(hl)			;b0ba
	pop hl			;b0bb
	ld (hl),a			;b0bc
L_B0BD:
	ld l,e			;b0bd
	ld h,000h		;b0be
	add hl,hl			;b0c0   ; por 2: la tabla es de palabras
	ld bc,0d0aeh		;b0c1   ; 0xD0AE ramos: X
	add hl,bc			;b0c4
	ld a,e			;b0c5
	ld (0d0c2h),a		;b0c6   ; 0xD0C2 ramo
	ld e,(hl)			;b0c9   ; la palabra a la que apunta
	inc hl			;b0ca
	ld d,(hl)			;b0cb
	push hl			;b0cc
	ld a,(0d0c2h)		;b0cd   ; 0xD0C2 ramo
	or a			;b0d0   ; 0?
	jp z,L_B0DA		;b0d1
	ld hl,0fffch		;b0d4   ; cuatro hacia el otro lado
	jp L_B0DD		;b0d7
L_B0DA:
	ld hl,00004h		;b0da   ; cuatro puntos
L_B0DD:
	add hl,de			;b0dd
	ex de,hl			;b0de
	pop hl			;b0df
	ld (hl),d			;b0e0   ; guarda la palabra
	dec hl			;b0e1
	ld (hl),e			;b0e2
L_B0E3:
	dec sp			;b0e3   ; recupera A de la pila
	pop af			;b0e4
	inc sp			;b0e5
	ld (0d0c2h),a		;b0e6   ; 0xD0C2 ramo
	push af			;b0e9
	add a,a			;b0ea   ; por 8
	add a,a			;b0eb
	add a,a			;b0ec
	add a,050h		;b0ed
	ld c,a			;b0ef
	push bc			;b0f0
	ld hl,(0d0c2h)		;b0f1   ; 0xD0C2 ramo
	ld h,000h		;b0f4
	ld a,l			;b0f6
	ld (0d0c2h),a		;b0f7   ; 0xD0C2 ramo
	add hl,hl			;b0fa   ; por 2: la tabla es de palabras
	ld bc,0d0aeh		;b0fb   ; 0xD0AE ramos: X
	add hl,bc			;b0fe
	ld e,(hl)			;b0ff   ; la palabra a la que apunta
	inc hl			;b100
	ld d,(hl)			;b101
	ld hl,(0ccbch)		;b102   ; 0xCCBC corredor 1: X de su ventana
	ld a,e			;b105   ; resta de 16 bits
	sub l			;b106
	ld e,a			;b107
	ld a,d			;b108
	sbc a,h			;b109
	ld d,a			;b10a
	push de			;b10b   ; se guarda el segundo parametro
	ld hl,0d0c2h		;b10c   ; 0xD0C2 ramo
	ld e,(hl)			;b10f
	ld l,e			;b110
	ld h,000h		;b111
	ld bc,0d0b2h		;b113   ; 0xD0B2 ramos: Y
	add hl,bc			;b116
	ld a,(hl)			;b117
	ld hl,0ccc3h		;b118   ; 0xCCC3 corredor 1: Y de su ventana
	sub (hl)			;b11b
	ld hl,0cccch		;b11c   ; 0xCCCC corredor 1: primera linea de su ventana
	add a,(hl)			;b11f
	ld c,a			;b120
	ld a,e			;b121
	add a,a			;b122   ; por 2
	add a,014h		;b123
	pop de			;b125
	call pinta_16		;b126   ; en la ventana 1
	pop bc			;b129
	pop hl			;b12a
	ld l,h			;b12b
	ld a,l			;b12c
	add a,a			;b12d   ; por 8
	add a,a			;b12e
	add a,a			;b12f
	add a,050h		;b130
	ld c,a			;b132
	push hl			;b133
	push bc			;b134
	ld h,000h		;b135
	ld a,l			;b137
	ld (0d0c2h),a		;b138   ; 0xD0C2 ramo
	add hl,hl			;b13b   ; por 2: la tabla es de palabras
	ld bc,0d0aeh		;b13c   ; 0xD0AE ramos: X
	add hl,bc			;b13f
	ld e,(hl)			;b140   ; la palabra a la que apunta
	inc hl			;b141
	ld d,(hl)			;b142
	ld hl,(0ccdfh)		;b143   ; 0xCCDF corredor 2: X de su ventana
	ld a,e			;b146   ; resta de 16 bits
	sub l			;b147
	ld e,a			;b148
	ld a,d			;b149
	sbc a,h			;b14a
	ld d,a			;b14b
	push de			;b14c   ; se guarda el segundo parametro
	ld hl,0d0c2h		;b14d   ; 0xD0C2 ramo
	ld e,(hl)			;b150
	ld l,e			;b151
	ld h,000h		;b152
	ld bc,0d0b2h		;b154   ; 0xD0B2 ramos: Y
	add hl,bc			;b157
	ld a,(hl)			;b158
	ld hl,0cce6h		;b159   ; 0xCCE6 corredor 2: Y de su ventana
	sub (hl)			;b15c
	ld hl,0ccefh		;b15d   ; 0xCCEF corredor 2: primera linea de su ventana
	add a,(hl)			;b160
	ld c,a			;b161
	ld a,e			;b162
	add a,a			;b163   ; por 2
	add a,01ch		;b164
	pop de			;b166
	call pinta_16		;b167   ; y en la 2
	pop bc			;b16a
	pop de			;b16b
	ld l,e			;b16c
	ld h,000h		;b16d
	ld bc,0d0b4h		;b16f   ; 0xD0B4 ramos: cuenta
	add hl,bc			;b172
	inc (hl)			;b173
	inc e			;b174
	jp L_B061		;b175
pinta_corazon:		; El corazon en las dos ventanas
	ld a,e			;b178
	ex de,hl			;b179
	ld c,078h		;b17a
	push bc			;b17c
	ld hl,0ccc3h		;b17d   ; 0xCCC3 corredor 1: Y de su ventana
	ld (0d0c5h),a		;b180   ; 0xD0C5 Y
	sub (hl)			;b183
	ld hl,0cccch		;b184   ; 0xCCCC corredor 1: primera linea de su ventana
	add a,(hl)			;b187
	ld c,a			;b188
	ld hl,(0ccbch)		;b189   ; 0xCCBC corredor 1: X de su ventana
	ex de,hl			;b18c
	ld (0d0c3h),hl		;b18d   ; 0xD0C3 X
	ex de,hl			;b190
	ld a,e			;b191   ; resta de 16 bits
	sub l			;b192
	ld e,a			;b193
	ld a,d			;b194
	sbc a,h			;b195
	ld d,a			;b196
	ld a,01ch		;b197   ; sprite 28
	call pinta_16		;b199   ; en la ventana 1
	pop bc			;b19c
	ld c,078h		;b19d
	push bc			;b19f
	ld a,(0d0c5h)		;b1a0   ; 0xD0C5 Y
	ld hl,0cce6h		;b1a3   ; 0xCCE6 corredor 2: Y de su ventana
	sub (hl)			;b1a6
	ld hl,0ccefh		;b1a7   ; 0xCCEF corredor 2: primera linea de su ventana
	add a,(hl)			;b1aa
	ld c,a			;b1ab
	ld hl,(0ccdfh)		;b1ac   ; 0xCCDF corredor 2: X de su ventana
	ex de,hl			;b1af
	ld hl,(0d0c3h)		;b1b0   ; 0xD0C3 X
	ex de,hl			;b1b3
	ld a,e			;b1b4   ; resta de 16 bits
	sub l			;b1b5
	ld e,a			;b1b6
	ld a,d			;b1b7
	sbc a,h			;b1b8
	ld d,a			;b1b9
	ld a,01eh		;b1ba   ; sprite 30
	call pinta_16		;b1bc   ; y en la 2
	pop bc			;b1bf
	ret			;b1c0
pinta_16:		; Un cuadro de 16 x 16 en las dos tablas de sprites
	ld hl,0d0c7h		;b1c1   ; 0xD0C7 Y
	ld (hl),c			;b1c4
	ld (0d0c6h),a		;b1c5   ; 0xD0C6 sprite
	ld a,e			;b1c8   ; compara DE con 0x0101
	sub 001h		;b1c9
	ld a,d			;b1cb
	sbc a,001h		;b1cc
	jp c,L_B1D7		;b1ce   ; se sale por la derecha
	ld c,0c0h		;b1d1   ; debajo de la pantalla
	ld hl,0d0c7h		;b1d3   ; 0xD0C7 Y
	ld (hl),c			;b1d6
L_B1D7:
	push de			;b1d7   ; se guarda el segundo parametro
	ld e,00eh		;b1d8   ; R#14
	ld a,002h		;b1da   ; = 0x02
	call 041afh		;b1dc   ; registro_vdp: R#E = A
	ld a,(0d0c7h)		;b1df   ; 0xD0C7 Y
	dec a			;b1e2
	pop de			;b1e3
	push de			;b1e4   ; se guarda el segundo parametro
	ld d,e			;b1e5
	ld e,a			;b1e6
	push af			;b1e7
	ld hl,00006h		;b1e8   ; el parametro de la pila, 0x0006
	add hl,sp			;b1eb
	ld c,(hl)			;b1ec
	ld a,(0d0c6h)		;b1ed   ; 0xD0C6 sprite
	ld (0d0c6h),a		;b1f0   ; 0xD0C6 sprite
	add a,a			;b1f3   ; por 4
	add a,a			;b1f4
	ld l,a			;b1f5   ; A, a 16 bits
	ld h,000h		;b1f6
	ld a,h			;b1f8
	or 01eh		;b1f9   ; la tabla de atributos, 0x1E00
	ld h,a			;b1fb
	call 04cf3h		;b1fc   ; la segunda tabla
	ld e,00eh		;b1ff   ; R#14
	xor a			;b201   ; = 0x00
	call 041afh		;b202   ; registro_vdp: R#E = A
	pop af			;b205
	pop de			;b206
	ld d,e			;b207
	ld e,a			;b208
	ld hl,00002h		;b209   ; el parametro de la pila, 0x0002
	add hl,sp			;b20c
	ld c,(hl)			;b20d
	ld a,(0d0c6h)		;b20e   ; 0xD0C6 sprite
	rrca			;b211   ; entre 2
	and 07fh		;b212
	xor 001h		;b214
	add a,a			;b216   ; por 8
	add a,a			;b217
	add a,a			;b218
	ld l,a			;b219   ; A, a 16 bits
	ld h,000h		;b21a
	ld a,h			;b21c
	or 01eh		;b21d   ; la tabla de atributos, 0x1E00
	ld h,a			;b21f
	call 04cf3h		;b220   ; y la primera
	ret			;b223
prepara_corazon:		; Sus patrones y colores
	ld c,040h		;b224   ; 64 bytes
	ld de,03bc0h		;b226   ; a la VRAM 0x3BC0
	ld hl,0b56fh		;b229   ; corazon: El corazon
	call 04d4ch		;b22c   ; el dibujo
	ld c,003h		;b22f   ; tablas 3
	ld de,0b58fh		;b231
	ld a,01ch		;b234   ; sprite 28
	call 04313h		;b236   ; y los colores
	ld c,003h		;b239   ; tablas 3
	ld de,0b58fh		;b23b
	ld a,01eh		;b23e   ; sprite 30
	call 04313h		;b240   ; colores_figura: Los 16 colores por linea de un sprite
	ret			;b243
pinta_ella:		; Ella en las dos ventanas
	push bc			;b244
	ex de,hl			;b245
	ld (0d0c8h),hl		;b246   ; 0xD0C8 X
	ex de,hl			;b249
	ld de,03900h		;b24a   ; a la VRAM 0x3900
	ld c,080h		;b24d   ; 128 bytes
	call 04d4ch		;b24f   ; sus 128 bytes
	dec sp			;b252   ; recupera A de la pila
	pop af			;b253
	inc sp			;b254
	ld hl,0ccc3h		;b255   ; 0xCCC3 corredor 1: Y de su ventana
	push af			;b258
	sub (hl)			;b259
	ld hl,0cccch		;b25a   ; 0xCCCC corredor 1: primera linea de su ventana
	add a,(hl)			;b25d
	ld c,a			;b25e
	ld hl,(0ccbch)		;b25f   ; 0xCCBC corredor 1: X de su ventana
	ex de,hl			;b262
	ld hl,(0d0c8h)		;b263   ; 0xD0C8 X
	ex de,hl			;b266
	ex de,hl			;b267
	ld (0d0c8h),hl		;b268   ; 0xD0C8 X
	ex de,hl			;b26b
	ld a,e			;b26c   ; resta de 16 bits
	sub l			;b26d
	ld e,a			;b26e
	ld a,d			;b26f
	sbc a,h			;b270
	ld d,a			;b271
	ld a,010h		;b272
	call cuatro_en_ventana		;b274   ; en la ventana 1
	pop af			;b277
	ld hl,0cce6h		;b278   ; 0xCCE6 corredor 2: Y de su ventana
	sub (hl)			;b27b
	ld hl,0ccefh		;b27c   ; 0xCCEF corredor 2: primera linea de su ventana
	add a,(hl)			;b27f
	ld c,a			;b280
	ld hl,(0ccdfh)		;b281   ; 0xCCDF corredor 2: X de su ventana
	ex de,hl			;b284
	ld hl,(0d0c8h)		;b285   ; 0xD0C8 X
	ex de,hl			;b288
	ld a,e			;b289   ; resta de 16 bits
	sub l			;b28a
	ld e,a			;b28b
	ld a,d			;b28c
	sbc a,h			;b28d
	ld d,a			;b28e
	ld a,018h		;b28f
	call cuatro_en_ventana		;b291   ; y en la 2
	ret			;b294
cuatro_en_ventana:		; Sus cuatro sprites, si se ven
	ld (0d0cah),a		;b295   ; 0xD0CA sprite
	ld hl,0d0cbh		;b298   ; 0xD0CB Y
	ld (hl),c			;b29b
	ld a,d			;b29c
	cp 001h		;b29d   ; menos de 1?
	jp c,L_B2A9		;b29f   ; se ve
	ld a,(0d0cah)		;b2a2   ; 0xD0CA sprite
	call 043a4h		;b2a5   ; no se ve
	ret			;b2a8
L_B2A9:
	push de			;b2a9   ; se guarda el segundo parametro
	ld e,00eh		;b2aa   ; R#14
	ld a,002h		;b2ac   ; = 0x02
	call 041afh		;b2ae   ; registro_vdp: R#E = A
	ld a,(0d0cah)		;b2b1   ; 0xD0CA sprite
	add a,a			;b2b4   ; por 4
	add a,a			;b2b5
	ld c,a			;b2b6
	ld b,01eh		;b2b7
	ld l,c			;b2b9
	ld h,b			;b2ba
	ld a,(0d0cbh)		;b2bb   ; 0xD0CB Y
	dec a			;b2be
	pop de			;b2bf
	push de			;b2c0   ; se guarda el segundo parametro
	ld d,e			;b2c1
	ld e,a			;b2c2
	push af			;b2c3
	ld c,020h		;b2c4
	ld (0d0cch),hl		;b2c6   ; 0xD0CC atributos
	call 04c9dh		;b2c9   ; la segunda tabla
	ld e,00eh		;b2cc   ; R#14
	xor a			;b2ce   ; = 0x00
	call 041afh		;b2cf   ; registro_vdp: R#E = A
	pop af			;b2d2
	pop de			;b2d3
	ld d,e			;b2d4
	ld e,a			;b2d5
	ld hl,(0d0cch)		;b2d6   ; 0xD0CC atributos
	ld c,020h		;b2d9
	call 04c9dh		;b2db   ; y la primera
	ret			;b2de

; ----------------------------------------------------------------------
; ===== UNA RUTINA SIN USO =====
; ----------------------------------------------------------------------
copia_vdp:		; Un punto con la orden PSET del V9938: la misma de b0E:B103 (nadie la llama)
	di			;b2df
	call espera_orden		;b2e0   ; espera_orden: Espera a que el VDP acabe la orden
	push bc			;b2e3
	ld c,098h		;b2e4   ; el puerto de datos
	inc c			;b2e6
	ld a,024h		;b2e7
	out (c),a		;b2e9   ; al VDP
	ld a,091h		;b2eb
	out (c),a		;b2ed   ; al VDP
	ld a,c			;b2ef
	inc c			;b2f0
	inc c			;b2f1
	out (c),l		;b2f2   ; al VDP
	out (c),h		;b2f4   ; al VDP
	out (c),e		;b2f6   ; al VDP
	out (c),d		;b2f8   ; al VDP
	ld c,a			;b2fa
	pop de			;b2fb
	ld a,02ch		;b2fc   ; R#44: el color
	out (c),a		;b2fe   ; al VDP
	ld a,091h		;b300
	out (c),a		;b302   ; al VDP
	inc c			;b304
	inc c			;b305
	out (c),e		;b306   ; al VDP
	xor a			;b308
	out (c),a		;b309   ; al VDP
	ld a,050h		;b30b   ; PSET
	or d			;b30d
	out (c),a		;b30e   ; al VDP
	ei			;b310
	ret			;b311
espera_orden:		; Espera a que el VDP acabe la orden
	ld a,002h		;b312
	call estado_vdp		;b314   ; estado_vdp: Lee el registro de estado A
	and 001h		;b317
	jp nz,espera_orden		;b319   ; espera_orden: Espera a que el VDP acabe la orden
	xor a			;b31c
	call estado_vdp		;b31d   ; estado_vdp: Lee el registro de estado A
	ret			;b320
estado_vdp:		; Lee el registro de estado A
	push bc			;b321
	ld c,098h		;b322   ; el puerto de datos
	inc c			;b324
	out (c),a		;b325   ; al VDP
	ld a,08fh		;b327
	out (c),a		;b329   ; al VDP
	in a,(c)		;b32b
	pop bc			;b32d
	ret			;b32e

; ----------------------------------------------------------------------
; DATOS paleta: Los 16 colores de los menus
;   0xb32f..0xb34f  (32 bytes)
DATA_paleta:
	defw 00000h,00000h,00611h,00733h,00117h,00327h,00151h,00627h	; b32f
	defw 00171h,00373h,00661h,00663h,00411h,00265h,00555h,00777h	; b33f

; ----------------------------------------------------------------------
; DATOS ella_1: Ella corriendo: 128 bytes, como los corredores
;   0xb34f..0xb3cf  (128 bytes)
DATA_ella_1:
	defb 000h,000h,000h,000h,000h,000h,000h,004h,00dh,00dh,01fh,01fh,00fh,003h,006h,009h	; b34f  ................
	defb 000h,000h,000h,000h,000h,000h,040h,070h,010h,080h,080h,080h,000h,000h,0a0h,070h	; b35f  ......@p.......p
	defb 000h,000h,000h,000h,007h,01fh,03fh,03fh,07fh,07fh,07fh,07fh,03fh,01fh,00fh,016h	; b36f  ......??....?...
	defb 000h,000h,000h,000h,000h,0c0h,0a0h,080h,0ech,0ffh,0feh,0fch,0feh,0f0h,070h,0f8h	; b37f  ..............p.
	defb 007h,013h,030h,033h,067h,040h,007h,00eh,01ch,018h,008h,00ch,004h,01ch,03ch,000h	; b38f  ..03g@........<.
	defb 0d8h,0d8h,00ch,0c6h,0e0h,0f0h,000h,000h,080h,0c0h,076h,01eh,006h,002h,000h,000h	; b39f  ..........v.....
	defb 018h,03ch,07fh,07ch,0f8h,0efh,04fh,01fh,03fh,03dh,01ch,01eh,00eh,022h,042h,03ch	; b3af  .<.|..O.?=..."B<
	defb 03ch,03ch,0feh,02fh,016h,008h,0f0h,0c0h,0c0h,0f6h,0f9h,039h,019h,005h,002h,000h	; b3bf  <<./.......9....

; ----------------------------------------------------------------------
; DATOS ella_2: El otro paso
;   0xb3cf..0xb44f  (128 bytes)
DATA_ella_2:
	defb 000h,000h,000h,000h,000h,000h,018h,014h,036h,03fh,03fh,01eh,006h,00ch,013h,01bh	; b3cf  ........6??.....
	defb 000h,000h,000h,000h,000h,080h,0e0h,020h,000h,000h,000h,000h,000h,000h,000h,000h	; b3df  ....... ........
	defb 000h,000h,000h,007h,01fh,03fh,03fh,07fh,07fh,07fh,07fh,03fh,01fh,01fh,02fh,027h	; b3ef  .....??....?../'
	defb 000h,000h,000h,000h,0c0h,060h,010h,0d0h,0f8h,0feh,0fch,0f8h,0fch,0e0h,080h,0c0h	; b3ff  .....`..........
	defb 006h,00ch,01bh,007h,000h,006h,00eh,00ch,006h,003h,000h,001h,000h,000h,000h,000h	; b40f  ................
	defb 080h,000h,0e0h,0fch,078h,080h,0c0h,0c0h,060h,0a0h,0b0h,0b0h,01ch,01ch,038h,000h	; b41f  ....x...`.....8.
	defb 01fh,01fh,03ch,018h,00fh,00fh,01fh,01fh,00fh,007h,003h,002h,003h,000h,000h,000h	; b42f  ..<.............
	defb 040h,0e0h,01ch,002h,084h,0f8h,0e0h,0e0h,0f0h,070h,078h,07ch,0b2h,022h,044h,038h	; b43f  @........px|."D8

; ----------------------------------------------------------------------
; DATOS ella_beso: Ella, dando el beso
;   0xb44f..0xb4cf  (128 bytes)
DATA_ella_beso:
	defb 000h,000h,000h,000h,000h,012h,03bh,028h,074h,07ch,03ch,01ch,008h,006h,016h,01bh	; b44f  .......(t|<.....
	defb 000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; b45f  ................
	defb 000h,000h,01eh,07fh,0ffh,0fdh,07ch,07fh,0ffh,0ffh,07fh,03fh,01fh,01fh,02fh,027h	; b46f  ......|....?../'
	defb 000h,000h,000h,000h,080h,080h,040h,040h,0c0h,0c0h,0e0h,0e0h,0e0h,0c0h,080h,080h	; b47f  ......@@........
	defb 00fh,001h,002h,007h,00fh,001h,002h,003h,003h,003h,001h,001h,000h,000h,001h,000h	; b48f  ................
	defb 000h,080h,0c0h,000h,0c0h,0c0h,000h,000h,000h,000h,000h,040h,0c0h,0c0h,080h,000h	; b49f  ...........@....
	defb 013h,00fh,005h,008h,010h,01eh,007h,007h,007h,007h,003h,003h,001h,001h,002h,001h	; b4af  ................
	defb 080h,0c0h,0e0h,0e0h,020h,020h,0c0h,0c0h,0c0h,0c0h,0c0h,0a0h,020h,020h,040h,080h	; b4bf  ....  ......  @.

; ----------------------------------------------------------------------
; DATOS ramo_1: Un ramo: dibujo, contorno y colores
;   0xb4cf..0xb51f  (80 bytes)
DATA_ramo_1:
	defb 000h,01bh,030h,00eh,075h,06bh,029h,073h,03fh,03fh,01fh,01fh,00fh,00ch,030h,018h	; b4cf  ..0.uk)s??....0.
	defb 090h,058h,0c8h,034h,0aah,0ddh,00ah,080h,0f8h,0fch,0f0h,0c0h,000h,000h,000h,000h	; b4df  .X.4............
	defb 01bh,03fh,07fh,07fh,0ffh,0ffh,0ffh,0ffh,07fh,07fh,03fh,03fh,01fh,03fh,07ch,03ch	; b4ef  .?........??.?|<
	defb 0f8h,0fch,0fch,0feh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0f8h,0e0h,0c0h,000h,000h,000h	; b4ff  ................
	defb 024h,024h,024h,024h,024h,024h,024h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; b50f  $$$$$$$.........

; ----------------------------------------------------------------------
; DATOS ramo_2: El otro
;   0xb51f..0xb56f  (80 bytes)
DATA_ramo_2:
	defb 009h,01ah,013h,02ch,055h,0bbh,050h,001h,01fh,03fh,00fh,003h,000h,000h,000h,000h	; b51f  ...,U.P..?......
	defb 000h,0d8h,00ch,070h,0aeh,0d6h,094h,0ceh,0fch,0fch,0f8h,0f8h,0f0h,030h,00ch,018h	; b52f  ...p.........0..
	defb 01fh,03fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,07fh,07fh,01fh,007h,003h,000h,000h,000h	; b53f  .??.............
	defb 0d8h,0fch,0feh,0feh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fch,0fch,0f8h,0fch,03eh,03ch	; b54f  ..............><
	defb 023h,023h,023h,023h,023h,023h,023h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; b55f  #######.........

; ----------------------------------------------------------------------
; DATOS corazon: El corazon
;   0xb56f..0xb5bf  (80 bytes)
DATA_corazon:
	defb 000h,00eh,01fh,03fh,03fh,03fh,03fh,02fh,01fh,017h,00bh,005h,003h,001h,000h,000h	; b56f  ...????/........
	defb 000h,038h,05ch,0beh,0feh,0feh,0feh,0feh,0fch,0fch,0f8h,0f0h,0e0h,0c0h,080h,000h	; b57f  .8\.............
	defb 00eh,01fh,03fh,07fh,07fh,07fh,07fh,07fh,03fh,03fh,01fh,00fh,007h,003h,001h,000h	; b58f  ..?.....??......
	defb 038h,07ch,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h	; b59f  8|..............
	defb 024h,024h,024h,024h,024h,024h,024h,024h,024h,024h,024h,024h,024h,024h,024h,024h	; b5af  $$$$$$$$$$$$$$$$

; ----------------------------------------------------------------------
; DATOS cola_b03: Sin uso: los ultimos 2.625 bytes del banco 2 (desde
;   b02:95C6), repetidos siete bytes mas arriba
;   0xb5bf..0xc000  (2625 bytes)
DATA_cola_b03:
	defb 021h,01fh,000h,019h,07eh,0e6h,0feh,077h,021h,01bh,000h,019h,07eh,0b7h,0c2h,01bh	; b5bf  !...~..w!...~...
	defb 096h,021h,01fh,000h,019h,036h,001h,03ah,016h,0cfh,0d6h,008h,0feh,002h,0d2h,0f8h	; b5cf  .!...6.:........
	defb 095h,021h,010h,000h,019h,07eh,0feh,008h,0dah,01bh,096h,021h,020h,000h,019h,036h	; b5df  .!...~.....! ..6
	defb 001h,0c9h,0d5h,03ah,05ah,0d0h,00fh,00fh,00fh,00fh,0e6h,00fh,03dh,05fh,02ah,056h	; b5ef  ...:Z.......=_*V
	defb 0d0h,006h,004h,0cdh,0f6h,09dh,0cdh,0d1h,05bh,0c1h,0b7h,0c2h,01bh,096h,021h,020h	; b5ff  ........[.....!
	defb 000h,009h,036h,001h,0c9h,03ah,055h,0d0h,0e6h,001h,0c8h,02ah,053h,0d0h,0ebh,021h	; b60f  ..6..:U....*S..!
	defb 00ah,000h,019h,07eh,0feh,003h,0c2h,05ch,096h,04bh,042h,03ah,05ah,0d0h,0feh,0d0h	; b61f  ...~...\.KB:Z...
	defb 0d0h,0c5h,00fh,00fh,00fh,00fh,0e6h,00fh,03ch,03ch,05fh,02ah,056h,0d0h,001h,008h	; b62f  ........<<_*V...
	defb 000h,009h,006h,004h,0cdh,0f6h,09dh,0cdh,0d1h,05bh,0c1h,0b7h,0c8h,021h,01fh,000h	; b63f  .........[...!..
	defb 009h,07eh,0f6h,008h,077h,0c9h,021h,01fh,000h,019h,07eh,0e6h,008h,0c8h,021h,010h	; b64f  .~..w.!...~...!.
	defb 000h,019h,07eh,0feh,008h,0d8h,021h,01fh,000h,019h,07eh,0e6h,0f7h,077h,0c9h,07bh	; b65f  ..~...!...~..w.{
	defb 032h,05dh,0d0h,022h,05bh,0d0h,021h,0f3h,0cdh,022h,05fh,0d0h,02ah,05fh,0d0h,001h	; b66f  2]."[.!.."_.*_..
	defb 01dh,000h,009h,0ebh,0ebh,022h,05fh,0d0h,0ebh,01ah,0feh,0ffh,0cah,059h,097h,03dh	; b67f  ....."_......Y.=
	defb 0feh,009h,0d2h,082h,096h,021h,003h,000h,019h,07eh,0feh,010h,0d2h,0fah,096h,021h	; b68f  .....!...~.....!
	defb 017h,000h,019h,0ebh,02ah,05bh,0d0h,0ebh,07eh,093h,04fh,023h,07eh,09ah,047h,079h	; b69f  ....*[..~.O#~.Gy
	defb 0d6h,040h,078h,0deh,000h,0d2h,082h,096h,02ah,05fh,0d0h,0ebh,021h,001h,000h,019h	; b6af  .@x.....*_..!...
	defb 07eh,02ah,05dh,0d0h,095h,032h,05eh,0d0h,0e6h,080h,0c2h,082h,096h,079h,0d6h,01eh	; b6bf  ~*]..2^......y..
	defb 078h,0deh,000h,0d2h,0efh,096h,03ah,05eh,0d0h,0feh,020h,0d2h,0efh,096h,03eh,001h	; b6cf  x.....:^.. ...>.
	defb 02ah,000h,0cdh,001h,020h,000h,009h,077h,0c9h,02ah,000h,0cdh,001h,01fh,000h,009h	; b6df  *... ..w.*......
	defb 036h,002h,0afh,0c9h,02ah,004h,0cdh,0ebh,02ah,000h,0cdh,07bh,0bdh,0c2h,008h,097h	; b6ef  6...*...*..{....
	defb 07ah,0bch,0c2h,082h,096h,02ah,05fh,0d0h,0ebh,021h,003h,000h,019h,07eh,0feh,018h	; b6ff  z....*_..!...~..
	defb 0d2h,023h,097h,021h,003h,000h,019h,07eh,0feh,013h,0c2h,082h,096h,021h,017h,000h	; b70f  .#.!...~.....!..
	defb 019h,0ebh,02ah,05bh,0d0h,0ebh,07eh,093h,04fh,023h,07eh,09ah,047h,079h,0d6h,028h	; b71f  ..*[..~.O#~.Gy.(
	defb 078h,0deh,000h,0d2h,082h,096h,02ah,05fh,0d0h,0ebh,021h,001h,000h,019h,07eh,02ah	; b72f  x.....*_..!...~*
	defb 05dh,0d0h,095h,0e6h,080h,0c2h,082h,096h,02ah,000h,0cdh,001h,01fh,000h,009h,036h	; b73f  ].......*......6
	defb 002h,0afh,0c9h,0afh,0c9h,07bh,032h,063h,0d0h,022h,061h,0d0h,011h,0f3h,0cdh,0ebh	; b74f  .....{2c."a.....
	defb 022h,065h,0d0h,02ah,065h,0d0h,0ebh,021h,01dh,000h,019h,0ebh,0ebh,022h,065h,0d0h	; b75f  "e.*e..!....."e.
	defb 0ebh,01ah,0feh,0ffh,0cah,02ah,098h,03dh,0feh,009h,0d2h,069h,097h,021h,003h,000h	; b76f  .....*.=...i.!..
	defb 019h,07eh,0feh,010h,0d2h,0e2h,097h,021h,017h,000h,019h,0ebh,02ah,061h,0d0h,0ebh	; b77f  .~.....!....*a..
	defb 07bh,096h,04fh,023h,07ah,09eh,047h,079h,0d6h,040h,078h,0deh,000h,0d2h,069h,097h	; b78f  {.O#z.Gy.@x...i.
	defb 02ah,065h,0d0h,0ebh,021h,001h,000h,019h,07eh,02ah,063h,0d0h,095h,032h,064h,0d0h	; b79f  *e..!...~*c..2d.
	defb 0e6h,080h,0c2h,069h,097h,079h,0d6h,01eh,078h,0deh,000h,0d2h,0d7h,097h,03ah,064h	; b7af  ...i.y..x.....:d
	defb 0d0h,0feh,020h,0d2h,0d7h,097h,03eh,001h,02ah,000h,0cdh,001h,020h,000h,009h,077h	; b7bf  .. ...>.*... ..w
	defb 0c9h,02ah,000h,0cdh,001h,01fh,000h,009h,036h,002h,0afh,0c9h,021h,003h,000h,019h	; b7cf  .*......6...!...
	defb 07eh,0feh,018h,0d2h,0f6h,097h,021h,003h,000h,019h,07eh,0feh,013h,0c2h,069h,097h	; b7df  ~.....!...~...i.
	defb 021h,017h,000h,019h,0d5h,0ebh,02ah,061h,0d0h,0ebh,07bh,096h,04fh,023h,07ah,09eh	; b7ef  !.....*a..{.O#z.
	defb 047h,0d1h,079h,0d6h,028h,078h,0deh,000h,0d2h,069h,097h,021h,001h,000h,019h,07eh	; b7ff  G.y.(x...i.!...~
	defb 02ah,063h,0d0h,095h,0e6h,080h,0c2h,069h,097h,02ah,000h,0cdh,001h,01fh,000h,009h	; b80f  *c.....i.*......
	defb 036h,002h,0afh,0c9h,0afh,0c9h,0e5h,02ah,088h,0cfh,07dh,0f6h,010h,06fh,022h,088h	; b81f  6......*..}..o".
	defb 0cfh,0e1h,022h,067h,0d0h,04eh,023h,046h,03ah,018h,0cfh,03dh,0c2h,04bh,098h,021h	; b82f  .."g.N#F:..=.K.!
	defb 010h,000h,0c3h,04eh,098h,021h,0ffh,0ffh,009h,006h,004h,0cdh,0f6h,09dh,0ebh,0ebh	; b83f  ...N.!..........
	defb 022h,069h,0d0h,0ebh,0d5h,02ah,067h,0d0h,001h,008h,000h,009h,07eh,0c6h,014h,00fh	; b84f  "i...*g.....~...
	defb 00fh,00fh,00fh,0e6h,00fh,05fh,0f5h,0d5h,03ah,018h,0cfh,03dh,0c2h,07bh,098h,021h	; b85f  ....._..:..=.{.!
	defb 001h,000h,0c3h,07eh,098h,021h,0ffh,0ffh,0ebh,02ah,069h,0d0h,0ebh,019h,0d1h,0cdh	; b86f  ...~.!...*i.....
	defb 0efh,05bh,0d1h,05ah,0e1h,0b7h,0cah,09bh,098h,00eh,081h,0cdh,09dh,098h,0b7h,0cah	; b87f  .[.Z............
	defb 09bh,098h,03eh,001h,0c9h,0afh,0c9h,079h,032h,06eh,0d0h,07bh,032h,06dh,0d0h,022h	; b88f  ..>....y2n.{2m."
	defb 06bh,0d0h,03ah,0f2h,0cdh,0b7h,0cah,0bbh,098h,0d5h,0cdh,012h,05ch,032h,06fh,0d0h	; b89f  k.:.........\2o.
	defb 0d1h,0b7h,0c2h,0bdh,098h,0afh,0c9h,021h,0f2h,0cdh,035h,02ah,06bh,0d0h,00eh,000h	; b8af  .......!..5*k...
	defb 0cdh,0cch,05ch,001h,0f6h,0cch,021h,012h,000h,009h,04dh,044h,00ah,0b7h,0c2h,0cch	; b8bf  ..\...!...MD....
	defb 098h,03ah,06eh,0d0h,0f5h,0e6h,07fh,002h,0f1h,0e6h,080h,0cah,0ebh,098h,03ah,015h	; b8cf  .:n...........:.
	defb 0cfh,03ch,0c3h,0ech,098h,0afh,021h,009h,000h,009h,077h,021h,00ah,000h,009h,0ebh	; b8df  .<....!...w!....
	defb 02ah,06bh,0d0h,0ebh,073h,023h,072h,0ebh,029h,029h,029h,029h,0ebh,021h,00ch,000h	; b8ef  *k..s#r.)))).!..
	defb 009h,073h,023h,072h,03ah,06dh,0d0h,0f5h,03dh,021h,001h,000h,009h,077h,0f1h,087h	; b8ff  .s#r:m..=!...w..
	defb 087h,087h,087h,021h,002h,000h,009h,077h,03ah,018h,0cfh,03dh,0c2h,02bh,099h,021h	; b90f  ...!...w:..=.+.!
	defb 008h,000h,0c3h,02eh,099h,021h,0f8h,0ffh,0ebh,021h,010h,000h,009h,073h,023h,072h	; b91f  .....!...!...s#r
	defb 03ah,06fh,0d0h,021h,008h,000h,009h,077h,0e6h,020h,0cah,048h,099h,03eh,080h,0c3h	; b92f  :o.!...w. .H.>..
	defb 04bh,099h,03ah,06fh,0d0h,0e6h,03fh,021h,007h,000h,009h,077h,021h,004h,000h,009h	; b93f  K.:o..?!...w!...
	defb 036h,000h,021h,005h,000h,009h,036h,000h,03eh,001h,0c9h,021h,0f6h,0cch,022h,070h	; b94f  6.!...6.>..!.."p
	defb 0d0h,02ah,070h,0d0h,001h,012h,000h,009h,0ebh,0ebh,022h,070h,0d0h,0ebh,01ah,0feh	; b95f  .*p......."p....
	defb 0ffh,0c8h,0b7h,0cah,067h,099h,021h,005h,000h,019h,034h,04fh,07eh,03dh,06fh,0e6h	; b96f  ....g.!...4O~=o.
	defb 001h,0c2h,0c4h,099h,0e5h,021h,00ch,000h,019h,0c5h,04eh,023h,046h,021h,00eh,000h	; b97f  .....!....N#F!..
	defb 019h,071h,023h,070h,069h,060h,022h,077h,0d0h,006h,004h,0cdh,0f6h,09dh,022h,075h	; b98f  .q#pi`"w......"u
	defb 0d0h,021h,002h,000h,019h,07eh,021h,003h,000h,019h,077h,032h,073h,0d0h,00fh,00fh	; b99f  .!...~!...w2s...
	defb 00fh,00fh,0e6h,00fh,05fh,021h,072h,0d0h,073h,0c1h,0e1h,0c3h,0cdh,099h,079h,0feh	; b9af  ...._!r.s.....y.
	defb 002h,0c2h,081h,09ah,0c3h,067h,099h,079h,03dh,0c2h,000h,09bh,0d5h,0e5h,02ah,070h	; b9bf  .....g.y=.....*p
	defb 0d0h,0ebh,06bh,062h,0cdh,0bfh,09bh,0e1h,0d1h,0b7h,0c0h,02ch,02dh,0cah,011h,09ah	; b9cf  ..kb.......,-...
	defb 0e5h,07bh,03ch,05fh,02ah,075h,0d0h,0cdh,0efh,05bh,0e1h,0b7h,0cah,011h,09ah,02ah	; b9df  .{<_*u...[.....*
	defb 070h,0d0h,0ebh,021h,004h,000h,019h,036h,008h,021h,005h,000h,019h,036h,00dh,021h	; b9ef  p..!...6.!...6.!
	defb 010h,000h,019h,036h,000h,023h,036h,000h,0c3h,081h,09ah,07dh,0feh,00ch,0d2h,044h	; b9ff  ...6.#6....}...D
	defb 09ah,0e5h,03ah,072h,0d0h,05fh,0d5h,02ah,070h,0d0h,001h,010h,000h,009h,07eh,0d6h	; ba0f  ..:r._.*p.....~.
	defb 008h,023h,0b6h,0c2h,032h,09ah,021h,001h,000h,0c3h,035h,09ah,021h,0ffh,0ffh,0ebh	; ba1f  .#..2.!...5.!...
	defb 02ah,075h,0d0h,0ebh,019h,0d1h,0cdh,0efh,05bh,0e1h,0b7h,0c2h,081h,09ah,02ch,02dh	; ba2f  *u......[.....,-
	defb 0cah,075h,09ah,02ah,070h,0d0h,0e5h,001h,008h,000h,009h,04eh,03ah,072h,0d0h,05fh	; ba3f  .u.*p......N:r._
	defb 02ah,075h,0d0h,0cdh,0cch,05ch,0d1h,021h,007h,000h,019h,04eh,0d5h,03ah,073h,0d0h	; ba4f  *u...\.!...N.:s.
	defb 05fh,02ah,077h,0d0h,0cdh,0e9h,064h,0d1h,0ebh,0cdh,0a4h,09bh,0c3h,067h,099h,02ah	; ba5f  _*w...d......g.*
	defb 070h,0d0h,001h,010h,000h,009h,036h,000h,023h,036h,000h,02ah,070h,0d0h,022h,070h	; ba6f  p.....6.#6.*p."p
	defb 0d0h,0e5h,023h,023h,023h,07eh,00fh,00fh,00fh,00fh,0e6h,00fh,05fh,02ah,070h,0d0h	; ba7f  ..###~......_*p.
	defb 022h,070h,0d0h,001h,00eh,000h,009h,07eh,023h,066h,06fh,006h,004h,0cdh,0f6h,09dh	; ba8f  "p.....~#fo.....
	defb 0cdh,06ah,05ch,04fh,0c5h,02ah,070h,0d0h,04dh,044h,021h,003h,000h,009h,05eh,021h	; ba9f  .j\O.*p.MD!...^!
	defb 00eh,000h,009h,07eh,023h,066h,06fh,0c1h,0cdh,0e9h,064h,0d1h,021h,007h,000h,019h	; baaf  ...~#fo...d.!...
	defb 04eh,0c5h,021h,002h,000h,019h,0e5h,07eh,021h,004h,000h,019h,086h,0e1h,077h,0ebh	; babf  N.!....~!.....w.
	defb 022h,070h,0d0h,05fh,0d5h,02ah,070h,0d0h,04dh,044h,021h,00ch,000h,009h,05eh,023h	; bacf  "p._.*p.MD!...^#
	defb 056h,0e5h,021h,010h,000h,009h,07eh,023h,066h,06fh,019h,0ebh,0e1h,072h,02bh,073h	; badf  V.!...~#fo...r+s
	defb 06bh,062h,0d1h,0c1h,0cdh,0e9h,064h,0c3h,067h,099h,07dh,0feh,004h,0c2h,049h,09bh	; baef  kb....d.g.}...I.
	defb 021h,072h,0d0h,073h,02ah,070h,0d0h,0ebh,021h,008h,000h,019h,0d5h,07eh,032h,074h	; baff  !r.s*p..!....~2t
	defb 0d0h,0e6h,020h,021h,072h,0d0h,05eh,0b7h,0cah,042h,09bh,0d5h,03ah,073h,0d0h,04fh	; bb0f  .. !r.^..B..:s.O
	defb 0c5h,02ah,077h,0d0h,04dh,044h,03ah,074h,0d0h,0e6h,03fh,0d6h,020h,01eh,001h,0cdh	; bb1f  .*w.MD:t..?. ...
	defb 05bh,075h,0c1h,0d1h,02ah,075h,0d0h,00eh,000h,0cdh,0cch,05ch,0e1h,0cdh,0a4h,09bh	; bb2f  [u..*u.....\....
	defb 0c3h,067h,099h,02ch,02dh,0c2h,090h,09bh,02ah,088h,0cfh,07dh,0f6h,040h,06fh,022h	; bb3f  .g.,-...*..}.@o"
	defb 088h,0cfh,03ah,073h,0d0h,04fh,0f5h,0c5h,02ah,077h,0d0h,04dh,044h,01eh,00ah,03eh	; bb4f  ..:s.O..*w.MD..>
	defb 01dh,022h,077h,0d0h,0cdh,05bh,075h,0c1h,0c1h,048h,0c5h,0c5h,02ah,077h,0d0h,04dh	; bb5f  ."w..[u..H..*w.M
	defb 044h,01eh,00ah,03eh,01eh,069h,060h,022h,077h,0d0h,0cdh,05bh,075h,0c1h,0d1h,02ah	; bb6f  D..>.i`"w..[u..*
	defb 077h,0d0h,00eh,001h,0cdh,0e9h,064h,0c3h,067h,099h,02ah,075h,0d0h,0cdh,07eh,05ch	; bb7f  w.....d.g.*u..~\
	defb 04fh,03ah,073h,0d0h,05fh,02ah,077h,0d0h,0cdh,0e9h,064h,0c3h,067h,099h,04dh,044h	; bb8f  O:s._*w...d.g.MD
	defb 021h,0f2h,0cdh,034h,0afh,002h,021h,001h,000h,009h,05eh,021h,00ah,000h,009h,07eh	; bb9f  !..4..!...^!...~
	defb 023h,066h,06fh,00eh,001h,0cdh,09dh,098h,0c9h,001h,0bah,0cch,0e5h,0c5h,022h,079h	; bbaf  #fo..........."y
	defb 0d0h,001h,010h,000h,009h,04eh,023h,046h,0c5h,02ah,079h,0d0h,04dh,044h,023h,023h	; bbbf  .....N#F.*y.MD##
	defb 05eh,021h,00ch,000h,009h,07eh,023h,066h,06fh,0e5h,069h,060h,022h,079h,0d0h,0e1h	; bbcf  ^!...~#fo.i`"y..
	defb 0c1h,022h,07bh,0d0h,0e5h,069h,060h,022h,07dh,0d0h,0e1h,07bh,032h,07fh,0d0h,0cdh	; bbdf  ."{..i`"}..{2...
	defb 062h,09ch,0c1h,001h,0ddh,0cch,0f5h,0c5h,02ah,07dh,0d0h,04dh,044h,021h,07fh,0d0h	; bbef  b.......*}.MD!..
	defb 05eh,02ah,07bh,0d0h,022h,07bh,0d0h,0e5h,069h,060h,022h,07dh,0d0h,0e1h,07bh,032h	; bbff  ^*{."{..i`"}..{2
	defb 07fh,0d0h,0cdh,062h,09ch,0c1h,0e1h,06ch,0b5h,0f5h,02ah,079h,0d0h,04dh,044h,021h	; bc0f  ...b...l..*y.MD!
	defb 009h,000h,009h,04eh,0c5h,021h,07fh,0d0h,05eh,02ah,07bh,0d0h,0e5h,02ah,07dh,0d0h	; bc1f  ...N.!..^*{..*}.
	defb 04dh,044h,0e1h,009h,0c1h,0cdh,087h,078h,0e1h,06ch,0b5h,0c1h,0b7h,0cah,060h,09ch	; bc2f  MD.....x.l....`.
	defb 021h,010h,000h,009h,036h,000h,023h,036h,000h,0e6h,002h,0cah,060h,09ch,03eh,002h	; bc3f  !...6.#6....`.>.
	defb 002h,021h,005h,000h,009h,036h,000h,03eh,001h,0c9h,0afh,0c9h,07bh,032h,082h,0d0h	; bc4f  .!...6.>....{2..
	defb 022h,080h,0d0h,00ch,00dh,0cah,0d4h,09ch,0d5h,0cdh,062h,09eh,0c5h,001h,00ah,000h	; bc5f  ".........b.....
	defb 009h,07eh,0c1h,0d1h,0feh,001h,0cah,0d4h,09ch,0feh,00bh,0d2h,0d4h,09ch,0d5h,079h	; bc6f  .~.............y
	defb 0c5h,0cdh,05ch,09eh,001h,00eh,000h,009h,0aeh,0e6h,080h,0e1h,0d1h,0b7h,0cah,0d4h	; bc7f  ..\.............
	defb 09ch,0d5h,022h,083h,0d0h,0cdh,062h,09eh,05eh,023h,056h,0d5h,02ah,083h,0d0h,029h	; bc8f  .."...b.^#V.*..)
	defb 0ebh,02ah,080h,0d0h,0ebh,019h,0d1h,07dh,093h,05fh,07ch,09ah,057h,021h,00fh,000h	; bc9f  .*.....}._|.W!..
	defb 019h,0d1h,07dh,0d6h,01fh,07ch,0deh,000h,0d2h,0d4h,09ch,07bh,0cdh,068h,09eh,001h	; bcaf  ..}..|.....{.h..
	defb 008h,000h,009h,096h,0c6h,00fh,0feh,02fh,0d2h,0d4h,09ch,03eh,001h,0c9h,0cdh,068h	; bcbf  ......./...>...h
	defb 09eh,0ebh,02ah,080h,0d0h,0ebh,07bh,096h,05fh,023h,07ah,09eh,057h,021h,00fh,000h	; bccf  ..*...{._#z.W!..
	defb 019h,07dh,0d6h,01fh,07ch,0deh,000h,0d2h,04ch,09dh,03ah,082h,0d0h,0cdh,068h,09eh	; bcdf  .}..|...L.:...h.
	defb 001h,008h,000h,009h,096h,0c6h,00fh,0feh,02fh,0d2h,04ch,09dh,0cdh,068h,09eh,001h	; bcef  ......../.L..h..
	defb 014h,000h,009h,07eh,0feh,003h,0cah,049h,09dh,0cdh,068h,09eh,001h,00ah,000h,009h	; bcff  ...~...I..h.....
	defb 07eh,0feh,00bh,0d2h,049h,09dh,0cdh,068h,09eh,001h,00ah,000h,009h,036h,00bh,0cdh	; bd0f  ~...I..h.....6..
	defb 068h,09eh,001h,00eh,000h,009h,0afh,096h,0cdh,068h,09eh,001h,00eh,000h,009h,077h	; bd1f  h........h.....w
	defb 0cdh,068h,09eh,001h,010h,000h,009h,036h,000h,02ah,088h,0cfh,07dh,0f6h,001h,06fh	; bd2f  .h.....6.*..}..o
	defb 022h,088h,0cfh,03eh,002h,0c9h,0afh,0c9h,07bh,032h,087h,0d0h,022h,085h,0d0h,011h	; bd3f  "..>....{2.."...
	defb 0f6h,0cch,021h,012h,000h,019h,0ebh,01ah,0feh,0ffh,0cah,098h,09dh,0b7h,0cah,058h	; bd4f  ..!............X
	defb 09dh,021h,00ch,000h,019h,0d5h,0ebh,02ah,085h,0d0h,0ebh,07bh,096h,04fh,023h,07ah	; bd5f  .!.....*...{.O#z
	defb 09eh,047h,021h,00fh,000h,009h,0d1h,07dh,0d6h,01fh,07ch,0deh,000h,0d2h,058h,09dh	; bd6f  .G!....}..|...X.
	defb 021h,002h,000h,019h,03ah,087h,0d0h,096h,0c6h,00fh,0feh,01fh,0d2h,058h,09dh,03eh	; bd7f  !...:........X.>
	defb 001h,0c9h,0afh,0c9h,07bh,032h,08ah,0d0h,022h,088h,0d0h,011h,0f6h,0cch,021h,012h	; bd8f  ....{2..".....!.
	defb 000h,019h,0ebh,01ah,0feh,0ffh,0cah,0e1h,09dh,0b7h,0cah,0a4h,09dh,021h,00ch,000h	; bd9f  .............!..
	defb 019h,0d5h,0ebh,02ah,088h,0d0h,0ebh,07bh,096h,04fh,023h,07ah,09eh,047h,0d1h,079h	; bdaf  ...*...{.O#z.G.y
	defb 0d6h,010h,078h,0deh,000h,0d2h,0a4h,09dh,021h,002h,000h,019h,07eh,02ah,08ah,0d0h	; bdbf  ..x.....!...~*..
	defb 095h,0c6h,00fh,0feh,02fh,0d2h,0a4h,09dh,03eh,001h,0c9h,0afh,0c9h,079h,0b0h,0c8h	; bdcf  ..../...>....y..
	defb 07eh,023h,012h,013h,00bh,0c3h,0e3h,09dh,004h,005h,0c8h,0a7h,01fh,0c3h,0efh,09dh	; bddf  ~#..............
	defb 004h,005h,0c8h,0a7h,07ch,01fh,067h,07dh,01fh,06fh,0c3h,0f7h,09dh,004h,005h,0c8h	; bdef  ....|.g}.o......
	defb 029h,0c3h,004h,09eh,06fh,026h,000h,00eh,008h,029h,07ch,0dah,018h,09eh,0b8h,0dah	; bdff  )...o&...)|.....
	defb 01bh,09eh,090h,02ch,067h,00dh,0c2h,00fh,09eh,07dh,044h,0c9h,042h,04bh,011h,000h	; be0f  ...,g....}D.BK..
	defb 000h,03eh,010h,0f5h,029h,07bh,017h,05fh,07ah,017h,057h,0dah,03bh,09eh,07bh,091h	; be1f  .>..){._z.W...{.
	defb 07ah,098h,0dah,042h,09eh,07bh,091h,05fh,07ah,098h,057h,02ch,0f1h,03dh,0c2h,029h	; be2f  z..B.{._z.W,.=.)
	defb 09eh,0c9h,044h,04dh,021h,000h,000h,03eh,010h,029h,0ebh,029h,0ebh,0d2h,057h,09eh	; be3f  ..DM!..>.).)..W.
	defb 009h,03dh,0c2h,04fh,09eh,0c9h,021h,008h,000h,0c3h,075h,09eh,021h,006h,000h,0c3h	; be4f  .=.O..!...u.!...
	defb 075h,09eh,021h,004h,000h,0c3h,075h,09eh,0e1h,05eh,023h,056h,023h,0e5h,0ebh,039h	; be5f  u.!...u..^#V#..9
	defb 05eh,023h,056h,0ebh,0c9h,001h,03eh,006h,0cdh,086h,041h,032h,08bh,0d0h,0feh,0ffh	; be6f  ^#V...>...A2....
	defb 0c2h,08bh,09eh,0afh,0c9h,0feh,06dh,0c2h,0a3h,09eh,011h,0bah,0cch,03eh,020h,0cdh	; be7f  ......m......> .
	defb 072h,054h,011h,0ddh,0cch,03eh,020h,0cdh,072h,054h,0c3h,0eeh,09eh,0feh,0beh,0c2h	; be8f  rT...> .rT......
	defb 0cch,09eh,03ah,023h,0cfh,0feh,03bh,0d2h,0cch,09eh,00eh,0f1h,0c5h,00eh,00ch,0c5h	; be9f  ..:#............
	defb 00eh,006h,01eh,002h,03ah,023h,0cfh,03ch,032h,023h,0cfh,06fh,026h,000h,0cdh,0d3h	; beaf  ....:#.<2#.o&...
	defb 04ah,0c1h,0c1h,0c3h,0eeh,09eh,03ah,08bh,0d0h,0feh,0cbh,0c2h,0e3h,09eh,03ah,014h	; bebf  J.....:.......:.
	defb 0cfh,0feh,014h,0d2h,0e3h,09eh,021h,014h,0cfh,034h,03eh,001h,0c9h,03ah,08bh,0d0h	; becf  ......!..4>..:..
	defb 0feh,017h,0c2h,0eeh,09eh,03eh,002h,0c9h,0afh,0c9h,06fh,0e5h,02ch,02dh,0cah,0fdh	; bedf  .....>....o.,-..
	defb 09eh,021h,000h,000h,0c3h,000h,09fh,021h,00fh,000h,07dh,032h,08dh,0d0h,03eh,010h	; beef  .!.....!..}2..>.
	defb 0e1h,0f5h,07dh,032h,08ch,0d0h,0f1h,0f5h,03ah,08ch,0c8h,0feh,003h,0dah,00eh,09fh	; beff  ..}2....:.......
	defb 0afh,032h,08ch,0c8h,0afh,0feh,010h,0d2h,073h,09fh,06fh,026h,000h,029h,001h,045h	; bf0f  .2......s.o&.).E
	defb 0c0h,009h,0f5h,07eh,023h,066h,06fh,04ch,059h,03ah,08dh,0d0h,0bbh,0d2h,037h,09fh	; bf1f  ...~#foLY:....7.
	defb 05fh,0d5h,0f5h,07dh,0e6h,00fh,047h,0f1h,0f5h,0b8h,0d2h,049h,09fh,05fh,07dh,0e6h	; bf2f  _..}..G....I._}.
	defb 0f0h,0b3h,06fh,07dh,00fh,00fh,00fh,00fh,0e6h,00fh,0e6h,00fh,047h,0d1h,05ah,07bh	; bf3f  ..o}........G.Z{
	defb 0b8h,0d2h,065h,09fh,07bh,087h,087h,087h,087h,047h,07dh,0e6h,00fh,0b0h,06fh,07dh	; bf4f  ..e.{....G}...o}
	defb 0d1h,053h,05fh,0f1h,0f5h,0cdh,00bh,04eh,0f1h,03ch,0c3h,01bh,09fh,02ah,08ch,0d0h	; bf5f  .S_....N.<...*..
	defb 02ch,02dh,0cah,085h,09fh,03ah,08dh,0d0h,03ch,032h,08dh,0d0h,0c3h,08ch,09fh,03ah	; bf6f  ,-...:..<2.....:
	defb 08dh,0d0h,03dh,032h,08dh,0d0h,0f1h,03dh,0c2h,007h,09fh,0c9h,096h,09fh,0aah,09fh	; bf7f  ..=2...=........
	defb 050h,04ch,041h,059h,045h,052h,031h,020h,056h,053h,020h,043h,04fh,04dh,050h,055h	; bf8f  PLAYER1 VS COMPU
	defb 054h,045h,052h,000h,050h,04ch,041h,059h,045h,052h,031h,020h,056h,053h,020h,050h	; bf9f  TER.PLAYER1 VS P
	defb 04ch,041h,059h,045h,052h,032h,000h,0c3h,09fh,0d0h,09fh,0dfh,09fh,020h,020h,020h	; bfaf  LAYER2.......
	defb 020h,020h,020h,020h,053h,054h,041h,052h,054h,000h,020h,020h,020h,020h,020h,020h	; bfbf      START.
	defb 043h,04fh,04eh,054h,049h,04eh,055h,045h,000h,020h,020h,020h,020h,020h,020h,050h	; bfcf  CONTINUE.      P
	defb 041h,053h,053h,057h,04fh,052h,044h,000h,053h,045h,04ch,045h,043h,054h,020h,04dh	; bfdf  ASSWORD.SELECT M
	defb 04fh,044h,045h,000h,022h,020h,020h,020h,020h,022h,000h,041h,042h,043h,044h,045h	; bfef  ODE."    ".ABCDE
	defb 046h	; bfff

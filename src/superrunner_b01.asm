; ==========================================================================
; Super Runner - Pony Canyon - MSX2 - MegaROM de 128 KB (ASCII 8 KB) - banco 01
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x06000


; ----------------------------------------------------------------------
; DATOS corte_00: El tercer byte del `ld a,(0CF19h)` que empieza en b00:5FFE
;   0x6000..0x6001  (1 bytes)
DATA_corte_00:
	defb 0cfh	; 6000

; ======================================================================
; CODIGO 0x6001..0x60d4  (211 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS ESTADOS (sigue) =====
; ----------------------------------------------------------------------
agachado_2:		; Agachado: resbala con la velocidad que llevaba, cae si no hay suelo y recoge la pelota
	push hl			;6001
	or a			;6002   ; 0?
	jp z,L_600C		;6003
	call 05d66h		;6006   ; con velocidad, resbala
	jp L_601B		;6009
L_600C:
	push hl			;600c
	call 05e3fh		;600d   ; cae: Baja 8 puntos, o lo que quepa
	pop hl			;6010
	or a			;6011   ; 0?
	jp z,L_601B		;6012
	ld bc,0000ah		;6015   ; +0x0A estado
	add hl,bc			;6018
	ld (hl),005h		;6019   ; al aire
L_601B:
	ld a,(0cdf3h)		;601b   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	pop hl			;601e
	cp 004h		;601f   ; 4 o 5: ya la lleva alguien
	jp nc,L_6051		;6021   ; que no la lleve ya otro
	ld (0cf67h),hl		;6024   ; 0xCF67 corredor
	push hl			;6027
	ld bc,00008h		;6028   ; +0x08 Y
	add hl,bc			;602b
	ld e,(hl)			;602c
	ld hl,(0cf67h)		;602d   ; 0xCF67 corredor
	ld a,(hl)			;6030   ; la palabra a la que apunta
	inc hl			;6031
	ld h,(hl)			;6032
	ld l,a			;6033
	call toca_pelota		;6034   ; toca la pelota?
	pop hl			;6037
	or a			;6038   ; 0?
	jp z,L_6051		;6039
	ld bc,00013h		;603c   ; +0x13 lleva la pelota
	add hl,bc			;603f
	ld (hl),001h		;6040   ; la coge
	ld a,004h		;6042
	ld (0cdf3h),a		;6044   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	ld hl,(0cf88h)		;6047   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,h			;604a
	or 004h		;604b   ; el sonido de cogerla
	ld h,a			;604d
	ld (0cf88h),hl		;604e   ; 0xCF88 sonidos pedidos, un bit cada uno
L_6051:
	ld a,(0cf18h)		;6051   ; 0xCF18 hacia donde mira
	dec a			;6054   ; 1?
	jp nz,L_605E		;6055
	ld hl,0aa80h		;6058   ; mira a la derecha
	jp L_6061		;605b
L_605E:
	ld hl,0a500h		;605e   ; mira a la izquierda
L_6061:
	ld (0cf28h),hl		;6061   ; 0xCF28 dibujo del corredor
	xor a			;6064   ; devuelve 0
	ret			;6065
patada_estado:		; Estados 6 y 7: cuatro pasadas; en la tercera, el golpe
	cp 004h		;6066   ; menos de 4?
	jp c,L_606E		;6068
	ld a,001h		;606b   ; devuelve 0x1
	ret			;606d
L_606E:
	cp 002h		;606e   ; es 2?
	jp nz,L_60BA		;6070
	ld hl,0000ah		;6073   ; +0x0A estado
	add hl,de			;6076
	ld a,(hl)			;6077
	cp 007h		;6078   ; 7: con el boton 2
	jp z,L_6086		;607a
	ld hl,0000dh		;607d   ; +0x0D boton 2 apretado
	add hl,de			;6080
	ld a,(hl)			;6081
	or a			;6082   ; 0?
	jp z,empujon		;6083   ; empujon: Estado 6 con el boton 1 suelto
L_6086:
	ex de,hl			;6086
	call 059d4h		;6087   ; rompe, mata o tumba
	ld a,(0cf18h)		;608a   ; 0xCF18 hacia donde mira
	dec a			;608d   ; 1?
	jp nz,L_6097		;608e
	ld hl,0a880h		;6091   ; patea_der_3: El corredor, 16 x 32
	jp L_609A		;6094
L_6097:
	ld hl,0a300h		;6097   ; patea_izq_3: El corredor, 16 x 32
L_609A:
	ld (0cf28h),hl		;609a   ; 0xCF28 dibujo del corredor
	jp L_60D2		;609d
empujon:		; Estado 6 con el boton 1 suelto: empuja el bloque
	ex de,hl			;60a0
	call 0982ch		;60a1   ; el bloque de delante
	ld a,(0cf18h)		;60a4   ; 0xCF18 hacia donde mira
	dec a			;60a7   ; 1?
	jp nz,L_60B1		;60a8
	ld hl,0a800h		;60ab   ; patea_der_2: El corredor, 16 x 32
	jp L_60B4		;60ae
L_60B1:
	ld hl,0a280h		;60b1   ; patea_izq_2: El corredor, 16 x 32
L_60B4:
	ld (0cf28h),hl		;60b4   ; 0xCF28 dibujo del corredor
	jp L_60D2		;60b7
L_60BA:
	cp 002h		;60ba   ; menos de 2?
	jp nc,L_60D2		;60bc
	ld a,(0cf18h)		;60bf   ; 0xCF18 hacia donde mira
	dec a			;60c2   ; 1?
	jp nz,L_60CC		;60c3
	ld hl,0a780h		;60c6   ; el brazo atras
	jp L_60CF		;60c9
L_60CC:
	ld hl,0a200h		;60cc   ; patea_izq_1: El corredor, 16 x 32
L_60CF:
	ld (0cf28h),hl		;60cf   ; 0xCF28 dibujo del corredor
L_60D2:
	xor a			;60d2   ; devuelve 0
	ret			;60d3

; ----------------------------------------------------------------------
; DATOS pasos_t: Los cuatro dibujos de correr, a la izquierda y a la derecha
;   0x60d4..0x60e4  (16 bytes)
DATA_pasos_t:
	defw 0a180h,0a100h,0a080h,0a000h	; 60d4
	defw 0a580h,0a600h,0a680h,0a700h	; 60dc

; ======================================================================
; CODIGO 0x60e4..0x6189  (165 bytes)
; ======================================================================


corre:		; Estados 2 y 3: corre a donde mira
	ex de,hl			;60e4
	push hl			;60e5
	call 05e3fh		;60e6   ; cae: Baja 8 puntos, o lo que quepa
	pop hl			;60e9
	or a			;60ea   ; 0?
	jp z,L_60F9		;60eb
	push hl			;60ee
	ld bc,0000ah		;60ef   ; +0x0A estado
	add hl,bc			;60f2
	ld (hl),005h		;60f3   ; sin suelo: al aire
	pop hl			;60f5
	jp corre_dibujo		;60f6   ; corre_dibujo: Cada 8 puntos, otro dibujo
L_60F9:
	ld a,(0cf19h)		;60f9   ; 0xCF19 velocidad
	or a			;60fc   ; 0?
	jp z,corre_dibujo		;60fd   ; corre_dibujo: Cada 8 puntos, otro dibujo
	push hl			;6100
	call 05d66h		;6101   ; avanza lo que diga la velocidad
	pop hl			;6104
	or a			;6105   ; 0?
	jp nz,corre_dibujo		;6106   ; corre_dibujo: Cada 8 puntos, otro dibujo
	ld bc,0000dh		;6109   ; +0x0D boton 2 apretado
	add hl,bc			;610c
	ld a,(hl)			;610d
	or a			;610e   ; 0?
	jp z,L_6118		;610f
	ld hl,00007h		;6112   ; choca con el boton apretado: patada
	jp L_611B		;6115
L_6118:
	ld hl,00006h		;6118   ; choca: empujon
L_611B:
	ld a,l			;611b
	ret			;611c
corre_dibujo:		; Cada 8 puntos, otro dibujo; frenando, el de frenar
	ld a,(0cf18h)		;611d   ; 0xCF18 hacia donde mira
	inc a			;6120
	ld e,a			;6121
	ld a,(0cf1ah)		;6122   ; 0xCF1A estado que pide el mando
	add a,a			;6125   ; por 2
	sub 004h		;6126
	cp e			;6128   ; mira hacia donde va?
	jp z,L_613D		;6129
	inc e			;612c   ; e es 0?
	dec e			;612d
	jp z,L_6137		;612e
	ld hl,0a700h		;6131   ; frenando
	jp L_6155		;6134
L_6137:
	ld hl,0a180h		;6137   ; quieto_izq: El corredor, 16 x 32
	jp L_6155		;613a
L_613D:
	ld a,(hl)			;613d   ; con la X se elige el dibujo
	rrca			;613e   ; entre 8
	rrca			;613f
	rrca			;6140
	and 01fh		;6141
	and 003h		;6143
	ld h,a			;6145
	ld a,e			;6146
	add a,a			;6147   ; por 2
	add a,h			;6148
	ld l,a			;6149   ; A, a 16 bits
	ld h,000h		;614a
	add hl,hl			;614c   ; por 2: la tabla es de palabras
	ld bc,060d4h		;614d   ; pasos_t: Los cuatro dibujos de correr, a la izquierda y a la derecha
	add hl,bc			;6150
	ld a,(hl)			;6151   ; la palabra a la que apunta
	inc hl			;6152
	ld h,(hl)			;6153
	ld l,a			;6154
L_6155:
	ld (0cf28h),hl		;6155   ; 0xCF28 dibujo del corredor
	xor a			;6158   ; devuelve 0
	ret			;6159
quieto:		; Estado 1
	ex de,hl			;615a
	push hl			;615b
	call 05e3fh		;615c   ; cae: Baja 8 puntos, o lo que quepa
	pop hl			;615f
	or a			;6160   ; 0?
	jp z,L_616A		;6161
	ld bc,0000ah		;6164   ; +0x0A estado
	add hl,bc			;6167   ; sin suelo: al aire
	ld (hl),005h		;6168   ; estado = en el aire
L_616A:
	ld a,(0cf19h)		;616a   ; 0xCF19 velocidad
	or a			;616d   ; 0?
	jp z,L_6174		;616e
	call 05d66h		;6171   ; aun resbala
L_6174:
	ld a,(0cf18h)		;6174   ; 0xCF18 hacia donde mira
	dec a			;6177   ; 1?
	jp nz,L_6181		;6178
	ld hl,0a700h		;617b   ; quieto_der: El corredor, 16 x 32
	jp L_6184		;617e
L_6181:
	ld hl,0a180h		;6181   ; quieto_izq: El corredor, 16 x 32
L_6184:
	ld (0cf28h),hl		;6184   ; 0xCF28 dibujo del corredor
	xor a			;6187   ; devuelve 0
	ret			;6188

; ----------------------------------------------------------------------
; DATOS salto_t: El salto: lo que sube o baja en cada paso
;   0x6189..0x619a  (17 bytes)
DATA_salto_t:
	defb 0f8h,0f8h,0fah,0fch,0fdh,0feh,0ffh,000h,000h,001h,002h,003h,004h,006h,008h,008h	; 6189  ................
	defb 008h	; 6199

; ======================================================================
; CODIGO 0x619a..0x6422  (648 bytes)
; ======================================================================


salta:		; Estados 8 y 9: sigue la tabla del salto; soltar el boton lo corta
	ex de,hl			;619a
	ld (0cf6ah),hl		;619b   ; 0xCF6A corredor
	ex de,hl			;619e
	ld (0cf69h),a		;619f   ; 0xCF69 paso del salto
	ld hl,0000ah		;61a2   ; +0x0A estado
	add hl,de			;61a5
	ld a,(hl)			;61a6
	cp 009h		;61a7   ; salto doble
	jp nz,L_61D1		;61a9
	ld a,(0cf69h)		;61ac   ; 0xCF69 paso del salto
	rrca			;61af   ; entre 2
	and 07fh		;61b0   ; el doble tarda el doble
	ld (0cf69h),a		;61b2   ; 0xCF69 paso del salto
	cp 006h		;61b5   ; menos de 6?
	jp nc,L_61ED		;61b7
	ld hl,0000ch		;61ba   ; +0x0C boton 1 apretado
	add hl,de			;61bd
	ld a,(hl)			;61be
	or a			;61bf   ; 0?
	jp nz,L_61ED		;61c0
	ld a,006h		;61c3   ; boton suelto: a la mitad del salto
	ld (0cf69h),a		;61c5   ; 0xCF69 paso del salto
	ld hl,00010h		;61c8   ; +0x10 cuenta del estado
	add hl,de			;61cb
	ld (hl),00ch		;61cc   ; cuenta del estado = 0x0C
	jp L_61ED		;61ce
L_61D1:
	ld a,(0cf69h)		;61d1   ; 0xCF69 paso del salto
	cp 006h		;61d4   ; menos de 6?
	jp nc,L_61ED		;61d6
	ld hl,0000ch		;61d9   ; +0x0C boton 1 apretado
	add hl,de			;61dc
	ld a,(hl)			;61dd
	or a			;61de   ; 0?
	jp nz,L_61ED		;61df
	ld hl,00010h		;61e2   ; +0x10 cuenta del estado
	add hl,de			;61e5
	ld (hl),006h		;61e6   ; cuenta del estado = 0x06
	ld a,006h		;61e8
	ld (0cf69h),a		;61ea   ; 0xCF69 paso del salto
L_61ED:
	ld a,(0cf69h)		;61ed   ; 0xCF69 paso del salto
	cp 010h		;61f0   ; menos de 16?
	jp nc,L_6216		;61f2
	ld l,a			;61f5   ; A, a 16 bits
	ld h,000h		;61f6
	ld bc,06189h		;61f8   ; salto_t: El salto
	add hl,bc			;61fb
	ld a,(hl)			;61fc
	call 05cddh		;61fd   ; sube o baja
	or a			;6200   ; 0?
	jp nz,L_6222		;6201
	ld a,(0cf69h)		;6204   ; 0xCF69 paso del salto
	or a			;6207   ; 0?
	jp nz,L_620E		;6208
	ld a,002h		;620b   ; no tiene sitio encima
	ret			;620d
L_620E:
	cp 009h		;620e   ; menos de 9?
	jp c,L_6222		;6210
	ld a,005h		;6213   ; 5: ya cae
	ret			;6215
L_6216:
	ld a,008h		;6216   ; 0x08 puntos, con signo
	call 05cddh		;6218   ; pasada la tabla, ocho por paso
	or a			;621b   ; 0?
	jp nz,L_6222		;621c
	ld a,005h		;621f   ; devuelve 0x5
	ret			;6221
L_6222:
	ld a,(0cf19h)		;6222   ; 0xCF19 velocidad
	or a			;6225   ; 0?
	jp z,L_622C		;6226
	call 05d66h		;6229   ; en el aire tambien avanza
L_622C:
	ld a,(0cf27h)		;622c   ; 0xCF27 acaba de apretar el boton 2
	or a			;622f   ; 0?
	jp z,L_6251		;6230
	ld a,(0cf69h)		;6233   ; 0xCF69 paso del salto
	or a			;6236   ; 0?
	jp z,L_6251		;6237   ; sin tocar el boton 2 al despegar
	ld hl,(0cf6ah)		;623a   ; 0xCF6A corredor
	ex de,hl			;623d
	ld hl,0000fh		;623e   ; +0x0F pasos con el brazo o el pie fuera
	add hl,de			;6241
	ld a,(hl)			;6242
	or a			;6243   ; 0?
	jp nz,L_6251		;6244
	ld hl,0000fh		;6247   ; +0x0F pasos con el brazo o el pie fuera
	add hl,de			;624a
	ld (hl),005h		;624b   ; lanza la pelota blanca o da la patada en el aire
	ex de,hl			;624d
	call 059d4h		;624e   ; el golpe en el aire
L_6251:
	ld hl,(0cf6ah)		;6251   ; 0xCF6A corredor
	ex de,hl			;6254
	ld hl,0000fh		;6255   ; +0x0F pasos con el brazo o el pie fuera
	add hl,de			;6258
	ld a,(hl)			;6259
	or a			;625a   ; 0?
	jp z,L_6279		;625b
	ld a,(0cf18h)		;625e   ; 0xCF18 hacia donde mira
	dec a			;6261   ; 1?
	jp nz,L_626B		;6262
	ld hl,0a900h		;6265   ; frena_der: El corredor, 16 x 32
	jp L_626E		;6268
L_626B:
	ld hl,0a380h		;626b   ; frena_izq: El corredor, 16 x 32
L_626E:
	ld (0cf28h),hl		;626e   ; 0xCF28 dibujo del corredor
	ld hl,0000fh		;6271   ; +0x0F pasos con el brazo o el pie fuera
	add hl,de			;6274
	dec (hl)			;6275   ; un paso menos con el pie fuera
	jp L_628C		;6276
L_6279:
	ld a,(0cf18h)		;6279   ; 0xCF18 hacia donde mira
	dec a			;627c   ; 1?
	jp nz,L_6286		;627d
	ld hl,0a600h		;6280   ; corre_der_2: El corredor, 16 x 32
	jp L_6289		;6283
L_6286:
	ld hl,0a080h		;6286   ; corre_izq_2: El corredor, 16 x 32
L_6289:
	ld (0cf28h),hl		;6289   ; 0xCF28 dibujo del corredor
L_628C:
	xor a			;628c   ; devuelve 0
	ret			;628d
despedido:		; Estado 0x0C: vuela hacia atras y hacia arriba 16 pasos, y baja
	ld (0cf6ch),a		;628e   ; 0xCF6C cuenta del estado
	push de			;6291   ; se guarda el segundo parametro
	cp 010h		;6292   ; menos de 16?
	jp nc,L_629D		;6294
	ld hl,0fff8h		;6297   ; si se cumple, 0xfff8
	jp L_62A0		;629a
L_629D:
	ld hl,00008h		;629d   ; si no, 0x0008
L_62A0:
	ld a,l			;62a0
	call 05cddh		;62a1   ; ocho arriba o abajo
	pop de			;62a4
	or a			;62a5   ; 0?
	jp nz,L_62D2		;62a6
	ld a,(0cf6ch)		;62a9   ; desde el paso 32
	cp 020h		;62ac   ; menos de 32?
	jp c,L_62D2		;62ae
	ld a,(0cf18h)		;62b1   ; 0xCF18 hacia donde mira
	dec a			;62b4   ; 1?
	jp nz,L_62BB		;62b5
	ld a,004h		;62b8   ; si iba a la derecha cae de pie
	ret			;62ba
L_62BB:
	ld hl,0000eh		;62bb   ; +0x0E hacia donde mira
	add hl,de			;62be
	ld a,001h		;62bf
	ld (0cf18h),a		;62c1   ; 0xCF18 hacia donde mira
	ld (hl),a			;62c4
	ld hl,(0cf88h)		;62c5   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;62c8
	or 008h		;62c9   ; sonido: al suelo
	ld l,a			;62cb
	ld (0cf88h),hl		;62cc   ; el sonido de caer
	ld a,00eh		;62cf   ; si iba a la izquierda, tumbado
	ret			;62d1
L_62D2:
	ld a,(0cf17h)		;62d2   ; 0xCF17 cuenta de pasos
	cp 080h		;62d5   ; al principio, 8 puntos por paso
	jp nc,L_62DF		;62d7
	ld a,001h		;62da   ; 1 si se cumple
	jp L_62E0		;62dc
L_62DF:
	xor a			;62df   ; 0 si no
L_62E0:
	ld b,a			;62e0
	ld a,008h		;62e1   ; 8 puntos
	sub b			;62e3
	push de			;62e4   ; se guarda el segundo parametro
	call 05d66h		;62e5   ; hacia atras
	ld a,(0cf18h)		;62e8   ; 0xCF18 hacia donde mira
	pop de			;62eb
	dec a			;62ec   ; 1?
	jp nz,L_62F9		;62ed
	ld hl,0a600h		;62f0   ; corre_der_2: El corredor, 16 x 32
	ld (0cf28h),hl		;62f3   ; 0xCF28 dibujo del corredor
	jp L_631E		;62f6
L_62F9:
	ld hl,00013h		;62f9   ; +0x13 lleva la pelota
	add hl,de			;62fc
	ld a,(hl)			;62fd
	or a			;62fe   ; 0?
	jp z,L_6318		;62ff
	ld hl,00013h		;6302   ; +0x13 lleva la pelota
	add hl,de			;6305
	xor a			;6306
	ld (0cdf7h),a		;6307   ; quieta en el aire
	ld (hl),a			;630a   ; ya no la lleva
	ex de,hl			;630b
	ld a,(hl)			;630c   ; la palabra a la que apunta
	inc hl			;630d
	ld h,(hl)			;630e
	ld l,a			;630f
	ld (0ce0ah),hl		;6310   ; 0xCE0A la pelota: X
	ld a,003h		;6313
	ld (0cdf3h),a		;6315   ; la pelota se le escapa hacia arriba
L_6318:
	ld hl,0a980h		;6318   ; despedido_der: El corredor, 16 x 32
	ld (0cf28h),hl		;631b   ; 0xCF28 dibujo del corredor
L_631E:
	xor a			;631e   ; devuelve 0
	ret			;631f
golpeado:		; Estado 0x0B: rebota con la tabla del salto y cae tumbado
	cp 010h		;6320   ; menos de 16?
	jp nc,L_6348		;6322
	push af			;6325
	ld a,(0cf18h)		;6326   ; 0xCF18 hacia donde mira
	dec a			;6329   ; 1?
	jp nz,L_6333		;632a
	ld hl,0a400h		;632d   ; despedido_izq: El corredor, 16 x 32
	jp L_6336		;6330
L_6333:
	ld hl,0a980h		;6333   ; despedido_der: El corredor, 16 x 32
L_6336:
	ld (0cf28h),hl		;6336   ; 0xCF28 dibujo del corredor
	pop af			;6339
	ld l,a			;633a   ; A, a 16 bits
	ld h,000h		;633b
	ld bc,06189h		;633d   ; salto_t: El salto
	add hl,bc			;6340
	ld a,(hl)			;6341
	call 05cddh		;6342   ; mueve_y: Sube o baja A puntos al corredor si cabe
	jp L_636D		;6345   ; rebota
L_6348:
	ld a,008h		;6348   ; 0x08 puntos, con signo
	push de			;634a   ; se guarda el segundo parametro
	call 05cddh		;634b   ; mueve_y: Sube o baja A puntos al corredor si cabe
	pop de			;634e
	or a			;634f   ; 0?
	jp nz,L_636D		;6350
	ld hl,0000eh		;6353   ; +0x0E hacia donde mira
	add hl,de			;6356
	ld a,(0cf18h)		;6357   ; 0xCF18 hacia donde mira
	cpl			;635a   ; cambia de signo
	inc a			;635b
	ld (0cf18h),a		;635c   ; 0xCF18 hacia donde mira
	ld (hl),a			;635f
	ld hl,(0cf88h)		;6360   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;6363
	or 008h		;6364   ; sonido: al suelo
	ld l,a			;6366
	ld (0cf88h),hl		;6367   ; el sonido de caer
	ld a,00eh		;636a   ; tumbado
	ret			;636c
L_636D:
	ld a,004h		;636d   ; 4 puntos
	call 05d66h		;636f   ; cuatro puntos por paso
	xor a			;6372   ; devuelve 0
	ret			;6373
resbala:		; Estado 0x0D: seis pasos de resbalon, y al suelo
	cp 006h		;6374   ; menos de 6?
	jp c,L_6386		;6376
	ld hl,(0cf88h)		;6379   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;637c
	or 008h		;637d   ; sonido: al suelo
	ld l,a			;637f
	ld (0cf88h),hl		;6380   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,00eh		;6383   ; devuelve 0xe
	ret			;6385
L_6386:
	ld a,(0cf18h)		;6386   ; 0xCF18 hacia donde mira
	dec a			;6389   ; 1?
	jp nz,L_6393		;638a
	ld hl,0a980h		;638d   ; despedido_der: El corredor, 16 x 32
	jp L_6396		;6390
L_6393:
	ld hl,0a400h		;6393   ; despedido_izq: El corredor, 16 x 32
L_6396:
	ld (0cf28h),hl		;6396   ; 0xCF28 dibujo del corredor
	ld a,008h		;6399   ; 8 puntos
	call 05d66h		;639b   ; ocho puntos por paso
	xor a			;639e   ; devuelve 0
	ret			;639f
tumbado:		; Estado 0x0E: 76 pasos en el suelo; suelta la pelota
	cp 04ch		;63a0   ; menos de 76?
	jp c,L_63CC		;63a2   ; aun no ha pasado el tiempo
	ld hl,0001ah		;63a5   ; +0x1A energia
	add hl,de			;63a8
	ld a,(hl)			;63a9
	or a			;63aa   ; 0?
	jp z,L_63C3		;63ab
	ld hl,00014h		;63ae   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;63b1
	ld (hl),001h		;63b2   ; 1: un rato a salvo
	ld hl,0001ah		;63b4   ; +0x1A energia
	add hl,de			;63b7
	ld a,02fh		;63b8   ; cuanta menos energia, mas largo
	sub (hl)			;63ba
	ld hl,00015h		;63bb   ; +0x15 lo que le queda al poder
	add hl,de			;63be
	ld (hl),a			;63bf   ; a lo que le queda al poder
	ld a,001h		;63c0   ; en pie
	ret			;63c2
L_63C3:
	ld hl,00010h		;63c3   ; +0x10 cuenta del estado
	add hl,de			;63c6
	ld (hl),04bh		;63c7   ; sin energia no se levanta
	jp L_6403		;63c9
L_63CC:
	or a			;63cc   ; 0?
	jp nz,L_6403		;63cd   ; solo al llegar al suelo
	ld hl,00013h		;63d0   ; +0x13 lleva la pelota
	add hl,de			;63d3
	ld a,(hl)			;63d4
	or a			;63d5   ; 0?
	jp z,L_63F0		;63d6
	ld hl,00013h		;63d9   ; +0x13 lleva la pelota
	add hl,de			;63dc
	xor a			;63dd
	ld (0cdf7h),a		;63de   ; 0xCDF7 la pelota: cuenta
	ld (hl),a			;63e1   ; ya no la lleva
	ld l,e			;63e2
	ld h,d			;63e3
	ld a,(hl)			;63e4   ; la palabra a la que apunta
	inc hl			;63e5
	ld h,(hl)			;63e6
	ld l,a			;63e7
	ld (0ce0ah),hl		;63e8   ; 0xCE0A la pelota: X
	ld a,002h		;63eb
	ld (0cdf3h),a		;63ed   ; la pelota, botando
L_63F0:
	ld a,(0cf18h)		;63f0   ; 0xCF18 hacia donde mira
	dec a			;63f3   ; 1?
	jp nz,L_63FD		;63f4
	ld hl,0aa00h		;63f7   ; sentado_der: El corredor, 16 x 32
	jp L_6400		;63fa
L_63FD:
	ld hl,0a480h		;63fd   ; sentado_izq: El corredor, 16 x 32
L_6400:
	ld (0cf28h),hl		;6400   ; 0xCF28 dibujo del corredor
L_6403:
	ld l,e			;6403
	ld h,d			;6404
	push de			;6405   ; se guarda el segundo parametro
	call 05e3fh		;6406   ; y si no hay suelo, cae
	pop de			;6409
	or a			;640a   ; 0?
	jp nz,L_6420		;640b   ; en el aire
	ld l,e			;640e
	ld h,d			;640f
	ld c,(hl)			;6410   ; la palabra a la que apunta
	inc hl			;6411
	ld b,(hl)			;6412
	ld hl,00008h		;6413   ; +0x08 Y
	add hl,bc			;6416
	ld a,l			;6417
	and 0f0h		;6418   ; se cuadra en su casilla
	ld c,a			;641a
	ld b,h			;641b
	ex de,hl			;641c
	ld (hl),c			;641d   ; guarda la palabra
	inc hl			;641e
	ld (hl),b			;641f
L_6420:
	xor a			;6420   ; devuelve 0
	ret			;6421

; ----------------------------------------------------------------------
; DATOS rumbo_t: De la direccion del mando al estado: 1 quieto, 3 derecha,
;   0x0A agachado, 2 izquierda
;   0x6422..0x642b  (9 bytes)
DATA_rumbo_t:
	defb 001h,001h,003h,003h,003h,00ah,002h,002h,002h	; 6422  .........

; ======================================================================
; CODIGO 0x642b..0x65cb  (416 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS MANDOS =====
; ----------------------------------------------------------------------
quiere:		; El estado que pide el mando del corredor; en los estados 0x0B y siguientes, ninguno
	ld c,l			;642b
	ld b,h			;642c
	ld a,(0cf16h)		;642d   ; 0xCF16 estado del corredor
	cp 00bh		;6430   ; golpeado
	jp c,L_6438		;6432
	ld a,001h		;6435   ; 1: lo mismo que quieto
	ret			;6437
L_6438:
	ld hl,0001ch		;6438   ; +0x1C es del ordenador
	add hl,bc			;643b
	ld a,(hl)			;643c
	or a			;643d   ; 0?
	jp z,L_644E		;643e   ; lo lleva el ordenador
	ld hl,0001eh		;6441   ; +0x1E mando del ordenador
	add hl,bc			;6444
	ld l,(hl)			;6445
	ld h,000h		;6446
	ld bc,06422h		;6448   ; rumbo_t: De la direccion del mando al estado
	add hl,bc			;644b
	ld a,(hl)			;644c
	ret			;644d
L_644E:
	ld a,e			;644e
	dec a			;644f   ; 1?
	jp nz,L_645B		;6450
	ld a,002h		;6453   ; el segundo jugador, con el mando 2
	call 0412ch		;6455   ; GTSTCK(2)
	jp L_6468		;6458
L_645B:
	xor a			;645b   ; 0: 0 cursores, 1 y 2 mandos
	call 0412ch		;645c   ; el primero, con los cursores
	or a			;645f   ; 0?
	jp nz,L_6468		;6460
	ld a,001h		;6463   ; o con el mando 1
	call 0412ch		;6465   ; GTSTCK(1)
L_6468:
	ld l,a			;6468   ; A, a 16 bits
	ld h,000h		;6469
	ld bc,06422h		;646b   ; rumbo_t: De la direccion del mando al estado
	add hl,bc			;646e
	ld a,(hl)			;646f
	ret			;6470
boton_1:		; El boton 1 de cada uno
	ld c,e			;6471
	ex de,hl			;6472
	ld a,(0cf16h)		;6473   ; 0xCF16 estado del corredor
	cp 00bh		;6476   ; golpeado
	jp c,L_647D		;6478
	xor a			;647b   ; caido no hay boton que valga
	ret			;647c
L_647D:
	ld hl,0001ch		;647d   ; +0x1C es del ordenador
	add hl,de			;6480
	ld a,(hl)			;6481
	or a			;6482   ; 0?
	jp z,L_648C		;6483
	ld hl,0001fh		;6486   ; +0x1F boton 1 del ordenador
	add hl,de			;6489
	ld a,(hl)			;648a
	ret			;648b
L_648C:
	ld a,c			;648c
	dec a			;648d   ; 1?
	jp nz,L_6497		;648e
	ld a,002h		;6491   ; mando 2
	call 0414eh		;6493   ; boton_de: GTTRIG de A
	ret			;6496
L_6497:
	xor a			;6497   ; espacio
	call 0414eh		;6498   ; boton_de: GTTRIG de A
	or a			;649b   ; 0?
	jp nz,L_64A8		;649c
	ld a,001h		;649f   ; mando 1
	call 0414eh		;64a1   ; boton_de: GTTRIG de A
	or a			;64a4   ; 0?
	jp z,L_64AB		;64a5
L_64A8:
	ld a,001h		;64a8   ; devuelve 0x1
	ret			;64aa
L_64AB:
	xor a			;64ab   ; devuelve 0
	ret			;64ac
boton_2:		; El boton 2 de cada uno
	ld c,e			;64ad
	ex de,hl			;64ae
	ld a,(0cf16h)		;64af   ; 0xCF16 estado del corredor
	cp 00bh		;64b2   ; golpeado
	jp c,L_64B9		;64b4
	xor a			;64b7   ; ni este
	ret			;64b8
L_64B9:
	ld hl,0001ch		;64b9   ; +0x1C es del ordenador
	add hl,de			;64bc
	ld a,(hl)			;64bd
	or a			;64be   ; 0?
	jp z,L_64C8		;64bf
	ld hl,00020h		;64c2   ; +0x20 boton 2 del ordenador
	add hl,de			;64c5
	ld a,(hl)			;64c6
	ret			;64c7
L_64C8:
	ld a,c			;64c8
	dec a			;64c9   ; 1?
	jp nz,L_64D3		;64ca
	ld a,002h		;64cd   ; mando 2
	call 0421dh		;64cf   ; boton_b: El segundo boton
	ret			;64d2
L_64D3:
	xor a			;64d3   ; GRAPH
	call 0421dh		;64d4   ; boton_b: El segundo boton
	or a			;64d7   ; 0?
	jp nz,L_64E4		;64d8
	ld a,001h		;64db   ; mando 1
	call 0421dh		;64dd   ; boton_b: El segundo boton
	or a			;64e0   ; 0?
	jp z,L_64E7		;64e1
L_64E4:
	ld a,001h		;64e4   ; devuelve 0x1
	ret			;64e6
L_64E7:
	xor a			;64e7   ; devuelve 0
	ret			;64e8

; ----------------------------------------------------------------------
; ===== PINTAR EN LAS DOS VENTANAS =====
; ----------------------------------------------------------------------
pinta_casilla:		; La casilla C en (X HL, Y E), en las dos ventanas si se ve
	ld a,c			;64e9
	ld c,l			;64ea
	ld b,h			;64eb
	add a,a			;64ec   ; cuatro letras por casilla
	add a,a			;64ed
	push af			;64ee
	ld a,e			;64ef
	ld hl,0ccc3h		;64f0   ; 0xCCC3 corredor 1: Y de su ventana
	sub (hl)			;64f3
	ld hl,0cf71h		;64f4   ; la Y, para la segunda ventana
	ld (hl),e			;64f7
	ld e,a			;64f8
	ld hl,(0ccbch)		;64f9   ; 0xCCBC corredor 1: X de su ventana
	ld a,c			;64fc   ; resta de 16 bits
	sub l			;64fd
	ld l,a			;64fe
	ld a,b			;64ff
	sbc a,h			;6500
	ld h,a			;6501
	push hl			;6502
	ld l,c			;6503
	ld h,b			;6504
	ld (0cf6fh),hl		;6505   ; 0xCF6F X
	pop hl			;6508
	call en_ventana		;6509   ; cuanto se ve en la primera
	pop bc			;650c
	ld c,b			;650d
	push bc			;650e
	or a			;650f   ; 0?
	jp z,L_651A		;6510
	ld e,a			;6513
	ld hl,(0cf6dh)		;6514   ; 0xCF6D nombres en la VRAM
	call 04da6h		;6517   ; las letras que se vean
L_651A:
	ld a,(0cf71h)		;651a   ; 0xCF71 Y
	ld hl,0cce6h		;651d   ; 0xCCE6 corredor 2: Y de su ventana
	sub (hl)			;6520
	ld e,a			;6521
	ld hl,(0ccdfh)		;6522   ; 0xCCDF corredor 2: X de su ventana
	push hl			;6525
	ld hl,(0cf6fh)		;6526   ; 0xCF6F X
	ld c,l			;6529
	ld b,h			;652a
	pop hl			;652b
	ld a,c			;652c   ; resta de 16 bits
	sub l			;652d
	ld l,a			;652e
	ld a,b			;652f
	sbc a,h			;6530
	ld h,a			;6531
	call en_ventana		;6532   ; y en la segunda
	pop bc			;6535
	or a			;6536
	ret z			;6537
	push bc			;6538
	ld hl,(0cf6dh)		;6539   ; 0xCF6D nombres en la VRAM
	ld bc,001a0h		;653c   ; trece lineas mas abajo, la ventana 2
	add hl,bc			;653f
	ld e,a			;6540
	pop bc			;6541
	call 04da6h		;6542   ; las letras que se vean
	ret			;6545
en_ventana:		; Que letras de la casilla caen dentro; 0 si ninguna
	ld c,l			;6546
	ld b,h			;6547
	ld a,c			;6548   ; compara BC con 0x00f1
	sub 0f1h		;6549
	ld a,b			;654b
	sbc a,000h		;654c
	jp c,L_6577		;654e
	ld hl,00008h		;6551   ; se sale por la derecha
	add hl,bc			;6554
	ld a,l			;6555   ; compara HL con 0x0101
	sub 001h		;6556
	ld a,h			;6558
	sbc a,001h		;6559
	jp c,L_6560		;655b
	xor a			;655e   ; ni un trozo
	ret			;655f
L_6560:
	ld a,c			;6560
	sub 0f8h		;6561
	or b			;6563
	jp nz,L_656D		;6564
	ld hl,00005h		;6567   ; solo las dos de la derecha
	jp L_6570		;656a
L_656D:
	ld hl,0000ah		;656d   ; solo las dos de la izquierda
L_6570:
	ld a,l			;6570
	ld (0cf72h),a		;6571   ; 0xCF72 letras que se ven
	jp L_657C		;6574
L_6577:
	ld a,00fh		;6577
	ld (0cf72h),a		;6579   ; 0xCF72 letras que se ven
L_657C:
	ld a,e			;657c
	cp 049h		;657d   ; la ventana mide 88 lineas
	jp c,L_65AA		;657f   ; por debajo de la ventana?
	ld a,e			;6582
	add a,008h		;6583
	cp 059h		;6585   ; menos de 89?
	jp nc,L_65A8		;6587
	ld a,e			;658a
	cp 050h		;658b   ; es 80?
	jp nz,L_6596		;658d
	ld hl,00003h		;6590   ; si se cumple, 0x0003
	jp L_6599		;6593
L_6596:
	ld hl,0000ch		;6596   ; si no, 0x000c
L_6599:
	push de			;6599   ; se guarda el segundo parametro
	ld a,(0cf72h)		;659a   ; 0xCF72 letras que se ven
	ld e,a			;659d
	ld a,e			;659e
	and l			;659f
	ld (0cf72h),a		;65a0   ; 0xCF72 letras que se ven
	pop de			;65a3
	or a			;65a4   ; 0?
	jp nz,L_65AA		;65a5
L_65A8:
	xor a			;65a8   ; ni un trozo
	ret			;65a9
L_65AA:
	ld hl,00008h		;65aa
	add hl,bc			;65ad
	ld b,003h		;65ae   ; 3 veces entre dos
	call 09df6h		;65b0   ; letra a lo ancho
	push hl			;65b3
	ld a,e			;65b4
	add a,008h		;65b5
	ld l,a			;65b7   ; A, a 16 bits
	ld h,000h		;65b8
	add hl,hl			;65ba   ; 32 letras por linea
	add hl,hl			;65bb
	pop de			;65bc
	add hl,de			;65bd
	ld bc,017dfh		;65be   ; tabla de nombres, menos una linea y una columna
	add hl,bc			;65c1
	ld (0cf6dh),hl		;65c2   ; 0xCF6D nombres en la VRAM
	ld hl,0cf72h		;65c5   ; 0xCF72 letras que se ven
	ld e,(hl)			;65c8
	ld a,e			;65c9
	ret			;65ca

; ----------------------------------------------------------------------
; DATOS colores_t: El primer color de cada corredor en sus cuatro casos:
;   normal, a salvo, con leche y con frasco azul
;   0x65cb..0x65d3  (8 bytes)
DATA_colores_t:
	defb 024h,061h,025h,024h	; 65cb
	defb 022h,061h,025h,022h	; 65cf

; ======================================================================
; CODIGO 0x65d3..0x6707  (308 bytes)
; ======================================================================


pinta_corredor:		; Colores, dibujo y sprites del corredor en su ventana, y en la del otro si anda cerca
	ld a,(0cf15h)		;65d3   ; 0xCF15 a que corredor le toca
	ld (0cf79h),a		;65d6   ; 0xCF79 sprites
	ld a,(0c88ah)		;65d9   ; 0xC88A banco puesto en 0xA000
	push hl			;65dc
	ld hl,0cf73h		;65dd   ; 0xCF73 poder
	ld (hl),e			;65e0
	ld (0cf78h),a		;65e1   ; 0xCF78 banco de antes
	ld a,00fh		;65e4   ; banco 0x0F
	call 041bfh		;65e6   ; los dibujos estan en el banco 0x0F
	pop de			;65e9
	ld hl,0000bh		;65ea   ; +0x0B colores puestos
	add hl,de			;65ed
	push de			;65ee   ; se guarda el segundo parametro
	ld a,(0cf73h)		;65ef   ; 0xCF73 poder
	ld c,a			;65f2
	ld a,c			;65f3
	cp (hl)			;65f4   ; los colores solo si cambian
	jp z,L_6620		;65f5
	ld hl,0000bh		;65f8   ; +0x0B colores puestos
	add hl,de			;65fb
	ld (hl),c			;65fc   ; a colores puestos
	ld a,(0cf79h)		;65fd   ; 0xCF79 sprites
	push af			;6600
	add a,a			;6601   ; por 4
	add a,a			;6602
	add a,c			;6603
	ld l,a			;6604   ; A, a 16 bits
	ld h,000h		;6605
	ld a,c			;6607
	ld bc,065cbh		;6608   ; colores_t: El primer color de cada corredor en sus cuatro casos
	add hl,bc			;660b
	ld e,(hl)			;660c
	cp 003h		;660d   ; con el frasco azul, otro contorno
	jp nz,L_6618		;660f
	ld hl,0006fh		;6612   ; si se cumple, 0x006f
	jp L_661B		;6615
L_6618:
	ld hl,00061h		;6618   ; si no, 0x0061
L_661B:
	ld c,l			;661b
	pop af			;661c
	call 043e1h		;661d   ; los pone
L_6620:
	pop de			;6620
	ld hl,00021h		;6621   ; +0x21 dibujo puesto
	add hl,de			;6624
	ld c,(hl)			;6625   ; la palabra a la que apunta
	inc hl			;6626
	ld b,(hl)			;6627
	ld hl,(0cf28h)		;6628   ; 0xCF28 dibujo del corredor
	push de			;662b   ; se guarda el segundo parametro
	ld a,l			;662c   ; son la misma ficha?
	cp c			;662d
	jp nz,L_6633		;662e
	ld a,h			;6631
	cp b			;6632
L_6633:
	jp z,L_6648		;6633
	ld hl,(0cf28h)		;6636   ; 0xCF28 dibujo del corredor
	push hl			;6639
	ld hl,00021h		;663a   ; +0x21 dibujo puesto
	add hl,de			;663d
	pop de			;663e
	ld (hl),e			;663f   ; a dibujo puesto
	inc hl			;6640
	ld (hl),d			;6641
	ld a,(0cf79h)		;6642   ; 0xCF79 sprites
	call 04452h		;6645   ; el dibujo solo si cambia
L_6648:
	pop de			;6648
	ld hl,00008h		;6649   ; +0x08 Y
	add hl,de			;664c
	ld a,(hl)			;664d
	ld hl,00009h		;664e   ; +0x09 Y de su ventana
	add hl,de			;6651
	sub (hl)			;6652   ; menos Y de su ventana
	ld (0cf7ah),a		;6653   ; 0xCF7A Y en su ventana
	and 080h		;6656   ; el signo
	jp z,L_665F		;6658   ; por encima de la ventana
	xor a			;665b
	ld (0cf7ah),a		;665c   ; 0xCF7A Y en su ventana
L_665F:
	ld hl,00012h		;665f   ; +0x12 primera linea de su ventana
	add hl,de			;6662
	ld a,(0cf7ah)		;6663   ; 0xCF7A Y en su ventana
	add a,(hl)			;6666
	ld c,a			;6667
	push de			;6668   ; se guarda el segundo parametro
	ld hl,00016h		;6669   ; +0x16 X en la pantalla
	add hl,de			;666c
	ld e,(hl)			;666d
	ld a,(0cf79h)		;666e   ; 0xCF79 sprites
	add a,a			;6671   ; por 4
	add a,a			;6672
	ld (0cf79h),a		;6673   ; 0xCF79 sprites
	call 0435dh		;6676   ; sus cuatro sprites
	ld hl,(0cd02h)		;6679   ; 0xCD02 el otro
	ld (0cf74h),hl		;667c   ; 0xCF74 el otro
	pop hl			;667f
	push hl			;6680
	ld c,(hl)			;6681   ; la palabra a la que apunta
	inc hl			;6682
	ld b,(hl)			;6683
	ld hl,(0cf74h)		;6684   ; 0xCF74 el otro
	ld a,c			;6687   ; resta de 16 bits
	sub (hl)			;6688
	ld c,a			;6689
	inc hl			;668a
	ld a,b			;668b
	sbc a,(hl)			;668c
	ld b,a			;668d
	dec hl			;668e
	push bc			;668f
	ld bc,00016h		;6690   ; +0x16 X en la pantalla
	add hl,bc			;6693
	ld l,(hl)			;6694
	ld h,000h		;6695
	pop bc			;6697
	add hl,bc			;6698
	ex de,hl			;6699
	ex de,hl			;669a
	ld (0cf76h),hl		;669b   ; 0xCF76 X en la ventana del otro
	ex de,hl			;669e
	pop hl			;669f
	ld a,d			;66a0
	cp 001h		;66a1   ; menos de 1?
	jp nc,L_66F1		;66a3   ; mas de 256 puntos: no se ve
	ld bc,00008h		;66a6   ; +0x08 Y
	add hl,bc			;66a9
	ld a,(hl)			;66aa
	ld hl,(0cf74h)		;66ab   ; 0xCF74 el otro
	ex de,hl			;66ae
	ld hl,00009h		;66af   ; +0x09 Y de su ventana
	add hl,de			;66b2
	sub (hl)			;66b3   ; menos Y de su ventana
	add a,018h		;66b4
	cp 069h		;66b6   ; en la ventana del otro
	jp nc,L_66F1		;66b8
	ld hl,00012h		;66bb   ; +0x12 primera linea de su ventana
	add hl,de			;66be
	push af			;66bf
	add a,(hl)			;66c0   ; mas primera linea de su ventana
	sub 018h		;66c1
	ld c,a			;66c3
	ld hl,(0cf76h)		;66c4   ; 0xCF76 X en la ventana del otro
	ex de,hl			;66c7
	ld a,(0cf79h)		;66c8   ; 0xCF79 sprites
	add a,008h		;66cb
	call 0435dh		;66cd   ; los otros cuatro
	pop af			;66d0
	cp 010h		;66d1   ; solo se ven las piernas
	jp nc,L_66E1		;66d3
	ld a,(0cf79h)		;66d6   ; 0xCF79 sprites
	add a,008h		;66d9
	call 043a4h		;66db   ; las piernas nada mas
	jp L_6700		;66de
L_66E1:
	cp 059h		;66e1   ; solo se ve la cabeza
	jp c,L_6700		;66e3
	ld a,(0cf79h)		;66e6   ; 0xCF79 sprites
	add a,00ah		;66e9
	call 043a4h		;66eb   ; la cabeza nada mas
	jp L_6700		;66ee
L_66F1:
	ld a,(0cf79h)		;66f1   ; 0xCF79 sprites
	push af			;66f4
	add a,008h		;66f5
	call 043a4h		;66f7   ; esconde_corredor: Dos sprites fuera, en las dos tablas
	pop af			;66fa
	add a,00ah		;66fb
	call 043a4h		;66fd   ; esconde_corredor: Dos sprites fuera, en las dos tablas
L_6700:
	ld a,(0cf78h)		;6700   ; 0xCF78 banco de antes
	call 041bfh		;6703   ; y el banco que habia
	ret			;6706

; ----------------------------------------------------------------------
; DATOS notas_t: Periodos de las 64 notas del PSG
;   0x6707..0x6787  (128 bytes)

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO =====
; ----------------------------------------------------------------------
DATA_notas_t:
	defw 006aeh,0064eh,005f4h,0059eh,0054dh,00501h,004b9h,00475h,00435h,003f9h,003c0h,0038ah	; 6707
	defw 00357h,00327h,002fah,002cfh,002a7h,00281h,0025dh,0023bh,0021bh,001fch,001e0h,001c5h	; 671f
	defw 001ach,00194h,0017dh,00168h,00153h,00140h,0012eh,0011dh,0010dh,000feh,000f0h,000e2h	; 6737
	defw 000d6h,000cah,000beh,000b4h,000aah,000a0h,00097h,0008fh,00087h,0007fh,00078h,00071h	; 674f
	defw 0006bh,00065h,0005fh,0005ah,00055h,00050h,0004ch,00047h,00043h,00040h,0003ch,00039h	; 6767
	defw 00035h,00000h,00000h,00000h	; 677f

; ======================================================================
; CODIGO 0x6787..0x6c5a  (1235 bytes)
; ======================================================================


musica:		; Un cuadro: la musica al ritmo de 0xCF85, los efectos cada seis cuadros y los volumenes
	ld a,(0cf8fh)		;6787   ; 0xCF8F cuadros del tiempo
	inc a			;678a
	ld (0cf8fh),a		;678b   ; 0xCF8F cuadros del tiempo
	ld b,a			;678e
	ld a,(0cf85h)		;678f   ; 0xCF85 compas de esta
	cp b			;6792
	jp nc,L_679A		;6793   ; aun no toca
	xor a			;6796
	ld (0cf8fh),a		;6797   ; 0xCF8F cuadros del tiempo
L_679A:
	ld a,(0cf91h)		;679a   ; 0xCF91 musica pedida
	or a			;679d   ; 0?
	jp z,L_67B4		;679e
	ld hl,0cf92h		;67a1   ; 0xCF92 musica en curso
	ld a,(0cf91h)		;67a4   ; 0xCF91 musica pedida
	cp (hl)			;67a7
	jp z,L_67B4		;67a8   ; ha cambiado la musica
	ld a,(0cf91h)		;67ab   ; 0xCF91 musica pedida
	call empieza_musica		;67ae   ; la nueva
	jp L_67C5		;67b1
L_67B4:
	ld a,(0cf8fh)		;67b4   ; 0xCF8F cuadros del tiempo
	or a			;67b7   ; 0?
	jp nz,L_67C5		;67b8
	ld a,(0cf92h)		;67bb   ; 0xCF92 musica en curso
	or a			;67be   ; 0?
	jp z,L_67C5		;67bf
	call avanza_musica		;67c2   ; un tiempo mas
L_67C5:
	ld a,(0cf90h)		;67c5   ; 0xCF90 cuadros del sonido
	inc a			;67c8
	ld (0cf90h),a		;67c9   ; 0xCF90 cuadros del sonido
	cp 006h		;67cc   ; seis cuadros
	jp c,L_67D5		;67ce
	xor a			;67d1
	ld (0cf90h),a		;67d2   ; 0xCF90 cuadros del sonido
L_67D5:
	ld hl,(0cf88h)		;67d5   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;67d8   ; HL es 0?
	or h			;67d9
	jp z,L_67EC		;67da
	ld hl,(0cf88h)		;67dd   ; 0xCF88 sonidos pedidos, un bit cada uno
	call empieza_sonido		;67e0   ; un sonido pedido
	ld hl,00000h		;67e3
	ld (0cf88h),hl		;67e6   ; y la peticion, borrada
	jp volumenes		;67e9   ; volumenes: Los tres canales siguen la forma de su volumen
L_67EC:
	ld a,(0cf90h)		;67ec   ; 0xCF90 cuadros del sonido
	or a			;67ef   ; 0?
	jp nz,volumenes		;67f0   ; volumenes: Los tres canales siguen la forma de su volumen
	ld hl,(0cf8ah)		;67f3   ; 0xCF8A sonido en curso
	ld a,l			;67f6   ; HL es 0?
	or h			;67f7
	jp z,volumenes		;67f8   ; volumenes: Los tres canales siguen la forma de su volumen
	call avanza_sonido		;67fb   ; el sonido en curso
volumenes:		; Los tres canales siguen la forma de su volumen
	ld c,000h		;67fe
	ld hl,0cfc0h		;6800   ; 0xCFC0 canal
	ld (hl),c			;6803
	ld de,0cf93h		;6804   ; 0xCF93 los tres canales
L_6807:
	ld hl,0cfc0h		;6807   ; 0xCFC0 canal
	ld c,(hl)			;680a
	ld a,c			;680b
	cp 003h		;680c   ; menos de 3?
	ret nc			;680e   ; los tres
	push de			;680f   ; se guarda el segundo parametro
	push bc			;6810
	ld hl,00005h		;6811   ; +0x05 volumen
	add hl,de			;6814
	ld a,(hl)			;6815
	or a			;6816   ; 0?
	jp z,L_684E		;6817   ; callado
	ld a,c			;681a
	ld (0cf87h),a		;681b   ; 0xCF87 canal
	ld hl,0000bh		;681e   ; +0x0B por donde va el volumen
	add hl,de			;6821
	ld c,e			;6822
	ld b,d			;6823
	ld e,(hl)			;6824   ; la palabra a la que apunta
	inc hl			;6825
	ld d,(hl)			;6826
	inc de			;6827
	ld (hl),d			;6828   ; guarda la palabra
	dec hl			;6829
	ld (hl),e			;682a
	ld l,e			;682b
	ld h,d			;682c
	ld a,(hl)			;682d
	cp 0ffh		;682e   ; acabada: se queda en el ultimo
	jp nz,L_6843		;6830   ; 0xFF
	ld hl,0000bh		;6833   ; +0x0B por donde va el volumen
	add hl,bc			;6836
	ld a,(hl)			;6837
	add a,0ffh		;6838
	ld (hl),a			;683a
	inc hl			;683b
	ld a,(hl)			;683c
	adc a,0ffh		;683d
	ld (hl),a			;683f
	jp L_684E		;6840
L_6843:
	ld e,a			;6843
	ld hl,0cfc0h		;6844   ; 0xCFC0 canal
	ld c,(hl)			;6847
	ld a,c			;6848
	or 008h		;6849
	call psg_musica		;684b   ; el volumen
L_684E:
	pop bc			;684e
	inc c			;684f
	ld hl,0cfc0h		;6850   ; 0xCFC0 canal
	ld (hl),c			;6853
	pop bc			;6854
	ld hl,0000fh		;6855   ; +0x0F el canal siguiente
	add hl,bc			;6858
	ex de,hl			;6859
	jp L_6807		;685a
apaga_sonido:		; Todo a cero, y a tocar la musica 0x0A, que es silencio
	call 0419eh		;685d   ; cierra_int: `di`
	call 04160h		;6860   ; calla_psg: GICINI y el mezclador en 0xB8
	ld hl,00000h		;6863
	ld (0cf8ah),hl		;6866   ; 0xCF8A sonido en curso
	ld (0cf88h),hl		;6869   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;686c
	ld (0cf92h),a		;686d   ; 0xCF92 musica en curso
	ld (0cf91h),a		;6870   ; 0xCF91 musica pedida
	ld c,000h		;6873   ; con 0x00
	ld de,0002dh		;6875   ; 0x002D bytes
	ld hl,0cf93h		;6878   ; 0xCF93 los tres canales
	call llena_ram		;687b   ; llena_ram: DE bytes desde HL, con C
	ld bc,0000ah		;687e   ; los compases de las diez musicas
	ld de,0cf7bh		;6881   ; 0xCF7B compas de cada musica
	ld hl,0741ch		;6884   ; compas_t: Cuadros por tiempo de cada musica, menos uno
	call 09de3h		;6887   ; b02 copia_corta: BC bytes de HL a DE
	ld a,00ah		;688a   ; musica 10
	ld (0cf91h),a		;688c   ; y arranca la musica del silencio
	call 0419ch		;688f   ; abre_int: `ei`
	ret			;6892
lee_nota:		; Las ordenes de la frase del canal HL: 0xFF fin; 0xC0 + n forma del volumen o ruido; 0x40 + n lo que duran las notas; 0x80 + n silencio; y nota
	ld (0cfc1h),hl		;6893   ; 0xCFC1 ficha del canal
L_6896:
	ld hl,(0cfc1h)		;6896   ; 0xCFC1 ficha del canal
	ld c,l			;6899
	ld b,h			;689a
	ld l,c			;689b
	ld h,b			;689c
	ld e,(hl)			;689d   ; la palabra a la que apunta
	inc hl			;689e
	ld d,(hl)			;689f
	inc de			;68a0
	ld (hl),d			;68a1   ; guarda la palabra
	dec hl			;68a2
	ld (hl),e			;68a3
	dec de			;68a4
	ld a,(de)			;68a5
	push af			;68a6
	and 0c0h		;68a7   ; bits 6 y 7: solido
	ld e,a			;68a9
	pop af			;68aa
	push af			;68ab
	and 03fh		;68ac
	ld (0cfc4h),a		;68ae   ; 0xCFC4 nota
	pop af			;68b1
	inc a			;68b2
	jp nz,L_68B9		;68b3   ; no era 0xFF
	ld a,001h		;68b6   ; 1: acabada
	ret			;68b8
L_68B9:
	ld a,e			;68b9
	cp 0c0h		;68ba   ; es 192?
	jp nz,L_6937		;68bc
	ld a,(0cfc4h)		;68bf   ; 0xCFC4 nota
	cp 020h		;68c2   ; menos de 32?
	jp c,L_690E		;68c4
	push af			;68c7
	ld a,007h		;68c8
	call 04175h		;68ca   ; lee_psg: Registro A del PSG
	and 0f7h		;68cd   ; ruido en el canal A
	or 001h		;68cf   ; el mezclador, sin quitarle nada a los demas
	ld e,a			;68d1
	ld a,007h		;68d2   ; R7
	call psg_musica		;68d4   ; psg_musica: Escribe en el PSG, salvo en el canal A si hay un sonido en curso
	pop af			;68d7
	push af			;68d8
	and 00fh		;68d9   ; el tono del ruido
	add a,a			;68db   ; por 2
	ld e,a			;68dc
	ld a,006h		;68dd   ; R6
	call psg_musica		;68df   ; psg_musica: Escribe en el PSG, salvo en el canal A si hay un sonido en curso
	pop af			;68e2
	cp 030h		;68e3   ; menos de 48?
	jp c,L_68F0		;68e5   ; 0xF0 o mas: ruido y tono a la vez
	ld a,001h		;68e8
	ld (0cf86h),a		;68ea   ; 0xCF86 hay ruido
	jp L_6896		;68ed
L_68F0:
	ld hl,(0cfc1h)		;68f0   ; 0xCFC1 ficha del canal
	ex de,hl			;68f3
	ld hl,00003h		;68f4   ; +0x03 lo que duran las notas
	add hl,de			;68f7
	ld a,(hl)			;68f8
	ld hl,00002h		;68f9   ; +0x02 tiempos que le quedan a la nota
	add hl,de			;68fc
	ld (hl),a			;68fd   ; a tiempos que le quedan a la nota
	ld hl,0000dh		;68fe   ; +0x0D la forma del volumen
	add hl,de			;6901
	ld c,(hl)			;6902   ; la palabra a la que apunta
	inc hl			;6903
	ld b,(hl)			;6904
	ld hl,0000bh		;6905   ; +0x0B por donde va el volumen
	add hl,de			;6908
	ld (hl),c			;6909   ; a por donde va el volumen
	inc hl			;690a
	ld (hl),b			;690b
	xor a			;690c   ; devuelve 0
	ret			;690d
L_690E:
	cp 010h		;690e   ; menos de 16?
	jp c,L_6896		;6910   ; 0xC0 a 0xCF no hacen nada
	sub 010h		;6913   ; la forma del volumen
	ld l,a			;6915   ; A, a 16 bits
	ld h,000h		;6916
	add hl,hl			;6918   ; por 16
	add hl,hl			;6919
	add hl,hl			;691a
	add hl,hl			;691b
	ld bc,06c5ah		;691c   ; formas_t: Siete formas de volumen, de 16 bytes
	add hl,bc			;691f
	ex de,hl			;6920
	ld hl,(0cfc1h)		;6921   ; 0xCFC1 ficha del canal
	push hl			;6924
	ld bc,0000dh		;6925   ; +0x0D la forma del volumen
	add hl,bc			;6928
	ld (hl),e			;6929   ; a la forma del volumen
	inc hl			;692a
	ld (hl),d			;692b
	pop hl			;692c
	ld bc,0000bh		;692d   ; +0x0B por donde va el volumen
	add hl,bc			;6930
	ld (hl),e			;6931   ; a por donde va el volumen
	inc hl			;6932
	ld (hl),d			;6933
	jp L_6896		;6934   ; y sigue leyendo
L_6937:
	ld a,e			;6937
	cp 040h		;6938   ; menos de 64?
	jp c,L_6964		;693a
	ld hl,00002h		;693d   ; +0x02 tiempos que le quedan a la nota
	add hl,bc			;6940
	ld a,(0cfc4h)		;6941   ; 0xCFC4 nota
	ld (hl),a			;6944
	ld hl,00003h		;6945   ; +0x03 lo que duran las notas
	add hl,bc			;6948
	ld (hl),a			;6949   ; a lo que duran las notas
	ld a,e			;694a
	cp 080h		;694b   ; es 128?
	jp nz,L_6896		;694d
	ld hl,00005h		;6950   ; +0x05 volumen
	add hl,bc			;6953
	ld (hl),000h		;6954   ; volumen = 0x00
	ld e,000h		;6956   ; silencio
	ld hl,00006h		;6958   ; +0x06 canal
	add hl,bc			;695b
	ld a,(hl)			;695c
	or 008h		;695d
	call psg_musica		;695f   ; volumen 0
	xor a			;6962   ; devuelve 0
	ret			;6963
L_6964:
	inc e			;6964   ; e es 0?
	dec e			;6965
	jp nz,L_6896		;6966
	ld hl,00006h		;6969   ; +0x06 canal
	add hl,bc			;696c
	push bc			;696d
	ld a,(hl)			;696e
	ld (0cfc3h),a		;696f   ; 0xCFC3 canal
	or a			;6972   ; 0?
	jp nz,L_69A0		;6973
	ld a,(0cf86h)		;6976   ; 0xCF86 hay ruido
	or a			;6979   ; 0?
	jp z,L_6991		;697a
	ld a,007h		;697d
	call 04175h		;697f   ; lee_psg: Registro A del PSG
	and 0feh		;6982
	ld e,a			;6984
	ld a,007h		;6985   ; R7
	call psg_musica		;6987   ; psg_musica: Escribe en el PSG, salvo en el canal A si hay un sonido en curso
	xor a			;698a
	ld (0cf86h),a		;698b   ; 0xCF86 hay ruido
	jp L_69A0		;698e   ; sin ruido
L_6991:
	ld a,007h		;6991
	call 04175h		;6993   ; lee_psg: Registro A del PSG
	or 008h		;6996
	and 0feh		;6998
	ld e,a			;699a
	ld a,007h		;699b   ; R7
	call psg_musica		;699d   ; psg_musica: Escribe en el PSG, salvo en el canal A si hay un sonido en curso
L_69A0:
	pop de			;69a0
	ld hl,0000bh		;69a1   ; +0x0B por donde va el volumen
	add hl,de			;69a4
	ld c,(hl)			;69a5   ; la palabra a la que apunta
	inc hl			;69a6
	ld b,(hl)			;69a7
	ld a,(bc)			;69a8   ; el primer volumen
	ld hl,00005h		;69a9   ; +0x05 volumen
	add hl,de			;69ac
	ld (hl),a			;69ad   ; a volumen
	push de			;69ae   ; se guarda el segundo parametro
	ld e,a			;69af
	ld a,(0cfc3h)		;69b0   ; 0xCFC3 canal
	ld (0cfc3h),a		;69b3   ; 0xCFC3 canal
	or 008h		;69b6
	call psg_musica		;69b8   ; psg_musica: Escribe en el PSG, salvo en el canal A si hay un sonido en curso
	ld hl,(0cfc4h)		;69bb   ; 0xCFC4 nota
	ld h,000h		;69be
	add hl,hl			;69c0   ; el periodo de la nota
	ld bc,06707h		;69c1   ; notas_t: Periodos de las 64 notas del PSG
	add hl,bc			;69c4
	ld e,(hl)			;69c5   ; la palabra a la que apunta
	inc hl			;69c6
	ld d,(hl)			;69c7
	push de			;69c8   ; se guarda el segundo parametro
	ld a,(0cfc3h)		;69c9   ; 0xCFC3 canal
	add a,a			;69cc   ; por 2
	ld (0cfc3h),a		;69cd   ; 0xCFC3 canal
	call psg_musica		;69d0   ; el byte bajo
	pop de			;69d3
	ld e,d			;69d4
	ld a,(0cfc3h)		;69d5   ; 0xCFC3 canal
	inc a			;69d8
	call psg_musica		;69d9   ; y el alto
	pop de			;69dc
	ld hl,00003h		;69dd   ; +0x03 lo que duran las notas
	add hl,de			;69e0
	ld a,(hl)			;69e1
	ld hl,00002h		;69e2   ; +0x02 tiempos que le quedan a la nota
	add hl,de			;69e5
	ld (hl),a			;69e6   ; a tiempos que le quedan a la nota
	ld hl,0000dh		;69e7   ; +0x0D la forma del volumen
	add hl,de			;69ea
	ld c,(hl)			;69eb   ; la palabra a la que apunta
	inc hl			;69ec
	ld b,(hl)			;69ed
	ld hl,0000bh		;69ee   ; +0x0B por donde va el volumen
	add hl,de			;69f1
	ld (hl),c			;69f2   ; a por donde va el volumen
	inc hl			;69f3
	ld (hl),b			;69f4
	xor a			;69f5   ; devuelve 0
	ret			;69f6
lee_frase:		; La frase siguiente de la lista: cuantas veces y donde; 0xFE o 0xFF, no hay mas
	ld (0cfc5h),hl		;69f7   ; 0xCFC5 ficha del canal
	push hl			;69fa
	ld bc,00007h		;69fb   ; +0x07 por donde va la lista
	add hl,bc			;69fe
	ld a,(hl)			;69ff   ; la palabra a la que apunta
	inc hl			;6a00
	ld h,(hl)			;6a01
	ld l,a			;6a02
	ld a,(hl)			;6a03
	push af			;6a04
	ld hl,(0cfc5h)		;6a05   ; 0xCFC5 ficha del canal
	ld bc,00007h		;6a08   ; +0x07 por donde va la lista
	add hl,bc			;6a0b
	ld e,(hl)			;6a0c
	ld a,e			;6a0d
	add a,003h		;6a0e   ; tres bytes por entrada
	ld (hl),a			;6a10
	inc hl			;6a11
	ld d,(hl)			;6a12
	ld a,d			;6a13
	adc a,000h		;6a14
	ld (hl),a			;6a16
	inc de			;6a17
	ex de,hl			;6a18
	ld e,(hl)			;6a19   ; la palabra a la que apunta
	inc hl			;6a1a
	ld d,(hl)			;6a1b
	pop af			;6a1c
	pop hl			;6a1d
	cp 0feh		;6a1e   ; menos de 254?
	ret nc			;6a20   ; no hay mas frases
	push hl			;6a21
	ld (hl),e			;6a22   ; guarda la palabra
	inc hl			;6a23
	ld (hl),d			;6a24
	dec a			;6a25   ; una vez menos
	pop hl			;6a26
	inc hl			;6a27   ; dos bytes mas alla
	inc hl			;6a28
	inc hl			;6a29   ; dos bytes mas alla
	inc hl			;6a2a
	ld (hl),a			;6a2b
	xor a			;6a2c   ; devuelve 0
	ret			;6a2d
avanza_musica:		; Los tres canales, un tiempo
	xor a			;6a2e
	ld (0cfc9h),a		;6a2f   ; 0xCFC9 canal
	ld hl,0cf93h		;6a32   ; 0xCF93 los tres canales
	ld (0cfc7h),hl		;6a35   ; 0xCFC7 ficha del canal
L_6A38:
	cp 003h		;6a38   ; menos de 3?
	ret nc			;6a3a   ; hechos los tres
	ld (0cf87h),a		;6a3b   ; 0xCF87 canal
	push hl			;6a3e
	inc hl			;6a3f   ; dos bytes mas alla
	inc hl			;6a40
	dec (hl)			;6a41   ; un tiempo menos
	ld a,(hl)			;6a42
	inc a			;6a43
	pop hl			;6a44
	or a			;6a45   ; 0?
	jp z,L_6A4C		;6a46
	jp L_6AD6		;6a49   ; aun suena la nota
L_6A4C:
	call lee_nota		;6a4c   ; lee_nota: Las ordenes de la frase del canal HL
	or a			;6a4f   ; 0?
	jp z,L_6AD6		;6a50   ; sigue la frase
	ld hl,(0cfc7h)		;6a53   ; 0xCFC7 ficha del canal
	ex de,hl			;6a56
	ld hl,00004h		;6a57   ; +0x04 veces que falta la frase
	add hl,de			;6a5a
	dec (hl)			;6a5b   ; una vez menos
	ld a,(hl)			;6a5c
	inc a			;6a5d
	jp z,L_6A8D		;6a5e
	ld hl,00009h		;6a61   ; +0x09 la frase de la lista
	add hl,de			;6a64
	ld c,(hl)			;6a65   ; la palabra a la que apunta
	inc hl			;6a66
	ld b,(hl)			;6a67
	ld hl,00007h		;6a68   ; +0x07 por donde va la lista
	add hl,de			;6a6b
	ld (hl),c			;6a6c   ; a por donde va la lista
	inc hl			;6a6d
	ld (hl),b			;6a6e
	ld hl,00007h		;6a6f   ; +0x07 por donde va la lista
	add hl,de			;6a72
	ld c,e			;6a73
	ld b,d			;6a74
	ld e,(hl)			;6a75
	ld a,e			;6a76
	add a,003h		;6a77
	ld (hl),a			;6a79
	inc hl			;6a7a
	ld d,(hl)			;6a7b
	ld a,d			;6a7c
	adc a,000h		;6a7d
	ld (hl),a			;6a7f
	inc de			;6a80
	ex de,hl			;6a81
	ld e,(hl)			;6a82   ; la palabra a la que apunta
	inc hl			;6a83
	ld d,(hl)			;6a84
	ld l,c			;6a85
	ld h,b			;6a86
	ld (hl),e			;6a87   ; guarda la palabra
	inc hl			;6a88
	ld (hl),d			;6a89
	jp L_6AD0		;6a8a
L_6A8D:
	ld hl,00009h		;6a8d   ; +0x09 la frase de la lista
	add hl,de			;6a90
	push de			;6a91   ; se guarda el segundo parametro
	ld a,(hl)			;6a92
	add a,003h		;6a93
	ld (hl),a			;6a95
	inc hl			;6a96
	ld a,(hl)			;6a97
	adc a,000h		;6a98
	ld (hl),a			;6a9a
	pop de			;6a9b
	ld l,e			;6a9c
	ld h,d			;6a9d
	call lee_frase		;6a9e   ; a la entrada siguiente
	ld (0cfc9h),a		;6aa1   ; 0xCFC9 canal
	or a			;6aa4   ; 0?
	jp z,L_6AD0		;6aa5   ; habia otra
	inc a			;6aa8
	jp nz,L_6AB6		;6aa9
	xor a			;6aac
	ld (0cf92h),a		;6aad   ; acabada: que nadie la tenga por sonando
	ld (0cf91h),a		;6ab0   ; 0xCF91 musica pedida
	jp L_6ABA		;6ab3
L_6AB6:
	xor a			;6ab6
	ld (0cf92h),a		;6ab7   ; 0xFE: vuelve a empezar
L_6ABA:
	ld e,000h		;6aba   ; = 0x00
	ld a,008h		;6abc   ; R8
	call psg_musica		;6abe   ; canal A a cero
	ld e,000h		;6ac1   ; = 0x00
	ld a,009h		;6ac3   ; R9
	call 04171h		;6ac5   ; canal B
	ld e,000h		;6ac8   ; = 0x00
	ld a,00ah		;6aca   ; R10
	call 04171h		;6acc   ; canal C
	ret			;6acf
L_6AD0:
	ld hl,(0cfc7h)		;6ad0   ; 0xCFC7 ficha del canal
	call lee_nota		;6ad3   ; lee_nota: Las ordenes de la frase del canal HL
L_6AD6:
	ld a,(0cfc9h)		;6ad6   ; 0xCFC9 canal
	inc a			;6ad9
	ld (0cfc9h),a		;6ada   ; 0xCFC9 canal
	ld hl,(0cfc7h)		;6add   ; 0xCFC7 ficha del canal
	ld bc,0000fh		;6ae0   ; +0x0F el canal siguiente
	add hl,bc			;6ae3
	ld (0cfc7h),hl		;6ae4   ; 0xCFC7 ficha del canal
	jp L_6A38		;6ae7
empieza_musica:		; La musica A: las listas de frases de sus tres canales y su compas
	ld (0cfcah),a		;6aea   ; 0xCFCA musica
	push af			;6aed
	xor a			;6aee
	ld (0cf86h),a		;6aef   ; 0xCF86 hay ruido
	pop af			;6af2
	ld (0cf92h),a		;6af3   ; 0xCF92 musica en curso
	ld c,000h		;6af6   ; con 0x00
	ld de,0002dh		;6af8   ; 0x002D bytes
	ld hl,0cf93h		;6afb   ; 0xCF93 los tres canales
	push af			;6afe
	call llena_ram		;6aff   ; llena_ram: DE bytes desde HL, con C
	xor a			;6b02
	ld hl,0cf93h		;6b03   ; 0xCF93 los tres canales
L_6B06:
	ld c,l			;6b06
	ld b,h			;6b07
	cp 003h		;6b08   ; menos de 3?
	jp nc,L_6B68		;6b0a   ; los tres
	ld l,c			;6b0d
	ld h,b			;6b0e
	ld (0cfcbh),hl		;6b0f   ; 0xCFCB ficha del canal
	ld l,a			;6b12   ; A, a 16 bits
	ld h,000h		;6b13
	add hl,hl			;6b15   ; por 2
	ex de,hl			;6b16
	push af			;6b17
	ld a,(0cfcah)		;6b18   ; 0xCFCA musica
	dec a			;6b1b
	ld l,a			;6b1c   ; A, a 16 bits
	ld h,000h		;6b1d
	add hl,hl			;6b1f   ; por 2
	ld c,l			;6b20
	ld b,h			;6b21
	add hl,hl			;6b22   ; por 2
	add hl,bc			;6b23
	ld bc,073e0h		;6b24   ; seis bytes por musica
	add hl,bc			;6b27
	add hl,de			;6b28
	ld e,(hl)			;6b29   ; la palabra a la que apunta
	inc hl			;6b2a
	ld d,(hl)			;6b2b
	ld hl,(0cfcbh)		;6b2c   ; 0xCFCB ficha del canal
	ld c,l			;6b2f
	ld b,h			;6b30
	ld hl,00009h		;6b31   ; +0x09 la frase de la lista
	add hl,bc			;6b34
	ld (hl),e			;6b35   ; a la frase de la lista
	inc hl			;6b36
	ld (hl),d			;6b37
	ld hl,00007h		;6b38   ; +0x07 por donde va la lista
	add hl,bc			;6b3b
	ld (hl),e			;6b3c   ; a por donde va la lista
	inc hl			;6b3d
	ld (hl),d			;6b3e
	ld hl,00003h		;6b3f   ; +0x03 lo que duran las notas
	add hl,bc			;6b42
	ld (hl),000h		;6b43   ; lo que duran las notas = 0x00
	ld hl,00002h		;6b45   ; +0x02 tiempos que le quedan a la nota
	add hl,bc			;6b48
	ld (hl),000h		;6b49   ; tiempos que le quedan a la nota = 0x00
	ld hl,00005h		;6b4b   ; +0x05 volumen
	add hl,bc			;6b4e
	ld (hl),00fh		;6b4f   ; a todo volumen hasta la primera nota
	ld hl,00006h		;6b51   ; +0x06 canal
	add hl,bc			;6b54
	pop af			;6b55
	ld (hl),a			;6b56   ; a canal
	ld l,c			;6b57
	ld h,b			;6b58
	push bc			;6b59
	push af			;6b5a
	call lee_frase		;6b5b   ; la primera frase
	pop af			;6b5e
	inc a			;6b5f
	pop bc			;6b60
	ld hl,0000fh		;6b61   ; +0x0F el canal siguiente
	add hl,bc			;6b64
	jp L_6B06		;6b65
L_6B68:
	pop af			;6b68
	dec a			;6b69
	ld l,a			;6b6a   ; A, a 16 bits
	ld h,000h		;6b6b
	ld bc,0cf7bh		;6b6d   ; 0xCF7B compas de cada musica
	add hl,bc			;6b70
	ld a,(hl)			;6b71
	ld (0cf85h),a		;6b72   ; 0xCF85 compas de esta
	call avanza_musica		;6b75   ; y a sonar
	ret			;6b78
empieza_sonido:		; Del bit mas alto pedido, su sonido: el canal A, y con ruido o tono
	ld (0cfcdh),hl		;6b79   ; 0xCFCD sonidos pedidos
	ld hl,08000h		;6b7c   ; el bit 15, el primero
	ld e,000h		;6b7f
	ld a,e			;6b81
	ld (0cfcfh),a		;6b82   ; 0xCFCF sonido
L_6B85:
	ld a,l			;6b85   ; HL es 0?
	or h			;6b86
	ret z			;6b87   ; no hay ninguno
	ex de,hl			;6b88
	ld hl,(0cfcdh)		;6b89   ; 0xCFCD sonidos pedidos
	ex de,hl			;6b8c
	ld a,e			;6b8d
	and l			;6b8e
	ld c,a			;6b8f
	ld a,d			;6b90
	and h			;6b91
	ld b,a			;6b92
	ld a,c			;6b93
	or b			;6b94
	jp z,L_6BE3		;6b95
	ld (0cf8ah),hl		;6b98   ; el mas urgente
	ld hl,0cfcfh		;6b9b   ; 0xCFCF sonido
	ld e,(hl)			;6b9e
	ld l,e			;6b9f
	ld h,000h		;6ba0
	add hl,hl			;6ba2   ; por 2: la tabla es de palabras
	ld bc,074cfh		;6ba3   ; sonidos_t: Los 16 sonidos, del bit 15 al 0
	add hl,bc			;6ba6
	ld a,(hl)			;6ba7   ; la palabra a la que apunta
	inc hl			;6ba8
	ld h,(hl)			;6ba9
	ld l,a			;6baa
	ld (0cf8ch),hl		;6bab   ; 0xCF8C por donde va el sonido
	ld hl,(0cf8ch)		;6bae   ; 0xCF8C por donde va el sonido
	ld a,(hl)			;6bb1
	ld (0cfcfh),a		;6bb2   ; 0xCFCF sonido
	and 0f0h		;6bb5
	jp z,L_6BC9		;6bb7   ; sin nibble alto, es un tono
	ld a,001h		;6bba
	ld (0cf8eh),a		;6bbc   ; 0xCF8E el sonido lleva ruido
	ld e,0b1h		;6bbf   ; tonos en B y C, ruido en A
	ld a,007h		;6bc1   ; R7
	call 04171h		;6bc3   ; psg: Registro A del PSG = E
	jp L_6BDF		;6bc6
L_6BC9:
	xor a			;6bc9
	ld (0cf8eh),a		;6bca   ; 0xCF8E el sonido lleva ruido
	ld e,0b8h		;6bcd   ; = 0xB8
	ld a,007h		;6bcf   ; R7
	call 04171h		;6bd1   ; psg: Registro A del PSG = E
	ld a,(0cfcfh)		;6bd4   ; 0xCFCF sonido
	and 00fh		;6bd7
	ld e,a			;6bd9
	ld a,001h		;6bda   ; R1
	call 04171h		;6bdc   ; el byte alto, fijo
L_6BDF:
	call avanza_sonido		;6bdf   ; el primer paso
	ret			;6be2
L_6BE3:
	ld b,001h		;6be3   ; 1 veces entre dos
	call 09df6h		;6be5   ; el bit siguiente
	ld a,(0cfcfh)		;6be8   ; 0xCFCF sonido
	ld e,a			;6beb
	inc e			;6bec
	ld a,e			;6bed
	ld (0cfcfh),a		;6bee   ; 0xCFCF sonido
	jp L_6B85		;6bf1
avanza_sonido:		; Un paso del sonido: el nibble alto, tono; el bajo, volumen
	ld hl,(0cf8ch)		;6bf4   ; 0xCF8C por donde va el sonido
	inc hl			;6bf7
	ld (0cf8ch),hl		;6bf8   ; 0xCF8C por donde va el sonido
	ld l,(hl)			;6bfb
	ld a,l			;6bfc
	inc a			;6bfd
	jp nz,L_6C0F		;6bfe
	ld hl,00000h		;6c01   ; 0xFF: fin
	ld (0cf8ah),hl		;6c04   ; 0xCF8A sonido en curso
	ld e,000h		;6c07   ; = 0x00
	ld a,008h		;6c09   ; R8
	call 04171h		;6c0b   ; volumen 0
	ret			;6c0e
L_6C0F:
	ld a,(0cf8eh)		;6c0f   ; 0xCF8E el sonido lleva ruido
	ld h,l			;6c12
	push hl			;6c13
	or a			;6c14   ; 0?
	jp z,L_6C27		;6c15
	ld a,l			;6c18
	rrca			;6c19   ; entre 8
	rrca			;6c1a
	rrca			;6c1b
	and 01fh		;6c1c
	ld e,a			;6c1e
	ld a,006h		;6c1f   ; R6
	call 04171h		;6c21   ; el tono del ruido
	jp L_6C2F		;6c24
L_6C27:
	ld a,l			;6c27
	and 0f0h		;6c28
	ld e,a			;6c2a
	xor a			;6c2b   ; R0
	call 04171h		;6c2c   ; el byte bajo del tono
L_6C2F:
	pop af			;6c2f
	and 00fh		;6c30
	ld e,a			;6c32
	ld a,008h		;6c33   ; R8
	call 04171h		;6c35   ; y el volumen
	ret			;6c38
psg_musica:		; Escribe en el PSG, salvo en el canal A si hay un sonido en curso
	ld (0cfd0h),a		;6c39   ; 0xCFD0 registro
	ld a,(0cf87h)		;6c3c   ; 0xCF87 canal
	or a			;6c3f   ; 0?
	jp nz,L_6C49		;6c40   ; solo se estorban en el canal A
	ld hl,(0cf8ah)		;6c43   ; 0xCF8A sonido en curso
	ld a,l			;6c46   ; HL es 0?
	or h			;6c47
	ret nz			;6c48   ; hay un sonido: la musica se calla ahi
L_6C49:
	ld a,(0cfd0h)		;6c49   ; 0xCFD0 registro
	call 04171h		;6c4c   ; psg: Registro A del PSG = E
	ret			;6c4f
llena_ram:		; DE bytes desde HL, con C
	ld a,e			;6c50
	or d			;6c51
	ret z			;6c52
	ld a,c			;6c53
	ld (hl),a			;6c54
	inc hl			;6c55
	dec de			;6c56
	jp llena_ram		;6c57   ; llena_ram: DE bytes desde HL, con C

; ----------------------------------------------------------------------
; DATOS formas_t: Siete formas de volumen, de 16 bytes; 0xFF, se queda como
;   esta. Las musicas usan la 1, la 3, la 5 y la 6
;   0x6c5a..0x6cca  (112 bytes)
DATA_formas_t:
	defb 00eh,00dh,00ch,00bh,00ah,009h,008h,007h,006h,005h,004h,003h,002h,001h,001h,0ffh	; 6c5a  ................
	defb 00eh,00eh,00dh,00dh,00ch,00ch,00bh,00bh,00ah,00ah,009h,009h,008h,008h,007h,0ffh	; 6c6a  ................
	defb 00eh,00dh,00ch,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,0ffh	; 6c7a  ................
	defb 00ch,00dh,00eh,00dh,00ch,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,0ffh	; 6c8a  ................
	defb 00ch,00ch,00dh,00dh,00eh,00eh,00fh,00fh,00eh,00eh,00dh,00dh,00ch,00ch,00bh,0ffh	; 6c9a  ................
	defb 00ch,00eh,00dh,00dh,00ch,00ch,00ch,00bh,00bh,00bh,00ah,00ah,00ah,009h,009h,0ffh	; 6caa  ................
	defb 00ch,00dh,00eh,00dh,00dh,00ch,00ch,00ch,00bh,00bh,00bh,00ah,00ah,00ah,009h,0ffh	; 6cba  ................

; ----------------------------------------------------------------------
; DATOS frases: Las frases de las musicas y, detras de las de cada canal, su
;   lista: veces y direccion; 0xFF fin, 0xFE vuelve a empezar
;   0x6cca..0x73e0  (1814 bytes)
DATA_frases:
	defb 08fh,0ffh,014h,0cah,06ch,0ffh,000h,000h,0d3h,083h,041h,01fh,040h,01fh,01fh,041h	; 6cca  ....l.....A.@..A
	defb 01fh,01ch,01fh,024h,042h,022h,040h,022h,041h,01dh,026h,042h,024h,040h,024h,043h	; 6cda  ...$B"@"A.&B$@$C
	defb 01fh,0ffh,002h,0d2h,06ch,0ffh,000h,000h,0d3h,087h,041h,01ch,018h,01ch,01fh,042h	; 6cea  ....l.....A....B
	defb 01dh,040h,01dh,041h,01ah,022h,042h,01fh,040h,01fh,043h,01ch,0ffh,002h,0f2h,06ch	; 6cfa  .@.A."B.@.C....l
	defb 0ffh,000h,000h,0d3h,041h,024h,040h,024h,024h,041h,024h,040h,024h,024h,041h,024h	; 6d0a  ....A$@$$A$@$$A$
	defb 01fh,024h,028h,042h,026h,040h,026h,041h,022h,029h,042h,028h,040h,028h,043h,024h	; 6d1a  .$(B&@&A")B(@(C$
	defb 0ffh,002h,00dh,06dh,0ffh,000h,000h,0d3h,043h,024h,042h,024h,040h,024h,041h,024h	; 6d2a  ...m....C$B$@$A$
	defb 021h,021h,021h,043h,024h,042h,024h,040h,024h,041h,024h,021h,01dh,021h,01ah,01dh	; 6d3a  !!!C$B$@$A$!.!..
	defb 043h,022h,026h,022h,022h,042h,026h,040h,022h,041h,01ch,040h,01ch,01ch,043h,01ch	; 6d4a  C"&""B&@"A.@..C.
	defb 0ffh,001h,031h,06dh,0ffh,000h,000h,0d3h,043h,01fh,042h,01fh,040h,01fh,041h,01fh	; 6d5a  ..1m....C.B.@.A.
	defb 01dh,01dh,01dh,043h,01fh,042h,01fh,040h,01fh,0d1h,040h,01fh,01ch,041h,018h,015h	; 6d6a  ...C.B.@..@..A..
	defb 011h,043h,013h,041h,013h,013h,081h,013h,081h,013h,013h,040h,007h,009h,041h,00bh	; 6d7a  .C.A.......@..A.
	defb 007h,041h,00ch,040h,00ch,00ch,043h,00ch,0ffh,001h,061h,06dh,0ffh,000h,000h,0d3h	; 6d8a  .A.@..C...am....
	defb 043h,028h,042h,028h,040h,028h,041h,028h,024h,024h,024h,043h,028h,042h,028h,040h	; 6d9a  C(B(@(A($$$C(B(@
	defb 028h,041h,028h,024h,024h,024h,01dh,022h,043h,026h,029h,026h,02bh,042h,02bh,040h	; 6daa  (A($$$."C&)&+B+@
	defb 02bh,041h,024h,040h,024h,024h,043h,024h,0ffh,001h,099h,06dh,0ffh,000h,000h,0d3h	; 6dba  +A$@$$C$...m....
	defb 041h,028h,027h,026h,025h,024h,023h,022h,021h,083h,0d1h,01dh,01ch,083h,0ffh,001h	; 6dca  A('&%$#"!.......
	defb 0c9h,06dh,0ffh,000h,000h,0d1h,043h,013h,041h,013h,013h,081h,013h,081h,013h,083h	; 6dda  .m....C.A.......
	defb 013h,00ch,083h,0ffh,001h,0dfh,06dh,0ffh,000h,000h,0d3h,041h,02bh,02ah,029h,028h	; 6dea  ......m....A+*)(
	defb 027h,026h,025h,024h,083h,0d1h,023h,024h,083h,0ffh,001h,0f4h,06dh,0ffh,000h,000h	; 6dfa  '&%$..#$....m...
	defb 08fh,0ffh,0d3h,041h,021h,023h,025h,043h,028h,041h,02bh,043h,028h,041h,02ah,043h	; 6e0a  ...A!#%C(A+C(A*C
	defb 026h,041h,028h,021h,023h,025h,051h,01eh,081h,026h,025h,021h,01eh,01fh,021h,01fh	; 6e1a  &A(!#%Q..&%!..!.
	defb 041h,021h,023h,025h,043h,028h,041h,02bh,043h,028h,041h,02ah,043h,026h,041h,028h	; 6e2a  A!#%C(A+C(A*C&A(
	defb 021h,023h,025h,051h,028h,040h,01eh,01fh,021h,023h,01fh,021h,023h,025h,01fh,023h	; 6e3a  !#%Q(@..!#.!#%.#
	defb 025h,026h,023h,025h,026h,028h,08fh,08fh,041h,028h,02ah,026h,028h,028h,02ah,026h	; 6e4a  %&#%&(..A(*&((*&
	defb 028h,028h,02ah,026h,028h,025h,026h,023h,025h,0ffh,045h,026h,028h,043h,02ah,045h	; 6e5a  ((*&(%&#%.E&(C*E
	defb 026h,028h,043h,02ah,045h,02bh,02bh,043h,028h,045h,02ah,026h,043h,028h,0ffh,045h	; 6e6a  &(C*E++C(E*&C(.E
	defb 028h,023h,01fh,028h,043h,023h,01fh,041h,015h,017h,01ch,015h,017h,01ch,015h,017h	; 6e7a  (#.(C#.A........
	defb 014h,017h,01ch,014h,017h,01ch,014h,017h,0ffh,004h,00ah,06eh,002h,00ch,06eh,002h	; 6e8a  ...........n..n.
	defb 064h,06eh,001h,079h,06eh,0feh,000h,000h,0d1h,041h,009h,009h,013h,012h,009h,013h	; 6e9a  dn.yn....A......
	defb 012h,010h,041h,009h,009h,013h,012h,015h,010h,012h,013h,041h,009h,009h,013h,012h	; 6eaa  ..A........A....
	defb 009h,013h,012h,010h,041h,009h,009h,013h,012h,015h,009h,012h,013h,0ffh,00eh,00eh	; 6eba  ....A...........
	defb 01ah,00eh,00eh,01ah,018h,01ah,00eh,00eh,01ah,00eh,00eh,01ah,01ah,019h,00ch,00ch	; 6eca  ................
	defb 018h,00ch,00ch,018h,016h,013h,00eh,00eh,01ah,00eh,00eh,01ah,018h,01ah,0ffh,004h	; 6eda  ................
	defb 004h,010h,004h,004h,010h,004h,010h,0ffh,004h,010h,004h,010h,004h,010h,004h,010h	; 6eea  ................
	defb 0ffh,007h,0a2h,06eh,002h,0c8h,06eh,003h,0e9h,06eh,001h,0f2h,06eh,0feh,000h,000h	; 6efa  ...n..n..n..n...
	defb 08fh,0ffh,0d3h,041h,025h,026h,028h,043h,02dh,041h,02fh,043h,02bh,041h,02dh,043h	; 6f0a  ...A%&(C-A/C+A-C
	defb 02ah,041h,02bh,025h,026h,028h,051h,021h,081h,026h,025h,021h,01eh,01fh,021h,01fh	; 6f1a  *A+%&(Q!.&%!..!.
	defb 041h,025h,026h,028h,043h,02dh,041h,02fh,043h,02bh,041h,02dh,043h,02ah,041h,02bh	; 6f2a  A%&(C-A/C+A-C*A+
	defb 025h,026h,028h,051h,021h,040h,021h,023h,025h,026h,023h,025h,026h,028h,025h,026h	; 6f3a  %&(Q!@!#%&#%&(%&
	defb 028h,02ah,026h,028h,02ah,02bh,041h,02bh,02dh,02ah,02bh,02bh,02dh,02ah,02bh,02bh	; 6f4a  (*&(*+A+-*++-*++
	defb 02dh,02ah,02bh,02bh,02dh,02ah,02bh,02bh,02dh,02ah,02bh,02bh,02dh,02ah,02bh,02bh	; 6f5a  -*++-*++-*++-*++
	defb 02dh,02ah,02bh,028h,02ah,026h,028h,0ffh,045h,02ah,02bh,043h,02dh,045h,02ah,02bh	; 6f6a  -*+(*&(.E*+C-E*+
	defb 043h,02dh,045h,030h,02fh,043h,02bh,045h,02dh,02ah,043h,02bh,0ffh,045h,02bh,028h	; 6f7a  C-E0/C+E-*C+.E+(
	defb 023h,02bh,043h,028h,023h,041h,02dh,028h,023h,02dh,028h,023h,02dh,028h,02fh,02ch	; 6f8a  #+C(#A-(#-(#-(/,
	defb 028h,02fh,02ch,028h,02fh,02ch,0ffh,004h,00ah,06fh,002h,00ch,06fh,002h,072h,06fh	; 6f9a  (/,(/,...o..o.ro
	defb 001h,087h,06fh,0feh,000h,000h,08bh,0ffh,0d6h,04bh,015h,015h,015h,0ffh,0d6h,04bh	; 6faa  ..o......K.....K
	defb 021h,021h,021h,0ffh,002h,0b0h,06fh,001h,0b2h,06fh,0ffh,000h,000h,002h,0b0h,06fh	; 6fba  !!!...o..o.....o
	defb 001h,0b8h,06fh,0ffh,000h,000h,0d6h,04fh,021h,0ffh,0d6h,04fh,02dh,0ffh,001h,0d0h	; 6fca  ..o....O!..O-...
	defb 06fh,0ffh,000h,000h,001h,0d4h,06fh,0ffh,000h,000h,0d5h,082h,040h,01fh,021h,080h	; 6fda  o.....o.....@.!.
	defb 022h,080h,024h,080h,022h,021h,022h,028h,080h,028h,082h,040h,01fh,021h,080h,022h	; 6fea  ".$."!"(.(.@.!."
	defb 080h,042h,01ch,040h,021h,022h,029h,028h,02bh,082h,040h,01fh,021h,080h,022h,080h	; 6ffa  .B.@!")(+.@.!.".
	defb 024h,080h,022h,021h,022h,029h,080h,029h,080h,01fh,021h,041h,022h,040h,01ch,01dh	; 700a  $."!").)..!A"@..
	defb 01fh,01ch,01dh,01fh,01dh,01fh,021h,022h,026h,082h,040h,01fh,021h,080h,022h,080h	; 701a  ......!"&.@.!.".
	defb 024h,080h,022h,021h,022h,028h,080h,028h,082h,040h,01fh,021h,080h,022h,080h,042h	; 702a  $."!"(.(.@.!.".B
	defb 01ch,040h,021h,022h,029h,028h,02bh,082h,040h,01fh,021h,080h,022h,080h,024h,080h	; 703a  .@!")(+.@.!.".$.
	defb 022h,021h,022h,029h,080h,029h,080h,024h,026h,041h,028h,040h,022h,024h,026h,047h	; 704a  "!").).$&A(@"$&G
	defb 01fh,080h,027h,026h,080h,024h,080h,021h,080h,042h,022h,040h,01ch,083h,080h,027h	; 705a  ..'&.$.!.B"@...'
	defb 026h,080h,024h,080h,021h,080h,042h,01fh,021h,041h,023h,080h,042h,01fh,041h,01fh	; 706a  &.$.!.B.!A#.B.A.
	defb 01fh,042h,01dh,01dh,041h,01dh,042h,024h,024h,041h,024h,042h,026h,026h,041h,026h	; 707a  .B..A.B$$A$B&&A&
	defb 0ffh,001h,0e4h,06fh,0ffh,000h,000h,0d1h,041h,00ch,080h,042h,00ch,041h,00ch,007h	; 708a  ...o....A..B.A..
	defb 00ah,007h,00ah,041h,00ch,080h,042h,007h,041h,00ah,007h,00ah,007h,00ah,0ffh,041h	; 709a  ...A..B.A......A
	defb 003h,080h,042h,003h,041h,003h,040h,003h,003h,00fh,080h,003h,00fh,080h,00fh,041h	; 70aa  ..B.A.@........A
	defb 005h,080h,042h,005h,041h,005h,042h,007h,009h,041h,00bh,041h,00ch,080h,042h,00ch	; 70ba  ..B.A.B..A.A..B.
	defb 041h,00ch,040h,00ah,00ah,080h,00ah,041h,00ah,00ah,041h,009h,080h,042h,009h,041h	; 70ca  A.@....A..A..B.A
	defb 009h,007h,080h,042h,009h,041h,00bh,0ffh,004h,091h,070h,001h,0a9h,070h,0ffh,000h	; 70da  ...B.A....p..p..
	defb 000h,0d5h,082h,040h,022h,024h,080h,026h,080h,028h,080h,026h,044h,024h,082h,040h	; 70ea  ...@"$.&.(.&D$.@
	defb 022h,024h,080h,026h,080h,042h,01fh,042h,026h,041h,024h,082h,040h,026h,024h,080h	; 70fa  "$.&.B.B&A$.@&$.
	defb 026h,080h,028h,080h,026h,044h,024h,080h,024h,026h,041h,028h,040h,01fh,022h,024h	; 710a  &.(.&D$.$&A(@."$
	defb 047h,01fh,082h,040h,022h,024h,080h,026h,080h,028h,080h,026h,044h,024h,082h,040h	; 711a  G..@"$.&.(.&D$.@
	defb 022h,024h,080h,026h,080h,042h,01fh,042h,026h,041h,024h,082h,040h,026h,024h,080h	; 712a  "$.&.B.B&A$.@&$.
	defb 026h,080h,028h,080h,026h,044h,024h,080h,024h,026h,041h,028h,040h,022h,024h,026h	; 713a  &.(.&D$.$&A(@"$&
	defb 047h,024h,080h,027h,026h,080h,024h,080h,021h,080h,042h,026h,040h,01fh,083h,080h	; 714a  G$.'&.$.!.B&@...
	defb 027h,026h,080h,024h,080h,021h,080h,042h,023h,042h,024h,041h,026h,080h,042h,024h	; 715a  '&.$.!.B#B$A&.B$
	defb 041h,026h,028h,042h,029h,028h,041h,026h,042h,028h,028h,041h,028h,042h,029h,029h	; 716a  A&(B)(A&B((A(B))
	defb 041h,029h,0ffh,001h,0ebh,070h,0ffh,000h,000h,0d3h,04fh,018h,015h,011h,043h,013h	; 717a  A)...p....O...C.
	defb 015h,017h,013h,0ffh,043h,011h,011h,011h,011h,013h,013h,013h,013h,04fh,013h,013h	; 718a  ....C........O..
	defb 0ffh,002h,083h,071h,001h,08eh,071h,0feh,000h,000h,0d3h,043h,024h,041h,01fh,045h	; 719a  ...q..q....C$A.E
	defb 01ch,043h,01ch,043h,024h,041h,021h,045h,01ch,043h,01ch,021h,021h,021h,021h,01fh	; 71aa  .C.C$A!E.C.!!!!.
	defb 01fh,01fh,01fh,0ffh,04bh,024h,043h,021h,04bh,023h,043h,01fh,047h,026h,041h,028h	; 71ba  ....K$C!K#C.G&A(
	defb 024h,026h,023h,024h,021h,040h,023h,021h,01fh,01dh,01ah,01ch,01dh,01fh,01dh,01fh	; 71ca  $&#$!@#!........
	defb 021h,023h,0ffh,002h,0a4h,071h,001h,0beh,071h,0feh,000h,000h,0d3h,041h,029h,028h	; 71da  !#...q..q....A)(
	defb 024h,045h,01fh,041h,021h,023h,029h,028h,024h,043h,021h,041h,024h,023h,021h,045h	; 71ea  $E.A!#)($C!A$#!E
	defb 028h,041h,02bh,029h,028h,026h,024h,043h,023h,024h,026h,028h,0ffh,045h,02bh,041h	; 71fa  (A+)(&$C#$&(.E+A
	defb 02dh,043h,028h,041h,026h,024h,045h,02bh,041h,02dh,026h,028h,029h,02bh,02fh,02bh	; 720a  -C(A&$E+A-&()+/+
	defb 02dh,029h,02dh,028h,029h,026h,028h,024h,040h,026h,024h,023h,021h,01fh,021h,023h	; 721a  -)-()&($@&$#!.!#
	defb 024h,023h,024h,026h,028h,0ffh,002h,0e6h,071h,001h,007h,072h,0feh,000h,000h,0d1h	; 722a  $#$&(...q..r....
	defb 041h,007h,043h,013h,013h,013h,041h,013h,007h,043h,013h,013h,013h,041h,013h,007h	; 723a  A.C...A..C...A..
	defb 043h,013h,013h,013h,041h,013h,009h,00bh,00ch,043h,005h,041h,006h,007h,00eh,0ffh	; 724a  C...A....C.A....
	defb 003h,00ah,003h,00ah,003h,00ah,003h,00ah,005h,00ch,005h,00ch,005h,00ch,005h,00ch	; 725a  ................
	defb 007h,043h,013h,013h,013h,041h,013h,007h,043h,013h,013h,013h,041h,013h,003h,00ah	; 726a  .C...A..C...A...
	defb 003h,00ah,003h,00ah,003h,00ah,005h,00ch,005h,00ch,005h,00ch,005h,00ch,00eh,00eh	; 727a  ................
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00dh,00eh,00fh,010h,011h,012h,0ffh,013h	; 728a  ................
	defb 013h,013h,013h,013h,013h,013h,013h,011h,011h,011h,011h,011h,011h,011h,011h,010h	; 729a  ................
	defb 010h,010h,010h,010h,010h,010h,010h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,0ffh	; 72aa  ................
	defb 042h,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh,0ffh,002h,039h	; 72ba  B..............9
	defb 072h,001h,05ah,072h,002h,099h,072h,001h,0bah,072h,0feh,000h,000h,0d5h,081h,023h	; 72ca  r.Zr..r..r.....#
	defb 021h,081h,021h,081h,021h,023h,081h,023h,021h,081h,021h,081h,021h,023h,081h,023h	; 72da  !.!.!#.#!.!.!#.#
	defb 021h,081h,021h,081h,021h,023h,045h,024h,021h,043h,023h,0ffh,081h,01fh,01fh,01fh	; 72ea  !.!.!#E$!C#.....
	defb 01bh,081h,01bh,081h,081h,021h,021h,021h,01dh,081h,01dh,081h,081h,023h,021h,081h	; 72fa  .....!!!.....#!.
	defb 021h,081h,021h,023h,081h,023h,021h,081h,021h,081h,021h,023h,081h,01fh,01fh,01fh	; 730a  !.!#.#!.!.!#....
	defb 01bh,081h,01bh,081h,081h,021h,021h,021h,01dh,081h,01dh,081h,081h,024h,021h,023h	; 731a  .....!!!.....$!#
	defb 024h,026h,028h,051h,02ah,0ffh,041h,021h,023h,026h,021h,023h,026h,023h,021h,021h	; 732a  $&(Q*.A!#&!#&#!!
	defb 023h,026h,021h,023h,026h,023h,026h,0ffh,042h,024h,024h,024h,024h,024h,024h,026h	; 733a  #&!#&#&.B$$$$$$&
	defb 026h,026h,026h,026h,026h,0ffh,002h,0d7h,072h,001h,0f6h,072h,004h,030h,073h,001h	; 734a  &&&&&...r..r.0s.
	defb 042h,073h,0feh,000h,000h,0d5h,081h,026h,024h,081h,024h,081h,024h,026h,081h,026h	; 735a  Bs.....&$.$.$&.&
	defb 024h,081h,024h,081h,024h,026h,081h,026h,024h,081h,024h,081h,024h,026h,045h,028h	; 736a  $.$.$&.&$.$.$&E(
	defb 024h,043h,026h,0ffh,041h,021h,022h,027h,022h,021h,022h,021h,022h,023h,024h,029h	; 737a  $C&.A!"'"!"!"#$)
	defb 024h,023h,024h,023h,024h,081h,026h,024h,081h,024h,081h,024h,026h,081h,026h,024h	; 738a  $#$#$.&$.$.$&.&$
	defb 081h,024h,081h,024h,026h,021h,022h,027h,022h,021h,022h,021h,022h,023h,024h,029h	; 739a  .$.$&!"'"!"!"#$)
	defb 024h,023h,024h,023h,024h,081h,028h,024h,026h,028h,02ah,02bh,051h,02dh,0ffh,041h	; 73aa  $#$#$.($&(*+Q-.A
	defb 026h,02bh,02ah,026h,02bh,026h,02ah,02bh,0ffh,042h,028h,028h,028h,028h,028h,028h	; 73ba  &+*&+&*+.B((((((
	defb 02ah,02ah,02ah,02ah,02ah,02ah,0ffh,002h,05fh,073h,001h,07eh,073h,008h,0b9h,073h	; 73ca  ******.._s.~s..s
	defb 001h,0c3h,073h,0feh,000h,000h	; 73da

; ----------------------------------------------------------------------
; DATOS musicas_t: Diez musicas: la lista de frases de cada canal
;   0x73e0..0x741c  (60 bytes)
DATA_musicas_t:
	defw 06cech,06d07h,06d2bh	; 73e0
	defw 06d5bh,06d93h,06dc3h	; 73e6
	defw 06dd9h,06deeh,06e04h	; 73ec
	defw 0708bh,070e2h,0717dh	; 73f2
	defw 06e93h,06efbh,06fa1h	; 73f8
	defw 07350h,072c8h,073d1h	; 73fe
	defw 06fc7h,06fbeh,06fc7h	; 7404
	defw 06fdeh,06fd8h,06fdeh	; 740a
	defw 0719bh,071ddh,07230h	; 7410
	defw 06ccch,06ccch,06ccch	; 7416

; ----------------------------------------------------------------------
; DATOS compas_t: Cuadros por tiempo de cada musica, menos uno
;   0x741c..0x7426  (10 bytes)
DATA_compas_t:
	defb 005h,005h,005h,006h,003h,003h,003h,003h,007h,0c8h	; 741c  ..........

; ----------------------------------------------------------------------
; DATOS sonidos_datos: Los sonidos: una cabecera (0x1x, con ruido; si no, el
;   byte alto del periodo) y un byte por paso
;   0x7426..0x74cf  (169 bytes)
DATA_sonidos_datos:
	defb 001h,0feh,0cdh,09ch,07bh,05ah,039h,018h,0ffh,002h,0feh,000h,00eh,01dh,02ch,03bh	; 7426  ....{Z9.......,.
	defb 04ah,059h,068h,077h,086h,095h,0a4h,0ffh,001h,02eh,05eh,06eh,03bh,06bh,07bh,0ffh	; 7436  JYhw......^n.k{.
	defb 003h,0feh,0feh,000h,0bdh,0bdh,000h,0bah,0bah,0ffh,010h,00fh,0efh,0ffh,000h,0efh	; 7446  ................
	defb 0ceh,0adh,0cch,09bh,07ah,059h,078h,0ffh,010h,0feh,000h,0fch,0ffh,000h,0ceh,07eh	; 7456  ....zYx........~
	defb 09dh,04ch,079h,028h,077h,026h,0ffh,000h,04fh,03eh,01dh,03ch,04bh,03ah,019h,038h	; 7466  .Ly(w&..O>.<K:.8
	defb 047h,036h,015h,0ffh,000h,07eh,05eh,03eh,07bh,05bh,03bh,077h,057h,037h,0ffh,000h	; 7476  G6...~^>{[.wW7..
	defb 0afh,06eh,03dh,01ch,00bh,06ah,039h,018h,007h,066h,035h,014h,003h,0ffh,000h,0efh	; 7486  .n=..j9..f5.....
	defb 000h,03fh,000h,03dh,000h,03ah,0ffh,004h,0efh,0beh,07dh,04ch,01bh,0fah,0b9h,07ah	; 7496  .?.=.:....}L...z
	defb 049h,028h,0ffh,010h,0efh,0cfh,09eh,0bdh,0f9h,0c9h,098h,067h,0ffh,001h,08eh,0ffh	; 74a6  I(.........g....
	defb 010h,00eh,01eh,02eh,03dh,04dh,05dh,06ch,07ch,08ch,09bh,0abh,0bbh,0cah,0cah,0cah	; 74b6  ....=M]l|.......
	defb 0d9h,0e8h,0f7h,0ffh,003h,08dh,08dh,08dh,0ffh	; 74c6  .........

; ----------------------------------------------------------------------
; DATOS sonidos_t: Los 16 sonidos, del bit 15 al 0
;   0x74cf..0x74ef  (32 bytes)
DATA_sonidos_t:
	defw 074cah,074b3h,074a9h,0749dh,07494h,07485h,0747ah,0746dh	; 74cf
	defw 074b6h,0745eh,07454h,07450h,07446h,0743eh,0742fh,07426h	; 74df

; ======================================================================
; CODIGO 0x74ef..0x753b  (76 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS COSAS: enemigos, objetos y la pelota =====
; ----------------------------------------------------------------------
saca_cosas:		; Crea las cosas puestas en la columna HL del mapa y borra su casilla
	ld a,007h		;74ef
	ld (0cfd5h),a		;74f1   ; 0xCFD5 fila
L_74F4:
	cp 00fh		;74f4   ; menos de 15?
	ret nc			;74f6   ; ocho filas
	ld e,a			;74f7
	push af			;74f8
	ld (0cfd2h),hl		;74f9   ; 0xCFD2 columna
	push hl			;74fc
	call 05c4ah		;74fd   ; casilla_cosa: La casilla, si es una cosa puesta en el mapa
	pop hl			;7500
	or a			;7501   ; 0?
	jp z,L_7530		;7502   ; nada en esa casilla
	ld (0cfd4h),a		;7505   ; 0xCFD4 casilla
	ld a,(0cfd5h)		;7508   ; 0xCFD5 fila
	push af			;750b
	add a,a			;750c   ; por 16
	add a,a			;750d
	add a,a			;750e
	add a,a			;750f
	ld c,a			;7510
	push bc			;7511
	ld (0cfd2h),hl		;7512   ; 0xCFD2 columna
	add hl,hl			;7515   ; por 16
	add hl,hl			;7516
	add hl,hl			;7517
	add hl,hl			;7518
	ld c,l			;7519
	ld b,h			;751a
	ld a,(0cfd4h)		;751b   ; 0xCFD4 casilla
	sub 020h		;751e
	ld e,001h		;7520   ; estado 1
	call nueva_cosa		;7522   ; la crea
	pop bc			;7525
	pop de			;7526
	ld e,d			;7527
	ld hl,(0cfd2h)		;7528   ; 0xCFD2 columna
	ld c,000h		;752b   ; casilla 0x00
	call 05ccch		;752d   ; y la quita del mapa
L_7530:
	pop af			;7530
	inc a			;7531
	ld (0cfd5h),a		;7532   ; 0xCFD5 fila
	ld hl,(0cfd2h)		;7535   ; 0xCFD2 columna
	jp L_74F4		;7538

; ----------------------------------------------------------------------
; DATOS altura_t: Lo que mide cada tipo, en cuadros de 16 lineas
;   0x753b..0x755b  (32 bytes)
DATA_altura_t:
	defb 002h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 753b  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 754b  ................

; ======================================================================
; CODIGO 0x755b..0x760b  (176 bytes)
; ======================================================================


nueva_cosa:		; Crea la cosa de tipo A en el estado E, en X = BC, con la Y en la pila; 0 si no hay sitio
	ld l,c			;755b
	ld h,b			;755c
	ld (0cfd8h),hl		;755d   ; 0xCFD8 X
	ld hl,0cfd7h		;7560   ; 0xCFD7 estado
	ld (hl),e			;7563
	ld (0cfd6h),a		;7564   ; 0xCFD6 tipo
	ld l,a			;7567   ; A, a 16 bits
	ld h,000h		;7568
	ld bc,0753bh		;756a   ; altura_t: Lo que mide cada tipo, en cuadros de 16 lineas
	add hl,bc			;756d
	ld c,(hl)			;756e
	ld a,(0ceffh)		;756f   ; 0xCEFF mitades de cosa libres
	cp c			;7572   ; quedan mitades libres?
	jp nc,L_7578		;7573   ; no caben
	xor a			;7576   ; devuelve 0
	ret			;7577
L_7578:
	ld a,(0ceffh)		;7578   ; 0xCEFF mitades de cosa libres
	sub c			;757b
	ld (0ceffh),a		;757c   ; gasta sus mitades
	ld de,0cdd6h		;757f   ; 0xCDD6 las ocho cosas, menos una ficha
L_7582:
	ld hl,0001dh		;7582   ; +0x1D la ficha siguiente
	add hl,de			;7585
	ex de,hl			;7586
	ld a,(de)			;7587
	or a			;7588   ; 0?
	jp nz,L_7582		;7589   ; ocupada: la siguiente
	ld l,e			;758c
	ld h,d			;758d
	ld (0cef8h),hl		;758e   ; 0xCEF8 la cosa recien creada
	ld a,(0cfd7h)		;7591   ; 0xCFD7 estado
	ld (hl),a			;7594
	ld a,(0cfd6h)		;7595   ; 0xCFD6 tipo
	ld hl,00003h		;7598   ; +0x03 tipo
	add hl,de			;759b
	ld (hl),a			;759c   ; a tipo
	cp 010h		;759d   ; de 0x10 en adelante no las mata un bloque
	jp c,L_75A7		;759f
	ld a,001h		;75a2   ; si, es dura
	jp L_75A8		;75a4
L_75A7:
	xor a			;75a7   ; 0 si no
L_75A8:
	ld hl,00006h		;75a8   ; +0x06 no la mata un bloque
	add hl,de			;75ab
	ld (hl),a			;75ac   ; a no la mata un bloque
	ld hl,00005h		;75ad   ; +0x05 alto, en mitades
	add hl,de			;75b0
	ld (hl),c			;75b1   ; a alto, en mitades
	ld hl,00017h		;75b2   ; +0x17 X
	add hl,de			;75b5
	push de			;75b6   ; se guarda el segundo parametro
	ex de,hl			;75b7
	ld hl,(0cfd8h)		;75b8   ; 0xCFD8 X
	ex de,hl			;75bb
	ld (hl),e			;75bc   ; guarda la palabra
	inc hl			;75bd
	ld (hl),d			;75be
	ld hl,00004h		;75bf   ; el parametro de la pila, 0x0004
	add hl,sp			;75c2
	ld a,(hl)			;75c3
	pop de			;75c4
	ld hl,00001h		;75c5   ; +0x01 Y
	add hl,de			;75c8
	ld (hl),a			;75c9   ; a Y
	ld hl,00002h		;75ca   ; +0x02 hacia donde va
	add hl,de			;75cd
	ld a,(0cf18h)		;75ce   ; 0xCF18 hacia donde mira
	cpl			;75d1   ; mira al reves que el corredor
	inc a			;75d2
	ld (hl),a			;75d3
	ld hl,0000ah		;75d4   ; +0x0A otra cuenta
	add hl,de			;75d7
	xor a			;75d8
	ld (hl),a			;75d9   ; a otra cuenta
	ld hl,00009h		;75da   ; +0x09 cuenta propia
	add hl,de			;75dd
	ld (hl),a			;75de   ; a cuenta propia
	ld hl,00004h		;75df   ; +0x04 cuenta
	add hl,de			;75e2
	ld (hl),a			;75e3   ; a cuenta
	ld hl,00008h		;75e4   ; +0x08 quien la ha matado
	add hl,de			;75e7
	ld (hl),a			;75e8   ; a quien la ha matado
	ld hl,00010h		;75e9   ; +0x10 vista de la ventana 2
	add hl,de			;75ec
	ld (hl),a			;75ed   ; a vista de la ventana 2
	ld hl,0000bh		;75ee   ; +0x0B vista de la ventana 1
	add hl,de			;75f1
	ld (hl),a			;75f2   ; a vista de la ventana 1
	ld hl,00015h		;75f3   ; +0x15 dibujo cargado
	add hl,de			;75f6
	ld (hl),000h		;75f7   ; dibujo cargado = 0x00
	inc hl			;75f9
	ld (hl),000h		;75fa
	ld hl,(0cd00h)		;75fc   ; 0xCD00 el corredor que se mueve
	push hl			;75ff
	ld hl,00019h		;7600   ; +0x19 el corredor que la ha sacado
	add hl,de			;7603
	pop de			;7604
	ld (hl),e			;7605   ; a el corredor que la ha sacado
	inc hl			;7606
	ld (hl),d			;7607
	ld a,001h		;7608   ; creada
	ret			;760a

; ----------------------------------------------------------------------
; DATOS comunes_t: Estados 0x0A a 0x0E, iguales para todas: cascote, (no se
;   usa), explosion, puntos y borrar
;   0x760b..0x7615  (10 bytes)
DATA_comunes_t:
	defw 0782bh,00000h,07774h,077d3h,07733h	; 760b

; ======================================================================
; CODIGO 0x7615..0x775c  (327 bytes)
; ======================================================================


mueve_cosas:		; Una pasada por las ocho cosas: su rutina, la cuenta y a pintarla
	ld hl,0cdd6h		;7615   ; 0xCDD6 las ocho cosas, menos una ficha
L_7618:
	ld bc,0001dh		;7618   ; +0x1D la ficha siguiente
	add hl,bc			;761b
	ex de,hl			;761c
	ex de,hl			;761d
	ld (0cfddh),hl		;761e   ; 0xCFDD cosa
	ex de,hl			;7621
	ld a,(de)			;7622
	ex de,hl			;7623
	ld (0cfd1h),a		;7624   ; 0xCFD1 estado de la cosa
	cp 0ffh		;7627   ; fin de la lista
	ret z			;7629
	push hl			;762a
	or a			;762b   ; 0?
	jp z,L_772F		;762c   ; sitio libre
	ld hl,(0cfddh)		;762f   ; 0xCFDD cosa
	ex de,hl			;7632
	ld hl,00015h		;7633   ; +0x15 dibujo cargado
	add hl,de			;7636
	ld (0cfdah),a		;7637   ; 0xCFDA estado
	ld a,(hl)			;763a   ; la palabra a la que apunta
	inc hl			;763b
	ld h,(hl)			;763c
	ld l,a			;763d
	ld (0cefdh),hl		;763e   ; 0xCEFD dibujo de la cosa
	push de			;7641   ; se guarda el segundo parametro
	ld a,(0cfdah)		;7642   ; 0xCFDA estado
	cp 00ah		;7645   ; menos de 10?
	jp nc,L_7702		;7647   ; de 0x0A en adelante, las comunes
	ld hl,mira_si_lejos		;764a
	push hl			;764d   ; la vuelta
	ld hl,00003h		;764e   ; +0x03 tipo
	add hl,de			;7651
	ld a,(hl)			;7652
	ld (0cefch),a		;7653   ; 0xCEFC tipo de la cosa
	ld l,a			;7656   ; la rutina del tipo
	ld h,000h		;7657
	add hl,hl			;7659   ; por 2: la tabla es de palabras
	ld bc,0c266h		;765a   ; 0xC266 rutina de cada tipo de cosa
	add hl,bc			;765d
	ld c,(hl)			;765e   ; la palabra a la que apunta
	inc hl			;765f
	ld b,(hl)			;7660
	push bc			;7661   ; y salta
	ld hl,00004h		;7662   ; +0x04 cuenta
	add hl,de			;7665
	ld c,e			;7666
	ld b,d			;7667
	ld e,(hl)			;7668
	ld l,c			;7669
	ld h,b			;766a
	push hl			;766b
	ld l,c			;766c
	ld h,b			;766d
	ld (0cfddh),hl		;766e   ; 0xCFDD cosa
	pop hl			;7671
	ret			;7672
mira_si_lejos:		; Fuera de las dos ventanas, la cosa vuelve a su casilla del mapa
	ld a,(0cefch)		;7673   ; 0xCEFC tipo de la cosa
	ld hl,(0cfddh)		;7676   ; 0xCFDD cosa
	ld c,l			;7679
	ld b,h			;767a
	cp 014h		;767b   ; la pelota no
	jp z,pinta_y_sigue		;767d   ; la pelota siempre esta
	ld hl,00017h		;7680   ; +0x17 X
	add hl,bc			;7683
	push bc			;7684
	ld e,(hl)			;7685   ; la palabra a la que apunta
	inc hl			;7686
	ld d,(hl)			;7687
	ld hl,(0cd00h)		;7688   ; 0xCD00 el corredor que se mueve
	inc hl			;768b   ; dos bytes mas alla
	inc hl			;768c
	ld a,e			;768d   ; resta de 16 bits
	sub (hl)			;768e
	ld c,a			;768f
	inc hl			;7690
	ld a,d			;7691
	sbc a,(hl)			;7692
	ld b,a			;7693
	ld hl,00010h		;7694   ; +0x10 vista de la ventana 2
	add hl,bc			;7697
	pop bc			;7698
	ld a,l			;7699   ; compara HL con 0x0121
	sub 021h		;769a   ; mas de 16 puntos fuera de la ventana 1
	ld a,h			;769c
	sbc a,001h		;769d
	jp c,pinta_y_sigue		;769f   ; en la ventana 1
	push bc			;76a2
	ld hl,(0cd02h)		;76a3   ; 0xCD02 el otro
	inc hl			;76a6   ; dos bytes mas alla
	inc hl			;76a7
	ld a,e			;76a8   ; resta de 16 bits
	sub (hl)			;76a9
	ld c,a			;76aa
	inc hl			;76ab
	ld a,d			;76ac
	sbc a,(hl)			;76ad
	ld b,a			;76ae
	ld hl,00010h		;76af   ; +0x10 vista de la ventana 2
	add hl,bc			;76b2
	pop bc			;76b3
	ld a,l			;76b4   ; compara HL con 0x0121
	sub 021h		;76b5   ; y de la 2
	ld a,h			;76b7
	sbc a,001h		;76b8
	jp c,pinta_y_sigue		;76ba   ; en la 2
	ld hl,00001h		;76bd   ; +0x01 Y
	add hl,bc			;76c0
	ld a,(hl)			;76c1
	rrca			;76c2   ; entre 16
	rrca			;76c3
	rrca			;76c4
	rrca			;76c5
	and 00fh		;76c6
	push bc			;76c8
	ex de,hl			;76c9
	ld (0cfdbh),hl		;76ca   ; 0xCFDB X
	ld e,a			;76cd
	push af			;76ce
	push de			;76cf   ; se guarda el segundo parametro
	ld hl,(0cfdbh)		;76d0   ; 0xCFDB X
	ex de,hl			;76d3
	ld l,e			;76d4
	ld h,d			;76d5
	ld b,004h		;76d6   ; 4 veces entre dos
	call 09df6h		;76d8   ; b02 entre_hl: HL dividido por dos, B veces
	pop de			;76db
	push hl			;76dc
	call 05c32h		;76dd   ; casilla: La casilla tal cual
	pop hl			;76e0
	pop de			;76e1
	ld e,d			;76e2
	or a			;76e3   ; 0?
	jp nz,L_76F0		;76e4   ; alli ya hay algo
	ld a,(0cefch)		;76e7   ; 0xCEFC tipo de la cosa
	add a,020h		;76ea   ; 0x20 mas el tipo: otra vez en el mapa
	ld c,a			;76ec
	call 05ccch		;76ed   ; otra vez puesta
L_76F0:
	pop bc			;76f0
	ld hl,00004h		;76f1   ; +0x04 cuenta
	add hl,bc			;76f4
	ld e,(hl)			;76f5
	ld l,c			;76f6
	ld h,b			;76f7
	ld a,(0cefch)		;76f8   ; 0xCEFC tipo de la cosa
	ld c,a			;76fb
	call borra		;76fc   ; y borrada
	jp pinta_y_sigue		;76ff   ; pinta_y_sigue: Suma uno a la cuenta y la pinta
L_7702:
	ld hl,pinta_y_sigue		;7702
	push hl			;7705
	sub 00ah		;7706
	ld l,a			;7708   ; A, a 16 bits
	ld h,000h		;7709
	add hl,hl			;770b   ; por 2: la tabla es de palabras
	ld bc,0760bh		;770c   ; comunes_t: Estados 0x0A a 0x0E, iguales para todas
	add hl,bc			;770f
	ld c,(hl)			;7710   ; la palabra a la que apunta
	inc hl			;7711
	ld b,(hl)			;7712
	push bc			;7713
	ld hl,00003h		;7714   ; +0x03 tipo
	add hl,de			;7717
	ld c,(hl)			;7718
	push bc			;7719
	ld hl,00004h		;771a   ; +0x04 cuenta
	add hl,de			;771d
	ld c,e			;771e
	ld b,d			;771f
	ld e,(hl)			;7720
	ld l,c			;7721
	ld h,b			;7722
	pop bc			;7723
	ret			;7724
pinta_y_sigue:		; Suma uno a la cuenta y la pinta
	pop de			;7725
	ld hl,00004h		;7726   ; +0x04 cuenta
	add hl,de			;7729
	inc (hl)			;772a   ; uno mas: cuenta
	ex de,hl			;772b
	call 08684h		;772c   ; b02 pinta_cosa: La cosa HL en las dos ventanas, si se ve
L_772F:
	pop hl			;772f
	jp L_7618		;7730
borra:		; Estado 0x0E: libera el sitio
	ex de,hl			;7733
	xor a			;7734
	ld (de),a			;7735
	ld hl,00017h		;7736   ; +0x17 X
	add hl,de			;7739
	ld (hl),000h		;773a   ; X = 0x00
	inc hl			;773c
	ld (hl),080h		;773d
	ld hl,00005h		;773f   ; +0x05 alto, en mitades
	add hl,de			;7742
	ld a,(0ceffh)		;7743   ; 0xCEFF mitades de cosa libres
	add a,(hl)			;7746
	ld (0ceffh),a		;7747   ; devuelve sus mitades
	ld a,c			;774a
	cp 017h		;774b   ; la pelota blanca lanzada: se puede lanzar otra
	ret nz			;774d
	ld hl,00019h		;774e   ; +0x19 el corredor que la ha sacado
	add hl,de			;7751
	ld c,(hl)			;7752   ; la palabra a la que apunta
	inc hl			;7753
	ld b,(hl)			;7754
	ld hl,00019h		;7755   ; +0x19 tiene una en el aire
	add hl,bc			;7758
	ld (hl),000h		;7759   ; tiene una en el aire = 0x00
	ret			;775b

; ----------------------------------------------------------------------
; DATOS nube_t: La explosion de las cosas bajas
;   0x775c..0x7768  (12 bytes)
DATA_nube_t:
	defw 0b0c0h,0b070h,0afd0h,0b020h,0b070h,0b0c0h	; 775c

; ----------------------------------------------------------------------
; DATOS nube_alta_t: La de las altas
;   0x7768..0x7774  (12 bytes)
DATA_nube_alta_t:
	defw 0b2f0h,0b250h,0b1b0h,0b110h,0b250h,0b2f0h	; 7768

; ======================================================================
; CODIGO 0x7774..0x77bb  (71 bytes)
; ======================================================================


explota:		; Estado 0x0C: once pasos de explosion; si la ha matado alguien, puntos
	ld a,e			;7774
	ex de,hl			;7775
	push af			;7776
	cp 00bh		;7777   ; menos de 11?
	jp c,L_7796		;7779   ; aun dura
	ld hl,00008h		;777c   ; +0x08 quien la ha matado
	add hl,de			;777f
	ld a,(hl)			;7780
	or a			;7781   ; 0?
	jp z,L_778B		;7782   ; no la ha matado nadie: sin puntos
	ld hl,0000dh		;7785   ; si se cumple, 0x000d
	jp L_778E		;7788
L_778B:
	ld hl,0000eh		;778b   ; si no, 0x000e
L_778E:
	ld a,l			;778e
	ld (de),a			;778f
	ld hl,00004h		;7790   ; +0x04 cuenta
	add hl,de			;7793
	ld (hl),0ffh		;7794   ; cuenta = 0xFF
L_7796:
	pop af			;7796
	rrca			;7797   ; entre 2
	and 07fh		;7798
	ld l,a			;779a   ; A, a 16 bits
	ld h,000h		;779b
	add hl,hl			;779d   ; por 2
	push hl			;779e
	ld hl,00005h		;779f   ; +0x05 alto, en mitades
	add hl,de			;77a2
	ld a,(hl)			;77a3
	dec a			;77a4   ; 1?
	jp nz,L_77AE		;77a5   ; alta?
	ld hl,0775ch		;77a8   ; nube_t: La explosion de las cosas bajas
	jp L_77B1		;77ab
L_77AE:
	ld hl,07768h		;77ae   ; nube_alta_t: La de las altas
L_77B1:
	pop de			;77b1
	add hl,de			;77b2
	ld a,(hl)			;77b3   ; la palabra a la que apunta
	inc hl			;77b4
	ld h,(hl)			;77b5
	ld l,a			;77b6
	ld (0cefdh),hl		;77b7   ; 0xCEFD dibujo de la cosa
	ret			;77ba

; ----------------------------------------------------------------------
; DATOS puntos_t: Los puntos de cada caso, entre diez
;   0x77bb..0x77c7  (12 bytes)
DATA_puntos_t:
	defw 00064h,00028h,00032h,0001eh,00014h,00028h	; 77bb

; ----------------------------------------------------------------------
; DATOS letrero_t: Su letrero: 1000, 400, 500, 300, 200, 400
;   0x77c7..0x77d3  (12 bytes)
DATA_letrero_t:
	defw 0b7a0h,0b8e0h,0b840h,0b930h,0b980h,0b8e0h	; 77c7

; ======================================================================
; CODIGO 0x77d3..0x7e48  (1653 bytes)
; ======================================================================


da_puntos:		; Estado 0x0D: el letrero de los puntos sube 32 pasos
	ld a,e			;77d3
	ex de,hl			;77d4
	push de			;77d5   ; se guarda el segundo parametro
	or a			;77d6   ; 0?
	jp nz,L_7815		;77d7   ; solo la primera vez
	ld l,c			;77da
	ld h,000h		;77db
	add hl,hl			;77dd   ; por 2
	push bc			;77de
	ld bc,077c7h		;77df   ; letrero_t: Su letrero
	add hl,bc			;77e2
	ld a,(hl)			;77e3   ; la palabra a la que apunta
	inc hl			;77e4
	ld h,(hl)			;77e5
	ld l,a			;77e6
	ld (0cefdh),hl		;77e7   ; 0xCEFD dibujo de la cosa
	ld hl,00008h		;77ea   ; +0x08 quien la ha matado
	add hl,de			;77ed
	ld a,(hl)			;77ee
	dec a			;77ef
	ld l,a			;77f0   ; A, a 16 bits
	ld h,000h		;77f1
	ld c,l			;77f3
	ld b,h			;77f4
	add hl,hl			;77f5   ; por 2
	ld e,l			;77f6
	ld d,h			;77f7
	add hl,hl			;77f8   ; por 16
	add hl,hl			;77f9
	add hl,hl			;77fa
	add hl,hl			;77fb
	add hl,bc			;77fc
	add hl,de			;77fd
	ld bc,0ccbah		;77fe   ; 0xCCBA corredor 1
	add hl,bc			;7801
	ex de,hl			;7802
	pop hl			;7803
	ld h,000h		;7804
	add hl,hl			;7806   ; por 2: la tabla es de palabras
	ld bc,077bbh		;7807   ; puntos_t: Los puntos de cada caso, entre diez
	add hl,bc			;780a
	ld a,(hl)			;780b   ; la palabra a la que apunta
	inc hl			;780c
	ld h,(hl)			;780d
	ld l,a			;780e
	call 0558eh		;780f   ; y se los da
	jp L_781D		;7812
L_7815:
	cp 020h		;7815   ; menos de 32?
	jp c,L_781D		;7817   ; aun sube
	ld a,00eh		;781a
	ld (de),a			;781c
L_781D:
	pop de			;781d
	ld hl,00001h		;781e   ; +0x01 Y
	add hl,de			;7821
	dec (hl)			;7822   ; un punto arriba
	ex de,hl			;7823
	ld de,00000h		;7824   ; 0x0000 puntos
	call vuela		;7827   ; vuela: DE a la X
	ret			;782a
cascote:		; Estado 0x0A: los dos trozos de un bloque roto
	push hl			;782b
	ld l,c			;782c
	pop bc			;782d
	ld a,e			;782e
	ld h,l			;782f
	push hl			;7830
	cp 008h		;7831   ; menos de 8?
	jp nc,L_7860		;7833   ; sube los ocho primeros
	inc e			;7836   ; e es 0?
	dec e			;7837
	jp nz,L_784E		;7838
	ld a,l			;783b
	cp 01eh		;783c   ; el tipo 0x1E salta a la derecha
	jp nz,L_7848		;783e
	ld e,004h		;7841
	ld hl,00004h		;7843   ; +0x04 cuenta
	add hl,bc			;7846
	ld (hl),e			;7847   ; a cuenta
L_7848:
	ld hl,0ba20h		;7848   ; cascote_dib: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;784b   ; 0xCEFD dibujo de la cosa
L_784E:
	ld hl,00001h		;784e   ; +0x01 Y
	add hl,bc			;7851
	push hl			;7852
	ld a,(hl)			;7853
	push af			;7854
	ld a,008h		;7855
	sub e			;7857
	ld h,a			;7858
	pop af			;7859
	sub h			;785a
	pop hl			;785b
	ld (hl),a			;785c
	jp L_7871		;785d
L_7860:
	ld hl,00001h		;7860   ; +0x01 Y
	add hl,bc			;7863
	ld a,e			;7864
	sub 008h		;7865
	add a,(hl)			;7867
	ld (hl),a			;7868
	cp 0e0h		;7869   ; menos de 224?
	jp c,L_7871		;786b   ; por debajo de la pantalla
	ld a,00eh		;786e
	ld (bc),a			;7870
L_7871:
	pop af			;7871
	cp 01eh		;7872   ; es 30?
	jp nz,L_787D		;7874
	ld hl,00003h		;7877   ; si se cumple, 0x0003
	jp L_7880		;787a
L_787D:
	ld hl,0fffdh		;787d   ; tres puntos a cada lado
L_7880:
	ex de,hl			;7880
	ld l,c			;7881
	ld h,b			;7882
	call vuela		;7883   ; vuela: DE a la X
	ret			;7886
mata_cosas:		; Mata lo que haya a menos de 16 puntos de (HL, E), por cuenta de C; devuelve 2 si hay algo que no se deja
	ld a,c			;7887
	ld (0cfe2h),a		;7888   ; 0xCFE2 quien mata
	ld a,e			;788b
	ld (0cfe1h),a		;788c   ; 0xCFE1 Y
	ld (0cfdfh),hl		;788f   ; 0xCFDF X
	xor a			;7892
	ld (0cfe3h),a		;7893   ; 0xCFE3 hay algo duro
	ld de,0cdd6h		;7896   ; 0xCDD6 las ocho cosas, menos una ficha
L_7899:
	ld hl,0001dh		;7899   ; +0x1D la ficha siguiente
	add hl,de			;789c
	ex de,hl			;789d
	ld a,(de)			;789e
	cp 0ffh		;789f   ; es 255?
	jp z,L_7914		;78a1   ; miradas todas
	push de			;78a4   ; se guarda el segundo parametro
	dec a			;78a5
	cp 009h		;78a6   ; solo las que estan vivas
	jp nc,L_7910		;78a8
	ld hl,00017h		;78ab   ; +0x17 X
	add hl,de			;78ae
	push de			;78af   ; se guarda el segundo parametro
	ex de,hl			;78b0
	ld hl,(0cfdfh)		;78b1   ; 0xCFDF X
	ex de,hl			;78b4
	ld a,e			;78b5   ; resta de 16 bits
	sub (hl)			;78b6
	ld c,a			;78b7
	inc hl			;78b8
	ld a,d			;78b9
	sbc a,(hl)			;78ba
	ld b,a			;78bb
	ld hl,0000fh		;78bc
	add hl,bc			;78bf
	pop de			;78c0
	ld a,l			;78c1   ; compara HL con 0x001f
	sub 01fh		;78c2
	ld a,h			;78c4
	sbc a,000h		;78c5
	jp nc,L_7910		;78c7   ; lejos a lo ancho
	ld hl,00001h		;78ca   ; +0x01 Y
	add hl,de			;78cd
	ld a,(0cfe1h)		;78ce   ; 0xCFE1 Y
	sub (hl)			;78d1
	add a,00fh		;78d2
	ld b,a			;78d4
	ld hl,00005h		;78d5   ; +0x05 alto, en mitades
	add hl,de			;78d8
	ld a,(hl)			;78d9
	add a,a			;78da   ; por 16
	add a,a			;78db
	add a,a			;78dc
	add a,a			;78dd
	add a,00eh		;78de
	cp b			;78e0
	jp c,L_7910		;78e1   ; o a lo alto
	ld hl,00006h		;78e4   ; +0x06 no la mata un bloque
	add hl,de			;78e7
	ld a,(hl)			;78e8
	or a			;78e9   ; 0?
	jp nz,L_790B		;78ea   ; dura
	ld a,00ch		;78ed   ; explota
	ld (de),a			;78ef   ; muere
	ld hl,00004h		;78f0   ; +0x04 cuenta
	add hl,de			;78f3
	ld (hl),000h		;78f4   ; cuenta = 0x00
	ld hl,00008h		;78f6   ; +0x08 quien la ha matado
	add hl,de			;78f9
	ld a,(0cfe2h)		;78fa   ; 0xCFE2 quien mata
	ld (hl),a			;78fd
	ld hl,(0cf88h)		;78fe   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;7901
	or 020h		;7902   ; sonido: enemigo muerto
	ld l,a			;7904
	ld (0cf88h),hl		;7905   ; 0xCF88 sonidos pedidos, un bit cada uno
	jp L_7910		;7908
L_790B:
	ld a,002h		;790b   ; una cosa dura: el bloque se para
	ld (0cfe3h),a		;790d   ; 0xCFE3 hay algo duro
L_7910:
	pop de			;7910
	jp L_7899		;7911
L_7914:
	ld a,(0cfe3h)		;7914   ; 0xCFE3 hay algo duro
	ret			;7917
baja:		; La cosa cae 4 puntos si no hay nada debajo; 1 si ha caido
	ld a,e			;7918
	ld (0cfe4h),hl		;7919   ; 0xCFE4 cosa
	ld (0cfe6h),a		;791c   ; 0xCFE6 Y
	add a,013h		;791f
	rrca			;7921   ; entre 16
	rrca			;7922
	rrca			;7923
	rrca			;7924
	and 00fh		;7925
	ld e,a			;7927
	push af			;7928
	ld bc,00017h		;7929   ; +0x17 X
	add hl,bc			;792c
	ld a,(hl)			;792d   ; la palabra a la que apunta
	inc hl			;792e
	ld h,(hl)			;792f
	ld l,a			;7930
	ld b,004h		;7931   ; 4 veces entre dos
	push hl			;7933
	call 09df6h		;7934   ; b02 entre_hl: HL dividido por dos, B veces
	ld (0cfe7h),hl		;7937   ; 0xCFE7 columna
	call 05befh		;793a   ; hay suelo?
	pop hl			;793d
	pop de			;793e
	ld e,d			;793f
	or a			;7940   ; 0?
	jp z,L_796F		;7941
	ld a,l			;7944
	and 00fh		;7945
	jp z,L_7957		;7947   ; encajada
	push hl			;794a
	ld hl,(0cfe7h)		;794b   ; 0xCFE7 columna
	inc hl			;794e
	call 05befh		;794f   ; y la de al lado?
	pop hl			;7952
	or a			;7953   ; 0?
	jp z,L_796F		;7954
L_7957:
	ld a,(0cfe6h)		;7957   ; 0xCFE6 Y
	add a,004h		;795a
	ld e,a			;795c
	call 09d4eh		;795d   ; ni un bloque en marcha
	or a			;7960   ; 0?
	jp nz,L_796F		;7961
	ld hl,(0cfe4h)		;7964   ; 0xCFE4 cosa
	inc hl			;7967
	ld a,(hl)			;7968
	add a,004h		;7969   ; cuatro puntos abajo
	ld (hl),a			;796b
	ld a,001h		;796c   ; devuelve 0x1
	ret			;796e
L_796F:
	xor a			;796f   ; devuelve 0
	ret			;7970
anda:		; La cosa avanza DE puntos si cabe; 1 si ha podido
	push de			;7971   ; se guarda el segundo parametro
	ex de,hl			;7972
	ex de,hl			;7973
	ld (0cfe9h),hl		;7974   ; 0xCFE9 cosa
	ex de,hl			;7977
	ld hl,00017h		;7978   ; +0x17 X
	add hl,de			;797b
	ld a,(hl)			;797c   ; la palabra a la que apunta
	inc hl			;797d
	ld h,(hl)			;797e
	ld l,a			;797f
	pop de			;7980
	add hl,de			;7981
	ld (0cfedh),hl		;7982   ; 0xCFED X nueva
	ld a,l			;7985   ; compara HL con 0x3ff1
	sub 0f1h		;7986
	ld a,h			;7988
	sbc a,03fh		;7989
	jp c,L_7990		;798b   ; dentro del mundo
	xor a			;798e   ; devuelve 0
	ret			;798f
L_7990:
	ld a,e			;7990
	and 080h		;7991   ; el signo
	jp z,L_799E		;7993   ; la casilla por delante
	ld b,004h		;7996   ; 4 veces entre dos
	call 09df6h		;7998   ; b02 entre_hl: HL dividido por dos, B veces
	jp L_79A7		;799b
L_799E:
	ld bc,0000fh		;799e
	add hl,bc			;79a1
	ld b,004h		;79a2   ; 4 veces entre dos
	call 09df6h		;79a4   ; b02 entre_hl: HL dividido por dos, B veces
L_79A7:
	ex de,hl			;79a7
	ld hl,(0cfe9h)		;79a8   ; 0xCFE9 cosa
	ex de,hl			;79ab
	ld (0cfebh),hl		;79ac   ; 0xCFEB columna
	push hl			;79af
	ld hl,00001h		;79b0   ; +0x01 Y
	add hl,de			;79b3
	ld a,(hl)			;79b4
	ld (0cfefh),a		;79b5   ; 0xCFEF Y
	rrca			;79b8   ; entre 16
	rrca			;79b9
	rrca			;79ba
	rrca			;79bb
	and 00fh		;79bc
	push de			;79be   ; se guarda el segundo parametro
	ld e,a			;79bf
	ld hl,(0cfebh)		;79c0   ; 0xCFEB columna
	call 05bd1h		;79c3   ; cabe por abajo?
	pop bc			;79c6
	pop hl			;79c7
	or a			;79c8   ; 0?
	jp z,L_7A13		;79c9
	push hl			;79cc
	push bc			;79cd
	ld a,(0cfefh)		;79ce   ; 0xCFEF Y
	add a,00fh		;79d1
	rrca			;79d3   ; entre 16
	rrca			;79d4
	rrca			;79d5
	rrca			;79d6
	and 00fh		;79d7
	ld e,a			;79d9
	call 05bd1h		;79da   ; y por arriba?
	pop bc			;79dd
	pop hl			;79de
	or a			;79df   ; 0?
	jp z,L_7A13		;79e0
	push hl			;79e3
	ld hl,00005h		;79e4   ; +0x05 alto, en mitades
	add hl,bc			;79e7
	ld a,(hl)			;79e8
	pop hl			;79e9
	cp 002h		;79ea   ; menos de 2?
	jp c,L_7A04		;79ec   ; una alta mide mas
	ld a,(0cfefh)		;79ef   ; 0xCFEF Y
	add a,01fh		;79f2
	rrca			;79f4   ; entre 16
	rrca			;79f5
	rrca			;79f6
	rrca			;79f7
	and 00fh		;79f8
	ld e,a			;79fa
	push bc			;79fb
	call 05bd1h		;79fc   ; cabe la cabeza?
	pop bc			;79ff
	or a			;7a00   ; 0?
	jp z,L_7A13		;7a01
L_7A04:
	ld hl,00017h		;7a04   ; +0x17 X
	add hl,bc			;7a07
	ex de,hl			;7a08
	ld hl,(0cfedh)		;7a09   ; 0xCFED X nueva
	ex de,hl			;7a0c
	ld (hl),e			;7a0d   ; pues avanza
	inc hl			;7a0e
	ld (hl),d			;7a0f
	ld a,001h		;7a10   ; devuelve 0x1
	ret			;7a12
L_7A13:
	xor a			;7a13   ; devuelve 0
	ret			;7a14
sube_baja:		; La cosa sube o baja E puntos si cabe; 1 si ha podido
	ld (0cff0h),hl		;7a15   ; 0xCFF0 cosa
	push hl			;7a18
	inc hl			;7a19
	ld a,(hl)			;7a1a
	add a,e			;7a1b
	ld c,a			;7a1c
	ld hl,0cff4h		;7a1d   ; 0xCFF4 Y nueva
	ld (hl),c			;7a20
	ld a,c			;7a21
	pop hl			;7a22
	cp 0e1h		;7a23   ; menos de 225?
	jp nc,L_7A48		;7a25   ; se sale por abajo
	ld bc,00005h		;7a28   ; +0x05 alto, en mitades
	add hl,bc			;7a2b
	ld a,(hl)			;7a2c
	cp 002h		;7a2d   ; menos de 2?
	jp c,L_7A37		;7a2f   ; mide una mitad
	ld a,001h		;7a32   ; 1 si se cumple
	jp L_7A38		;7a34
L_7A37:
	xor a			;7a37   ; 0 si no
L_7A38:
	ld l,a			;7a38
	inc l			;7a39   ; L es 0?
	dec l			;7a3a
	jp z,L_7A4A		;7a3b
	ld a,(0cff4h)		;7a3e   ; 0xCFF4 Y nueva
	ld c,a			;7a41
	ld a,c			;7a42
	cp 0d1h		;7a43   ; menos de 209?
	jp c,L_7A4A		;7a45   ; una alta tampoco
L_7A48:
	xor a			;7a48   ; devuelve 0
	ret			;7a49
L_7A4A:
	ld a,e			;7a4a
	and 080h		;7a4b   ; el signo
	jp z,L_7A5E		;7a4d
	ld hl,0cff4h		;7a50   ; 0xCFF4 Y nueva
	ld c,(hl)			;7a53   ; hacia arriba, la casilla de encima
	ld a,c			;7a54
	rrca			;7a55   ; entre 16
	rrca			;7a56
	rrca			;7a57
	rrca			;7a58
	and 00fh		;7a59
	jp L_7A78		;7a5b
L_7A5E:
	inc l			;7a5e   ; L es 0?
	dec l			;7a5f
	jp z,L_7A69		;7a60
	ld hl,0001fh		;7a63   ; si se cumple, 0x001f
	jp L_7A6C		;7a66
L_7A69:
	ld hl,0000fh		;7a69   ; si no, 0x000f
L_7A6C:
	ld a,(0cff4h)		;7a6c   ; hacia abajo, la de los pies
	ld c,a			;7a6f
	ld a,c			;7a70
	add a,l			;7a71
	rrca			;7a72   ; entre 16
	rrca			;7a73
	rrca			;7a74
	rrca			;7a75
	and 00fh		;7a76
L_7A78:
	ld e,a			;7a78
	push bc			;7a79
	push de			;7a7a   ; se guarda el segundo parametro
	ld hl,(0cff0h)		;7a7b   ; 0xCFF0 cosa
	ex de,hl			;7a7e
	ld hl,00017h		;7a7f   ; +0x17 X
	add hl,de			;7a82
	ld a,(hl)			;7a83   ; la palabra a la que apunta
	inc hl			;7a84
	ld h,(hl)			;7a85
	ld l,a			;7a86
	ld b,004h		;7a87   ; 4 veces entre dos
	ld (0cff2h),hl		;7a89   ; 0xCFF2 X
	call 09df6h		;7a8c   ; b02 entre_hl: HL dividido por dos, B veces
	pop de			;7a8f
	push de			;7a90   ; se guarda el segundo parametro
	call 05bd1h		;7a91   ; cabe?
	pop de			;7a94
	ld hl,(0cff2h)		;7a95   ; 0xCFF2 X
	pop bc			;7a98
	or a			;7a99   ; 0?
	jp z,L_7AB7		;7a9a
	push bc			;7a9d
	ld bc,0000fh		;7a9e
	add hl,bc			;7aa1
	ld b,004h		;7aa2   ; 4 veces entre dos
	call 09df6h		;7aa4   ; b02 entre_hl: HL dividido por dos, B veces
	call 05bd1h		;7aa7   ; y la de al lado?
	pop bc			;7aaa
	or a			;7aab   ; 0?
	jp z,L_7AB7		;7aac
	ld hl,(0cff0h)		;7aaf   ; 0xCFF0 cosa
	inc hl			;7ab2
	ld (hl),c			;7ab3   ; pues sube o baja
	ld a,001h		;7ab4   ; devuelve 0x1
	ret			;7ab6
L_7AB7:
	xor a			;7ab7   ; devuelve 0
	ret			;7ab8
suma:		; DE a la X de la cosa y C a la Y, sin mirar nada
	push bc			;7ab9
	ld c,l			;7aba
	ld b,h			;7abb
	ld hl,00017h		;7abc   ; +0x17 X
	add hl,bc			;7abf
	ld a,(hl)			;7ac0   ; la palabra a la que apunta
	inc hl			;7ac1
	ld h,(hl)			;7ac2
	ld l,a			;7ac3
	add hl,de			;7ac4
	ld a,l			;7ac5   ; compara HL con 0x3ff1
	sub 0f1h		;7ac6
	ld a,h			;7ac8
	sbc a,03fh		;7ac9
	jp nc,L_7AE7		;7acb   ; no se sale del mundo
	ld hl,00017h		;7ace   ; +0x17 X
	add hl,bc			;7ad1
	ex de,hl			;7ad2
	ld (0cff5h),hl		;7ad3   ; 0xCFF5 cosa
	ex de,hl			;7ad6
	ld e,(hl)			;7ad7   ; la palabra a la que apunta
	inc hl			;7ad8
	ld d,(hl)			;7ad9
	push hl			;7ada
	ex de,hl			;7adb
	ex de,hl			;7adc
	ld hl,(0cff5h)		;7add   ; 0xCFF5 cosa
	ex de,hl			;7ae0
	add hl,de			;7ae1
	ex de,hl			;7ae2
	pop hl			;7ae3
	ld (hl),d			;7ae4   ; guarda la palabra
	dec hl			;7ae5
	ld (hl),e			;7ae6
L_7AE7:
	ld hl,00001h		;7ae7   ; +0x01 Y
	add hl,bc			;7aea
	ld a,(hl)			;7aeb
	pop bc			;7aec
	add a,c			;7aed
	ld (hl),a			;7aee   ; la Y
	ret			;7aef
vuela:		; DE a la X; si se sale de las dos ventanas, se borra
	ld (0cff7h),hl		;7af0   ; 0xCFF7 cosa
	ld bc,00017h		;7af3   ; +0x17 X
	add hl,bc			;7af6
	ld a,(hl)			;7af7   ; la palabra a la que apunta
	inc hl			;7af8
	ld h,(hl)			;7af9
	ld l,a			;7afa
	add hl,de			;7afb
	ex de,hl			;7afc
	ld a,e			;7afd   ; compara DE con 0x3ff1
	sub 0f1h		;7afe
	ld a,d			;7b00
	sbc a,03fh		;7b01
	jp nc,L_7B2A		;7b03   ; fuera del mundo
	ld hl,(0cd00h)		;7b06   ; 0xCD00 el corredor que se mueve
	inc hl			;7b09   ; dos bytes mas alla
	inc hl			;7b0a
	ld a,e			;7b0b   ; resta de 16 bits
	sub (hl)			;7b0c
	ld c,a			;7b0d
	inc hl			;7b0e
	ld a,d			;7b0f
	sbc a,(hl)			;7b10
	ld b,a			;7b11
	ld a,b			;7b12
	cp 001h		;7b13   ; menos de 1?
	jp c,L_7B32		;7b15   ; en la ventana 1
	ld hl,(0cd02h)		;7b18   ; 0xCD02 el otro
	inc hl			;7b1b   ; dos bytes mas alla
	inc hl			;7b1c
	ld a,e			;7b1d   ; resta de 16 bits
	sub (hl)			;7b1e
	ld c,a			;7b1f
	inc hl			;7b20
	ld a,d			;7b21
	sbc a,(hl)			;7b22
	ld b,a			;7b23
	ld a,b			;7b24
	cp 001h		;7b25   ; menos de 1?
	jp c,L_7B32		;7b27   ; en la 2
L_7B2A:
	ld a,00eh		;7b2a
	ld hl,(0cff7h)		;7b2c   ; 0xCFF7 cosa
	ld (hl),a			;7b2f
	xor a			;7b30   ; devuelve 0
	ret			;7b31
L_7B32:
	ld hl,(0cff7h)		;7b32   ; 0xCFF7 cosa
	ld bc,00017h		;7b35   ; +0x17 X
	add hl,bc			;7b38
	ld (hl),e			;7b39   ; a X
	inc hl			;7b3a
	ld (hl),d			;7b3b
	ld a,001h		;7b3c   ; devuelve 0x1
	ret			;7b3e
toca_pelota:		; 1 si (HL, E) toca la pelota
	push de			;7b3f   ; se guarda el segundo parametro
	ex de,hl			;7b40
	ld hl,(0ce0ah)		;7b41   ; 0xCE0A la pelota: X
	ld a,e			;7b44   ; resta de 16 bits
	sub l			;7b45
	ld c,a			;7b46
	ld a,d			;7b47
	sbc a,h			;7b48
	ld b,a			;7b49
	ld hl,0000ch		;7b4a
	add hl,bc			;7b4d
	pop de			;7b4e
	ld a,l			;7b4f   ; compara HL con 0x0019
	sub 019h		;7b50
	ld a,h			;7b52
	sbc a,000h		;7b53
	jp nc,L_7B66		;7b55   ; a mas de 12 puntos
	ld a,(0cdf4h)		;7b58   ; 0xCDF4 la pelota: Y
	sub e			;7b5b
	add a,008h		;7b5c
	cp 021h		;7b5e   ; menos de 33?
	jp nc,L_7B66		;7b60   ; o de 24 lineas
	ld a,001h		;7b63   ; devuelve 0x1
	ret			;7b65
L_7B66:
	xor a			;7b66   ; devuelve 0
	ret			;7b67
toca_corredor:		; 1 o 2 si (HL, E) toca a un corredor que no este caido; cual, en 0xCEFA
	ld a,e			;7b68
	ld c,l			;7b69
	ld b,h			;7b6a
	ld l,c			;7b6b
	ld h,b			;7b6c
	ld (0cff9h),hl		;7b6d   ; 0xCFF9 X
	ld (0cffbh),a		;7b70   ; 0xCFFB Y
	ld hl,(0cd00h)		;7b73   ; 0xCD00 el corredor que se mueve
	ex de,hl			;7b76
	ld hl,0000ah		;7b77   ; +0x0A estado
	add hl,de			;7b7a
	ld a,(hl)			;7b7b
	cp 00bh		;7b7c   ; golpeado
	jp nc,L_7BC1		;7b7e
	ld l,e			;7b81
	ld h,d			;7b82
	ld a,(hl)			;7b83
	sub c			;7b84
	ld c,a			;7b85
	inc hl			;7b86
	ld a,(hl)			;7b87
	sbc a,b			;7b88
	ld b,a			;7b89
	ld hl,0000ch		;7b8a   ; +0x0C boton 1 apretado
	add hl,bc			;7b8d
	ld a,l			;7b8e   ; compara HL con 0x0019
	sub 019h		;7b8f
	ld a,h			;7b91
	sbc a,000h		;7b92
	jp nc,L_7BC1		;7b94   ; lejos a lo ancho
	ld hl,0000ah		;7b97   ; +0x0A estado
	add hl,de			;7b9a
	ld a,(hl)			;7b9b
	cp 00ah		;7b9c   ; agachado
	jp c,L_7BA7		;7b9e
	ld hl,0fff8h		;7ba1   ; si se cumple, 0xfff8
	jp L_7BAA		;7ba4
L_7BA7:
	ld hl,00008h		;7ba7   ; si no, 0x0008
L_7BAA:
	push hl			;7baa
	ld hl,00008h		;7bab   ; +0x08 Y
	add hl,de			;7bae
	ld a,(0cffbh)		;7baf   ; 0xCFFB Y
	sub (hl)			;7bb2
	pop hl			;7bb3
	add a,l			;7bb4
	cp 021h		;7bb5   ; menos de 33?
	jp nc,L_7BC1		;7bb7   ; o a lo alto
	ex de,hl			;7bba
	ld (0cefah),hl		;7bbb   ; 0xCEFA el corredor tocado
	ld a,001h		;7bbe   ; devuelve 0x1
	ret			;7bc0
L_7BC1:
	ld hl,(0cd02h)		;7bc1   ; 0xCD02 el otro
	ex de,hl			;7bc4
	ld hl,0000ah		;7bc5   ; +0x0A estado
	add hl,de			;7bc8
	ld a,(hl)			;7bc9
	cp 00bh		;7bca   ; golpeado
	jp nc,L_7C16		;7bcc
	ld l,e			;7bcf
	ld h,d			;7bd0
	push de			;7bd1   ; se guarda el segundo parametro
	ex de,hl			;7bd2
	ld hl,(0cff9h)		;7bd3   ; 0xCFF9 X
	ex de,hl			;7bd6
	ld a,(hl)			;7bd7
	sub e			;7bd8
	ld c,a			;7bd9
	inc hl			;7bda
	ld a,(hl)			;7bdb
	sbc a,d			;7bdc
	ld b,a			;7bdd
	ld hl,0000ch		;7bde   ; +0x0C boton 1 apretado
	add hl,bc			;7be1
	pop de			;7be2
	ld a,l			;7be3   ; compara HL con 0x0019
	sub 019h		;7be4
	ld a,h			;7be6
	sbc a,000h		;7be7
	jp nc,L_7C16		;7be9   ; lejos a lo ancho
	ld hl,0000ah		;7bec   ; +0x0A estado
	add hl,de			;7bef
	ld a,(hl)			;7bf0
	cp 00ah		;7bf1   ; agachado
	jp c,L_7BFC		;7bf3
	ld hl,0fff8h		;7bf6   ; si se cumple, 0xfff8
	jp L_7BFF		;7bf9
L_7BFC:
	ld hl,00008h		;7bfc   ; si no, 0x0008
L_7BFF:
	push hl			;7bff
	ld hl,00008h		;7c00   ; +0x08 Y
	add hl,de			;7c03
	ld a,(0cffbh)		;7c04   ; 0xCFFB Y
	sub (hl)			;7c07
	pop hl			;7c08
	add a,l			;7c09
	cp 021h		;7c0a   ; menos de 33?
	jp nc,L_7C16		;7c0c   ; o a lo alto
	ex de,hl			;7c0f
	ld (0cefah),hl		;7c10   ; 0xCEFA el corredor tocado
	ld a,002h		;7c13   ; devuelve 0x2
	ret			;7c15
L_7C16:
	xor a			;7c16   ; devuelve 0
	ret			;7c17
toca_a_alguien:		; Igual, aunque este caido
	ld c,l			;7c18
	ld b,h			;7c19
	ld l,c			;7c1a
	ld h,b			;7c1b
	ld (0cffch),hl		;7c1c   ; 0xCFFC X
	ld hl,0cffeh		;7c1f   ; 0xCFFE Y
	ld (hl),e			;7c22
	ld hl,(0cd00h)		;7c23   ; 0xCD00 el corredor que se mueve
	ex de,hl			;7c26
	ld l,e			;7c27
	ld h,d			;7c28
	ld a,(hl)			;7c29
	sub c			;7c2a
	ld c,a			;7c2b
	inc hl			;7c2c
	ld a,(hl)			;7c2d
	sbc a,b			;7c2e
	ld b,a			;7c2f
	ld hl,0000ch		;7c30   ; +0x0C boton 1 apretado
	add hl,bc			;7c33
	ld a,l			;7c34   ; compara HL con 0x0019
	sub 019h		;7c35
	ld a,h			;7c37
	sbc a,000h		;7c38
	jp nc,L_7C67		;7c3a
	ld hl,0000ah		;7c3d   ; +0x0A estado
	add hl,de			;7c40
	ld a,(hl)			;7c41
	cp 00ah		;7c42   ; agachado
	jp c,L_7C4D		;7c44
	ld hl,0fff8h		;7c47   ; si se cumple, 0xfff8
	jp L_7C50		;7c4a
L_7C4D:
	ld hl,00008h		;7c4d   ; si no, 0x0008
L_7C50:
	push hl			;7c50
	ld hl,00008h		;7c51   ; +0x08 Y
	add hl,de			;7c54
	ld a,(0cffeh)		;7c55   ; 0xCFFE Y
	sub (hl)			;7c58
	pop hl			;7c59
	add a,l			;7c5a
	cp 021h		;7c5b   ; menos de 33?
	jp nc,L_7C67		;7c5d
	ex de,hl			;7c60
	ld (0cefah),hl		;7c61   ; 0xCEFA el corredor tocado
	ld a,001h		;7c64   ; devuelve 0x1
	ret			;7c66
L_7C67:
	ld hl,(0cd02h)		;7c67   ; 0xCD02 el otro
	ex de,hl			;7c6a
	ld l,e			;7c6b
	ld h,d			;7c6c
	push de			;7c6d   ; se guarda el segundo parametro
	ex de,hl			;7c6e
	ld hl,(0cffch)		;7c6f   ; 0xCFFC X
	ex de,hl			;7c72
	ld a,(hl)			;7c73
	sub e			;7c74
	ld c,a			;7c75
	inc hl			;7c76
	ld a,(hl)			;7c77
	sbc a,d			;7c78
	ld b,a			;7c79
	ld hl,0000ch		;7c7a   ; +0x0C boton 1 apretado
	add hl,bc			;7c7d
	pop de			;7c7e
	ld a,l			;7c7f   ; compara HL con 0x0019
	sub 019h		;7c80
	ld a,h			;7c82
	sbc a,000h		;7c83
	jp nc,L_7CB2		;7c85
	ld hl,0000ah		;7c88   ; +0x0A estado
	add hl,de			;7c8b
	ld a,(hl)			;7c8c
	cp 00ah		;7c8d   ; agachado
	jp c,L_7C98		;7c8f
	ld hl,0fff8h		;7c92   ; si se cumple, 0xfff8
	jp L_7C9B		;7c95
L_7C98:
	ld hl,00008h		;7c98   ; si no, 0x0008
L_7C9B:
	push hl			;7c9b
	ld hl,00008h		;7c9c   ; +0x08 Y
	add hl,de			;7c9f
	ld a,(0cffeh)		;7ca0   ; 0xCFFE Y
	sub (hl)			;7ca3
	pop hl			;7ca4
	add a,l			;7ca5
	cp 021h		;7ca6   ; menos de 33?
	jp nc,L_7CB2		;7ca8
	ex de,hl			;7cab
	ld (0cefah),hl		;7cac   ; 0xCEFA el corredor tocado
	ld a,002h		;7caf   ; devuelve 0x2
	ret			;7cb1
L_7CB2:
	xor a			;7cb2   ; devuelve 0
	ret			;7cb3
ataca:		; La cosa toca a un corredor: lo tumba y le quita 3; si va con leche o frasco azul, muere ella
	ld (0cfffh),hl		;7cb4   ; 0xCFFF cosa
	push hl			;7cb7
	inc hl			;7cb8
	ld e,(hl)			;7cb9
	pop hl			;7cba
	ld bc,00017h		;7cbb   ; +0x17 X
	add hl,bc			;7cbe
	ld a,(hl)			;7cbf   ; la palabra a la que apunta
	inc hl			;7cc0
	ld h,(hl)			;7cc1
	ld l,a			;7cc2
	call toca_corredor		;7cc3   ; toca_corredor: 1 o 2 si
	ld c,a			;7cc6
	inc c			;7cc7   ; c es 0?
	dec c			;7cc8
	jp z,L_7D30		;7cc9   ; no toca a nadie
	ld hl,(0cefah)		;7ccc   ; 0xCEFA el corredor tocado
	ex de,hl			;7ccf
	ld hl,00014h		;7cd0   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;7cd3
	ld a,(hl)			;7cd4
	or a			;7cd5   ; 0?
	jp nz,L_7D02		;7cd6   ; lleva algun poder
	ld hl,0000ah		;7cd9   ; +0x0A estado
	add hl,de			;7cdc
	ld (hl),00bh		;7cdd   ; estado = golpeado
	ld hl,00010h		;7cdf   ; +0x10 cuenta del estado
	add hl,de			;7ce2
	ld (hl),000h		;7ce3   ; cuenta del estado = 0x00
	ld hl,(0cfffh)		;7ce5   ; 0xCFFF cosa
	inc hl			;7ce8   ; dos bytes mas alla
	inc hl			;7ce9
	ld a,(hl)			;7cea
	ld hl,0000eh		;7ceb   ; +0x0E hacia donde mira
	add hl,de			;7cee
	ld (hl),a			;7cef   ; cae hacia donde iba la cosa
	ld a,0fdh		;7cf0   ; 3 menos
	call 05472h		;7cf2   ; energia: Suma A
	ld hl,(0cf88h)		;7cf5   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;7cf8
	or 001h		;7cf9   ; sonido: golpe
	ld l,a			;7cfb
	ld (0cf88h),hl		;7cfc   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,001h		;7cff   ; devuelve 0x1
	ret			;7d01
L_7D02:
	ld hl,00014h		;7d02   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;7d05
	ld a,(hl)			;7d06
	cp 002h		;7d07   ; leche o frasco azul
	jp c,L_7D30		;7d09   ; 1: a salvo, no pasa nada
	ld a,00ch		;7d0c
	ld hl,(0cfffh)		;7d0e   ; 0xCFFF cosa
	ld (hl),a			;7d11   ; la cosa explota
	push hl			;7d12
	inc hl			;7d13   ; dos bytes mas alla
	inc hl			;7d14
	inc hl			;7d15   ; dos bytes mas alla
	inc hl			;7d16
	ld (hl),0ffh		;7d17
	ld a,c			;7d19
	dec a			;7d1a
	ld hl,0cf15h		;7d1b   ; 0xCF15 a que corredor le toca
	xor (hl)			;7d1e   ; quien se lleva los puntos
	inc a			;7d1f
	pop hl			;7d20
	ld bc,00008h		;7d21   ; +0x08 quien la ha matado
	add hl,bc			;7d24
	ld (hl),a			;7d25   ; a quien la ha matado
	ld hl,(0cf88h)		;7d26   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;7d29
	or 020h		;7d2a   ; sonido: enemigo muerto
	ld l,a			;7d2c
	ld (0cf88h),hl		;7d2d   ; 0xCF88 sonidos pedidos, un bit cada uno
L_7D30:
	xor a			;7d30   ; devuelve 0
	ret			;7d31
golpea:		; Igual, pero con los que tienen poder no pasa nada
	ld (0d001h),hl		;7d32   ; 0xD001 cosa
	push hl			;7d35
	inc hl			;7d36
	ld e,(hl)			;7d37
	ld hl,(0d001h)		;7d38   ; 0xD001 cosa
	ld bc,00017h		;7d3b   ; +0x17 X
	add hl,bc			;7d3e
	ld a,(hl)			;7d3f   ; la palabra a la que apunta
	inc hl			;7d40
	ld h,(hl)			;7d41
	ld l,a			;7d42
	call toca_corredor		;7d43   ; toca_corredor: 1 o 2 si
	pop bc			;7d46
	or a			;7d47   ; 0?
	jp z,L_7D74		;7d48   ; no toca a nadie
	ld hl,(0cefah)		;7d4b   ; 0xCEFA el corredor tocado
	ex de,hl			;7d4e
	ld hl,00014h		;7d4f   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;7d52
	ld a,(hl)			;7d53
	or a			;7d54   ; 0?
	jp nz,L_7D74		;7d55   ; lleva algun poder
	push bc			;7d58
	ld hl,00010h		;7d59   ; +0x10 cuenta del estado
	add hl,de			;7d5c
	ld (hl),000h		;7d5d   ; cuenta del estado = 0x00
	ld hl,0000ah		;7d5f   ; +0x0A estado
	add hl,de			;7d62
	ld (hl),00bh		;7d63   ; estado = golpeado
	ld a,0fdh		;7d65   ; 3 menos
	call 05472h		;7d67   ; energia: Suma A
	pop bc			;7d6a
	ld hl,00004h		;7d6b   ; +0x04 cuenta
	add hl,bc			;7d6e
	ld (hl),0ffh		;7d6f   ; cuenta = 0xFF
	ld a,001h		;7d71   ; devuelve 0x1
	ret			;7d73
L_7D74:
	xor a			;7d74   ; devuelve 0
	ret			;7d75
cogida:		; Alguien la toca: suena y devuelve 1
	ld (0d003h),hl		;7d76   ; 0xD003 cosa
	push hl			;7d79
	inc hl			;7d7a
	ld e,(hl)			;7d7b
	ld hl,(0d003h)		;7d7c   ; 0xD003 cosa
	ld bc,00017h		;7d7f   ; +0x17 X
	add hl,bc			;7d82
	ld a,(hl)			;7d83   ; la palabra a la que apunta
	inc hl			;7d84
	ld h,(hl)			;7d85
	ld l,a			;7d86
	call toca_corredor		;7d87   ; toca_corredor: 1 o 2 si
	pop hl			;7d8a
	or a			;7d8b   ; 0?
	jp z,L_7DA2		;7d8c   ; no la toca nadie
	inc hl			;7d8f   ; dos bytes mas alla
	inc hl			;7d90
	inc hl			;7d91   ; dos bytes mas alla
	inc hl			;7d92
	ld (hl),0ffh		;7d93   ; y la cuenta, a empezar
	ld hl,(0cf88h)		;7d95   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,h			;7d98
	or 002h		;7d99   ; sonido: objeto
	ld h,a			;7d9b
	ld (0cf88h),hl		;7d9c   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,001h		;7d9f   ; devuelve 0x1
	ret			;7da1
L_7DA2:
	xor a			;7da2   ; devuelve 0
	ret			;7da3
suelta:		; Cae a un lado hasta que pueda quedarse
	ld a,e			;7da4
	cp 011h		;7da5   ; menos de 17?
	jp nc,L_7DBF		;7da7
	push hl			;7daa
	inc hl			;7dab
	ld e,(hl)			;7dac
	pop hl			;7dad
	push hl			;7dae
	call baja		;7daf   ; baja: La cosa cae 4 puntos si no hay nada debajo
	pop hl			;7db2
	or a			;7db3
	ret nz			;7db4
	ld de,0fffch		;7db5   ; 0xFFFC puntos
	push hl			;7db8
	call anda		;7db9   ; anda: La cosa avanza DE puntos si cabe
	pop hl			;7dbc
	or a			;7dbd
	ret nz			;7dbe
L_7DBF:
	ld a,001h		;7dbf
	ld (hl),a			;7dc1
	inc hl			;7dc2   ; dos bytes mas alla
	inc hl			;7dc3
	inc hl			;7dc4   ; dos bytes mas alla
	inc hl			;7dc5
	ld (hl),0ffh		;7dc6
	ret			;7dc8
cae_y_cogida:		; Cae, y mira si la cogen
	push hl			;7dc9
	inc hl			;7dca
	ld e,(hl)			;7dcb
	pop hl			;7dcc
	push hl			;7dcd
	call baja		;7dce   ; baja: La cosa cae 4 puntos si no hay nada debajo
	pop hl			;7dd1
	call cogida		;7dd2   ; cogida: Alguien la toca
	ret			;7dd5
leche:		; Cosa 0x10: 200 pasos en los que tocar a un enemigo lo mata
	push hl			;7dd6
	call cae_y_cogida		;7dd7   ; cae_y_cogida: Cae, y mira si la cogen
	pop hl			;7dda
	or a			;7ddb   ; 0?
	jp z,L_7DF3		;7ddc   ; sigue ahi
	ld a,00eh		;7ddf
	ld (hl),a			;7de1
	ld hl,(0cefah)		;7de2   ; su dueno
	ex de,hl			;7de5
	ld hl,00014h		;7de6   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;7de9
	ld (hl),002h		;7dea   ; poder: 1 a salvo, 2 leche, 3 frasco azul = leche
	ld hl,00015h		;7dec   ; +0x15 lo que le queda al poder
	add hl,de			;7def
	ld (hl),0c8h		;7df0   ; lo que le queda al poder = 0xC8
	ret			;7df2
L_7DF3:
	ld hl,0b390h		;7df3   ; leche_dib: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;7df6   ; 0xCEFD dibujo de la cosa
	ret			;7df9
oro:		; Cosa 0x11: 300 puntos
	push hl			;7dfa
	call cae_y_cogida		;7dfb   ; cae_y_cogida: Cae, y mira si la cogen
	pop de			;7dfe
	or a			;7dff   ; 0?
	jp z,L_7E25		;7e00   ; sigue ahi
	ld a,00dh		;7e03   ; al letrero de los puntos
	ld (de),a			;7e05
	ld hl,00003h		;7e06   ; +0x03 tipo
	add hl,de			;7e09
	ld (hl),003h		;7e0a   ; tipo = 0x03
	ld hl,(0cefah)		;7e0c   ; 0xCEFA el corredor tocado
	ld bc,00017h		;7e0f   ; +0x17 numero
	add hl,bc			;7e12
	ld a,(hl)			;7e13
	inc a			;7e14
	ld hl,00008h		;7e15   ; +0x08 quien la ha matado
	add hl,de			;7e18
	ld (hl),a			;7e19   ; a quien la ha matado
	ld hl,(0cf88h)		;7e1a   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,h			;7e1d
	or 001h		;7e1e   ; sonido: puntos
	ld h,a			;7e20
	ld (0cf88h),hl		;7e21   ; 0xCF88 sonidos pedidos, un bit cada uno
	ret			;7e24
L_7E25:
	ld hl,0b3e0h		;7e25   ; oro_dib: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;7e28   ; 0xCEFD dibujo de la cosa
	ret			;7e2b
frasco_rojo:		; Cosa 0x15: la energia a tope
	push hl			;7e2c
	call cae_y_cogida		;7e2d   ; cae_y_cogida: Cae, y mira si la cogen
	pop hl			;7e30
	or a			;7e31   ; 0?
	jp z,L_7E41		;7e32   ; sigue ahi
	ld a,00eh		;7e35
	ld (hl),a			;7e37
	ld hl,(0cefah)		;7e38   ; 0xCEFA el corredor tocado
	ex de,hl			;7e3b
	ld a,020h		;7e3c   ; 32: a tope
	call 05472h		;7e3e   ; energia: Suma A
L_7E41:
	ld hl,0bbb0h		;7e41   ; frasco_rojo_dib: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;7e44   ; 0xCEFD dibujo de la cosa
	ret			;7e47

; ----------------------------------------------------------------------
; DATOS bote_t: Lo que sube o baja en cada paso de un bote de 32
;   0x7e48..0x7e68  (32 bytes)
DATA_bote_t:
	defb 000h,000h,000h,000h,0f7h,0f8h,0f9h,0f9h,0fah,0fah,0fbh,0fch,0fch,0fdh,0feh,0feh	; 7e48  ................
	defb 0ffh,000h,000h,001h,002h,002h,003h,004h,004h,005h,006h,006h,007h,007h,008h,009h	; 7e58  ................

; ======================================================================
; CODIGO 0x7e68..0x7f06  (158 bytes)
; ======================================================================


moneda:		; Cosa 0x12: sale del suelo dando vueltas; 200 puntos
	ld a,e			;7e68
	ex de,hl			;7e69
	and 01fh		;7e6a
	jp nz,L_7E75		;7e6c   ; cada 32 pasos vuelve a salir
	ld hl,00001h		;7e6f   ; +0x01 Y
	add hl,de			;7e72
	ld (hl),0e0h		;7e73   ; Y = 0xE0
L_7E75:
	push af			;7e75
	cp 004h		;7e76   ; menos de 4?
	jp nc,L_7E81		;7e78
	ld hl,0b4d0h		;7e7b   ; tumbada
	jp L_7E8F		;7e7e
L_7E81:
	and 004h		;7e81
	jp z,L_7E8C		;7e83
	ld hl,0b430h		;7e86   ; de frente
	jp L_7E8F		;7e89
L_7E8C:
	ld hl,0b480h		;7e8c   ; de canto
L_7E8F:
	ld (0cefdh),hl		;7e8f   ; 0xCEFD dibujo de la cosa
	pop af			;7e92
	push de			;7e93   ; se guarda el segundo parametro
	cp 004h		;7e94   ; menos de 4?
	jp c,L_7EB9		;7e96   ; aun no salta
	ld l,a			;7e99   ; A, a 16 bits
	ld h,000h		;7e9a
	ld bc,07e48h		;7e9c   ; bote_t: Lo que sube o baja en cada paso de un bote de 32
	add hl,bc			;7e9f
	ld c,(hl)			;7ea0
	ld hl,00002h		;7ea1   ; +0x02 hacia donde va
	add hl,de			;7ea4
	ld a,(hl)			;7ea5
	dec a			;7ea6   ; 1?
	jp nz,L_7EB0		;7ea7
	ld hl,00001h		;7eaa   ; si se cumple, 0x0001
	jp L_7EB3		;7ead
L_7EB0:
	ld hl,0ffffh		;7eb0   ; si no, 0xffff
L_7EB3:
	push hl			;7eb3
	ex de,hl			;7eb4
	pop de			;7eb5
	call suma		;7eb6   ; y avanza un punto
L_7EB9:
	pop hl			;7eb9
	push hl			;7eba
	call cogida		;7ebb   ; cogida: Alguien la toca
	pop de			;7ebe
	or a			;7ebf
	ret z			;7ec0
	ld a,00dh		;7ec1   ; al letrero de los puntos
	ld (de),a			;7ec3
	ld hl,00003h		;7ec4   ; +0x03 tipo
	add hl,de			;7ec7
	ld (hl),004h		;7ec8   ; tipo = 0x04
	ld hl,(0cefah)		;7eca   ; 0xCEFA el corredor tocado
	ld bc,00017h		;7ecd   ; +0x17 numero
	add hl,bc			;7ed0
	ld a,(hl)			;7ed1
	inc a			;7ed2
	ld hl,00008h		;7ed3   ; +0x08 quien la ha matado
	add hl,de			;7ed6
	ld (hl),a			;7ed7   ; a quien la ha matado
	ld hl,(0cf88h)		;7ed8   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,h			;7edb
	or 001h		;7edc   ; sonido: puntos
	ld h,a			;7ede
	ld (0cf88h),hl		;7edf   ; 0xCF88 sonidos pedidos, un bit cada uno
	ret			;7ee2
frasco_azul:		; Cosa 0x16: 200 pasos atravesando bloques
	push hl			;7ee3
	call cae_y_cogida		;7ee4   ; cae_y_cogida: Cae, y mira si la cogen
	pop hl			;7ee7
	or a			;7ee8   ; 0?
	jp z,L_7EFF		;7ee9   ; sigue ahi
	ld a,00eh		;7eec
	ld (hl),a			;7eee
	ld hl,(0cefah)		;7eef   ; 0xCEFA el corredor tocado
	ex de,hl			;7ef2
	ld hl,00014h		;7ef3   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;7ef6
	ld (hl),003h		;7ef7   ; poder: 1 a salvo, 2 leche, 3 frasco azul = frasco azul
	ld hl,00015h		;7ef9   ; +0x15 lo que le queda al poder
	add hl,de			;7efc
	ld (hl),0c8h		;7efd   ; lo que le queda al poder = 0xC8
L_7EFF:
	ld hl,0b520h		;7eff   ; frasco_azul_dib: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;7f02   ; 0xCEFD dibujo de la cosa
	ret			;7f05

; ----------------------------------------------------------------------
; DATOS muelle_t: Ladrillo falso, entero y hundido; muelle, plano y estirado
;   0x7f06..0x7f0e  (8 bytes)
DATA_muelle_t:
	defw 0bca0h,0bcf0h,0bc00h,0bc50h	; 7f06

; ======================================================================
; CODIGO 0x7f0e..0x7feb  (221 bytes)
; ======================================================================


muelle:		; Cosas 0x13 (muelle) y 0x1D (ladrillo falso): lanza por el aire al que lo pisa, atras si va el primero, adelante si no
	ld c,e			;7f0e
	ld (0d005h),hl		;7f0f   ; 0xD005 cosa
	ld a,(0cefch)		;7f12   ; 0xCEFC tipo de la cosa
	cp 013h		;7f15   ; muelle
	jp nz,L_7F1F		;7f17
	ld a,001h		;7f1a   ; muelle
	jp L_7F20		;7f1c
L_7F1F:
	xor a			;7f1f   ; 0 si no
L_7F20:
	ld e,a			;7f20
	ld a,(hl)			;7f21
	push hl			;7f22
	push af			;7f23
	ld a,e			;7f24
	ld (0d007h),a		;7f25   ; 0xD007 es el muelle
	pop af			;7f28
	dec a			;7f29   ; 1?
	jp nz,L_7FBB		;7f2a   ; ya disparado
	push hl			;7f2d
	inc hl			;7f2e
	ld e,(hl)			;7f2f
	pop hl			;7f30
	push hl			;7f31
	call baja		;7f32   ; cae si no tiene suelo
	pop de			;7f35
	ld hl,00001h		;7f36   ; +0x01 Y
	add hl,de			;7f39
	ld a,(hl)			;7f3a
	sub 008h		;7f3b
	ld (hl),a			;7f3d
	ld l,e			;7f3e
	ld h,d			;7f3f
	push de			;7f40   ; se guarda el segundo parametro
	call cogida		;7f41   ; lo pisa alguien?
	pop hl			;7f44
	push hl			;7f45
	or a			;7f46   ; 0?
	jp z,L_7F86		;7f47
	ld a,002h		;7f4a   ; 2: disparado
	ld (hl),a			;7f4c
	ld hl,(0cefah)		;7f4d   ; 0xCEFA el corredor tocado
	ex de,hl			;7f50
	ld hl,0000ah		;7f51   ; +0x0A estado
	add hl,de			;7f54
	ld (hl),00ch		;7f55   ; estado = despedido
	ld hl,00010h		;7f57   ; +0x10 cuenta del estado
	add hl,de			;7f5a
	ld (hl),000h		;7f5b   ; cuenta del estado = 0x00
	ld hl,(0cd04h)		;7f5d   ; es el primero?
	ld a,e			;7f60   ; son la misma ficha?
	cp l			;7f61
	jp nz,L_7F67		;7f62
	ld a,d			;7f65
	cp h			;7f66
L_7F67:
	jp nz,L_7F70		;7f67
	ld hl,0ffffh		;7f6a   ; atras
	jp L_7F73		;7f6d
L_7F70:
	ld hl,00001h		;7f70   ; adelante
L_7F73:
	ld a,l			;7f73
	ld hl,0000eh		;7f74   ; +0x0E hacia donde mira
	add hl,de			;7f77
	ld (hl),a			;7f78   ; a hacia donde mira
	ld hl,(0cf88h)		;7f79   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;7f7c
	or 002h		;7f7d   ; sonido: despedido
	ld l,a			;7f7f
	ld (0cf88h),hl		;7f80   ; 0xCF88 sonidos pedidos, un bit cada uno
	jp L_7FB2		;7f83
L_7F86:
	ld a,(0cdf3h)		;7f86   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	cp 003h		;7f89   ; a punto de saltar
	jp nc,L_7FB2		;7f8b   ; la pelota la lleva alguien
	ld c,l			;7f8e
	ld b,h			;7f8f
	ld hl,00001h		;7f90   ; +0x01 Y
	add hl,bc			;7f93
	ld e,(hl)			;7f94
	ld hl,00017h		;7f95   ; +0x17 X
	add hl,bc			;7f98
	ld a,(hl)			;7f99   ; la palabra a la que apunta
	inc hl			;7f9a
	ld h,(hl)			;7f9b
	ld l,a			;7f9c
	push bc			;7f9d
	call toca_pelota		;7f9e   ; la pelota tambien salta
	pop bc			;7fa1
	or a			;7fa2   ; 0?
	jp z,L_7FB2		;7fa3
	ld a,002h		;7fa6
	ld (bc),a			;7fa8
	ld a,003h		;7fa9   ; 3: salta
	ld (0cdf3h),a		;7fab   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	xor a			;7fae
	ld (0cdf7h),a		;7faf   ; 0xCDF7 la pelota: cuenta
L_7FB2:
	pop hl			;7fb2
	inc hl			;7fb3
	ld a,(hl)			;7fb4
	add a,008h		;7fb5
	ld (hl),a			;7fb7
	jp L_7FD4		;7fb8
L_7FBB:
	inc e			;7fbb   ; e es 0?
	dec e			;7fbc
	jp z,L_7FC6		;7fbd
	ld hl,0001eh		;7fc0   ; el muelle tarda 30 pasos en volver
	jp L_7FC9		;7fc3
L_7FC6:
	ld hl,00006h		;7fc6   ; el ladrillo, 6
L_7FC9:
	ld a,l			;7fc9
	cp c			;7fca
	jp nc,L_7FD4		;7fcb
	ld a,001h		;7fce
	ld hl,(0d005h)		;7fd0   ; 0xD005 cosa
	ld (hl),a			;7fd3
L_7FD4:
	pop hl			;7fd4
	ld a,(0d007h)		;7fd5   ; 0xD007 es el muelle
	add a,a			;7fd8   ; por 2
	add a,(hl)			;7fd9
	dec a			;7fda
	ld l,a			;7fdb   ; A, a 16 bits
	ld h,000h		;7fdc
	add hl,hl			;7fde   ; por 2: la tabla es de palabras
	ld bc,07f06h		;7fdf   ; muelle_t: Ladrillo falso, entero y hundido
	add hl,bc			;7fe2
	ld a,(hl)			;7fe3   ; la palabra a la que apunta
	inc hl			;7fe4
	ld h,(hl)			;7fe5
	ld l,a			;7fe6
	ld (0cefdh),hl		;7fe7   ; 0xCEFD dibujo de la cosa
	ret			;7fea

; ----------------------------------------------------------------------
; DATOS rueda_t: La pelota rodando: cinco dibujos
;   0x7feb..0x7ff5  (10 bytes)
DATA_rueda_t:
	defw 0b570h,0b5c0h,0c7cah,0b610h,0c76ah	; 7feb

; ----------------------------------------------------------------------
; DATOS vuelta_t: Y dando vueltas en el aire: cuatro
;   0x7ff5..0x7ffd  (8 bytes)
DATA_vuelta_t:
	defw 0b570h,0b5c0h,0b570h,0c76ah	; 7ff5

; ======================================================================
; CODIGO 0x7ffd..0x8000  (3 bytes)
; ======================================================================


pelota:		; Cosa 0x14: la pelota. Sus cinco estados siguen en el banco 2
	push hl			;7ffd
	ld l,e			;7ffe
	pop de			;7fff

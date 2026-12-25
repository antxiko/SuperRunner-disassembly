; ==========================================================================
; Super Runner - Pony Canyon - MSX2 - MegaROM de 128 KB (ASCII 8 KB) - banco 02
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ======================================================================
; CODIGO 0x8000..0x900f  (4111 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PELOTA =====
; ----------------------------------------------------------------------
pelota_2:		; Sigue el banco 1: segun el estado, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 la lleva un enemigo
	ld a,(de)			;8000
	cp 001h		;8001   ; es 1?
	jp z,pelota_bota		;8003   ; pelota_bota: Estado 1
	cp 002h		;8006   ; es 2?
	jp z,pelota_cae		;8008   ; pelota_cae: Estado 2
	cp 003h		;800b   ; es 3?
	jp z,pelota_salta		;800d   ; pelota_salta: Estado 3
	cp 004h		;8010   ; es 4?
	jp z,pelota_llevada		;8012   ; pelota_llevada: Estado 4
	cp 005h		;8015   ; es 5?
	jp z,pelota_robada		;8017   ; pelota_robada: Estado 5
	ret			;801a
pelota_bota:		; Estado 1: rueda a la izquierda, un punto por paso
	push de			;801b   ; se guarda el segundo parametro
	ld a,l			;801c
	rrca			;801d   ; entre 4
	rrca			;801e
	and 03fh		;801f
	ld b,005h		;8021   ; cinco dibujos
	call divide_a		;8023   ; divide_a: A entre B
	ld l,b			;8026
	ld h,000h		;8027
	add hl,hl			;8029   ; por 2: la tabla es de palabras
	ld bc,07febh		;802a   ; rueda_t: La pelota rodando
	add hl,bc			;802d
	ld a,(hl)			;802e   ; la palabra a la que apunta
	inc hl			;802f
	ld h,(hl)			;8030
	ld l,a			;8031
	ld (0cefdh),hl		;8032   ; 0xCEFD dibujo de la cosa
	pop hl			;8035
	push hl			;8036
	inc hl			;8037
	ld e,(hl)			;8038
	pop hl			;8039
	push hl			;803a
	call 07918h		;803b   ; b01 baja: La cosa cae 4 puntos si no hay nada debajo
	pop hl			;803e
	or a			;803f
	ret nz			;8040
	ld de,0ffffh		;8041   ; un punto a la izquierda
	call 07971h		;8044   ; y resbala un punto
	ret			;8047
pelota_cae:		; Estado 2: cae a un lado
	push de			;8048   ; se guarda el segundo parametro
	ld a,l			;8049
	rrca			;804a   ; entre 4
	rrca			;804b
	and 03fh		;804c
	and 003h		;804e
	ld e,l			;8050
	ld l,a			;8051   ; A, a 16 bits
	ld h,000h		;8052
	add hl,hl			;8054   ; por 2: la tabla es de palabras
	ld bc,07ff5h		;8055   ; vuelta_t: Y dando vueltas en el aire
	add hl,bc			;8058
	ld a,(hl)			;8059   ; la palabra a la que apunta
	inc hl			;805a
	ld h,(hl)			;805b
	ld l,a			;805c
	ld (0cefdh),hl		;805d   ; 0xCEFD dibujo de la cosa
	pop hl			;8060
	call 07da4h		;8061   ; a un lado, y a botar cuando se pare
	ret			;8064
pelota_salta:		; Estado 3: 16 pasos hacia arriba y 16 hacia abajo, siempre hacia la izquierda
	ex de,hl			;8065
	ld (0d008h),hl		;8066   ; 0xD008 cosa
	ex de,hl			;8069
	push hl			;806a
	push de			;806b   ; se guarda el segundo parametro
	ld a,l			;806c
	rrca			;806d   ; entre 4
	rrca			;806e
	and 03fh		;806f
	and 003h		;8071
	ld e,l			;8073
	ld l,a			;8074   ; A, a 16 bits
	ld h,000h		;8075
	add hl,hl			;8077   ; por 2: la tabla es de palabras
	ld bc,07ff5h		;8078   ; vuelta_t: Y dando vueltas en el aire
	add hl,bc			;807b
	ld a,(hl)			;807c   ; la palabra a la que apunta
	inc hl			;807d
	ld h,(hl)			;807e
	ld l,a			;807f
	ld (0cefdh),hl		;8080   ; 0xCEFD dibujo de la cosa
	ld a,e			;8083
	cp 010h		;8084   ; menos de 16?
	jp nc,L_808F		;8086   ; los 16 primeros
	ld hl,0fff7h		;8089   ; sube 9
	jp L_8092		;808c
L_808F:
	ld hl,00009h		;808f   ; baja 9
L_8092:
	push hl			;8092
	ld hl,(0d008h)		;8093   ; 0xD008 cosa
	ex de,hl			;8096
	ld l,e			;8097
	ld h,d			;8098
	pop de			;8099
	call 07a15h		;809a   ; b01 sube_baja: La cosa sube o baja E puntos si cabe
	pop hl			;809d
	pop de			;809e
	or a			;809f   ; 0?
	jp nz,L_80AD		;80a0   ; ha topado arriba o abajo
	ld a,e			;80a3
	cp 020h		;80a4   ; menos de 32?
	jp c,L_80AD		;80a6   ; 32 pasos
	ld a,001h		;80a9   ; 1: a botar
	ld (hl),a			;80ab
	ret			;80ac
L_80AD:
	ld de,0fff7h		;80ad   ; 9 atras
	call 07971h		;80b0   ; y nueve a la izquierda
	ret			;80b3
pelota_llevada:		; Estado 4: va con el corredor (b00:52AB)
	ld hl,0b570h		;80b4   ; pelota_1: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;80b7   ; 0xCEFD dibujo de la cosa
	ret			;80ba
pelota_robada:		; Estado 5: va con el enemigo
	ld hl,0b570h		;80bb   ; pelota_1: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;80be   ; 0xCEFD dibujo de la cosa
	ld hl,0001bh		;80c1   ; +0x1B quien la ha tirado
	add hl,de			;80c4
	ld c,(hl)			;80c5   ; la palabra a la que apunta
	inc hl			;80c6
	ld b,(hl)			;80c7
	ld a,(bc)			;80c8
	cp 009h		;80c9   ; si el enemigo ya no la lleva, a botar
	jp z,L_80D2		;80cb
	ld a,001h		;80ce   ; 1: a botar
	ld (de),a			;80d0
	ret			;80d1
L_80D2:
	ld hl,00001h		;80d2   ; +0x01 Y
	add hl,bc			;80d5
	ld a,(hl)			;80d6
	add a,004h		;80d7
	ld hl,00001h		;80d9   ; +0x01 Y
	add hl,de			;80dc
	ld (hl),a			;80dd   ; en las manos del enemigo
	ld hl,00017h		;80de   ; +0x17 X
	add hl,bc			;80e1
	ld c,(hl)			;80e2   ; la palabra a la que apunta
	inc hl			;80e3
	ld b,(hl)			;80e4
	ld hl,00017h		;80e5   ; +0x17 X
	add hl,de			;80e8
	ld (hl),c			;80e9   ; y en su X
	inc hl			;80ea
	ld (hl),b			;80eb
	ret			;80ec

; ----------------------------------------------------------------------
; ===== LOS OBJETOS =====
; ----------------------------------------------------------------------
blanca:		; Cosa 0x17: pelota blanca. En el suelo, da diez; lanzada, 12 puntos por paso
	ld a,(hl)			;80ed
	dec a			;80ee   ; 1?
	jp nz,L_810A		;80ef
	push hl			;80f2
	call 07dc9h		;80f3   ; b01 cae_y_cogida: Cae, y mira si la cogen
	pop hl			;80f6
	or a			;80f7   ; 0?
	jp z,L_81AA		;80f8   ; sigue ahi
	ld a,00eh		;80fb   ; cogida
	ld (hl),a			;80fd
	ld hl,(0cefah)		;80fe   ; 0xCEFA el corredor tocado
	ld bc,00018h		;8101   ; +0x18 pelotas blancas
	add hl,bc			;8104
	ld (hl),00ah		;8105   ; diez tiros
	jp L_81AA		;8107
L_810A:
	ld (0d00ah),hl		;810a   ; 0xD00A cosa
	inc hl			;810d   ; dos bytes mas alla
	inc hl			;810e
	ld a,(hl)			;810f
	dec a			;8110   ; 1?
	jp nz,L_811A		;8111
	ld hl,0fff4h		;8114   ; a la izquierda
	jp L_811D		;8117
L_811A:
	ld hl,0000ch		;811a   ; a la derecha
L_811D:
	push de			;811d   ; se guarda el segundo parametro
	ex de,hl			;811e
	ld hl,(0d00ah)		;811f   ; 0xD00A cosa
	push hl			;8122
	call 07af0h		;8123   ; avanza
	pop hl			;8126
	pop de			;8127
	or a			;8128   ; 0?
	jp z,L_81AA		;8129   ; se ha salido
	push de			;812c   ; se guarda el segundo parametro
	push hl			;812d
	inc hl			;812e
	ld e,(hl)			;812f
	ld hl,0d00eh		;8130   ; 0xD00E Y
	ld (hl),e			;8133
	pop hl			;8134
	ld bc,00017h		;8135   ; +0x17 X
	add hl,bc			;8138
	ld a,(hl)			;8139   ; la palabra a la que apunta
	inc hl			;813a
	ld h,(hl)			;813b
	ld l,a			;813c
	ld (0d00ch),hl		;813d   ; 0xD00C X
	ld a,(0cf15h)		;8140   ; 0xCF15 a que corredor le toca
	inc a			;8143
	ld c,a			;8144
	call 07887h		;8145   ; mata lo que toca
	pop de			;8148
	inc e			;8149   ; e es 0?
	dec e			;814a
	jp z,L_8183		;814b   ; aun esta saliendo
	ld hl,(0d00ah)		;814e   ; el corredor al que da
	push hl			;8151
	call 07d32h		;8152   ; b01 golpea: Igual, pero con los que tienen poder no pasa nada
	pop hl			;8155
	or a			;8156   ; 0?
	jp z,L_8183		;8157   ; no ha dado a nadie
	push hl			;815a
	ld hl,(0cefah)		;815b   ; 0xCEFA el corredor tocado
	ld bc,0000ah		;815e   ; +0x0A estado
	add hl,bc			;8161
	ld (hl),00bh		;8162   ; golpeado
	pop hl			;8164
	push hl			;8165
	inc hl			;8166   ; dos bytes mas alla
	inc hl			;8167
	xor a			;8168   ; mirando al que ha tirado
	sub (hl)			;8169   ; cambia de signo
	ld hl,(0cefah)		;816a   ; 0xCEFA el corredor tocado
	ld bc,0000eh		;816d   ; +0x0E hacia donde mira
	add hl,bc			;8170
	ld (hl),a			;8171   ; a hacia donde mira
	ld a,00ch		;8172   ; se acabo la pelota
	pop hl			;8174
	ld (hl),a			;8175
	ld hl,(0cf88h)		;8176   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;8179
	or 001h		;817a   ; sonido: golpe
	ld l,a			;817c
	ld (0cf88h),hl		;817d   ; 0xCF88 sonidos pedidos, un bit cada uno
	jp L_81AA		;8180
L_8183:
	ld a,(0d00eh)		;8183   ; 0xD00E Y
	add a,008h		;8186
	rrca			;8188   ; entre 16
	rrca			;8189
	rrca			;818a
	rrca			;818b
	and 00fh		;818c
	ld e,a			;818e
	ld hl,(0d00ch)		;818f   ; 0xD00C X
	ld b,004h		;8192   ; 4 veces entre dos
	call entre_hl		;8194   ; entre_hl: HL dividido por dos, B veces
	call 05bbch		;8197   ; el bloque se rompe
	dec a			;819a   ; 1?
	jp z,L_81AA		;819b   ; no lo habia
	ld a,00ch		;819e   ; explota
	ld hl,(0d00ah)		;81a0   ; 0xD00A cosa
	ld (hl),a			;81a3
	inc hl			;81a4   ; dos bytes mas alla
	inc hl			;81a5
	inc hl			;81a6   ; dos bytes mas alla
	inc hl			;81a7
	ld (hl),0ffh		;81a8
L_81AA:
	ld hl,0af80h		;81aa   ; blanca: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;81ad   ; 0xCEFD dibujo de la cosa
	ret			;81b0
en_el_suelo:		; Estados 1 a 3 de los objetos que van a por el primero (0x18 a 0x1C): quien lo coge
	ex de,hl			;81b1
	ld a,(de)			;81b2
	dec a			;81b3   ; 1?
	jp nz,L_81F4		;81b4
	ld l,e			;81b7
	ld h,d			;81b8
	push de			;81b9   ; se guarda el segundo parametro
	call 07dc9h		;81ba   ; b01 cae_y_cogida: Cae, y mira si la cogen
	pop bc			;81bd
	or a			;81be
	ret z			;81bf   ; sigue ahi
	ld hl,(0cefah)		;81c0   ; 0xCEFA el corredor tocado
	ex de,hl			;81c3
	ld hl,00019h		;81c4   ; +0x19 el corredor que la ha sacado
	add hl,bc			;81c7
	ld (hl),e			;81c8   ; a el corredor que la ha sacado
	inc hl			;81c9
	ld (hl),d			;81ca
	ld hl,(0cd04h)		;81cb   ; lo ha cogido el que va el primero
	ld a,e			;81ce   ; son la misma ficha?
	cp l			;81cf
	jp nz,L_81D5		;81d0
	ld a,d			;81d3
	cp h			;81d4
L_81D5:
	jp nz,L_81E6		;81d5
	ld a,004h		;81d8   ; 4: le cae a el
	ld (bc),a			;81da
	ld hl,(0cf88h)		;81db   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,h			;81de
	or 010h		;81df   ; sonido: al primero le ha caido
	ld h,a			;81e1
	ld (0cf88h),hl		;81e2   ; 0xCF88 sonidos pedidos, un bit cada uno
	ret			;81e5
L_81E6:
	ld a,002h		;81e6   ; 2: sale volando hacia el primero
	ld (bc),a			;81e8
	ld hl,(0cf88h)		;81e9   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,h			;81ec
	or 008h		;81ed   ; sonido: objeto que sale volando
	ld h,a			;81ef
	ld (0cf88h),hl		;81f0   ; 0xCF88 sonidos pedidos, un bit cada uno
	ret			;81f3
L_81F4:
	ld a,(de)			;81f4
	cp 002h		;81f5   ; es 2?
	jp nz,L_825A		;81f7
	ld hl,00019h		;81fa   ; quien lo ha cogido
	add hl,de			;81fd
	ld a,(hl)			;81fe   ; la palabra a la que apunta
	inc hl			;81ff
	ld h,(hl)			;8200
	ld l,a			;8201
	inc hl			;8202   ; dos bytes mas alla
	inc hl			;8203
	ld c,(hl)			;8204   ; la palabra a la que apunta
	inc hl			;8205
	ld b,(hl)			;8206
	inc b			;8207   ; 256 puntos mas alla de su ventana
	ld hl,(0cd04h)		;8208   ; 0xCD04 el que va el primero
	inc hl			;820b   ; dos bytes mas alla
	inc hl			;820c
	ld a,c			;820d   ; compara dos numeros de 16 bits
	sub (hl)			;820e
	inc hl			;820f
	ld a,b			;8210
	sbc a,(hl)			;8211
	jp c,L_8219		;8212   ; aun va por delante
	ld a,003h		;8215   ; 3: ya aparece en la ventana del primero
	ld (de),a			;8217
	ret			;8218
L_8219:
	ld hl,00017h		;8219   ; +0x17 X
	add hl,de			;821c
	ld a,(hl)			;821d
	sub c			;821e
	inc hl			;821f
	ld a,(hl)			;8220
	sbc a,b			;8221
	jp c,L_8255		;8222
	ld a,003h		;8225
	ld (de),a			;8227
	ld hl,(0cd04h)		;8228   ; 0xCD04 el que va el primero
	inc hl			;822b   ; dos bytes mas alla
	inc hl			;822c
	ld c,(hl)			;822d   ; la palabra a la que apunta
	inc hl			;822e
	ld b,(hl)			;822f
	ld hl,00017h		;8230   ; +0x17 X
	add hl,de			;8233
	ld (hl),c			;8234   ; aparece en el borde de la ventana
	inc hl			;8235
	ld (hl),b			;8236
	ld a,(0cefch)		;8237   ; 0xCEFC tipo de la cosa
	cp 01ah		;823a   ; platano y bulto se posan en el suelo
	ret c			;823c   ; los demas, por el aire
	ld hl,00017h		;823d   ; +0x17 X
	add hl,de			;8240
	ld a,(hl)			;8241   ; la palabra a la que apunta
	inc hl			;8242
	ld h,(hl)			;8243
	ld l,a			;8244
	ld b,004h		;8245   ; 4 veces entre dos
	call entre_hl		;8247   ; entre_hl: HL dividido por dos, B veces
	push de			;824a   ; se guarda el segundo parametro
	call suelo_de		;824b   ; suelo_de: La Y de la primera casilla libre de la columna HL, de abajo arriba
	pop bc			;824e
	ld hl,00001h		;824f   ; +0x01 Y
	add hl,bc			;8252
	ld (hl),a			;8253   ; y ahi se queda
	ret			;8254
L_8255:
	ex de,hl			;8255
	call hacia_el_primero		;8256   ; hacia_el_primero: 8 puntos adelante, y 4 arriba o abajo buscandolo
	ret			;8259
L_825A:
	ld a,(0cefch)		;825a   ; 0xCEFC tipo de la cosa
	push de			;825d   ; se guarda el segundo parametro
	cp 01ah		;825e   ; menos de 26?
	jp nc,L_826A		;8260
	ex de,hl			;8263
	call hacia_el_primero		;8264   ; hacia_el_primero: 8 puntos adelante, y 4 arriba o abajo buscandolo
	jp L_827D		;8267
L_826A:
	ld l,e			;826a
	ld h,d			;826b
	push de			;826c   ; se guarda el segundo parametro
	ld e,004h		;826d   ; 4 puntos
	call 07a15h		;826f   ; cae
	pop hl			;8272
	or a			;8273   ; 0?
	jp nz,L_827D		;8274
	ld de,00008h		;8277   ; 0x0008 puntos
	call 07971h		;827a   ; y avanza ocho
L_827D:
	ld hl,(0cd04h)		;827d   ; 0xCD04 el que va el primero
	ld c,(hl)			;8280   ; la palabra a la que apunta
	inc hl			;8281
	ld b,(hl)			;8282
	pop de			;8283
	ld hl,00017h		;8284   ; +0x17 X
	add hl,de			;8287
	ld a,c			;8288   ; compara dos numeros de 16 bits
	sub (hl)			;8289
	inc hl			;828a
	ld a,b			;828b
	sbc a,(hl)			;828c
	ret nc			;828d   ; aun no ha llegado
	ld a,004h		;828e
	ld (de),a			;8290   ; 4: le ha alcanzado
	ld hl,00004h		;8291   ; +0x04 cuenta
	add hl,de			;8294
	ld (hl),0ffh		;8295   ; cuenta = 0xFF
	ld hl,(0cd04h)		;8297   ; 0xCD04 el que va el primero
	push hl			;829a
	ld hl,00019h		;829b   ; +0x19 el corredor que la ha sacado
	add hl,de			;829e
	pop de			;829f
	ld (hl),e			;82a0   ; a el corredor que la ha sacado
	inc hl			;82a1
	ld (hl),d			;82a2
	ret			;82a3
hacia_el_primero:		; 8 puntos adelante, y 4 arriba o abajo buscandolo
	push hl			;82a4
	inc hl			;82a5
	ld a,(hl)			;82a6
	ld hl,(0cd04h)		;82a7   ; 0xCD04 el que va el primero
	ld bc,00008h		;82aa   ; +0x08 Y
	add hl,bc			;82ad
	sub (hl)			;82ae   ; menos Y
	cp 014h		;82af   ; misma altura, mas o menos
	jp nc,L_82BA		;82b1
	ld hl,00000h		;82b4
	jp L_82C8		;82b7
L_82BA:
	and 080h		;82ba   ; el signo
	jp z,L_82C5		;82bc
	ld hl,00004h		;82bf   ; si se cumple, 0x0004
	jp L_82C8		;82c2
L_82C5:
	ld hl,0fffch		;82c5   ; si no, 0xfffc
L_82C8:
	ld c,l			;82c8
	pop hl			;82c9
	ld de,00008h		;82ca   ; 0x0008 a lo ancho
	call 07ab9h		;82cd   ; ocho adelante
	ret			;82d0
suelo_de:		; La Y de la primera casilla libre de la columna HL, de abajo arriba
	ld e,00fh		;82d1
L_82D3:
	dec e			;82d3
	push hl			;82d4
	push de			;82d5   ; se guarda el segundo parametro
	call 05bd1h		;82d6   ; libre: 1 si en la casilla
	pop de			;82d9
	pop hl			;82da
	or a			;82db   ; 0?
	jp z,L_82D3		;82dc   ; hasta que haya una casilla libre
	ld a,e			;82df
	add a,a			;82e0   ; por 16
	add a,a			;82e1
	add a,a			;82e2
	add a,a			;82e3
	ret			;82e4
cohete:		; Cosa 0x18: va a por el primero y explota
	ld c,l			;82e5
	ld b,h			;82e6
	ld l,c			;82e7
	ld h,b			;82e8
	ld (0d00fh),hl		;82e9   ; 0xD00F cosa
	ld a,e			;82ec
	and 004h		;82ed   ; la llama, cada cuatro pasos
	jp z,L_82F8		;82ef
	ld hl,0b6b0h		;82f2   ; cohete_1: Dibujo, colores por linea y contorno
	jp L_82FB		;82f5
L_82F8:
	ld hl,0b700h		;82f8   ; cohete_2: Dibujo, colores por linea y contorno
L_82FB:
	ld (0cefdh),hl		;82fb   ; 0xCEFD dibujo de la cosa
	ld hl,00001h		;82fe   ; +0x01 Y
	add hl,bc			;8301
	ld e,(hl)			;8302
	ld hl,00017h		;8303   ; +0x17 X
	add hl,bc			;8306
	ld a,(hl)			;8307   ; la palabra a la que apunta
	inc hl			;8308
	ld h,(hl)			;8309
	ld l,a			;830a
	call 07c18h		;830b   ; b01 toca_a_alguien: Igual, aunque este caido
	or a			;830e   ; 0?
	jp z,L_832A		;830f
	ld hl,(0cefah)		;8312   ; 0xCEFA el corredor tocado
	ex de,hl			;8315
	ld hl,(0cd04h)		;8316   ; 0xCD04 el que va el primero
	ld a,e			;8319   ; son la misma ficha?
	cp l			;831a
	jp nz,L_8320		;831b
	ld a,d			;831e
	cp h			;831f
L_8320:
	jp nz,L_832A		;8320   ; no es el primero
	ld hl,(0d00fh)		;8323   ; 0xD00F cosa
	call explota_cohete		;8326   ; explota
	ret			;8329
L_832A:
	ld hl,(0d00fh)		;832a   ; 0xD00F cosa
	ld a,(hl)			;832d
	cp 004h		;832e   ; es 4?
	jp nz,L_8337		;8330   ; 4: ha fallado
	ld a,001h		;8333
	ld (hl),a			;8335
	ret			;8336
L_8337:
	call en_el_suelo		;8337   ; en el suelo o volando
	ret			;833a
explota_cohete:		; Tumba al primero (menos 3) y rompe nueve bloques a la redonda
	ld (0d011h),hl		;833b   ; 0xD011 cosa
	push hl			;833e
	ld hl,(0cf88h)		;833f   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,h			;8342
	or 020h		;8343   ; sonido: cohete
	ld h,a			;8345
	ld (0cf88h),hl		;8346   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld hl,(0cefah)		;8349   ; 0xCEFA el corredor tocado
	ex de,hl			;834c
	ld hl,00014h		;834d   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;8350
	ld a,(hl)			;8351
	cp 002h		;8352   ; el que lleva leche o frasco azul aguanta
	jp nc,L_8378		;8354   ; aguanta la explosion
	ld hl,0000ah		;8357   ; +0x0A estado
	add hl,de			;835a
	ld (hl),00ch		;835b   ; estado = despedido
	ld hl,00010h		;835d   ; +0x10 cuenta del estado
	add hl,de			;8360
	ld (hl),000h		;8361   ; cuenta del estado = 0x00
	ld hl,0000eh		;8363   ; +0x0E hacia donde mira
	add hl,de			;8366
	ld (hl),0ffh		;8367   ; hacia atras
	ld a,0fdh		;8369   ; tres menos
	call 05472h		;836b   ; energia: Suma A
	ld hl,(0cf88h)		;836e   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;8371
	or 002h		;8372   ; sonido: despedido
	ld l,a			;8374
	ld (0cf88h),hl		;8375   ; 0xCF88 sonidos pedidos, un bit cada uno
L_8378:
	pop hl			;8378
	push hl			;8379
	ld bc,00017h		;837a   ; +0x17 X
	add hl,bc			;837d
	ld c,(hl)			;837e   ; la palabra a la que apunta
	inc hl			;837f
	ld b,(hl)			;8380
	ld hl,0fff0h		;8381
	add hl,bc			;8384
	ld (0d013h),hl		;8385   ; 0xD013 X
	ld a,003h		;8388   ; tres columnas
L_838A:
	push af			;838a
	ld a,003h		;838b   ; de tres casillas
	push hl			;838d
	push af			;838e   ; la fila
	ld hl,(0d011h)		;838f   ; 0xD011 cosa
	inc hl			;8392
	ld a,(hl)			;8393
	sub 020h		;8394
	ld (0d015h),a		;8396   ; 0xD015 Y
	pop af			;8399
L_839A:
	push af			;839a
	ld a,(0d015h)		;839b   ; 0xD015 Y
	add a,010h		;839e
	ld (0d015h),a		;83a0   ; 0xD015 Y
	ld e,a			;83a3
	push af			;83a4
	ld hl,(0d013h)		;83a5   ; 0xD013 X
	ld c,000h		;83a8
	ld (0d013h),hl		;83aa   ; 0xD013 X
	call 07887h		;83ad   ; los enemigos de alrededor
	pop af			;83b0
	rrca			;83b1   ; entre 16
	rrca			;83b2
	rrca			;83b3
	rrca			;83b4
	and 00fh		;83b5
	ld e,a			;83b7
	ld hl,(0d013h)		;83b8   ; 0xD013 X
	ld b,004h		;83bb   ; 4 veces entre dos
	call entre_hl		;83bd   ; entre_hl: HL dividido por dos, B veces
	ld c,002h		;83c0   ; 0x02: 1 cae, 2 roto, 0x81 empujado
	call suelta		;83c2   ; y los bloques
	pop af			;83c5
	dec a			;83c6   ; 1?
	jp nz,L_839A		;83c7
	pop hl			;83ca
	ld bc,00010h		;83cb   ; +0x10 vista de la ventana 2
	add hl,bc			;83ce
	ld (0d013h),hl		;83cf   ; 0xD013 X
	pop af			;83d2
	dec a			;83d3   ; 1?
	jp nz,L_838A		;83d4
	ld a,00ch		;83d7   ; y el cohete explota
	pop hl			;83d9
	ld (hl),a			;83da
	inc hl			;83db   ; dos bytes mas alla
	inc hl			;83dc
	inc hl			;83dd   ; dos bytes mas alla
	inc hl			;83de
	ld (hl),0ffh		;83df
	ret			;83e1
aro:		; Cosa 0x19: 150 pasos sobre la cabeza del primero, que no pasa de velocidad 1
	push hl			;83e2
	ld a,e			;83e3
	and 004h		;83e4
	jp z,L_83EF		;83e6
	ld hl,0b750h		;83e9   ; aro_dib: Dibujo, colores por linea y contorno
	jp L_83F2		;83ec
L_83EF:
	ld hl,0c82ah		;83ef   ; si no, 0xc82a
L_83F2:
	ld (0cefdh),hl		;83f2   ; 0xCEFD dibujo de la cosa
	pop hl			;83f5
	ld a,(hl)			;83f6
	cp 004h		;83f7   ; menos de 4?
	jp nc,L_8400		;83f9   ; aun no lo lleva nadie
	call en_el_suelo		;83fc   ; en_el_suelo: Estados 1 a 3 de los objetos que van a por el primero
	ret			;83ff
L_8400:
	ld c,e			;8400
	ld e,096h		;8401   ; 150
	push hl			;8403
	call pegado		;8404   ; pegado: Mientras no pasen E pasos y siga siendo el primero, su velocidad es 1
	pop de			;8407
	or a			;8408
	ret z			;8409   ; se ha acabado
	ld hl,(0cd04h)		;840a   ; 0xCD04 el que va el primero
	ld c,(hl)			;840d   ; la palabra a la que apunta
	inc hl			;840e
	ld b,(hl)			;840f
	ld hl,00017h		;8410   ; +0x17 X
	add hl,de			;8413
	ld (hl),c			;8414   ; a X
	inc hl			;8415
	ld (hl),b			;8416
	ld hl,(0cd04h)		;8417   ; 0xCD04 el que va el primero
	ld bc,00008h		;841a   ; +0x08 Y
	add hl,bc			;841d
	ld a,(hl)			;841e
	sub 008h		;841f   ; 8 puntos mas arriba
	ld hl,00001h		;8421   ; +0x01 Y
	add hl,de			;8424
	ld (hl),a			;8425   ; sobre la cabeza
	ret			;8426
iman:		; Cosa 0x1A: igual, tirando de la espalda del primero
	ld a,(hl)			;8427
	cp 004h		;8428   ; menos de 4?
	jp nc,L_8433		;842a   ; aun no lo lleva nadie
	call en_el_suelo		;842d   ; en_el_suelo: Estados 1 a 3 de los objetos que van a por el primero
	jp L_8461		;8430
L_8433:
	ld c,e			;8433
	ld e,096h		;8434   ; 150
	push hl			;8436
	call pegado		;8437   ; pegado: Mientras no pasen E pasos y siga siendo el primero, su velocidad es 1
	pop hl			;843a
	or a			;843b   ; 0?
	jp z,L_8461		;843c   ; se ha acabado
	push hl			;843f
	ld hl,(0cd04h)		;8440   ; 0xCD04 el que va el primero
	ld c,(hl)			;8443   ; la palabra a la que apunta
	inc hl			;8444
	ld b,(hl)			;8445
	ld hl,0fff4h		;8446   ; doce puntos atras
	add hl,bc			;8449
	ex de,hl			;844a
	pop hl			;844b
	push hl			;844c
	ld bc,00017h		;844d   ; +0x17 X
	add hl,bc			;8450
	ld (hl),e			;8451   ; a X
	inc hl			;8452
	ld (hl),d			;8453
	ld hl,(0cd04h)		;8454   ; 0xCD04 el que va el primero
	ld bc,00008h		;8457   ; +0x08 Y
	add hl,bc			;845a
	ld a,(hl)			;845b
	add a,008h		;845c   ; ocho lineas mas abajo
	pop hl			;845e
	inc hl			;845f
	ld (hl),a			;8460
L_8461:
	ld hl,0b660h		;8461   ; iman_dib: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;8464   ; 0xCEFD dibujo de la cosa
	ret			;8467
platano:		; Cosa 0x1B: el primero que lo pisa resbala
	ld c,e			;8468
	ex de,hl			;8469
	ld hl,0bb10h		;846a   ; platano_1: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;846d   ; 0xCEFD dibujo de la cosa
	ld a,(de)			;8470
	cp 004h		;8471   ; menos de 4?
	jp nc,L_847B		;8473
	ex de,hl			;8476
	call en_el_suelo		;8477   ; en_el_suelo: Estados 1 a 3 de los objetos que van a por el primero
	ret			;847a
L_847B:
	ld a,(de)			;847b
	cp 004h		;847c   ; es 4?
	jp nz,L_84B0		;847e   ; esperando al que lo pise
	ld l,e			;8481
	ld h,d			;8482
	push de			;8483   ; se guarda el segundo parametro
	call 07d32h		;8484   ; b01 golpea: Igual, pero con los que tienen poder no pasa nada
	pop de			;8487
	or a			;8488   ; 0?
	jp z,L_84AC		;8489   ; no lo pisa nadie
	ld a,005h		;848c   ; 5: pisado
	ld (de),a			;848e
	ld hl,(0cefah)		;848f   ; 0xCEFA el corredor tocado
	push hl			;8492
	ld hl,00019h		;8493   ; +0x19 el corredor que la ha sacado
	add hl,de			;8496
	pop de			;8497
	ld (hl),e			;8498   ; a el corredor que la ha sacado
	inc hl			;8499
	ld (hl),d			;849a
	ld hl,0000ah		;849b   ; +0x0A estado
	add hl,de			;849e
	ld (hl),00dh		;849f   ; 0x0D: resbala
	ld hl,(0cf88h)		;84a1   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;84a4
	or 004h		;84a5   ; sonido: resbalon
	ld l,a			;84a7
	ld (0cf88h),hl		;84a8   ; 0xCF88 sonidos pedidos, un bit cada uno
	ret			;84ab
L_84AC:
	ld a,001h		;84ac   ; se queda en el suelo
	ld (de),a			;84ae
	ret			;84af
L_84B0:
	ld a,c			;84b0
	cp 015h		;84b1   ; menos de 21?
	jp c,L_84BC		;84b3   ; 21 pasos pisado
	ld a,00eh		;84b6
	ld (de),a			;84b8
	jp L_84D4		;84b9
L_84BC:
	ld a,c			;84bc
	cp 003h		;84bd   ; menos de 3?
	jp nc,L_84D4		;84bf
	ld hl,00019h		;84c2   ; +0x19 el corredor que la ha sacado
	add hl,de			;84c5
	ld a,(hl)			;84c6   ; la palabra a la que apunta
	inc hl			;84c7
	ld h,(hl)			;84c8
	ld l,a			;84c9
	ld c,(hl)			;84ca   ; la palabra a la que apunta
	inc hl			;84cb
	ld b,(hl)			;84cc
	ld hl,00017h		;84cd   ; +0x17 X
	add hl,de			;84d0
	ld (hl),c			;84d1   ; se va con el
	inc hl			;84d2
	ld (hl),b			;84d3
L_84D4:
	ld hl,0bb60h		;84d4   ; platano_2: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;84d7   ; 0xCEFD dibujo de la cosa
	ret			;84da
bulto:		; Cosa 0x1C: igual que el aro, a los pies
	ld a,e			;84db
	ld (0d016h),a		;84dc   ; 0xD016 cuenta
	push hl			;84df
	ld hl,0ba70h		;84e0   ; bulto_1: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;84e3   ; 0xCEFD dibujo de la cosa
	pop hl			;84e6
	ld a,(hl)			;84e7
	cp 004h		;84e8   ; menos de 4?
	jp nc,L_84F1		;84ea   ; aun no lo lleva nadie
	call en_el_suelo		;84ed   ; en_el_suelo: Estados 1 a 3 de los objetos que van a por el primero
	ret			;84f0
L_84F1:
	ld c,e			;84f1
	ld e,096h		;84f2   ; 150
	push hl			;84f4
	call pegado		;84f5   ; pegado: Mientras no pasen E pasos y siga siendo el primero, su velocidad es 1
	pop de			;84f8
	or a			;84f9
	ret z			;84fa   ; se ha acabado
	ld a,(0d016h)		;84fb   ; 0xD016 cuenta
	and 004h		;84fe
	jp z,L_8509		;8500
	ld hl,0bac0h		;8503   ; bulto_2: Dibujo, colores por linea y contorno
	ld (0cefdh),hl		;8506   ; 0xCEFD dibujo de la cosa
L_8509:
	ld hl,(0cd04h)		;8509   ; 0xCD04 el que va el primero
	ld c,(hl)			;850c   ; la palabra a la que apunta
	inc hl			;850d
	ld b,(hl)			;850e
	ld hl,00017h		;850f   ; +0x17 X
	add hl,de			;8512
	ld (hl),c			;8513   ; a X
	inc hl			;8514
	ld (hl),b			;8515
	ld hl,(0cd04h)		;8516   ; 0xCD04 el que va el primero
	ld bc,00008h		;8519   ; +0x08 Y
	add hl,bc			;851c
	ld a,(hl)			;851d
	add a,010h		;851e   ; a los pies
	ld hl,00001h		;8520   ; +0x01 Y
	add hl,de			;8523
	ld (hl),a			;8524   ; a Y
	ret			;8525
pegado:		; Mientras no pasen E pasos y siga siendo el primero, su velocidad es 1; si no, se borra
	ld a,e			;8526
	ex de,hl			;8527
	cp c			;8528
	jp c,L_8540		;8529   ; se acabo el tiempo
	ld hl,00019h		;852c   ; +0x19 el corredor que la ha sacado
	add hl,de			;852f
	ld c,(hl)			;8530   ; la palabra a la que apunta
	inc hl			;8531
	ld b,(hl)			;8532
	ld hl,(0cd04h)		;8533   ; 0xCD04 el que va el primero
	ld a,c			;8536   ; son la misma ficha?
	cp l			;8537
	jp nz,L_853D		;8538
	ld a,b			;853b
	cp h			;853c
L_853D:
	jp z,L_8545		;853d   ; ya no es el primero: se libra
L_8540:
	ld a,00eh		;8540
	ld (de),a			;8542
	xor a			;8543   ; devuelve 0
	ret			;8544
L_8545:
	ld hl,(0cd04h)		;8545   ; 0xCD04 el que va el primero
	ex de,hl			;8548
	ld hl,00011h		;8549   ; +0x11 velocidad
	add hl,de			;854c
	ld a,(hl)			;854d
	or a			;854e   ; 0?
	jp z,L_8558		;854f
	ld hl,00011h		;8552   ; +0x11 velocidad
	add hl,de			;8555
	ld (hl),001h		;8556   ; no pasa de 1
L_8558:
	ld a,001h		;8558   ; devuelve 0x1
	ret			;855a

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS =====
; ----------------------------------------------------------------------
saltarin:		; Cosa 2: anda, bota con la tabla del salto y da la vuelta al chocar
	ld (0d017h),hl		;855b   ; 0xD017 cosa
	push hl			;855e
	ld bc,00009h		;855f   ; +0x09 cuenta propia
	add hl,bc			;8562
	inc (hl)			;8563   ; uno mas: cuenta propia
	ld a,(hl)			;8564
	dec a			;8565
	pop hl			;8566
	push de			;8567   ; se guarda el segundo parametro
	push hl			;8568
	cp 008h		;8569   ; menos de 8?
	jp c,L_85E9		;856b   ; ocho pasos parado
	push af			;856e
	push hl			;856f
	cp 018h		;8570   ; 24 pasos de salto
	jp nc,L_8588		;8572
	sub 008h		;8575
	ld l,a			;8577   ; A, a 16 bits
	ld h,000h		;8578
	ld bc,06189h		;857a   ; salto_t: El salto
	add hl,bc			;857d
	ld e,(hl)			;857e
	ld hl,(0d017h)		;857f   ; 0xD017 cosa
	call 07a15h		;8582   ; sube y baja con la tabla
	jp L_859A		;8585
L_8588:
	ld e,008h		;8588   ; 8 puntos
	call 07a15h		;858a   ; y luego cae
	or a			;858d   ; 0?
	jp nz,L_859A		;858e
	ld hl,(0d017h)		;8591   ; 0xD017 cosa
	ld bc,00009h		;8594   ; +0x09 cuenta propia
	add hl,bc			;8597
	ld (hl),000h		;8598   ; en el suelo: a esperar otra vez
L_859A:
	pop hl			;859a
	ld (0d017h),hl		;859b   ; 0xD017 cosa
	inc hl			;859e   ; dos bytes mas alla
	inc hl			;859f
	push af			;85a0
	ld a,(hl)			;85a1
	dec a			;85a2   ; 1?
	jp nz,L_85AC		;85a3
	ld hl,00001h		;85a6   ; si se cumple, 0x0001
	jp L_85AF		;85a9
L_85AC:
	ld hl,0ffffh		;85ac   ; si no, 0xffff
L_85AF:
	ex de,hl			;85af
	ld hl,(0d017h)		;85b0   ; 0xD017 cosa
	call 07971h		;85b3   ; tres puntos
	pop hl			;85b6
	ld l,h			;85b7
	or a			;85b8   ; 0?
	jp nz,L_85D0		;85b9
	inc l			;85bc   ; L es 0?
	dec l			;85bd
	jp nz,L_85D0		;85be   ; en el aire no se da la vuelta
	ld hl,(0d017h)		;85c1   ; 0xD017 cosa
	ex de,hl			;85c4
	ld hl,00002h		;85c5   ; +0x02 hacia donde va
	add hl,de			;85c8
	xor a			;85c9   ; 0
	sub (hl)			;85ca   ; menos hacia donde va
	ld hl,00002h		;85cb   ; +0x02 hacia donde va
	add hl,de			;85ce
	ld (hl),a			;85cf   ; ha chocado: se da la vuelta
L_85D0:
	pop af			;85d0
	rrca			;85d1   ; el dibujo cambia cada cuatro pasos
	rrca			;85d2
	and 03fh		;85d3
	and 001h		;85d5
	ld l,a			;85d7   ; A, a 16 bits
	ld h,000h		;85d8
	add hl,hl			;85da   ; por 2: la tabla es de palabras
	ld bc,0c2c2h		;85db   ; 0xC2C2 dibujos de la cosa 2
	add hl,bc			;85de
	ld a,(hl)			;85df   ; la palabra a la que apunta
	inc hl			;85e0
	ld h,(hl)			;85e1
	ld l,a			;85e2
	ld (0cefdh),hl		;85e3   ; 0xCEFD dibujo de la cosa
	jp L_85EF		;85e6
L_85E9:
	ld hl,(0c2c6h)		;85e9   ; agachado
	ld (0cefdh),hl		;85ec   ; 0xCEFD dibujo de la cosa
L_85EF:
	pop hl			;85ef
	push hl			;85f0
	call 07cb4h		;85f1   ; a quien toque
	ld a,(0c265h)		;85f4   ; 0xC265 los rodadores disparan
	pop bc			;85f7
	pop de			;85f8
	or a			;85f9
	ret z			;85fa   ; en los decorados que disparan, cada 64 pasos
	ld a,e			;85fb
	and 03fh		;85fc
	cp 008h		;85fe   ; menos de 8?
	ret nc			;8600
	cp 003h		;8601   ; es 3?
	jp nz,L_861B		;8603   ; el tercer paso
	ld hl,00001h		;8606   ; +0x01 Y
	add hl,bc			;8609
	ld l,(hl)			;860a
	push hl			;860b
	ld hl,00017h		;860c   ; +0x17 X
	add hl,bc			;860f
	ld c,(hl)			;8610   ; la palabra a la que apunta
	inc hl			;8611
	ld b,(hl)			;8612
	ld e,002h		;8613   ; estado 0x02
	ld a,004h		;8615   ; cosa 4: el disparo
	call 0755bh		;8617   ; sale de el
	pop bc			;861a
L_861B:
	ld hl,(0c2c8h)		;861b   ; con la boca abierta
	ld (0cefdh),hl		;861e   ; 0xCEFD dibujo de la cosa
	ret			;8621
rodador:		; Cosa 3: rueda a la izquierda 3 puntos por paso y revienta contra lo que encuentra
	push hl			;8622
	ld a,e			;8623
	rrca			;8624   ; entre 4
	rrca			;8625
	and 03fh		;8626
	and 003h		;8628
	ld l,a			;862a   ; A, a 16 bits
	ld h,000h		;862b
	add hl,hl			;862d   ; por 2: la tabla es de palabras
	ld bc,0c2cah		;862e   ; 0xC2CA dibujos de la cosa 3
	add hl,bc			;8631
	ld a,(hl)			;8632   ; la palabra a la que apunta
	inc hl			;8633
	ld h,(hl)			;8634
	ld l,a			;8635
	ld (0cefdh),hl		;8636   ; 0xCEFD dibujo de la cosa
	pop hl			;8639
	ld e,004h		;863a   ; 4 puntos
	push hl			;863c
	call 07a15h		;863d   ; cae si no hay suelo
	pop hl			;8640
	push hl			;8641
	or a			;8642   ; 0?
	jp nz,L_865B		;8643
	ld de,0fffdh		;8646   ; 0xFFFD puntos
	push hl			;8649
	call 07971h		;864a   ; tres a la izquierda
	pop hl			;864d
	or a			;864e   ; 0?
	jp nz,L_865B		;864f
	ld a,00ch		;8652   ; 0x0C: explota
	ld (hl),a			;8654
	inc hl			;8655   ; dos bytes mas alla
	inc hl			;8656
	inc hl			;8657   ; dos bytes mas alla
	inc hl			;8658
	ld (hl),0ffh		;8659
L_865B:
	pop hl			;865b
	call 07cb4h		;865c   ; a quien toque
	ret			;865f
disparo:		; Cosa 4: en linea recta, 3 puntos por paso
	push hl			;8660
	ld a,e			;8661
	rrca			;8662   ; entre 4
	rrca			;8663
	and 03fh		;8664
	and 001h		;8666
	ld l,a			;8668   ; A, a 16 bits
	ld h,000h		;8669
	add hl,hl			;866b   ; por 2: la tabla es de palabras
	ld bc,0c2d2h		;866c   ; 0xC2D2 dibujos de la cosa 4
	add hl,bc			;866f
	ld a,(hl)			;8670   ; la palabra a la que apunta
	inc hl			;8671
	ld h,(hl)			;8672
	ld l,a			;8673
	ld (0cefdh),hl		;8674   ; 0xCEFD dibujo de la cosa
	pop hl			;8677
	ld de,0fffdh		;8678   ; 0xFFFD puntos
	push hl			;867b
	call 07af0h		;867c   ; tres a la izquierda
	pop hl			;867f
	call 07cb4h		;8680   ; b01 ataca: La cosa toca a un corredor
	ret			;8683

; ----------------------------------------------------------------------
; ===== PINTAR LAS COSAS =====
; ----------------------------------------------------------------------
pinta_cosa:		; La cosa HL en las dos ventanas, si se ve
	push hl			;8684
	ld bc,00005h		;8685   ; +0x05 alto, en mitades
	add hl,bc			;8688
	ld a,(hl)			;8689
	ld (0d019h),a		;868a   ; 0xD019 alto
	pop hl			;868d
	push hl			;868e
	ld bc,00007h		;868f   ; +0x07 grupo de patrones
	add hl,bc			;8692
	ld a,(hl)			;8693
	ld (0d01ah),a		;8694   ; 0xD01A grupo de patrones
	ld a,(0c88ah)		;8697   ; 0xC88A banco puesto en 0xA000
	ld (0d021h),a		;869a   ; 0xD021 banco de antes
	ld a,(0cefch)		;869d   ; 0xCEFC tipo de la cosa
	cp 010h		;86a0   ; las comunes, del banco 0x0F
	jp nc,L_86AD		;86a2
	ld a,(0cfd1h)		;86a5   ; 0xCFD1 estado de la cosa
	cp 00ah		;86a8   ; las explosiones tambien
	jp c,L_86B2		;86aa
L_86AD:
	ld a,00fh		;86ad   ; banco 0x0F
	call 041bfh		;86af   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
L_86B2:
	pop de			;86b2
	ld hl,00010h		;86b3   ; +0x10 vista de la ventana 2
	add hl,de			;86b6
	ld (0d01fh),hl		;86b7   ; 0xD01F la otra vista
	ld bc,0fffbh		;86ba
	add hl,bc			;86bd
	ld c,l			;86be
	ld b,h			;86bf
	ld l,e			;86c0
	ld h,d			;86c1
	push de			;86c2   ; se guarda el segundo parametro
	ld de,0ccbah		;86c3   ; ventana 1
	call pinta_en		;86c6   ; la ventana 1
	ld hl,(0d01fh)		;86c9   ; 0xD01F la otra vista
	ld bc,0fffbh		;86cc
	add hl,bc			;86cf
	ld (0d01fh),hl		;86d0   ; 0xD01F la otra vista
	ld bc,00005h		;86d3   ; +0x05 alto, en mitades
	add hl,bc			;86d6
	ld c,l			;86d7
	ld b,h			;86d8
	pop hl			;86d9
	ld de,0ccddh		;86da   ; ventana 2
	call pinta_en		;86dd   ; la ventana 2
	ld a,(0d021h)		;86e0   ; 0xD021 banco de antes
	call 041bfh		;86e3   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ret			;86e6
pinta_en:		; La cosa HL en la ventana del corredor DE; BC, lo apuntado de esa ventana
	ex de,hl			;86e7
	ld (0d024h),hl		;86e8   ; 0xD024 corredor
	ex de,hl			;86eb
	push de			;86ec   ; se guarda el segundo parametro
	ex de,hl			;86ed
	ld l,c			;86ee
	ld h,b			;86ef
	ld (0d026h),hl		;86f0   ; 0xD026 vista
	ld hl,00017h		;86f3   ; +0x17 X
	add hl,de			;86f6
	ld c,(hl)			;86f7   ; la palabra a la que apunta
	inc hl			;86f8
	ld b,(hl)			;86f9
	pop hl			;86fa
	ld a,c			;86fb   ; resta de 16 bits
	sub (hl)			;86fc
	ld c,a			;86fd
	inc hl			;86fe
	ld a,b			;86ff
	sbc a,(hl)			;8700
	ld b,a			;8701
	dec hl			;8702
	push bc			;8703
	ld bc,00016h		;8704   ; +0x16 X en la pantalla
	add hl,bc			;8707
	ld l,(hl)			;8708
	ld h,000h		;8709
	pop bc			;870b
	add hl,bc			;870c   ; la X dentro de la ventana
	ld (0d028h),hl		;870d   ; 0xD028 X en la ventana
	ld a,h			;8710
	cp 001h		;8711   ; fuera de la vista
	jp nc,L_87E6		;8713
	ld hl,00001h		;8716   ; +0x01 Y
	add hl,de			;8719
	ld a,(hl)			;871a
	push de			;871b   ; se guarda el segundo parametro
	ld hl,(0d024h)		;871c   ; 0xD024 corredor
	ld (0d024h),hl		;871f   ; 0xD024 corredor
	ld bc,00009h		;8722   ; +0x09 Y de su ventana
	add hl,bc			;8725
	sub (hl)			;8726   ; menos Y de su ventana
	add a,010h		;8727
	ld (0d02ah),a		;8729   ; 0xD02A Y en la ventana
	call que_mitades		;872c   ; que mitades se ven
	ld (0d02bh),a		;872f   ; 0xD02B mitades que se ven
	pop de			;8732
	ld hl,(0d024h)		;8733   ; 0xD024 corredor
	or a			;8736   ; 0?
	jp z,L_87E6		;8737   ; ninguna
	push hl			;873a
	ex de,hl			;873b
	ld (0d022h),hl		;873c   ; 0xD022 cosa
	ld hl,(0d026h)		;873f   ; 0xD026 vista
	ex de,hl			;8742
	push af			;8743
	ld a,(de)			;8744
	or a			;8745   ; 0?
	jp nz,L_8765		;8746   ; ya tiene sprites
	ld hl,00003h		;8749
	add hl,de			;874c
	push de			;874d   ; se guarda el segundo parametro
	ld a,(0d019h)		;874e   ; 0xD019 alto
	ld e,a			;8751
	call pide_sprites		;8752   ; los pide
	ld a,001h		;8755
	pop de			;8757
	ld (de),a			;8758
	ld hl,00002h		;8759
	add hl,de			;875c
	ld (hl),000h		;875d
	ld hl,00001h		;875f
	add hl,de			;8762
	ld (hl),000h		;8763
L_8765:
	ld l,e			;8765
	ld h,d			;8766
	push de			;8767   ; se guarda el segundo parametro
	call sus_sprites		;8768   ; cuales son
	ld hl,(0d022h)		;876b   ; 0xD022 cosa
	ex de,hl			;876e
	pop hl			;876f
	call carga_dibujo		;8770   ; el dibujo, si ha cambiado
	pop af			;8773
	and 001h		;8774
	pop hl			;8776
	push hl			;8777
	or a			;8778   ; 0?
	jp z,L_87A0		;8779   ; la de arriba no se ve
	ld a,(0d01dh)		;877c   ; 0xD01D tablas de la mitad 1
	ld c,a			;877f
	push bc			;8780
	ld a,(0d01ah)		;8781   ; 0xD01A grupo de patrones
	ld c,a			;8784
	push bc			;8785
	ld bc,00012h		;8786   ; la primera linea de su ventana
	add hl,bc			;8789
	ld a,(0d02ah)		;878a   ; 0xD02A Y en la ventana
	sub 010h		;878d
	add a,(hl)			;878f
	ld c,a			;8790
	ld hl,(0d028h)		;8791   ; 0xD028 X en la ventana
	ld e,l			;8794
	ld a,(0d01bh)		;8795   ; 0xD01B sprite de la mitad 1
	call 0426ah		;8798   ; pone sus dos sprites
	pop bc			;879b   ; quita los parametros de la pila
	pop bc			;879c
	jp L_87AA		;879d
L_87A0:
	ld a,(0d01dh)		;87a0   ; 0xD01D tablas de la mitad 1
	ld e,a			;87a3
	ld a,(0d01bh)		;87a4   ; 0xD01B sprite de la mitad 1
	call 042c7h		;87a7   ; los quita
L_87AA:
	ld a,(0d019h)		;87aa   ; 0xD019 alto
	pop hl			;87ad
	cp 002h		;87ae   ; mide dos cuadros?
	ret c			;87b0   ; una baja ya esta
	ld a,(0d02bh)		;87b1   ; 0xD02B mitades que se ven
	and 002h		;87b4
	jp z,L_87DB		;87b6
	ld a,(0d01eh)		;87b9   ; 0xD01E tablas de la mitad 2
	ld c,a			;87bc
	push bc			;87bd
	ld a,(0d01ah)		;87be   ; 0xD01A grupo de patrones
	add a,008h		;87c1
	ld c,a			;87c3
	push bc			;87c4
	ld bc,00012h		;87c5   ; +0x12 primera linea de su ventana
	add hl,bc			;87c8
	ld a,(0d02ah)		;87c9   ; 0xD02A Y en la ventana
	add a,(hl)			;87cc
	ld c,a			;87cd
	ld hl,(0d028h)		;87ce   ; 0xD028 X en la ventana
	ld e,l			;87d1
	ld a,(0d01ch)		;87d2   ; 0xD01C sprite de la mitad 2
	call 0426ah		;87d5   ; la mitad de abajo
	pop bc			;87d8   ; quita los parametros de la pila
	pop bc			;87d9
	ret			;87da
L_87DB:
	ld a,(0d01eh)		;87db   ; 0xD01E tablas de la mitad 2
	ld e,a			;87de
	ld a,(0d01ch)		;87df   ; 0xD01C sprite de la mitad 2
	call 042c7h		;87e2   ; la quita
	ret			;87e5
L_87E6:
	ld hl,(0d026h)		;87e6   ; 0xD026 vista
	ld a,(hl)			;87e9
	or a			;87ea
	ret z			;87eb   ; no tenia
	call quita_sprites		;87ec   ; los suelta
	ret			;87ef
quita_sprites:		; Deja libres sus sprites en esa ventana
	ld (0d02ch),hl		;87f0   ; 0xD02C vista
	inc hl			;87f3   ; dos bytes mas alla
	inc hl			;87f4
	inc hl			;87f5
	ld a,(hl)			;87f6
	ld l,a			;87f7   ; A, a 16 bits
	ld h,000h		;87f8
	ld bc,0cf00h		;87fa   ; 0xCF00 sprites en uso: ocho de una tabla y ocho de la otra
	add hl,bc			;87fd
	push af			;87fe
	xor a			;87ff
	ld (hl),a			;8800
	ld hl,(0d02ch)		;8801   ; 0xD02C vista
	ld (hl),a			;8804
	pop af			;8805
	ld (0d02eh),a		;8806   ; 0xD02E sprite
	push hl			;8809
	call en_que_tabla		;880a   ; en_que_tabla: 1, 2 o las dos, segun si el sprite de la otra tabla esta en uso
	ld e,a			;880d
	ld a,(0d02eh)		;880e   ; 0xD02E sprite
	and 007h		;8811
	add a,a			;8813   ; por 2
	add a,010h		;8814
	call 042c7h		;8816   ; fuera de la vista
	ld a,(0d019h)		;8819   ; 0xD019 alto
	pop hl			;881c
	cp 002h		;881d   ; menos de 2?
	ret c			;881f   ; una baja ya esta
	inc hl			;8820   ; dos bytes mas alla
	inc hl			;8821
	inc hl			;8822   ; dos bytes mas alla
	inc hl			;8823
	ld a,(hl)			;8824
	ld l,a			;8825   ; A, a 16 bits
	ld h,000h		;8826
	ld bc,0cf00h		;8828   ; 0xCF00 sprites en uso: ocho de una tabla y ocho de la otra
	add hl,bc			;882b
	ld (hl),000h		;882c
	push af			;882e
	call en_que_tabla		;882f   ; en_que_tabla: 1, 2 o las dos, segun si el sprite de la otra tabla esta en uso
	ld e,a			;8832
	pop af			;8833
	and 007h		;8834
	add a,a			;8836   ; por 2
	add a,010h		;8837
	call 042c7h		;8839   ; la mitad de abajo
	ret			;883c
sus_sprites:		; Numero de sprite y tablas de cada cuadro
	push hl			;883d
	inc hl			;883e   ; dos bytes mas alla
	inc hl			;883f
	inc hl			;8840
	ld a,(hl)			;8841
	push af			;8842
	and 007h		;8843
	add a,a			;8845   ; por 2
	add a,010h		;8846
	ld (0d01bh),a		;8848   ; el sprite: 16 y dos por numero
	pop af			;884b
	call en_que_tabla		;884c   ; en_que_tabla: 1, 2 o las dos, segun si el sprite de la otra tabla esta en uso
	ld (0d01dh),a		;884f   ; 0xD01D tablas de la mitad 1
	ld a,(0d019h)		;8852   ; 0xD019 alto
	pop hl			;8855
	cp 002h		;8856   ; menos de 2?
	ret c			;8858   ; una baja ya esta
	inc hl			;8859   ; dos bytes mas alla
	inc hl			;885a
	inc hl			;885b   ; dos bytes mas alla
	inc hl			;885c
	ld a,(hl)			;885d
	push af			;885e
	and 007h		;885f
	add a,a			;8861   ; por 2
	add a,010h		;8862
	ld (0d01ch),a		;8864   ; 0xD01C sprite de la mitad 2
	pop af			;8867
	call en_que_tabla		;8868   ; en_que_tabla: 1, 2 o las dos, segun si el sprite de la otra tabla esta en uso
	ld (0d01eh),a		;886b   ; 0xD01E tablas de la mitad 2
	ret			;886e
carga_dibujo:		; Patrones y colores, solo si el dibujo ha cambiado
	ld (0d02fh),hl		;886f   ; 0xD02F vista
	ld hl,00015h		;8872   ; +0x15 dibujo cargado
	add hl,de			;8875
	ld c,(hl)			;8876   ; la palabra a la que apunta
	inc hl			;8877
	ld b,(hl)			;8878
	ld hl,(0cefdh)		;8879   ; 0xCEFD dibujo de la cosa
	ld a,l			;887c   ; son la misma ficha?
	cp c			;887d
	jp nz,L_8883		;887e
	ld a,h			;8881
	cp b			;8882
L_8883:
	jp z,L_88F3		;8883   ; el mismo de antes
	ld hl,(0cefdh)		;8886   ; 0xCEFD dibujo de la cosa
	push hl			;8889
	ld hl,00015h		;888a   ; +0x15 dibujo cargado
	add hl,de			;888d
	pop de			;888e
	ld (hl),e			;888f   ; a dibujo cargado
	inc hl			;8890
	ld (hl),d			;8891
	ld a,(0d01ah)		;8892   ; 0xD01A grupo de patrones
	call 04468h		;8895   ; los patrones
	ld hl,(0d02fh)		;8898   ; 0xD02F vista
	push hl			;889b
	inc hl			;889c
	ld a,(0d01dh)		;889d   ; 0xD01D tablas de la mitad 1
	ld (hl),a			;88a0
	ld c,a			;88a1
	ld hl,(0cefdh)		;88a2   ; 0xCEFD dibujo de la cosa
	ex de,hl			;88a5
	ld a,(0d01bh)		;88a6   ; 0xD01B sprite de la mitad 1
	call 04313h		;88a9   ; y los colores
	ld a,(0d019h)		;88ac   ; 0xD019 alto
	pop de			;88af
	cp 002h		;88b0   ; menos de 2?
	jp c,L_88E5		;88b2   ; una baja ya esta
	ex de,hl			;88b5
	ld (0d02fh),hl		;88b6   ; 0xD02F vista
	ld hl,(0cefdh)		;88b9   ; 0xCEFD dibujo de la cosa
	ld bc,00050h		;88bc
	add hl,bc			;88bf
	ex de,hl			;88c0
	ld a,(0d01ah)		;88c1   ; 0xD01A grupo de patrones
	add a,008h		;88c4
	call 04468h		;88c6   ; los patrones de la de abajo
	ld hl,(0cefdh)		;88c9   ; 0xCEFD dibujo de la cosa
	ld bc,00050h		;88cc
	add hl,bc			;88cf
	push hl			;88d0
	ld hl,(0d02fh)		;88d1   ; 0xD02F vista
	ex de,hl			;88d4
	ld hl,00002h		;88d5
	add hl,de			;88d8
	ld a,(0d01eh)		;88d9   ; 0xD01E tablas de la mitad 2
	ld (hl),a			;88dc
	ld c,a			;88dd
	ld a,(0d01ch)		;88de   ; 0xD01C sprite de la mitad 2
	pop de			;88e1
	call 04313h		;88e2   ; y sus colores
L_88E5:
	ld hl,(0d01fh)		;88e5   ; 0xD01F la otra vista
	inc hl			;88e8   ; dos bytes mas alla
	inc hl			;88e9
	ld (hl),000h		;88ea
	ld hl,(0d01fh)		;88ec   ; 0xD01F la otra vista
	inc hl			;88ef
	ld (hl),000h		;88f0
	ret			;88f2
L_88F3:
	ld hl,(0d02fh)		;88f3   ; 0xD02F vista
	push hl			;88f6
	inc hl			;88f7
	ld e,(hl)			;88f8
	ld a,(0d01dh)		;88f9   ; 0xD01D tablas de la mitad 1
	pop hl			;88fc
	push hl			;88fd
	cp e			;88fe
	jp z,L_891C		;88ff
	inc hl			;8902
	ld a,(0d01dh)		;8903   ; 0xD01D tablas de la mitad 1
	ld (hl),a			;8906
	ld h,a			;8907
	ld a,e			;8908
	cp h			;8909
	jp nc,L_891C		;890a
	ld a,(0d01dh)		;890d   ; 0xD01D tablas de la mitad 1
	xor e			;8910
	ld c,a			;8911
	ld hl,(0cefdh)		;8912   ; 0xCEFD dibujo de la cosa
	ex de,hl			;8915
	ld a,(0d01bh)		;8916   ; 0xD01B sprite de la mitad 1
	call 04313h		;8919   ; los colores, donde aun no estaban
L_891C:
	ld a,(0d019h)		;891c   ; 0xD019 alto
	pop hl			;891f
	cp 002h		;8920   ; menos de 2?
	ret c			;8922
	push hl			;8923
	inc hl			;8924   ; dos bytes mas alla
	inc hl			;8925
	ld e,(hl)			;8926
	ld a,(0d01eh)		;8927   ; 0xD01E tablas de la mitad 2
	pop hl			;892a
	cp e			;892b
	ret z			;892c   ; en las mismas tablas
	inc hl			;892d   ; dos bytes mas alla
	inc hl			;892e
	ld a,(0d01eh)		;892f   ; 0xD01E tablas de la mitad 2
	ld (hl),a			;8932
	ld h,a			;8933
	ld a,e			;8934
	cp h			;8935
	ret nc			;8936
	ld hl,(0cefdh)		;8937   ; 0xCEFD dibujo de la cosa
	ld bc,00050h		;893a
	add hl,bc			;893d
	ld a,(0d01eh)		;893e   ; 0xD01E tablas de la mitad 2
	xor e			;8941
	ld c,a			;8942
	ld a,(0d01ch)		;8943   ; 0xD01C sprite de la mitad 2
	ex de,hl			;8946
	call 04313h		;8947   ; los colores, donde aun no estaban
	ret			;894a
en_que_tabla:		; 1, 2 o las dos, segun si el sprite de la otra tabla esta en uso: solo parpadea lo que no cabe
	cp 008h		;894b   ; menos de 8?
	jp c,L_896A		;894d   ; mira el sprite gemelo de la otra tabla
	sub 008h		;8950
	ld l,a			;8952   ; A, a 16 bits
	ld h,000h		;8953
	ld bc,0cf00h		;8955   ; 0xCF00 sprites en uso: ocho de una tabla y ocho de la otra
	add hl,bc			;8958
	ld a,(hl)			;8959
	or a			;895a   ; 0?
	jp z,L_8964		;895b   ; libre: puede estar en las dos
	ld hl,00002h		;895e   ; si se cumple, 0x0002
	jp L_8981		;8961
L_8964:
	ld hl,00003h		;8964   ; si no, 0x0003
	jp L_8981		;8967
L_896A:
	add a,008h		;896a
	ld l,a			;896c   ; A, a 16 bits
	ld h,000h		;896d
	ld bc,0cf00h		;896f   ; 0xCF00 sprites en uso: ocho de una tabla y ocho de la otra
	add hl,bc			;8972
	ld a,(hl)			;8973
	or a			;8974   ; 0?
	jp z,L_897E		;8975
	ld hl,00001h		;8978   ; si se cumple, 0x0001
	jp L_8981		;897b
L_897E:
	ld hl,00003h		;897e   ; si no, 0x0003
L_8981:
	ld a,l			;8981
	ret			;8982
que_mitades:		; Bit 0, la de arriba se ve; bit 1, la de abajo
	ld e,a			;8983
	ld a,(0d019h)		;8984   ; 0xD019 alto
	dec a			;8987   ; 1?
	jp nz,L_8998		;8988
	ld a,e			;898b
	sub 008h		;898c
	cp 059h		;898e   ; menos de 89?
	jp nc,L_8996		;8990
	ld a,001h		;8993   ; se ve
	ret			;8995
L_8996:
	xor a			;8996   ; devuelve 0
	ret			;8997
L_8998:
	ld a,e			;8998
	sub 008h		;8999
	cp 059h		;899b   ; menos de 89?
	jp nc,L_89A6		;899d
	ld hl,00001h		;89a0   ; si se cumple, 0x0001
	jp L_89A9		;89a3
L_89A6:
	ld hl,00000h		;89a6   ; si no, 0x0000
L_89A9:
	push hl			;89a9
	ld a,e			;89aa
	cp 051h		;89ab   ; menos de 81?
	jp nc,L_89B6		;89ad   ; la mitad de abajo
	ld hl,00001h		;89b0   ; si se cumple, 0x0001
	jp L_89B9		;89b3
L_89B6:
	ld hl,00000h		;89b6   ; si no, 0x0000
L_89B9:
	add hl,hl			;89b9   ; por 2
	pop de			;89ba
	ld a,e			;89bb
	or l			;89bc
	ld e,a			;89bd
	ld a,d			;89be
	or h			;89bf
	ld d,a			;89c0
	ld a,e			;89c1
	ret			;89c2
pide_sprites:		; Reserva E sprites libres
	ld c,l			;89c3
	ld b,h			;89c4
	ld l,c			;89c5
	ld h,b			;89c6
	ld (0d031h),hl		;89c7   ; 0xD031 donde se apuntan
	ld hl,0ceffh		;89ca   ; 0xCEFF mitades de cosa libres
	ld c,000h		;89cd
L_89CF:
	inc hl			;89cf
	ld a,(hl)			;89d0
	or a			;89d1   ; 0?
	jp nz,L_89EF		;89d2   ; ocupado
	ld a,001h		;89d5
	ld (hl),a			;89d7   ; lo ocupa
	ld a,c			;89d8
	push bc			;89d9
	push hl			;89da
	ld hl,(0d031h)		;89db   ; 0xD031 donde se apuntan
	ld c,l			;89de
	ld b,h			;89df
	pop hl			;89e0
	ld (bc),a			;89e1   ; y apunta su numero
	inc bc			;89e2
	push hl			;89e3
	ld l,c			;89e4
	ld h,b			;89e5
	ld (0d031h),hl		;89e6   ; 0xD031 donde se apuntan
	pop hl			;89e9
	dec e			;89ea
	pop bc			;89eb
	inc e			;89ec   ; e es 0?
	dec e			;89ed
	ret z			;89ee   ; ya estan todos
L_89EF:
	inc c			;89ef
	jp L_89CF		;89f0

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS DE CADA DECORADO =====
; ----------------------------------------------------------------------
al_acecho:		; Cosa 0 de SIND y GOBY (y TASMAN y HARTOON): espera quieta y, cuando un corredor le da la espalda, corre a por el
	ld c,e			;89f3
	ld a,c			;89f4
	ld (0d035h),a		;89f5   ; 0xD035 cuenta
	ex de,hl			;89f8
	ld a,(de)			;89f9
	dec a			;89fa   ; 1?
	jp nz,L_8A82		;89fb
	ld a,(0cf17h)		;89fe   ; 0xCF17 cuenta de pasos
	rlca			;8a01   ; mira a un lado y a otro cada 32 pasos
	rlca			;8a02
	rlca			;8a03
	and 007h		;8a04
	and 001h		;8a06
	ld (0d037h),a		;8a08   ; 0xD037 mira a la derecha
	add a,a			;8a0b   ; por 4
	add a,a			;8a0c
	inc a			;8a0d
	inc a			;8a0e
	ld (0d036h),a		;8a0f   ; 0xD036 dibujo
	ld hl,00019h		;8a12   ; +0x19 el corredor que la ha sacado
	add hl,de			;8a15
	ld c,(hl)			;8a16   ; la palabra a la que apunta
	inc hl			;8a17
	ld b,(hl)			;8a18
	ld hl,0000ah		;8a19   ; +0x0A estado
	add hl,bc			;8a1c
	ld a,(hl)			;8a1d
	dec a			;8a1e   ; 1?
	jp z,L_8AF2		;8a1f   ; no hay nadie corriendo
	ld a,(0d035h)		;8a22   ; 0xD035 cuenta
	cp 008h		;8a25   ; menos de 8?
	jp c,L_8AF2		;8a27   ; los ocho primeros pasos no se mueve
	ld hl,00017h		;8a2a   ; +0x17 X
	add hl,de			;8a2d
	push bc			;8a2e
	push de			;8a2f   ; se guarda el segundo parametro
	ld e,(hl)			;8a30   ; la palabra a la que apunta
	inc hl			;8a31
	ld d,(hl)			;8a32
	ex de,hl			;8a33
	ld (0d038h),hl		;8a34   ; 0xD038 X
	ex de,hl			;8a37
	ld hl,00002h		;8a38   ; +0x02 X de su ventana
	add hl,bc			;8a3b
	ld a,e			;8a3c   ; resta de 16 bits
	sub (hl)			;8a3d
	ld c,a			;8a3e
	inc hl			;8a3f
	ld a,d			;8a40
	sbc a,(hl)			;8a41
	ld b,a			;8a42
	pop de			;8a43
	pop hl			;8a44
	ld a,b			;8a45
	cp 001h		;8a46   ; menos de 1?
	jp nc,L_8AF2		;8a48   ; lejos
	push de			;8a4b   ; se guarda el segundo parametro
	ex de,hl			;8a4c
	ld hl,(0d038h)		;8a4d   ; 0xD038 X
	ex de,hl			;8a50
	ld a,(hl)			;8a51
	sub e			;8a52
	inc hl			;8a53
	ld a,(hl)			;8a54
	sbc a,d			;8a55
	jp nc,L_8A5E		;8a56   ; a que lado esta
	ld a,001h		;8a59   ; 1 si se cumple
	jp L_8A5F		;8a5b
L_8A5E:
	xor a			;8a5e   ; 0 si no
L_8A5F:
	ld h,a			;8a5f
	ld a,(0d037h)		;8a60   ; 0xD037 mira a la derecha
	or a			;8a63   ; 0?
	jp nz,L_8A6C		;8a64
	ld a,001h		;8a67   ; 1 si se cumple
	jp L_8A6D		;8a69
L_8A6C:
	xor a			;8a6c   ; 0 si no
L_8A6D:
	pop de			;8a6d
	cp h			;8a6e
	jp nz,L_8AF2		;8a6f   ; no le mira de espaldas
	ld a,002h		;8a72   ; 2: a correr
	ld (de),a			;8a74
	ld a,(0d037h)		;8a75   ; 0xD037 mira a la derecha
	add a,a			;8a78   ; por 2
	dec a			;8a79
	ld hl,00002h		;8a7a   ; +0x02 hacia donde va
	add hl,de			;8a7d
	ld (hl),a			;8a7e   ; a hacia donde va
	jp L_8AF2		;8a7f
L_8A82:
	ld hl,00002h		;8a82   ; +0x02 hacia donde va
	add hl,de			;8a85
	ld a,(hl)			;8a86
	dec a			;8a87   ; 1?
	jp nz,L_8A90		;8a88
	ld a,001h		;8a8b   ; 1 si se cumple
	jp L_8A91		;8a8d
L_8A90:
	xor a			;8a90   ; 0 si no
L_8A91:
	ld (0d037h),a		;8a91   ; 0xD037 mira a la derecha
	add a,a			;8a94   ; por 4
	add a,a			;8a95
	ld h,a			;8a96
	ld a,c			;8a97
	rrca			;8a98   ; entre 16
	rrca			;8a99
	rrca			;8a9a
	rrca			;8a9b
	and 00fh		;8a9c
	and 001h		;8a9e
	add a,h			;8aa0
	ld (0d036h),a		;8aa1   ; 0xD036 dibujo
	ld hl,00001h		;8aa4   ; +0x01 Y
	add hl,de			;8aa7
	ld a,(hl)			;8aa8
	add a,010h		;8aa9
	ex de,hl			;8aab
	ld (0d033h),hl		;8aac   ; 0xD033 cosa
	ex de,hl			;8aaf
	push de			;8ab0   ; se guarda el segundo parametro
	ld e,a			;8ab1
	push de			;8ab2   ; se guarda el segundo parametro
	ld hl,(0d033h)		;8ab3   ; 0xD033 cosa
	ex de,hl			;8ab6
	ld l,e			;8ab7
	ld h,d			;8ab8
	pop de			;8ab9
	call 07918h		;8aba   ; cae si no hay suelo
	pop hl			;8abd
	push hl			;8abe
	push af			;8abf
	ld a,(0d037h)		;8ac0   ; 0xD037 mira a la derecha
	ld e,a			;8ac3
	pop af			;8ac4
	or a			;8ac5   ; 0?
	jp nz,L_8AEE		;8ac6   ; cayendo no avanza
	push hl			;8ac9
	inc e			;8aca   ; e es 0?
	dec e			;8acb
	jp z,L_8AD5		;8acc
	ld hl,00003h		;8acf   ; tres puntos a la derecha
	jp L_8AD8		;8ad2
L_8AD5:
	ld hl,0fffdh		;8ad5   ; tres a la izquierda
L_8AD8:
	ex de,hl			;8ad8
	pop hl			;8ad9
	push hl			;8ada
	call 07971h		;8adb   ; b01 anda: La cosa avanza DE puntos si cabe
	pop de			;8ade
	or a			;8adf   ; 0?
	jp nz,L_8AEE		;8ae0   ; ha podido
	ld hl,00002h		;8ae3   ; +0x02 hacia donde va
	add hl,de			;8ae6
	xor a			;8ae7   ; 0
	sub (hl)			;8ae8   ; menos hacia donde va
	ld hl,00002h		;8ae9   ; +0x02 hacia donde va
	add hl,de			;8aec
	ld (hl),a			;8aed   ; choca: se da la vuelta
L_8AEE:
	pop hl			;8aee
	call 07cb4h		;8aef   ; a quien toque
L_8AF2:
	ld hl,(0d036h)		;8af2   ; 0xD036 dibujo
	ld h,000h		;8af5
	add hl,hl			;8af7   ; por 2: la tabla es de palabras
	ld bc,0c2a2h		;8af8   ; 0xC2A2 dibujos de la cosa 0
	add hl,bc			;8afb
	ld a,(hl)			;8afc   ; la palabra a la que apunta
	inc hl			;8afd
	ld h,(hl)			;8afe
	ld l,a			;8aff
	ld (0cefdh),hl		;8b00   ; 0xCEFD dibujo de la cosa
	ret			;8b03
volador:		; Cosa 1: vuela en linea recta y cada 16 pasos corrige la altura hacia el corredor
	push hl			;8b04
	ld l,e			;8b05
	pop de			;8b06
	ld a,(0cf14h)		;8b07   ; 0xCF14 etapa, desde 0
	cp 004h		;8b0a   ; en KANO, mas despacio
	jp z,L_8B14		;8b0c
	ld a,001h		;8b0f   ; 1 si se cumple
	jp L_8B15		;8b11
L_8B14:
	xor a			;8b14   ; KANO
L_8B15:
	push af			;8b15
	ld a,l			;8b16
	and 00fh		;8b17
	push af			;8b19
	ld a,l			;8b1a
	ld (0d03ah),a		;8b1b   ; 0xD03A cuenta
	pop af			;8b1e
	pop hl			;8b1f
	ld l,h			;8b20
	push af			;8b21
	ld a,l			;8b22
	ld (0d03bh),a		;8b23   ; 0xD03B deprisa
	pop af			;8b26
	or a			;8b27   ; 0?
	jp nz,L_8B5F		;8b28   ; solo cada 16 pasos
	ld a,l			;8b2b
	ld (0d03bh),a		;8b2c   ; 0xD03B deprisa
	ld hl,00019h		;8b2f   ; a quien sigue
	add hl,de			;8b32
	ld c,(hl)			;8b33   ; la palabra a la que apunta
	inc hl			;8b34
	ld b,(hl)			;8b35
	ld hl,00008h		;8b36   ; +0x08 Y
	add hl,bc			;8b39
	ld a,(hl)			;8b3a
	add a,004h		;8b3b
	ld b,a			;8b3d
	ld hl,00001h		;8b3e   ; +0x01 Y
	add hl,de			;8b41
	ld a,(hl)			;8b42
	cp b			;8b43
	jp nc,L_8B4D		;8b44   ; lo tiene por encima
	ld hl,00001h		;8b47   ; bajara uno
	jp L_8B50		;8b4a
L_8B4D:
	ld hl,0ffffh		;8b4d   ; subira uno
L_8B50:
	push hl			;8b50
	ld hl,(0d03bh)		;8b51   ; 0xD03B deprisa
	ld b,l			;8b54
	pop hl			;8b55
	call por_hl		;8b56   ; por_hl: HL por dos, B veces
	ld a,l			;8b59
	ld hl,00009h		;8b5a   ; +0x09 cuenta propia
	add hl,de			;8b5d
	ld (hl),a			;8b5e   ; a cuenta propia
L_8B5F:
	ld hl,00002h		;8b5f   ; +0x02 hacia donde va
	add hl,de			;8b62
	ld a,(hl)			;8b63
	dec a			;8b64   ; 1?
	jp nz,L_8B6D		;8b65
	ld a,001h		;8b68   ; 1 si se cumple
	jp L_8B6E		;8b6a
L_8B6D:
	xor a			;8b6d   ; 0 si no
L_8B6E:
	push de			;8b6e   ; se guarda el segundo parametro
	push af			;8b6f
	or a			;8b70   ; 0?
	jp z,L_8B7F		;8b71
	ld a,(0d03bh)		;8b74   ; a la derecha, 1 o 3 puntos
	add a,a			;8b77   ; por 2
	inc a			;8b78
	ld l,a			;8b79   ; A, a 16 bits
	ld h,000h		;8b7a
	jp L_8B8E		;8b7c
L_8B7F:
	ld hl,(0d03bh)		;8b7f   ; a la izquierda, 1 o 3 puntos
	ld h,000h		;8b82
	add hl,hl			;8b84   ; por 2: la tabla es de palabras
	ld bc,0ffffh		;8b85
	ld a,c			;8b88   ; resta de 16 bits
	sub l			;8b89
	ld l,a			;8b8a
	ld a,b			;8b8b
	sbc a,h			;8b8c
	ld h,a			;8b8d
L_8B8E:
	push hl			;8b8e
	ld hl,00009h		;8b8f   ; +0x09 cuenta propia
	add hl,de			;8b92
	ld c,(hl)			;8b93
	ex de,hl			;8b94
	pop de			;8b95
	call 07ab9h		;8b96   ; vuela
	ld a,(0d03bh)		;8b99   ; 0xD03B deprisa
	add a,a			;8b9c   ; por 2
	ld b,a			;8b9d
	ld a,004h		;8b9e
	sub b			;8ba0
	ld b,a			;8ba1
	ld a,(0d03ah)		;8ba2   ; 0xD03A cuenta
	call entre_a		;8ba5   ; el aleteo
	and 003h		;8ba8
	ld b,a			;8baa
	pop af			;8bab
	add a,a			;8bac   ; por 4
	add a,a			;8bad
	add a,b			;8bae
	ld l,a			;8baf   ; A, a 16 bits
	ld h,000h		;8bb0
	add hl,hl			;8bb2   ; por 2: la tabla es de palabras
	ld bc,0c2b2h		;8bb3   ; 0xC2B2 dibujos de la cosa 1
	add hl,bc			;8bb6
	ld a,(hl)			;8bb7   ; la palabra a la que apunta
	inc hl			;8bb8
	ld h,(hl)			;8bb9
	ld l,a			;8bba
	ld (0cefdh),hl		;8bbb   ; 0xCEFD dibujo de la cosa
	pop hl			;8bbe
	call 07cb4h		;8bbf   ; a quien toque
	ret			;8bc2
ladron:		; Cosa 0 de MOSUL y UTTAR: roba la pelota al primero y se la da al que va detras
	ld a,e			;8bc3
	ex de,hl			;8bc4
	ex de,hl			;8bc5
	ld (0d03ch),hl		;8bc6   ; 0xD03C cosa
	ex de,hl			;8bc9
	rrca			;8bca   ; entre 16
	rrca			;8bcb
	rrca			;8bcc
	rrca			;8bcd
	and 00fh		;8bce
	and 001h		;8bd0
	ld l,a			;8bd2   ; A, a 16 bits
	ld h,000h		;8bd3
	add hl,hl			;8bd5   ; por 2: la tabla es de palabras
	ld bc,0c2a2h		;8bd6   ; 0xC2A2 dibujos de la cosa 0
	add hl,bc			;8bd9
	ld a,(hl)			;8bda   ; la palabra a la que apunta
	inc hl			;8bdb
	ld h,(hl)			;8bdc
	ld l,a			;8bdd
	ld (0cefdh),hl		;8bde   ; 0xCEFD dibujo de la cosa
	ld hl,00006h		;8be1   ; +0x06 no la mata un bloque
	add hl,de			;8be4
	ld a,(0ccf9h)		;8be5   ; contra el ordenador, o con uno solo en pie, los bloques no lo matan
	or a			;8be8   ; 0?
	jp nz,L_8BF4		;8be9
	ld a,(0cf1eh)		;8bec   ; 0xCF1E corredores en pie, un bit cada uno
	cp 003h		;8bef   ; es 3?
	jp nz,L_8BF9		;8bf1   ; quedan los dos
L_8BF4:
	ld a,001h		;8bf4   ; 1 si se cumple
	jp L_8BFA		;8bf6
L_8BF9:
	xor a			;8bf9   ; 0 si no
L_8BFA:
	ld (hl),a			;8bfa
	ld hl,00001h		;8bfb   ; +0x01 Y
	add hl,de			;8bfe
	ld a,(hl)			;8bff
	add a,010h		;8c00
	ld l,e			;8c02
	ld h,d			;8c03
	ld e,a			;8c04
	push hl			;8c05
	call 07918h		;8c06   ; cae si no hay suelo
	pop hl			;8c09
	push hl			;8c0a
	or a			;8c0b   ; 0?
	jp nz,L_8C15		;8c0c   ; cayendo no avanza
	ld de,0fffdh		;8c0f   ; 0xFFFD puntos
	call 07971h		;8c12   ; tres a la izquierda
L_8C15:
	pop bc			;8c15
	ld hl,00001h		;8c16   ; +0x01 Y
	add hl,bc			;8c19
	ld e,(hl)			;8c1a
	ld hl,00017h		;8c1b   ; +0x17 X
	add hl,bc			;8c1e
	ld a,(hl)			;8c1f   ; la palabra a la que apunta
	inc hl			;8c20
	ld h,(hl)			;8c21
	ld l,a			;8c22
	push bc			;8c23
	call 07b68h		;8c24   ; toca a alguien?
	pop bc			;8c27
	or a			;8c28   ; 0?
	jp z,L_8C7F		;8c29
	ld hl,(0cefah)		;8c2c   ; 0xCEFA el corredor tocado
	ex de,hl			;8c2f
	ld hl,(0cd04h)		;8c30   ; 0xCD04 el que va el primero
	ld a,e			;8c33   ; son la misma ficha?
	cp l			;8c34
	jp nz,L_8C3A		;8c35
	ld a,d			;8c38
	cp h			;8c39
L_8C3A:
	jp nz,L_8C69		;8c3a   ; no es el primero
	ld hl,00013h		;8c3d   ; la lleva el primero
	add hl,de			;8c40
	ld a,(hl)			;8c41
	or a			;8c42   ; 0?
	jp z,L_8C62		;8c43   ; el primero no lleva la pelota
	ld hl,00013h		;8c46   ; +0x13 lleva la pelota
	add hl,de			;8c49
	ld (hl),000h		;8c4a   ; se la quita
	ex de,hl			;8c4c
	ld a,(hl)			;8c4d   ; la palabra a la que apunta
	inc hl			;8c4e
	ld h,(hl)			;8c4f
	ld l,a			;8c50
	ld (0ce0ah),hl		;8c51   ; la pelota se queda donde esta el
	ld hl,(0d03ch)		;8c54   ; 0xD03C cosa
	ld (0ce0eh),hl		;8c57   ; 0xCE0E la pelota: el enemigo que la lleva
	ld a,005h		;8c5a
	ld (0cdf3h),a		;8c5c   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	ld a,009h		;8c5f   ; 9: la tiene el
	ld (hl),a			;8c61
L_8C62:
	ld hl,(0d03ch)		;8c62   ; 0xD03C cosa
	call 07cb4h		;8c65   ; y ademas le pega
	ret			;8c68
L_8C69:
	ld hl,(0d03ch)		;8c69   ; 0xD03C cosa
	ld a,(hl)			;8c6c
	cp 009h		;8c6d   ; es 9?
	ret nz			;8c6f   ; no la tiene
	ld a,003h		;8c70   ; 3: se va sin ella
	ld (hl),a			;8c72
	ld hl,00013h		;8c73   ; +0x13 lleva la pelota
	add hl,de			;8c76
	ld (hl),001h		;8c77   ; se la da al otro
	ld a,004h		;8c79
	ld (0cdf3h),a		;8c7b   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	ret			;8c7e
L_8C7F:
	ld a,(bc)			;8c7f
	dec a			;8c80
	ret nz			;8c81   ; ya esta en otra cosa
	ld a,(0cdf3h)		;8c82   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	cp 005h		;8c85   ; la lleva un enemigo
	ret nc			;8c87   ; la pelota ya la lleva otro
	ld hl,00001h		;8c88   ; +0x01 Y
	add hl,bc			;8c8b
	ld e,(hl)			;8c8c
	ld hl,00017h		;8c8d   ; +0x17 X
	add hl,bc			;8c90
	ld a,(hl)			;8c91   ; la palabra a la que apunta
	inc hl			;8c92
	ld h,(hl)			;8c93
	ld l,a			;8c94
	push bc			;8c95
	call 07b3fh		;8c96   ; toca la pelota suelta?
	pop hl			;8c99
	or a			;8c9a
	ret z			;8c9b
	ld a,009h		;8c9c
	ld (hl),a			;8c9e
	ld (0ce0eh),hl		;8c9f   ; 0xCE0E la pelota: el enemigo que la lleva
	ld a,005h		;8ca2
	ld (0cdf3h),a		;8ca4   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	ret			;8ca7
balon_playa:		; Cosa 5 de MOSUL: bota hacia la izquierda con la tabla del bote
	ld a,e			;8ca8
	and 01fh		;8ca9
	ld (0d03eh),a		;8cab   ; 0xD03E paso del bote
	push hl			;8cae
	push af			;8caf
	or a			;8cb0   ; 0?
	jp nz,L_8CC8		;8cb1
	ld e,008h		;8cb4   ; 8 puntos
	push hl			;8cb6
	call 07a15h		;8cb7   ; los primeros ocho puntos, hacia abajo
	pop hl			;8cba
	or a			;8cbb   ; 0?
	jp z,L_8CC8		;8cbc   ; sigue cayendo
	inc hl			;8cbf   ; dos bytes mas alla
	inc hl			;8cc0
	inc hl			;8cc1   ; dos bytes mas alla
	inc hl			;8cc2
	ld (hl),0ffh		;8cc3   ; en el suelo: a empezar
	jp L_8CE0		;8cc5
L_8CC8:
	ld a,(0d03eh)		;8cc8   ; 0xD03E paso del bote
	cp 004h		;8ccb   ; menos de 4?
	jp c,L_8CE0		;8ccd   ; aplastado, cuatro pasos
	push hl			;8cd0
	ld l,a			;8cd1   ; A, a 16 bits
	ld h,000h		;8cd2
	ld bc,07e48h		;8cd4   ; bote_t: Lo que sube o baja en cada paso de un bote de 32
	add hl,bc			;8cd7
	ld c,(hl)			;8cd8
	pop hl			;8cd9
	ld de,0ffffh		;8cda   ; 0xFFFF a lo ancho
	call 07ab9h		;8cdd   ; y un punto a la izquierda
L_8CE0:
	pop af			;8ce0
	cp 004h		;8ce1   ; menos de 4?
	jp nc,L_8CEB		;8ce3
	ld a,004h		;8ce6
	jp L_8CF0		;8ce8
L_8CEB:
	rrca			;8ceb   ; entre 2
	and 07fh		;8cec
	and 003h		;8cee
L_8CF0:
	ld l,a			;8cf0   ; A, a 16 bits
	ld h,000h		;8cf1
	add hl,hl			;8cf3   ; por 2: la tabla es de palabras
	ld bc,0c2dah		;8cf4   ; 0xC2DA dibujos de la cosa 5
	add hl,bc			;8cf7
	ld a,(hl)			;8cf8   ; la palabra a la que apunta
	inc hl			;8cf9
	ld h,(hl)			;8cfa
	ld l,a			;8cfb
	ld (0cefdh),hl		;8cfc   ; 0xCEFD dibujo de la cosa
	pop hl			;8cff
	call 07cb4h		;8d00   ; a quien toque
	ret			;8d03
andador:		; Cosa 0 de SHABA: anda sin parar y explota al chocar
	push hl			;8d04
	inc hl			;8d05   ; dos bytes mas alla
	inc hl			;8d06
	ld a,(hl)			;8d07
	dec a			;8d08   ; 1?
	jp nz,L_8D11		;8d09
	ld a,001h		;8d0c   ; 1 si se cumple
	jp L_8D12		;8d0e
L_8D11:
	xor a			;8d11   ; 0 si no
L_8D12:
	ld (0d03fh),a		;8d12   ; 0xD03F mira a la derecha
	add a,a			;8d15   ; por 4
	add a,a			;8d16
	ld h,a			;8d17
	ld a,e			;8d18
	rrca			;8d19   ; entre 16
	rrca			;8d1a
	rrca			;8d1b
	rrca			;8d1c
	and 00fh		;8d1d
	and 001h		;8d1f
	add a,h			;8d21
	ld l,a			;8d22   ; A, a 16 bits
	ld h,000h		;8d23
	add hl,hl			;8d25   ; por 2: la tabla es de palabras
	ld bc,0c2a2h		;8d26   ; 0xC2A2 dibujos de la cosa 0
	add hl,bc			;8d29
	ld a,(hl)			;8d2a   ; la palabra a la que apunta
	inc hl			;8d2b
	ld h,(hl)			;8d2c
	ld l,a			;8d2d
	ld (0cefdh),hl		;8d2e   ; 0xCEFD dibujo de la cosa
	pop hl			;8d31
	push hl			;8d32
	inc hl			;8d33
	ld a,(hl)			;8d34
	add a,010h		;8d35
	ld e,a			;8d37
	pop hl			;8d38
	push hl			;8d39
	call 07918h		;8d3a   ; cae si no hay suelo
	pop hl			;8d3d
	push hl			;8d3e
	push af			;8d3f
	ld a,(0d03fh)		;8d40   ; 0xD03F mira a la derecha
	ld e,a			;8d43
	pop af			;8d44
	or a			;8d45   ; 0?
	jp nz,L_8D6C		;8d46   ; cayendo no avanza
	push hl			;8d49
	inc e			;8d4a   ; e es 0?
	dec e			;8d4b
	jp z,L_8D55		;8d4c
	ld hl,00001h		;8d4f   ; uno a la derecha
	jp L_8D58		;8d52
L_8D55:
	ld hl,0ffffh		;8d55   ; uno a la izquierda
L_8D58:
	ex de,hl			;8d58
	pop hl			;8d59
	push hl			;8d5a
	call 07971h		;8d5b   ; b01 anda: La cosa avanza DE puntos si cabe
	pop hl			;8d5e
	or a			;8d5f   ; 0?
	jp nz,L_8D6C		;8d60   ; ha podido
	ld a,00ch		;8d63   ; choca: explota
	ld (hl),a			;8d65
	inc hl			;8d66   ; dos bytes mas alla
	inc hl			;8d67
	inc hl			;8d68   ; dos bytes mas alla
	inc hl			;8d69
	ld (hl),0ffh		;8d6a
L_8D6C:
	pop hl			;8d6c
	call 07cb4h		;8d6d   ; a quien toque
	ret			;8d70
mirador:		; Cosa 1 de SHABA: sube y baja en el sitio y dispara cada 64 pasos
	push hl			;8d71
	ld bc,00009h		;8d72   ; +0x09 cuenta propia
	add hl,bc			;8d75
	push hl			;8d76
	ld a,(hl)			;8d77
	ld b,060h		;8d78   ; ciclos de 96 pasos
	ld hl,0d040h		;8d7a   ; 0xD040 cuenta
	ld (hl),e			;8d7d
	call divide_a		;8d7e   ; divide_a: A entre B
	pop hl			;8d81
	ld (hl),b			;8d82
	ld a,b			;8d83
	cp 030h		;8d84   ; menos de 48?
	jp nc,L_8D8F		;8d86   ; medio ciclo sube
	ld hl,0ffffh		;8d89   ; si se cumple, 0xffff
	jp L_8D92		;8d8c
L_8D8F:
	ld hl,00001h		;8d8f   ; si no, 0x0001
L_8D92:
	ld c,l			;8d92
	pop hl			;8d93
	ld de,00000h		;8d94   ; 0x0000 a lo ancho
	push hl			;8d97
	call 07ab9h		;8d98   ; sin mirar nada
	pop de			;8d9b
	ld hl,00009h		;8d9c   ; +0x09 cuenta propia
	add hl,de			;8d9f
	inc (hl)			;8da0   ; uno mas: cuenta propia
	push de			;8da1   ; se guarda el segundo parametro
	ld a,(0d040h)		;8da2   ; 0xD040 cuenta
	and 03fh		;8da5
	push af			;8da7
	or a			;8da8   ; 0?
	jp nz,L_8DC1		;8da9   ; uno de cada 64
	ld hl,00001h		;8dac   ; +0x01 Y
	add hl,de			;8daf
	ld l,(hl)			;8db0
	push hl			;8db1
	ld hl,00017h		;8db2   ; +0x17 X
	add hl,de			;8db5
	ld c,(hl)			;8db6   ; la palabra a la que apunta
	inc hl			;8db7
	ld b,(hl)			;8db8
	ld e,002h		;8db9   ; estado 0x02
	ld a,004h		;8dbb   ; tipo 0x04
	call 0755bh		;8dbd   ; el disparo
	pop bc			;8dc0
L_8DC1:
	pop af			;8dc1
	cp 008h		;8dc2   ; menos de 8?
	jp nc,L_8DCC		;8dc4   ; ocho pasos con el ojo abierto
	ld a,001h		;8dc7   ; 1 si se cumple
	jp L_8DCD		;8dc9
L_8DCC:
	xor a			;8dcc   ; 0 si no
L_8DCD:
	ld l,a			;8dcd   ; A, a 16 bits
	ld h,000h		;8dce
	add hl,hl			;8dd0   ; por 2: la tabla es de palabras
	ld bc,0c2b2h		;8dd1   ; 0xC2B2 dibujos de la cosa 1
	add hl,bc			;8dd4
	ld a,(hl)			;8dd5   ; la palabra a la que apunta
	inc hl			;8dd6
	ld h,(hl)			;8dd7
	ld l,a			;8dd8
	ld (0cefdh),hl		;8dd9   ; 0xCEFD dibujo de la cosa
	pop hl			;8ddc
	call 07cb4h		;8ddd   ; a quien toque
	ret			;8de0
lapa:		; Cosa 0 de ALMATA y KINSHA: persigue al primero y se le cuelga; lo frena hasta 254 pasos
	ld c,e			;8de1
	ex de,hl			;8de2
	ld a,(de)			;8de3
	and 001h		;8de4
	push de			;8de6   ; se guarda el segundo parametro
	ld b,c			;8de7
	push bc			;8de8
	or a			;8de9   ; 0?
	jp z,L_8E87		;8dea   ; colgada del primero
	ld a,(de)			;8ded
	dec a			;8dee   ; 1?
	jp nz,L_8E19		;8def
	ld a,c			;8df2
	and 007h		;8df3   ; cada ocho pasos mira donde esta
	jp nz,L_8E19		;8df5
	ld hl,00017h		;8df8   ; +0x17 X
	add hl,de			;8dfb
	ld c,(hl)			;8dfc   ; la palabra a la que apunta
	inc hl			;8dfd
	ld b,(hl)			;8dfe
	ld hl,(0cd04h)		;8dff   ; 0xCD04 el que va el primero
	ld a,c			;8e02   ; compara dos numeros de 16 bits
	sub (hl)			;8e03
	inc hl			;8e04
	ld a,b			;8e05
	sbc a,(hl)			;8e06
	jp nc,L_8E10		;8e07   ; a que lado lo tiene
	ld hl,00001h		;8e0a   ; si se cumple, 0x0001
	jp L_8E13		;8e0d
L_8E10:
	ld hl,0ffffh		;8e10   ; si no, 0xffff
L_8E13:
	ld a,l			;8e13
	ld hl,00002h		;8e14   ; +0x02 hacia donde va
	add hl,de			;8e17
	ld (hl),a			;8e18   ; a hacia donde va
L_8E19:
	ld hl,00001h		;8e19   ; +0x01 Y
	add hl,de			;8e1c
	ld a,(hl)			;8e1d
	add a,010h		;8e1e
	ld l,e			;8e20
	ld h,d			;8e21
	ld e,a			;8e22
	push hl			;8e23
	call 07918h		;8e24   ; cae si no hay suelo
	pop hl			;8e27
	push hl			;8e28
	or a			;8e29   ; 0?
	jp nz,L_8E43		;8e2a
	push hl			;8e2d
	inc hl			;8e2e   ; dos bytes mas alla
	inc hl			;8e2f
	ld a,(hl)			;8e30
	dec a			;8e31   ; 1?
	jp nz,L_8E3B		;8e32
	ld hl,00003h		;8e35   ; si se cumple, 0x0003
	jp L_8E3E		;8e38
L_8E3B:
	ld hl,0fffdh		;8e3b   ; si no, 0xfffd
L_8E3E:
	ex de,hl			;8e3e
	pop hl			;8e3f
	call 07971h		;8e40   ; tres puntos hacia el
L_8E43:
	pop bc			;8e43
	ld a,(bc)			;8e44
	dec a			;8e45   ; 1?
	jp nz,L_8ED2		;8e46   ; ya colgada
	ld hl,00001h		;8e49   ; +0x01 Y
	add hl,bc			;8e4c
	ld e,(hl)			;8e4d
	ld hl,00017h		;8e4e   ; +0x17 X
	add hl,bc			;8e51
	ld a,(hl)			;8e52   ; la palabra a la que apunta
	inc hl			;8e53
	ld h,(hl)			;8e54
	ld l,a			;8e55
	push bc			;8e56
	call 07b68h		;8e57   ; lo toca?
	pop bc			;8e5a
	or a			;8e5b   ; 0?
	jp z,L_8ED2		;8e5c
	ld hl,(0cefah)		;8e5f   ; 0xCEFA el corredor tocado
	ex de,hl			;8e62
	ld hl,(0cd04h)		;8e63   ; 0xCD04 el que va el primero
	ld a,e			;8e66   ; son la misma ficha?
	cp l			;8e67
	jp nz,L_8E6D		;8e68
	ld a,d			;8e6b
	cp h			;8e6c
L_8E6D:
	jp nz,L_8ED2		;8e6d   ; no es el primero
	ld a,002h		;8e70   ; colgada
	ld (bc),a			;8e72
	ld hl,00004h		;8e73   ; +0x04 cuenta
	add hl,bc			;8e76
	ld (hl),000h		;8e77   ; cuenta = 0x00
	ld hl,(0cefah)		;8e79   ; 0xCEFA el corredor tocado
	ex de,hl			;8e7c
	ld hl,00019h		;8e7d   ; +0x19 el corredor que la ha sacado
	add hl,bc			;8e80
	ld (hl),e			;8e81   ; a el corredor que la ha sacado
	inc hl			;8e82
	ld (hl),d			;8e83
	jp L_8ED2		;8e84
L_8E87:
	push de			;8e87   ; se guarda el segundo parametro
	ld l,e			;8e88
	ld h,d			;8e89
	ld e,0feh		;8e8a   ; 254 pasos
	call pegado		;8e8c   ; lo frena
	pop de			;8e8f
	or a			;8e90   ; 0?
	jp z,L_8EC9		;8e91   ; se ha cansado
	ld hl,(0cd04h)		;8e94   ; 0xCD04 el que va el primero
	ld bc,00008h		;8e97   ; +0x08 Y
	add hl,bc			;8e9a
	ld b,(hl)			;8e9b
	ld hl,00001h		;8e9c
	add hl,de			;8e9f
	ld (hl),b			;8ea0   ; a su altura
	ld hl,(0cd04h)		;8ea1   ; 0xCD04 el que va el primero
	ld c,(hl)			;8ea4   ; la palabra a la que apunta
	inc hl			;8ea5
	ld b,(hl)			;8ea6
	ld hl,00002h		;8ea7   ; +0x02 hacia donde va
	add hl,de			;8eaa
	ld a,(0cf18h)		;8eab   ; 0xCF18 hacia donde mira
	ld (hl),a			;8eae
	dec a			;8eaf   ; 1?
	jp nz,L_8EB9		;8eb0
	ld hl,0fff8h		;8eb3   ; ocho atras
	jp L_8EBC		;8eb6
L_8EB9:
	ld hl,00008h		;8eb9   ; +0x08 quien la ha matado
L_8EBC:
	add hl,bc			;8ebc
	push hl			;8ebd
	ld hl,00017h		;8ebe   ; +0x17 X
	add hl,de			;8ec1
	pop de			;8ec2
	ld (hl),e			;8ec3   ; a X
	inc hl			;8ec4
	ld (hl),d			;8ec5
	jp L_8ED2		;8ec6
L_8EC9:
	ld a,003h		;8ec9   ; 3: se va
	ld (de),a			;8ecb
	ld hl,00002h		;8ecc   ; +0x02 hacia donde va
	add hl,de			;8ecf
	ld (hl),0ffh		;8ed0   ; a la izquierda
L_8ED2:
	pop af			;8ed2
	rrca			;8ed3   ; entre 4
	rrca			;8ed4
	and 03fh		;8ed5
	and 003h		;8ed7
	ld c,a			;8ed9   ; A, a 16 bits
	ld b,000h		;8eda
	pop de			;8edc
	ld hl,00002h		;8edd   ; +0x02 hacia donde va
	add hl,de			;8ee0
	ld a,(hl)			;8ee1
	dec a			;8ee2   ; 1?
	jp nz,L_8EEC		;8ee3
	ld hl,00001h		;8ee6   ; si se cumple, 0x0001
	jp L_8EEF		;8ee9
L_8EEC:
	ld hl,00000h		;8eec   ; si no, 0x0000
L_8EEF:
	add hl,hl			;8eef   ; por 4
	add hl,hl			;8ef0
	add hl,bc			;8ef1
	add hl,hl			;8ef2   ; por 2: la tabla es de palabras
	ld bc,0c2a2h		;8ef3   ; 0xC2A2 dibujos de la cosa 0
	add hl,bc			;8ef6
	ld a,(hl)			;8ef7   ; la palabra a la que apunta
	inc hl			;8ef8
	ld h,(hl)			;8ef9
	ld l,a			;8efa
	ld (0cefdh),hl		;8efb   ; 0xCEFD dibujo de la cosa
	ret			;8efe
asoma:		; Cosa 5 de ALMATA: sale de la arena, sube y baja en el sitio
	ld c,e			;8eff
	ex de,hl			;8f00
	ld hl,00009h		;8f01   ; +0x09 cuenta propia
	add hl,de			;8f04
	ld a,(hl)			;8f05
	or a			;8f06   ; 0?
	jp nz,L_8F36		;8f07   ; ya esta fuera
	ld hl,00001h		;8f0a   ; +0x01 Y
	add hl,de			;8f0d
	ld (hl),0e0h		;8f0e   ; en el suelo
	push de			;8f10   ; se guarda el segundo parametro
	ld a,c			;8f11
	rrca			;8f12   ; entre 4
	rrca			;8f13
	and 03fh		;8f14
	ld l,a			;8f16   ; A, a 16 bits
	ld h,000h		;8f17
	add hl,hl			;8f19   ; por 2
	ld e,c			;8f1a
	ld bc,0c2dah		;8f1b   ; 0xC2DA dibujos de la cosa 5
	add hl,bc			;8f1e
	ld a,(hl)			;8f1f   ; la palabra a la que apunta
	inc hl			;8f20
	ld h,(hl)			;8f21
	ld l,a			;8f22
	ld (0cefdh),hl		;8f23   ; 0xCEFD dibujo de la cosa
	ld a,e			;8f26
	pop de			;8f27
	cp 00bh		;8f28   ; menos de 11?
	jp c,L_8F82		;8f2a   ; aun sale
	ld hl,00009h		;8f2d   ; +0x09 cuenta propia
	add hl,de			;8f30
	ld (hl),001h		;8f31   ; ya esta
	jp L_8F82		;8f33
L_8F36:
	ld a,c			;8f36   ; saca la lengua
	rrca			;8f37   ; entre 8
	rrca			;8f38
	rrca			;8f39
	and 01fh		;8f3a
	and 001h		;8f3c
	add a,003h		;8f3e
	ld l,a			;8f40   ; A, a 16 bits
	ld h,000h		;8f41
	add hl,hl			;8f43   ; por 2: la tabla es de palabras
	ld bc,0c2dah		;8f44   ; 0xC2DA dibujos de la cosa 5
	add hl,bc			;8f47
	ld a,(hl)			;8f48   ; la palabra a la que apunta
	inc hl			;8f49
	ld h,(hl)			;8f4a
	ld l,a			;8f4b
	ld (0cefdh),hl		;8f4c   ; 0xCEFD dibujo de la cosa
	ld hl,0000ah		;8f4f   ; +0x0A otra cuenta
	add hl,de			;8f52
	push de			;8f53   ; se guarda el segundo parametro
	push hl			;8f54
	ld a,(hl)			;8f55
	ld b,0c0h		;8f56   ; entre 192
	ex de,hl			;8f58
	ld (0d041h),hl		;8f59   ; 0xD041 cosa
	call divide_a		;8f5c   ; divide_a: A entre B
	pop hl			;8f5f
	ld (hl),b			;8f60
	ld a,b			;8f61
	cp 060h		;8f62   ; menos de 96?
	jp nc,L_8F6D		;8f64   ; medio ciclo baja
	ld hl,0ffffh		;8f67   ; si se cumple, 0xffff
	jp L_8F70		;8f6a
L_8F6D:
	ld hl,00001h		;8f6d   ; si no, 0x0001
L_8F70:
	ld c,l			;8f70
	ld hl,(0d041h)		;8f71   ; 0xD041 cosa
	ex de,hl			;8f74
	ex de,hl			;8f75
	ld de,00000h		;8f76   ; 0x0000 a lo ancho
	call 07ab9h		;8f79   ; flota
	pop de			;8f7c
	ld hl,0000ah		;8f7d   ; +0x0A otra cuenta
	add hl,de			;8f80
	inc (hl)			;8f81   ; uno mas: otra cuenta
L_8F82:
	ex de,hl			;8f82
	call 07cb4h		;8f83   ; a quien toque
	ret			;8f86
tirador:		; Cosa 0 de KANO: anda y tira una cosa 3 cada 64 pasos con la capa abierta
	push hl			;8f87
	inc hl			;8f88   ; dos bytes mas alla
	inc hl			;8f89
	ld a,(hl)			;8f8a
	ld (0d045h),a		;8f8b   ; 0xD045 hacia donde mira
	pop hl			;8f8e
	ld (0d043h),hl		;8f8f   ; 0xD043 cosa
	inc hl			;8f92
	ld a,(hl)			;8f93
	add a,010h		;8f94
	push de			;8f96   ; se guarda el segundo parametro
	ld e,a			;8f97
	ld hl,(0d043h)		;8f98   ; 0xD043 cosa
	push hl			;8f9b
	call 07918h		;8f9c   ; cae si no hay suelo
	pop hl			;8f9f
	push hl			;8fa0
	or a			;8fa1   ; 0?
	jp nz,L_8FCA		;8fa2   ; cayendo no avanza
	push hl			;8fa5
	ld a,(0d045h)		;8fa6   ; 0xD045 hacia donde mira
	cp 001h		;8fa9   ; es 1?
	jp nz,L_8FB4		;8fab
	ld hl,00002h		;8fae   ; dos a la derecha
	jp L_8FB7		;8fb1
L_8FB4:
	ld hl,0fffeh		;8fb4   ; dos a la izquierda
L_8FB7:
	ex de,hl			;8fb7
	pop hl			;8fb8
	push af			;8fb9
	push hl			;8fba
	call 07971h		;8fbb   ; si cabe
	pop hl			;8fbe
	pop de			;8fbf
	ld e,d			;8fc0
	or a			;8fc1   ; 0?
	jp nz,L_8FCA		;8fc2
	xor a			;8fc5
	sub e			;8fc6
	inc hl			;8fc7   ; dos bytes mas alla
	inc hl			;8fc8
	ld (hl),a			;8fc9   ; choca: se da la vuelta
L_8FCA:
	pop hl			;8fca
	call 07cb4h		;8fcb   ; a quien toque
	dec sp			;8fce   ; recupera A de la pila
	pop af			;8fcf
	inc sp			;8fd0
	rrca			;8fd1   ; entre 8
	rrca			;8fd2
	rrca			;8fd3
	and 01fh		;8fd4
	and 001h		;8fd6
	ld e,a			;8fd8
	ld l,e			;8fd9
	ld h,000h		;8fda
	add hl,hl			;8fdc   ; por 2: la tabla es de palabras
	ld bc,0c2a2h		;8fdd   ; 0xC2A2 dibujos de la cosa 0
	add hl,bc			;8fe0
	ld a,(hl)			;8fe1   ; la palabra a la que apunta
	inc hl			;8fe2
	ld h,(hl)			;8fe3
	ld l,a			;8fe4
	ld (0cefdh),hl		;8fe5   ; 0xCEFD dibujo de la cosa
	inc e			;8fe8   ; e es 0?
	dec e			;8fe9
	ret z			;8fea   ; con la capa cerrada no tira
	ld hl,(0d043h)		;8feb   ; 0xD043 cosa
	ex de,hl			;8fee
	ld hl,00009h		;8fef   ; +0x09 cuenta propia
	add hl,de			;8ff2
	inc (hl)			;8ff3   ; uno mas: cuenta propia
	ld a,(hl)			;8ff4
	dec a			;8ff5
	and 03fh		;8ff6
	ret nz			;8ff8   ; uno de cada 64
	ld hl,00001h		;8ff9   ; +0x01 Y
	add hl,de			;8ffc
	ld l,(hl)			;8ffd
	push hl			;8ffe
	ld hl,00017h		;8fff   ; +0x17 X
	add hl,de			;9002
	ld c,(hl)			;9003   ; la palabra a la que apunta
	inc hl			;9004
	ld b,(hl)			;9005
	ld e,001h		;9006   ; estado 0x01
	ld a,003h		;9008   ; cosa 3
	call 0755bh		;900a   ; sale de el
	pop bc			;900d
	ret			;900e

; ----------------------------------------------------------------------
; DATOS zigzag_t: Lo que sube o baja en cada cuarto
;   0x900f..0x9013  (4 bytes)
DATA_zigzag_t:
	defb 0feh,002h,000h,000h	; 900f

; ======================================================================
; CODIGO 0x9013..0x9279  (614 bytes)
; ======================================================================


zigzag:		; Cosa 1 de UTTAR: 52 pasos en zigzag
	ld a,e			;9013
	ex de,hl			;9014
	cp 034h		;9015   ; 52 pasos
	jp c,L_9020		;9017
	ld hl,00004h		;901a   ; +0x04 cuenta
	add hl,de			;901d
	ld (hl),0ffh		;901e   ; cuenta = 0xFF
L_9020:
	rrca			;9020   ; entre 4
	rrca			;9021
	and 03fh		;9022
	push af			;9024
	and 001h		;9025
	ld l,a			;9027   ; A, a 16 bits
	ld h,000h		;9028
	add hl,hl			;902a   ; por 2: la tabla es de palabras
	ld bc,0c2b2h		;902b   ; 0xC2B2 dibujos de la cosa 1
	add hl,bc			;902e
	ld a,(hl)			;902f   ; la palabra a la que apunta
	inc hl			;9030
	ld h,(hl)			;9031
	ld l,a			;9032
	ld (0cefdh),hl		;9033   ; 0xCEFD dibujo de la cosa
	pop af			;9036
	rrca			;9037   ; entre 4
	rrca			;9038
	and 03fh		;9039
	ld l,a			;903b   ; A, a 16 bits
	ld h,000h		;903c
	ld bc,0900fh		;903e   ; zigzag_t: Lo que sube o baja en cada cuarto
	add hl,bc			;9041
	ld c,(hl)			;9042   ; lo que sube o baja
	push de			;9043   ; se guarda el segundo parametro
	push af			;9044
	ld hl,00002h		;9045   ; +0x02 hacia donde va
	add hl,de			;9048
	ld a,(hl)			;9049
	dec a			;904a   ; 1?
	jp nz,L_9053		;904b
	ld a,001h		;904e   ; 1 si se cumple
	jp L_9054		;9050
L_9053:
	xor a			;9053   ; 0 si no
L_9054:
	ld h,a			;9054
	pop af			;9055
	cp 002h		;9056   ; menos de 2?
	jp nc,L_9060		;9058   ; la primera mitad
	ld a,001h		;905b   ; 1 si se cumple
	jp L_9061		;905d
L_9060:
	xor a			;9060   ; 0 si no
L_9061:
	xor h			;9061
	jp z,L_906B		;9062
	ld hl,0fffeh		;9065   ; si se cumple, 0xfffe
	jp L_906E		;9068
L_906B:
	ld hl,00002h		;906b   ; si no, 0x0002
L_906E:
	push hl			;906e
	ex de,hl			;906f
	pop de			;9070
	call 07ab9h		;9071   ; dos puntos a cada lado
	pop hl			;9074
	call 07cb4h		;9075   ; a quien toque
	ret			;9078
bumeranero:		; Cosa 0 de ABEBA: va y viene, y cada 128 pasos tira un bumeran
	ld (0d046h),hl		;9079   ; 0xD046 cosa
	push hl			;907c
	inc hl			;907d   ; dos bytes mas alla
	inc hl			;907e
	ld a,(hl)			;907f
	dec a			;9080   ; 1?
	jp nz,L_9089		;9081
	ld a,001h		;9084   ; 1 si se cumple
	jp L_908A		;9086
L_9089:
	xor a			;9089   ; 0 si no
L_908A:
	ld (0d049h),a		;908a   ; 0xD049 mira a la derecha
	add a,a			;908d   ; por 4
	add a,a			;908e
	ld h,a			;908f
	ld a,e			;9090
	rrca			;9091   ; entre 8
	rrca			;9092
	rrca			;9093
	and 01fh		;9094
	and 001h		;9096
	add a,h			;9098
	ld l,a			;9099   ; A, a 16 bits
	ld h,000h		;909a
	add hl,hl			;909c   ; por 2: la tabla es de palabras
	ld bc,0c2a2h		;909d   ; 0xC2A2 dibujos de la cosa 0
	add hl,bc			;90a0
	ld a,(hl)			;90a1   ; la palabra a la que apunta
	inc hl			;90a2
	ld h,(hl)			;90a3
	ld l,a			;90a4
	ld (0cefdh),hl		;90a5   ; 0xCEFD dibujo de la cosa
	pop hl			;90a8
	ld a,e			;90a9
	ld (0d048h),a		;90aa   ; 0xD048 cuenta
	ld e,004h		;90ad   ; 4 puntos
	push hl			;90af
	call 07a15h		;90b0   ; cae si no hay suelo
	ld hl,(0d049h)		;90b3   ; 0xD049 mira a la derecha
	push af			;90b6
	ld a,(0d048h)		;90b7   ; 0xD048 cuenta
	ld e,a			;90ba
	pop af			;90bb
	ld d,e			;90bc
	push de			;90bd   ; se guarda el segundo parametro
	or a			;90be   ; 0?
	jp nz,L_90F7		;90bf   ; cayendo no avanza
	ld a,e			;90c2
	and 07fh		;90c3
	cp 048h		;90c5   ; 72 pasos para un lado
	jp nc,L_90E2		;90c7
	inc l			;90ca   ; L es 0?
	dec l			;90cb
	jp z,L_90D5		;90cc
	ld hl,00001h		;90cf   ; si se cumple, 0x0001
	jp L_90D8		;90d2
L_90D5:
	ld hl,0ffffh		;90d5   ; si no, 0xffff
L_90D8:
	ex de,hl			;90d8
	ld hl,(0d046h)		;90d9   ; 0xD046 cosa
	call 07971h		;90dc   ; b01 anda: La cosa avanza DE puntos si cabe
	jp L_90F7		;90df
L_90E2:
	inc l			;90e2   ; 56 para el otro
	dec l			;90e3
	jp z,L_90ED		;90e4
	ld hl,0ffffh		;90e7   ; si se cumple, 0xffff
	jp L_90F0		;90ea
L_90ED:
	ld hl,00001h		;90ed   ; si no, 0x0001
L_90F0:
	ex de,hl			;90f0
	ld hl,(0d046h)		;90f1   ; 0xD046 cosa
	call 07971h		;90f4   ; b01 anda: La cosa avanza DE puntos si cabe
L_90F7:
	pop af			;90f7
	and 07fh		;90f8
	pop bc			;90fa
	or a			;90fb   ; 0?
	jp nz,L_9131		;90fc   ; uno de cada 128
	ld hl,00001h		;90ff   ; +0x01 Y
	add hl,bc			;9102
	ld l,(hl)			;9103
	push bc			;9104
	push hl			;9105
	ld hl,00017h		;9106   ; +0x17 X
	add hl,bc			;9109
	ld c,(hl)			;910a   ; la palabra a la que apunta
	inc hl			;910b
	ld b,(hl)			;910c
	ld e,002h		;910d   ; estado 0x02
	ld a,005h		;910f   ; cosa 5
	call 0755bh		;9111   ; sale de el
	pop bc			;9114   ; quita los parametros de la pila
	pop bc			;9115
	or a			;9116   ; 0?
	jp z,L_9131		;9117   ; no cabian mas
	push bc			;911a
	ld hl,(0cef8h)		;911b   ; 0xCEF8 la cosa recien creada
	ld bc,0001bh		;911e   ; el bumeran se acuerda de quien lo ha tirado
	add hl,bc			;9121
	pop bc			;9122
	ld (hl),c			;9123   ; a quien la ha tirado
	inc hl			;9124
	ld (hl),b			;9125
	ld hl,00002h		;9126   ; +0x02 hacia donde va
	add hl,bc			;9129
	ld a,(hl)			;912a
	ld hl,(0cef8h)		;912b   ; 0xCEF8 la cosa recien creada
	inc hl			;912e   ; dos bytes mas alla
	inc hl			;912f
	ld (hl),a			;9130
L_9131:
	ld l,c			;9131
	ld h,b			;9132
	call 07cb4h		;9133   ; a quien toque
	ret			;9136
bumeran:		; Cosa 5 de ABEBA: 22 pasos de ida, cada vez mas despacio, y vuelta
	ld a,e			;9137
	ex de,hl			;9138
	push af			;9139
	rrca			;913a   ; entre 2
	and 07fh		;913b
	and 003h		;913d
	ld l,a			;913f   ; A, a 16 bits
	ld h,000h		;9140
	add hl,hl			;9142   ; por 2: la tabla es de palabras
	ld bc,0c2dah		;9143   ; 0xC2DA dibujos de la cosa 5
	add hl,bc			;9146
	ld a,(hl)			;9147   ; la palabra a la que apunta
	inc hl			;9148
	ld h,(hl)			;9149
	ld l,a			;914a
	ld (0cefdh),hl		;914b   ; 0xCEFD dibujo de la cosa
	pop af			;914e
	push de			;914f   ; se guarda el segundo parametro
	cp 016h		;9150   ; de ida
	jp nc,L_917D		;9152
	rrca			;9155   ; entre 2
	and 07fh		;9156
	ld b,a			;9158
	ld a,00ah		;9159
	sub b			;915b
	ld c,a			;915c   ; A, a 16 bits
	ld b,000h		;915d
	ld hl,00002h		;915f   ; +0x02 hacia donde va
	add hl,de			;9162
	ld a,(hl)			;9163
	dec a			;9164   ; 1?
	jp z,L_9172		;9165
	ld a,c			;9168   ; hacia la izquierda
	cpl			;9169
	ld l,a			;916a
	ld a,b			;916b
	cpl			;916c
	ld h,a			;916d
	inc hl			;916e
	jp L_9174		;916f
L_9172:
	ld l,c			;9172
	ld h,b			;9173
L_9174:
	push hl			;9174
	ex de,hl			;9175
	pop de			;9176
	call 07af0h		;9177   ; cada paso avanza menos
	jp L_91D7		;917a
L_917D:
	sub 016h		;917d
	rrca			;917f   ; entre 2
	and 07fh		;9180
	ld c,a			;9182   ; A, a 16 bits
	ld b,000h		;9183
	ld a,c			;9185   ; compara BC con 0x000b
	sub 00bh		;9186
	ld a,b			;9188
	sbc a,000h		;9189
	jp c,L_9191		;918b
	ld bc,0000ah		;918e   ; como mucho diez
L_9191:
	ld hl,00002h		;9191   ; +0x02 hacia donde va
	add hl,de			;9194
	ld a,(hl)			;9195
	dec a			;9196   ; 1?
	jp nz,L_91A4		;9197
	ld a,c			;919a   ; de vuelta, al reves
	cpl			;919b
	ld l,a			;919c
	ld a,b			;919d
	cpl			;919e
	ld h,a			;919f
	inc hl			;91a0
	jp L_91A6		;91a1
L_91A4:
	ld l,c			;91a4
	ld h,b			;91a5
L_91A6:
	push de			;91a6   ; se guarda el segundo parametro
	push hl			;91a7
	ex de,hl			;91a8
	pop de			;91a9
	call 07af0h		;91aa   ; cada paso avanza mas
	pop de			;91ad
	ld hl,0001bh		;91ae   ; +0x1B quien la ha tirado
	add hl,de			;91b1
	ld c,(hl)			;91b2   ; la palabra a la que apunta
	inc hl			;91b3
	ld b,(hl)			;91b4
	ld hl,00017h		;91b5   ; +0x17 X
	add hl,bc			;91b8
	ld c,(hl)			;91b9   ; la palabra a la que apunta
	inc hl			;91ba
	ld b,(hl)			;91bb
	ld hl,00017h		;91bc   ; +0x17 X
	add hl,de			;91bf
	ld a,c			;91c0   ; resta de 16 bits
	sub (hl)			;91c1
	ld c,a			;91c2
	inc hl			;91c3
	ld a,b			;91c4
	sbc a,(hl)			;91c5
	ld b,a			;91c6
	ld hl,0000fh		;91c7
	add hl,bc			;91ca
	ld a,l			;91cb   ; compara HL con 0x001f
	sub 01fh		;91cc
	ld a,h			;91ce
	sbc a,000h		;91cf
	jp nc,L_91D7		;91d1   ; no esta con su dueno
	ld a,00eh		;91d4   ; lo ha recogido
	ld (de),a			;91d6
L_91D7:
	pop hl			;91d7
	call 07cb4h		;91d8   ; a quien toque
	ret			;91db
tambaleo:		; Cosa 0 de PADAN: cuatro pasos adelante por cada uno atras
	ld (0d04ah),hl		;91dc   ; 0xD04A cosa
	push hl			;91df
	inc hl			;91e0   ; dos bytes mas alla
	inc hl			;91e1
	ld a,(hl)			;91e2
	dec a			;91e3   ; 1?
	jp nz,L_91EC		;91e4
	ld a,001h		;91e7   ; 1 si se cumple
	jp L_91ED		;91e9
L_91EC:
	xor a			;91ec   ; 0 si no
L_91ED:
	ld (0d04dh),a		;91ed   ; 0xD04D mira a la derecha
	add a,a			;91f0   ; por 4
	add a,a			;91f1
	ld h,a			;91f2
	ld a,e			;91f3
	rrca			;91f4   ; entre 8
	rrca			;91f5
	rrca			;91f6
	and 01fh		;91f7
	and 001h		;91f9
	add a,h			;91fb
	ld l,a			;91fc   ; A, a 16 bits
	ld h,000h		;91fd
	add hl,hl			;91ff   ; por 2: la tabla es de palabras
	ld bc,0c2a2h		;9200   ; 0xC2A2 dibujos de la cosa 0
	add hl,bc			;9203
	ld a,(hl)			;9204   ; la palabra a la que apunta
	inc hl			;9205
	ld h,(hl)			;9206
	ld l,a			;9207
	ld (0cefdh),hl		;9208   ; 0xCEFD dibujo de la cosa
	pop hl			;920b
	push hl			;920c
	inc hl			;920d
	ld a,(hl)			;920e
	add a,010h		;920f
	ld hl,0d04ch		;9211   ; 0xD04C cuenta
	ld (hl),e			;9214
	ld e,a			;9215
	pop hl			;9216
	push hl			;9217
	call 07918h		;9218   ; cae si no hay suelo
	ld hl,(0d04dh)		;921b   ; 0xD04D mira a la derecha
	push af			;921e
	ld a,(0d04ch)		;921f   ; 0xD04C cuenta
	ld e,a			;9222
	pop af			;9223
	or a			;9224   ; 0?
	jp nz,L_9274		;9225   ; cayendo no avanza
	ld a,e			;9228
	and 01fh		;9229
	cp 018h		;922b   ; 24 pasos adelante
	jp c,L_9248		;922d
	inc l			;9230   ; L es 0?
	dec l			;9231
	jp z,L_923B		;9232
	ld hl,0fffeh		;9235   ; y ocho atras
	jp L_923E		;9238
L_923B:
	ld hl,00002h		;923b   ; si no, 0x0002
L_923E:
	ex de,hl			;923e
	ld hl,(0d04ah)		;923f   ; 0xD04A cosa
	call 07971h		;9242   ; atras
	jp L_9274		;9245
L_9248:
	inc l			;9248   ; L es 0?
	dec l			;9249
	jp z,L_9253		;924a
	ld hl,00002h		;924d   ; dos a la derecha
	jp L_9256		;9250
L_9253:
	ld hl,0fffeh		;9253   ; dos a la izquierda
L_9256:
	ex de,hl			;9256
	ld hl,(0d04ah)		;9257   ; 0xD04A cosa
	push hl			;925a
	call 07971h		;925b   ; adelante
	pop de			;925e
	or a			;925f   ; 0?
	jp nz,L_9274		;9260   ; ha podido
	ld hl,00002h		;9263   ; +0x02 hacia donde va
	add hl,de			;9266
	xor a			;9267   ; 0
	sub (hl)			;9268   ; menos hacia donde va
	ld hl,00002h		;9269   ; +0x02 hacia donde va
	add hl,de			;926c
	ld (hl),a			;926d   ; choca: se da la vuelta
	ld hl,00004h		;926e   ; +0x04 cuenta
	add hl,de			;9271
	ld (hl),0ffh		;9272   ; cuenta = 0xFF
L_9274:
	pop hl			;9274
	call 07cb4h		;9275   ; a quien toque
	ret			;9278

; ----------------------------------------------------------------------
; DATOS patinador_t: El salto del patinador
;   0x9279..0x928f  (22 bytes)
DATA_patinador_t:
	defb 0f8h,0f8h,0f9h,0fah,0fbh,0fch,0fch,0fdh,0feh,0ffh,000h,000h,001h,002h,003h,004h,004h,005h,006h,007h,008h,008h	; 9279  ......................

; ----------------------------------------------------------------------
; DATOS patinador_2_t: Su segundo salto
;   0x928f..0x929f  (16 bytes)
DATA_patinador_2_t:
	defb 0fah,0fbh,0fbh,0fch,0fdh,0feh,0ffh,000h,000h,001h,002h,003h,004h,005h,005h,006h	; 928f  ................

; ======================================================================
; CODIGO 0x929f..0x9e7b  (3036 bytes)
; ======================================================================


patinador:		; Cosa 1 de GOBY: tres saltos distintos y vuelta a empezar. Tambien esta apuntada como cosa 5 de UTTAR, pero ningun mapa la lleva
	ld (0d04eh),hl		;929f   ; 0xD04E cosa
	ld a,e			;92a2
	rrca			;92a3   ; entre 4
	rrca			;92a4
	and 03fh		;92a5
	and 001h		;92a7
	ld (0d052h),a		;92a9   ; 0xD052 dibujo
	push hl			;92ac
	inc hl			;92ad   ; dos bytes mas alla
	inc hl			;92ae
	ld a,(hl)			;92af
	ld (0d051h),a		;92b0   ; 0xD051 hacia donde mira
	pop hl			;92b3
	ld a,(hl)			;92b4
	push hl			;92b5
	dec a			;92b6   ; 1?
	jp nz,L_9324		;92b7   ; en otro estado
	ld a,e			;92ba
	push hl			;92bb
	cp 016h		;92bc   ; la tabla dura 22 pasos
	jp nc,L_92D4		;92be
	push hl			;92c1
	ld l,e			;92c2
	ld h,000h		;92c3
	ld bc,09279h		;92c5   ; patinador_t: El salto del patinador
	add hl,bc			;92c8
	ld e,(hl)			;92c9
	pop hl			;92ca
	call 07a15h		;92cb   ; sube y baja
	ld (0d050h),a		;92ce   ; 0xD050 ha subido o bajado
	jp L_92F4		;92d1
L_92D4:
	ld e,008h		;92d4   ; 8 puntos
	call 07a15h		;92d6   ; y luego cae
	ld (0d050h),a		;92d9   ; 0xD050 ha subido o bajado
	or a			;92dc   ; 0?
	jp nz,L_92F4		;92dd   ; aun no hay suelo
	ld a,002h		;92e0
	ld hl,(0d04eh)		;92e2   ; 0xD04E cosa
	ld (hl),a			;92e5
	push hl			;92e6
	inc hl			;92e7   ; dos bytes mas alla
	inc hl			;92e8
	inc hl			;92e9   ; dos bytes mas alla
	inc hl			;92ea
	ld (hl),0ffh		;92eb   ; en el suelo
	pop hl			;92ed
	ld bc,00009h		;92ee   ; +0x09 cuenta propia
	add hl,bc			;92f1
	ld (hl),000h		;92f2   ; cuenta propia = 0x00
L_92F4:
	ld a,(0d051h)		;92f4   ; 0xD051 hacia donde mira
	cp 001h		;92f7   ; es 1?
	jp nz,L_9302		;92f9
	ld hl,00002h		;92fc   ; dos a la derecha
	jp L_9305		;92ff
L_9302:
	ld hl,0fffeh		;9302   ; dos a la izquierda
L_9305:
	ex de,hl			;9305
	pop hl			;9306
	push af			;9307
	call 07971h		;9308   ; avanza
	pop de			;930b
	ld e,d			;930c
	or a			;930d   ; 0?
	jp nz,L_93A0		;930e   ; ha podido
	ld hl,(0d050h)		;9311   ; 0xD050 ha subido o bajado
	inc l			;9314   ; L es 0?
	dec l			;9315
	jp nz,L_93A0		;9316   ; en el aire no se da la vuelta
	xor a			;9319
	sub e			;931a
	ld hl,(0d04eh)		;931b   ; 0xD04E cosa
	inc hl			;931e   ; dos bytes mas alla
	inc hl			;931f
	ld (hl),a			;9320   ; choca: se da la vuelta
	jp L_93A0		;9321
L_9324:
	ld a,(hl)			;9324
	cp 002h		;9325   ; es 2?
	jp nz,L_9355		;9327
	ld a,e			;932a
	cp 003h		;932b   ; tres pasos agachado
	jp c,L_934D		;932d
	push hl			;9330
	ld bc,00009h		;9331   ; +0x09 cuenta propia
	add hl,bc			;9334
	ld a,(hl)			;9335
	cp 002h		;9336   ; menos de 2?
	jp c,L_9341		;9338
	ld hl,00001h		;933b   ; a los dos saltos altos, 1
	jp L_9344		;933e
L_9341:
	ld hl,00003h		;9341   ; 3: salto corto
L_9344:
	ld a,l			;9344
	pop hl			;9345
	ld (hl),a			;9346
	inc hl			;9347   ; dos bytes mas alla
	inc hl			;9348
	inc hl			;9349   ; dos bytes mas alla
	inc hl			;934a
	ld (hl),0ffh		;934b
L_934D:
	ld a,002h		;934d   ; el dibujo de agachado
	ld (0d052h),a		;934f   ; 0xD052 dibujo
	jp L_93A0		;9352
L_9355:
	ld a,(hl)			;9355
	cp 003h		;9356   ; es 3?
	jp nz,L_93A0		;9358
	ld a,e			;935b
	push hl			;935c
	cp 010h		;935d   ; la tabla dura 16 pasos
	jp nc,L_9372		;935f
	push hl			;9362
	ld l,e			;9363
	ld h,000h		;9364
	ld bc,0928fh		;9366   ; patinador_2_t: Su segundo salto
	add hl,bc			;9369
	ld e,(hl)			;936a
	pop hl			;936b
	call 07a15h		;936c   ; b01 sube_baja: La cosa sube o baja E puntos si cabe
	jp L_938B		;936f
L_9372:
	ld e,008h		;9372   ; 8 puntos
	push hl			;9374
	call 07a15h		;9375   ; y luego cae
	pop de			;9378
	or a			;9379   ; 0?
	jp nz,L_938B		;937a
	ld a,002h		;937d
	ld (de),a			;937f
	ld hl,00004h		;9380   ; +0x04 cuenta
	add hl,de			;9383
	ld (hl),0ffh		;9384   ; cuenta = 0xFF
	ld hl,00009h		;9386   ; +0x09 cuenta propia
	add hl,de			;9389
	inc (hl)			;938a   ; un salto mas
L_938B:
	ld a,(0d051h)		;938b   ; 0xD051 hacia donde mira
	dec a			;938e   ; 1?
	jp nz,L_9398		;938f
	ld hl,0ffffh		;9392   ; uno atras
	jp L_939B		;9395
L_9398:
	ld hl,00001h		;9398   ; o al reves
L_939B:
	ex de,hl			;939b
	pop hl			;939c
	call 07971h		;939d   ; avanza
L_93A0:
	ld a,(0cf14h)		;93a0   ; 0xCF14 etapa, desde 0
	pop hl			;93a3
	push hl			;93a4
	cp 007h		;93a5   ; es 7?
	jp nz,L_93C2		;93a7
	ld a,(0d051h)		;93aa   ; 0xD051 hacia donde mira
	inc a			;93ad
	add a,a			;93ae   ; por 2
	ld hl,(0d052h)		;93af   ; 0xD052 dibujo
	add a,l			;93b2
	ld l,a			;93b3   ; A, a 16 bits
	ld h,000h		;93b4
	add hl,hl			;93b6   ; por 2: la tabla es de palabras
	ld bc,0c2b2h		;93b7   ; 0xC2B2 dibujos de la cosa 1
	add hl,bc			;93ba
	ld a,(hl)			;93bb   ; la palabra a la que apunta
	inc hl			;93bc
	ld h,(hl)			;93bd
	ld l,a			;93be
	jp L_93D1		;93bf
L_93C2:
	ld a,(hl)			;93c2
	and 001h		;93c3
	ld l,a			;93c5   ; A, a 16 bits
	ld h,000h		;93c6
	add hl,hl			;93c8   ; por 2: la tabla es de palabras
	ld bc,0c2c2h		;93c9   ; 0xC2C2 dibujos de la cosa 2
	add hl,bc			;93cc
	ld a,(hl)			;93cd   ; la palabra a la que apunta
	inc hl			;93ce
	ld h,(hl)			;93cf
	ld l,a			;93d0
L_93D1:
	ld (0cefdh),hl		;93d1   ; 0xCEFD dibujo de la cosa
	pop hl			;93d4
	call 07cb4h		;93d5   ; a quien toque
	ret			;93d8
carambano:		; Cosa 5 de GOBY: cae del techo, 6 puntos por paso, y vuelve a caer
	push hl			;93d9
	ld a,e			;93da
	rrca			;93db   ; entre 4
	rrca			;93dc
	and 03fh		;93dd
	and 001h		;93df
	ld l,a			;93e1   ; A, a 16 bits
	ld h,000h		;93e2
	add hl,hl			;93e4   ; por 2: la tabla es de palabras
	ld bc,0c2dah		;93e5   ; 0xC2DA dibujos de la cosa 5
	add hl,bc			;93e8
	ld a,(hl)			;93e9   ; la palabra a la que apunta
	inc hl			;93ea
	ld h,(hl)			;93eb
	ld l,a			;93ec
	ld (0cefdh),hl		;93ed   ; 0xCEFD dibujo de la cosa
	pop hl			;93f0
	ld e,006h		;93f1   ; 6 puntos
	push hl			;93f3
	call 07a15h		;93f4   ; cae
	pop hl			;93f7
	push hl			;93f8
	or a			;93f9   ; 0?
	jp nz,L_9400		;93fa
	inc hl			;93fd
	ld (hl),000h		;93fe   ; en el suelo: arriba otra vez
L_9400:
	pop hl			;9400
	call 07cb4h		;9401   ; a quien toque
	ret			;9404

; ----------------------------------------------------------------------
; ===== EL CORREDOR DEL ORDENADOR =====
; ----------------------------------------------------------------------
ordenador:		; Decide el mando y los botones del corredor HL; E, la cuenta de pasos
	ld a,e			;9405
	ld (0d055h),a		;9406   ; 0xD055 cuenta
	ex de,hl			;9409
	ex de,hl			;940a
	ld (0d053h),hl		;940b   ; 0xD053 corredor
	ex de,hl			;940e
	ld hl,00020h		;940f   ; +0x20 boton 2 del ordenador
	add hl,de			;9412
	ld (hl),000h		;9413   ; boton 2 del ordenador = 0x00
	ld l,e			;9415
	ld h,d			;9416
	ld a,(hl)			;9417   ; la palabra a la que apunta
	inc hl			;9418
	ld h,(hl)			;9419
	ld l,a			;941a
	ld (0d056h),hl		;941b   ; 0xD056 X
	push hl			;941e
	ld hl,00008h		;941f   ; +0x08 Y
	add hl,de			;9422
	ld a,(hl)			;9423
	ld (0d05ah),a		;9424   ; 0xD05A Y
	ld hl,0001dh		;9427   ; +0x1D torpeza: siempre 0
	add hl,de			;942a
	push af			;942b
	ld a,(hl)			;942c
	add a,007h		;942d   ; cada cuanto piensa: mas a menudo en los niveles 2 y 3
	rrca			;942f   ; entre 8
	rrca			;9430
	rrca			;9431
	and 01fh		;9432
	ld l,a			;9434
	ld e,l			;9435
	ld a,(0cf24h)		;9436   ; 0xCF24 nivel del ordenador
	cp 002h		;9439   ; es 2?
	jp nz,L_9443		;943b
	ld e,003h		;943e   ; nivel 2: decide el rumbo el doble de veces
	jp L_944D		;9440
L_9443:
	ld a,(0cf24h)		;9443   ; 0xCF24 nivel del ordenador
	cp 003h		;9446   ; es 3?
	jp nz,L_944D		;9448
	ld l,003h		;944b   ; nivel 3: mira a los enemigos el doble de veces
L_944D:
	ld b,l			;944d
	ld hl,0001fh		;944e
	call entre_hl		;9451   ; 31, 15 o 3 segun el nivel
	ld a,(0d055h)		;9454   ; 0xD055 cuenta
	and l			;9457
	and 007h		;9458
	pop hl			;945a
	ld l,h			;945b
	pop bc			;945c
	or a			;945d   ; 0?
	jp nz,L_949A		;945e   ; no le toca mirar a los enemigos
	push hl			;9461
	ld hl,(0d053h)		;9462   ; 0xD053 corredor
	ex de,hl			;9465
	ld hl,0001fh		;9466   ; +0x1F boton 1 del ordenador
	add hl,de			;9469
	ld a,(hl)			;946a
	and 0fdh		;946b
	ld (hl),a			;946d   ; a boton 1 del ordenador
	ld hl,00014h		;946e   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;9471
	ld a,(hl)			;9472
	pop hl			;9473
	cp 002h		;9474   ; con leche o frasco azul no le hacen falta
	jp nc,ordenador_huecos		;9476   ; con poder, ni los mira
	push hl			;9479
	ld hl,0000eh		;947a   ; +0x0E hacia donde mira
	add hl,de			;947d
	ld a,(hl)			;947e
	pop hl			;947f
	dec a			;9480   ; 1?
	jp nz,L_948E		;9481   ; corre a la izquierda
	ld e,l			;9484
	ld hl,(0d056h)		;9485   ; 0xD056 X
	call mira_derecha		;9488   ; mira_derecha: Hay un enemigo delante, yendo a la derecha
	jp L_9495		;948b
L_948E:
	ld e,l			;948e
	ld hl,(0d056h)		;948f   ; 0xD056 X
	call mira_izquierda		;9492   ; mira_izquierda: Lo mismo yendo a la izquierda
L_9495:
	or a			;9495   ; 0?
	jp z,ordenador_huecos		;9496   ; ordenador_huecos: Corriendo a la derecha, salta si delante hay un hueco sin suelo
	ret			;9499   ; hay uno: ya sabe que hacer
L_949A:
	push bc			;949a
	push hl			;949b
	ld b,e			;949c
	ld hl,0000fh		;949d
	call entre_hl		;94a0   ; y el rumbo, la mitad de veces
	ld a,(0d055h)		;94a3   ; 0xD055 cuenta
	and l			;94a6
	pop de			;94a7
	pop bc			;94a8
	dec a			;94a9   ; 1?
	jp nz,L_9546		;94aa   ; no le toca mirar al otro
	push bc			;94ad
	ld hl,(0d053h)		;94ae   ; 0xD053 corredor
	ex de,hl			;94b1
	ld hl,0001fh		;94b2   ; +0x1F boton 1 del ordenador
	add hl,de			;94b5
	ld a,(hl)			;94b6
	and 0fbh		;94b7
	ld (hl),a			;94b9   ; a boton 1 del ordenador
	ld hl,(0cd02h)		;94ba   ; 0xCD02 el otro
	ld (0d058h),hl		;94bd   ; 0xD058 el otro
	push hl			;94c0
	ld bc,0000ah		;94c1   ; +0x0A estado
	add hl,bc			;94c4
	ld a,(hl)			;94c5
	pop hl			;94c6
	pop bc			;94c7
	cp 00bh		;94c8   ; el otro ya esta en el suelo
	jp nc,ordenador_huecos		;94ca   ; ordenador_huecos: Corriendo a la derecha, salta si delante hay un hueco sin suelo
	ld a,(hl)			;94cd
	sub c			;94ce
	ld c,a			;94cf
	inc hl			;94d0
	ld a,(hl)			;94d1
	sbc a,b			;94d2
	ld b,a			;94d3   ; cuanto le saca
	ld hl,0000eh		;94d4   ; +0x0E hacia donde mira
	add hl,de			;94d7
	ld a,(hl)			;94d8
	dec a			;94d9   ; 1?
	jp z,L_94E4		;94da   ; mira a la derecha
	ld a,c			;94dd   ; cambia de signo
	cpl			;94de
	ld c,a			;94df
	ld a,b			;94e0
	cpl			;94e1
	ld b,a			;94e2
	inc bc			;94e3
L_94E4:
	ld hl,00018h		;94e4   ; mirando a la izquierda, al reves
	add hl,de			;94e7
	ld e,(hl)			;94e8
	inc e			;94e9   ; e es 0?
	dec e			;94ea
	jp z,L_94F4		;94eb   ; con pelotas blancas tira desde 128 puntos
	ld hl,00080h		;94ee   ; si se cumple, 0x0080
	jp L_94F7		;94f1
L_94F4:
	ld hl,00030h		;94f4   ; sin ellas, a menos de 48
L_94F7:
	ld a,c			;94f7   ; compara dos numeros de 16 bits
	sub l			;94f8
	ld a,b			;94f9
	sbc a,h			;94fa
	jp nc,ordenador_huecos		;94fb   ; lejos
	inc e			;94fe   ; e es 0?
	dec e			;94ff
	jp nz,L_950C		;9500
	ld a,c			;9503   ; compara BC con 0x0018
	sub 018h		;9504   ; a menos de 24, patada
	ld a,b			;9506
	sbc a,000h		;9507
	jp nc,L_9528		;9509   ; a mas de 24
L_950C:
	ld hl,(0d058h)		;950c   ; 0xD058 el otro
	ld bc,00008h		;950f   ; +0x08 Y
	add hl,bc			;9512
	ld a,(hl)			;9513
	ld hl,(0d05ah)		;9514   ; 0xD05A Y
	sub l			;9517
	cp 018h		;9518   ; menos de 24?
	jp nc,L_9528		;951a   ; no esta a su altura
	ld hl,(0d053h)		;951d   ; 0xD053 corredor
	ex de,hl			;9520
	ld hl,00020h		;9521   ; +0x20 boton 2 del ordenador
	add hl,de			;9524
	ld (hl),001h		;9525   ; patada o pelota blanca
	ret			;9527
L_9528:
	ld hl,(0d058h)		;9528   ; 0xD058 el otro
	ld bc,00008h		;952b   ; +0x08 Y
	add hl,bc			;952e
	ld a,(hl)			;952f
	ld hl,(0d05ah)		;9530   ; 0xD05A Y
	sub l			;9533
	add a,010h		;9534
	cp 021h		;9536   ; menos de 33?
	jp nc,ordenador_huecos		;9538   ; no esta a su altura
	ld hl,(0d053h)		;953b   ; 0xD053 corredor
	ex de,hl			;953e
	ld hl,0001fh		;953f   ; +0x1F boton 1 del ordenador
	add hl,de			;9542
	ld (hl),004h		;9543   ; mas lejos, salta
	ret			;9545
L_9546:
	ld l,c			;9546
	ld h,b			;9547
	ld a,(0d055h)		;9548   ; 0xD055 cuenta
	and 003h		;954b
	cp 002h		;954d   ; es 2?
	jp nz,ordenador_huecos		;954f   ; tampoco le toca pensar el rumbo
	ld a,(0cdf3h)		;9552   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	cp 004h		;9555   ; la lleva alguien
	jp nc,L_956B		;9557   ; la pelota la lleva alguien
	call 07b3fh		;955a   ; b01 toca_pelota: 1 si
	or a			;955d   ; 0?
	jp z,L_956B		;955e   ; no la tiene al lado
	ld hl,(0d053h)		;9561   ; 5: abajo, a coger la pelota
	ld bc,0001eh		;9564   ; +0x1E mando del ordenador
	add hl,bc			;9567
	ld (hl),005h		;9568   ; mando del ordenador = 0x05
	ret			;956a
L_956B:
	ld a,(0cf24h)		;956b   ; 0xCF24 nivel del ordenador
	cp 002h		;956e   ; es 2?
	jp nz,L_9598		;9570
	ld hl,(0cd02h)		;9573   ; 0xCD02 el otro
	ex de,hl			;9576   ; el otro
	ld hl,(0d056h)		;9577   ; 0xD056 X
	ex de,hl			;957a
	ld a,e			;957b   ; resta de 16 bits
	sub (hl)			;957c
	ld c,a			;957d
	inc hl			;957e
	ld a,d			;957f
	sbc a,(hl)			;9580
	ld b,a			;9581
	ld a,c			;9582   ; compara BC con 0x0050
	sub 050h		;9583   ; nivel 2: a por el otro, si esta a menos de 80 puntos por detras
	ld a,b			;9585
	sbc a,000h		;9586
	jp nc,L_9598		;9588   ; lejos
	ld hl,(0cd02h)		;958b   ; 0xCD02 el otro
	ld bc,0000ah		;958e   ; +0x0A estado
	add hl,bc			;9591
	ld a,(hl)			;9592
	cp 00bh		;9593   ; golpeado
	jp c,L_95B3		;9595   ; el otro sigue en pie: a por el
L_9598:
	ld hl,(0d053h)		;9598   ; 0xD053 corredor
	ld bc,00013h		;959b   ; +0x13 lleva la pelota
	add hl,bc			;959e
	ld a,(hl)			;959f
	or a			;95a0   ; 0?
	jp nz,L_95B9		;95a1   ; la lleva: a la meta
	ld hl,(0ce0ah)		;95a4   ; 0xCE0A la pelota: X
	ex de,hl			;95a7
	ld hl,(0d056h)		;95a8   ; 0xD056 X
	ex de,hl			;95ab
	ld a,l			;95ac   ; compara dos numeros de 16 bits
	sub e			;95ad
	ld a,h			;95ae
	sbc a,d			;95af
	jp nc,L_95B9		;95b0   ; la pelota esta mas adelante
L_95B3:
	ld hl,00007h		;95b3   ; 7: izquierda
	jp L_95BC		;95b6
L_95B9:
	ld hl,00003h		;95b9   ; 3: derecha
L_95BC:
	ld a,l			;95bc
	ld hl,(0d053h)		;95bd   ; 0xD053 corredor
	ex de,hl			;95c0
	ld hl,0001eh		;95c1   ; +0x1E mando del ordenador
	add hl,de			;95c4
	ld (hl),a			;95c5   ; el rumbo
	ld hl,0001fh		;95c6   ; +0x1F boton 1 del ordenador
	add hl,de			;95c9
	ld a,(hl)			;95ca
	and 0feh		;95cb
	ld (hl),a			;95cd   ; suelta el boton 1
	ld hl,0001bh		;95ce   ; +0x1B ha chocado
	add hl,de			;95d1
	ld a,(hl)			;95d2
	or a			;95d3   ; 0?
	jp nz,ordenador_huecos		;95d4   ; no ha chocado
	ld hl,0001fh		;95d7   ; +0x1F boton 1 del ordenador
	add hl,de			;95da
	ld (hl),001h		;95db   ; ha chocado: salta
	ld a,(0cf16h)		;95dd   ; 0xCF16 estado del corredor
	sub 008h		;95e0
	cp 002h		;95e2   ; menos de 2?
	jp nc,L_95F8		;95e4
	ld hl,00010h		;95e7   ; +0x10 cuenta del estado
	add hl,de			;95ea
	ld a,(hl)			;95eb
	cp 008h		;95ec   ; menos de 8?
	jp c,ordenador_huecos		;95ee   ; recien saltado
	ld hl,00020h		;95f1   ; +0x20 boton 2 del ordenador
	add hl,de			;95f4
	ld (hl),001h		;95f5   ; patada en el aire
	ret			;95f7
L_95F8:
	push de			;95f8   ; se guarda el segundo parametro
	ld a,(0d05ah)		;95f9   ; 0xD05A Y
	rrca			;95fc   ; entre 16
	rrca			;95fd
	rrca			;95fe
	rrca			;95ff
	and 00fh		;9600
	dec a			;9602
	ld e,a			;9603
	ld hl,(0d056h)		;9604   ; 0xD056 X
	ld b,004h		;9607   ; 4 veces entre dos
	call entre_hl		;9609   ; entre_hl: HL dividido por dos, B veces
	call 05bd1h		;960c   ; hay algo a la altura de la cabeza?
	pop bc			;960f
	or a			;9610   ; 0?
	jp nz,ordenador_huecos		;9611   ; no
	ld hl,00020h		;9614   ; +0x20 boton 2 del ordenador
	add hl,bc			;9617
	ld (hl),001h		;9618   ; si hay sitio, patada
	ret			;961a
ordenador_huecos:		; Corriendo a la derecha, salta si delante hay un hueco sin suelo
	ld a,(0d055h)		;961b   ; 0xD055 cuenta
	and 001h		;961e
	ret z			;9620   ; uno si y otro no
	ld hl,(0d053h)		;9621   ; 0xD053 corredor
	ex de,hl			;9624
	ld hl,0000ah		;9625   ; +0x0A estado
	add hl,de			;9628
	ld a,(hl)			;9629
	cp 003h		;962a   ; corre a la derecha
	jp nz,L_965C		;962c   ; solo corriendo a la derecha
	ld c,e			;962f
	ld b,d			;9630
	ld a,(0d05ah)		;9631   ; 0xD05A Y
	cp 0d0h		;9634   ; menos de 208?
	ret nc			;9636   ; en el fondo no
	push bc			;9637
	rrca			;9638   ; entre 16
	rrca			;9639
	rrca			;963a
	rrca			;963b
	and 00fh		;963c
	inc a			;963e   ; la casilla de debajo de los pies
	inc a			;963f
	ld e,a			;9640
	ld hl,(0d056h)		;9641   ; 0xD056 X
	ld bc,00008h		;9644   ; +0x08 Y
	add hl,bc			;9647
	ld b,004h		;9648   ; 4 veces entre dos
	call entre_hl		;964a   ; entre_hl: HL dividido por dos, B veces
	call 05bd1h		;964d   ; hay suelo?
	pop bc			;9650
	or a			;9651
	ret z			;9652   ; si
	ld hl,0001fh		;9653   ; +0x1F boton 1 del ordenador
	add hl,bc			;9656
	ld a,(hl)			;9657
	or 008h		;9658
	ld (hl),a			;965a   ; salta
	ret			;965b
L_965C:
	ld hl,0001fh		;965c   ; +0x1F boton 1 del ordenador
	add hl,de			;965f
	ld a,(hl)			;9660
	and 008h		;9661
	ret z			;9663   ; no iba a saltar
	ld hl,00010h		;9664   ; +0x10 cuenta del estado
	add hl,de			;9667
	ld a,(hl)			;9668
	cp 008h		;9669   ; menos de 8?
	ret c			;966b   ; aguanta ocho pasos el boton
	ld hl,0001fh		;966c   ; +0x1F boton 1 del ordenador
	add hl,de			;966f
	ld a,(hl)			;9670
	and 0f7h		;9671
	ld (hl),a			;9673   ; y lo suelta
	ret			;9674
mira_derecha:		; Hay un enemigo delante, yendo a la derecha: a menos de 30, patada; hasta 64, salto
	ld a,e			;9675
	ld (0d05dh),a		;9676   ; 0xD05D Y
	ld (0d05bh),hl		;9679   ; 0xD05B X
	ld hl,0cdf3h		;967c   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	ld (0d05fh),hl		;967f   ; 0xD05F cosa
L_9682:
	ld hl,(0d05fh)		;9682   ; 0xD05F cosa
	ld bc,0001dh		;9685   ; +0x1D la ficha siguiente
	add hl,bc			;9688
	ex de,hl			;9689
	ex de,hl			;968a
	ld (0d05fh),hl		;968b   ; 0xD05F cosa
	ex de,hl			;968e
	ld a,(de)			;968f
	cp 0ffh		;9690   ; es 255?
	jp z,L_9759		;9692   ; miradas todas
	dec a			;9695
	cp 009h		;9696   ; menos de 9?
	jp nc,L_9682		;9698   ; esa ya no cuenta
	ld hl,00003h		;969b   ; +0x03 tipo
	add hl,de			;969e
	ld a,(hl)			;969f
	cp 010h		;96a0   ; leche
	jp nc,L_96FA		;96a2   ; los objetos y los muelles, aparte
	ld hl,00017h		;96a5   ; +0x17 X
	add hl,de			;96a8
	ex de,hl			;96a9
	ld hl,(0d05bh)		;96aa   ; 0xD05B X
	ex de,hl			;96ad
	ld a,(hl)			;96ae
	sub e			;96af
	ld c,a			;96b0
	inc hl			;96b1
	ld a,(hl)			;96b2
	sbc a,d			;96b3
	ld b,a			;96b4
	ld a,c			;96b5   ; compara BC con 0x0040
	sub 040h		;96b6
	ld a,b			;96b8
	sbc a,000h		;96b9
	jp nc,L_9682		;96bb   ; a mas de 64 puntos
	ld hl,(0d05fh)		;96be   ; 0xD05F cosa
	ex de,hl			;96c1
	ld hl,00001h		;96c2   ; +0x01 Y
	add hl,de			;96c5
	ld a,(hl)			;96c6
	ld hl,(0d05dh)		;96c7   ; 0xD05D Y
	sub l			;96ca
	ld (0d05eh),a		;96cb   ; 0xD05E distancia en Y
	and 080h		;96ce   ; el signo
	jp nz,L_9682		;96d0   ; por encima de el
	ld a,c			;96d3   ; compara BC con 0x001e
	sub 01eh		;96d4
	ld a,b			;96d6
	sbc a,000h		;96d7
	jp nc,L_96EF		;96d9   ; a mas de 30
	ld a,(0d05eh)		;96dc   ; 0xD05E distancia en Y
	cp 020h		;96df   ; menos de 32?
	jp nc,L_96EF		;96e1   ; o mucho mas arriba
	ld a,001h		;96e4   ; patada
	ld hl,(0cd00h)		;96e6   ; 0xCD00 el corredor que se mueve
	ld bc,00020h		;96e9   ; +0x20 boton 2 del ordenador
	add hl,bc			;96ec
	ld (hl),a			;96ed   ; a boton 2 del ordenador
	ret			;96ee
L_96EF:
	ld hl,(0cd00h)		;96ef   ; 0xCD00 el corredor que se mueve
	ld bc,0001fh		;96f2   ; +0x1F boton 1 del ordenador
	add hl,bc			;96f5
	ld (hl),002h		;96f6   ; salta
	xor a			;96f8   ; devuelve 0
	ret			;96f9
L_96FA:
	ld hl,(0cd04h)		;96fa   ; los objetos, solo si va el primero
	ex de,hl			;96fd
	ld hl,(0cd00h)		;96fe   ; 0xCD00 el corredor que se mueve
	ld a,e			;9701   ; son la misma ficha?
	cp l			;9702
	jp nz,L_9708		;9703
	ld a,d			;9706
	cp h			;9707
L_9708:
	jp nz,L_9682		;9708   ; va detras: que los pise
	ld hl,(0d05fh)		;970b   ; 0xD05F cosa
	ex de,hl			;970e
	ld hl,00003h		;970f   ; +0x03 tipo
	add hl,de			;9712
	ld a,(hl)			;9713
	cp 018h		;9714   ; cohete
	jp nc,L_9723		;9716   ; cohetes, aros, imanes, platanos, bultos y ladrillos
	ld hl,00003h		;9719   ; +0x03 tipo
	add hl,de			;971c
	ld a,(hl)			;971d
	cp 013h		;971e   ; muelle
	jp nz,L_9682		;9720   ; y muelles
L_9723:
	ld hl,00017h		;9723   ; +0x17 X
	add hl,de			;9726
	ex de,hl			;9727
	ld hl,(0d05bh)		;9728   ; 0xD05B X
	ex de,hl			;972b
	ld a,(hl)			;972c
	sub e			;972d
	ld c,a			;972e
	inc hl			;972f
	ld a,(hl)			;9730
	sbc a,d			;9731
	ld b,a			;9732
	ld a,c			;9733   ; compara BC con 0x0028
	sub 028h		;9734
	ld a,b			;9736
	sbc a,000h		;9737
	jp nc,L_9682		;9739   ; a mas de 40
	ld hl,(0d05fh)		;973c   ; 0xD05F cosa
	ex de,hl			;973f
	ld hl,00001h		;9740   ; +0x01 Y
	add hl,de			;9743
	ld a,(hl)			;9744
	ld hl,(0d05dh)		;9745   ; 0xD05D Y
	sub l			;9748
	and 080h		;9749   ; el signo
	jp nz,L_9682		;974b   ; por encima de el
	ld hl,(0cd00h)		;974e   ; 0xCD00 el corredor que se mueve
	ld bc,0001fh		;9751   ; +0x1F boton 1 del ordenador
	add hl,bc			;9754
	ld (hl),002h		;9755   ; salta
	xor a			;9757   ; devuelve 0
	ret			;9758
L_9759:
	xor a			;9759   ; no hay nada
	ret			;975a
mira_izquierda:		; Lo mismo yendo a la izquierda
	ld a,e			;975b
	ld (0d063h),a		;975c   ; 0xD063 Y
	ld (0d061h),hl		;975f   ; 0xD061 X
	ld de,0cdf3h		;9762   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	ex de,hl			;9765
	ld (0d065h),hl		;9766   ; 0xD065 cosa
L_9769:
	ld hl,(0d065h)		;9769   ; 0xD065 cosa
	ex de,hl			;976c
	ld hl,0001dh		;976d   ; +0x1D la ficha siguiente
	add hl,de			;9770
	ex de,hl			;9771
	ex de,hl			;9772
	ld (0d065h),hl		;9773   ; 0xD065 cosa
	ex de,hl			;9776
	ld a,(de)			;9777
	cp 0ffh		;9778   ; es 255?
	jp z,L_982A		;977a   ; miradas todas
	dec a			;977d
	cp 009h		;977e   ; menos de 9?
	jp nc,L_9769		;9780   ; esa ya no cuenta
	ld hl,00003h		;9783   ; +0x03 tipo
	add hl,de			;9786
	ld a,(hl)			;9787
	cp 010h		;9788   ; leche
	jp nc,L_97E2		;978a
	ld hl,00017h		;978d   ; +0x17 X
	add hl,de			;9790
	ex de,hl			;9791
	ld hl,(0d061h)		;9792   ; 0xD061 X
	ex de,hl			;9795
	ld a,e			;9796   ; resta de 16 bits
	sub (hl)			;9797
	ld c,a			;9798
	inc hl			;9799
	ld a,d			;979a
	sbc a,(hl)			;979b
	ld b,a			;979c
	ld a,c			;979d   ; compara BC con 0x0040
	sub 040h		;979e
	ld a,b			;97a0
	sbc a,000h		;97a1
	jp nc,L_9769		;97a3   ; a mas de 64 puntos
	ld hl,(0d065h)		;97a6   ; 0xD065 cosa
	ex de,hl			;97a9
	ld hl,00001h		;97aa   ; +0x01 Y
	add hl,de			;97ad
	ld a,(hl)			;97ae
	ld hl,(0d063h)		;97af   ; 0xD063 Y
	sub l			;97b2
	ld (0d064h),a		;97b3   ; 0xD064 distancia en Y
	and 080h		;97b6   ; el signo
	jp nz,L_9769		;97b8
	ld a,c			;97bb   ; compara BC con 0x001e
	sub 01eh		;97bc
	ld a,b			;97be
	sbc a,000h		;97bf
	jp nc,L_97D7		;97c1   ; a mas de 30
	ld a,(0d064h)		;97c4   ; 0xD064 distancia en Y
	cp 020h		;97c7   ; menos de 32?
	jp nc,L_97D7		;97c9
	ld a,001h		;97cc   ; patada
	ld hl,(0cd00h)		;97ce   ; 0xCD00 el corredor que se mueve
	ld bc,00020h		;97d1   ; +0x20 boton 2 del ordenador
	add hl,bc			;97d4
	ld (hl),a			;97d5   ; a boton 2 del ordenador
	ret			;97d6
L_97D7:
	ld hl,(0cd00h)		;97d7   ; 0xCD00 el corredor que se mueve
	ld bc,0001fh		;97da   ; +0x1F boton 1 del ordenador
	add hl,bc			;97dd
	ld (hl),002h		;97de   ; salta
	xor a			;97e0   ; devuelve 0
	ret			;97e1
L_97E2:
	ld hl,00003h		;97e2   ; +0x03 tipo
	add hl,de			;97e5
	ld a,(hl)			;97e6
	cp 018h		;97e7   ; cohete
	jp nc,L_97F6		;97e9
	ld hl,00003h		;97ec   ; +0x03 tipo
	add hl,de			;97ef
	ld a,(hl)			;97f0
	cp 013h		;97f1   ; muelle
	jp nz,L_9769		;97f3
L_97F6:
	ld hl,00017h		;97f6   ; +0x17 X
	add hl,de			;97f9
	push de			;97fa   ; se guarda el segundo parametro
	ex de,hl			;97fb
	ld hl,(0d061h)		;97fc   ; 0xD061 X
	ex de,hl			;97ff
	ld a,e			;9800   ; resta de 16 bits
	sub (hl)			;9801
	ld c,a			;9802
	inc hl			;9803
	ld a,d			;9804
	sbc a,(hl)			;9805
	ld b,a			;9806
	pop de			;9807
	ld a,c			;9808   ; compara BC con 0x0028
	sub 028h		;9809
	ld a,b			;980b
	sbc a,000h		;980c
	jp nc,L_9769		;980e   ; a mas de 40
	ld hl,00001h		;9811   ; +0x01 Y
	add hl,de			;9814
	ld a,(hl)			;9815
	ld hl,(0d063h)		;9816   ; 0xD063 Y
	sub l			;9819
	and 080h		;981a   ; el signo
	jp nz,L_9769		;981c
	ld hl,(0cd00h)		;981f   ; 0xCD00 el corredor que se mueve
	ld bc,0001fh		;9822   ; +0x1F boton 1 del ordenador
	add hl,bc			;9825
	ld (hl),002h		;9826   ; salta
	xor a			;9828   ; devuelve 0
	ret			;9829
L_982A:
	xor a			;982a   ; devuelve 0
	ret			;982b

; ----------------------------------------------------------------------
; ===== LOS BLOQUES =====
; ----------------------------------------------------------------------
empuja:		; Empuja el bloque de delante, si al otro lado no hay nada
	push hl			;982c
	ld hl,(0cf88h)		;982d   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;9830
	or 010h		;9831   ; sonido: patada
	ld l,a			;9833
	ld (0cf88h),hl		;9834   ; 0xCF88 sonidos pedidos, un bit cada uno
	pop hl			;9837
	ld (0d067h),hl		;9838   ; 0xD067 corredor
	ld c,(hl)			;983b   ; la palabra a la que apunta
	inc hl			;983c
	ld b,(hl)			;983d
	ld a,(0cf18h)		;983e   ; 0xCF18 hacia donde mira
	dec a			;9841   ; 1?
	jp nz,L_984B		;9842
	ld hl,00010h		;9845   ; 16 delante
	jp L_984E		;9848
L_984B:
	ld hl,0ffffh		;984b   ; uno detras
L_984E:
	add hl,bc			;984e
	ld b,004h		;984f   ; 4 veces entre dos
	call entre_hl		;9851   ; la columna del bloque
	ex de,hl			;9854
	ex de,hl			;9855
	ld (0d069h),hl		;9856   ; 0xD069 columna
	ex de,hl			;9859
	push de			;985a   ; se guarda el segundo parametro
	ld hl,(0d067h)		;985b   ; 0xD067 corredor
	ld bc,00008h		;985e   ; +0x08 Y
	add hl,bc			;9861
	ld a,(hl)			;9862
	add a,014h		;9863   ; a media altura
	rrca			;9865   ; entre 16
	rrca			;9866
	rrca			;9867
	rrca			;9868
	and 00fh		;9869
	ld e,a			;986b
	push af			;986c
	push de			;986d   ; se guarda el segundo parametro
	ld a,(0cf18h)		;986e   ; 0xCF18 hacia donde mira
	dec a			;9871   ; 1?
	jp nz,L_987B		;9872
	ld hl,00001h		;9875   ; la casilla de detras del bloque
	jp L_987E		;9878
L_987B:
	ld hl,0ffffh		;987b   ; si no, 0xffff
L_987E:
	ex de,hl			;987e
	ld hl,(0d069h)		;987f   ; 0xD069 columna
	ex de,hl			;9882
	add hl,de			;9883
	pop de			;9884
	call 05befh		;9885   ; libre?
	pop de			;9888
	ld e,d			;9889
	pop hl			;988a
	or a			;988b   ; 0?
	jp z,L_989B		;988c   ; no hay sitio
	ld c,081h		;988f   ; 0x81: 1 cae, 2 roto, 0x81 empujado
	call suelta		;9891   ; lo empuja
	or a			;9894   ; 0?
	jp z,L_989B		;9895
	ld a,001h		;9898   ; devuelve 0x1
	ret			;989a
L_989B:
	xor a			;989b   ; devuelve 0
	ret			;989c
suelta:		; Saca del mapa el bloque (columna HL, fila E) y lo pone en marcha: C, 1 cae, 0x81 empujado, 2 roto
	ld a,c			;989d
	ld (0d06eh),a		;989e   ; 0xD06E como
	ld a,e			;98a1
	ld (0d06dh),a		;98a2   ; 0xD06D fila
	ld (0d06bh),hl		;98a5   ; 0xD06B columna
	ld a,(0cdf2h)		;98a8   ; 0xCDF2 bloques que se pueden mover aun
	or a			;98ab   ; doce como mucho
	jp z,L_98BB		;98ac   ; ya hay doce en marcha
	push de			;98af   ; se guarda el segundo parametro
	call 05c12h		;98b0   ; hay un bloque?
	ld (0d06fh),a		;98b3   ; 0xD06F casilla
	pop de			;98b6
	or a			;98b7   ; 0?
	jp nz,L_98BD		;98b8   ; no
L_98BB:
	xor a			;98bb   ; devuelve 0
	ret			;98bc
L_98BD:
	ld hl,0cdf2h		;98bd   ; 0xCDF2 bloques que se pueden mover aun
	dec (hl)			;98c0
	ld hl,(0d06bh)		;98c1   ; 0xD06B columna
	ld c,000h		;98c4   ; casilla 0x00
	call 05ccch		;98c6   ; casilla vacia
	ld bc,0ccf6h		;98c9   ; un sitio libre
L_98CC:
	ld hl,00012h		;98cc   ; +0x12 la ficha siguiente
	add hl,bc			;98cf
	ld c,l			;98d0
	ld b,h			;98d1
	ld a,(bc)			;98d2
	or a			;98d3   ; 0?
	jp nz,L_98CC		;98d4   ; ocupado
	ld a,(0d06eh)		;98d7   ; 0xD06E como
	push af			;98da
	and 07fh		;98db   ; el modo, sin el bit 7
	ld (bc),a			;98dd
	pop af			;98de
	and 080h		;98df   ; el signo
	jp z,L_98EB		;98e1   ; no lo ha empujado nadie
	ld a,(0cf15h)		;98e4   ; 0xCF15 a que corredor le toca
	inc a			;98e7
	jp L_98EC		;98e8
L_98EB:
	xor a			;98eb
L_98EC:
	ld hl,00009h		;98ec   ; +0x09 quien lo ha empujado
	add hl,bc			;98ef
	ld (hl),a			;98f0   ; a quien lo ha empujado
	ld hl,0000ah		;98f1   ; +0x0A columna de donde sale
	add hl,bc			;98f4
	ex de,hl			;98f5
	ld hl,(0d06bh)		;98f6   ; 0xD06B columna
	ex de,hl			;98f9
	ld (hl),e			;98fa   ; guarda la palabra
	inc hl			;98fb
	ld (hl),d			;98fc
	ex de,hl			;98fd
	add hl,hl			;98fe   ; por 16
	add hl,hl			;98ff
	add hl,hl			;9900
	add hl,hl			;9901
	ex de,hl			;9902
	ld hl,0000ch		;9903   ; +0x0C X
	add hl,bc			;9906
	ld (hl),e			;9907   ; a X
	inc hl			;9908
	ld (hl),d			;9909
	ld a,(0d06dh)		;990a   ; 0xD06D fila
	push af			;990d
	dec a			;990e   ; una fila menos: para soltar luego la de encima
	ld hl,00001h		;990f   ; +0x01 fila de donde sale
	add hl,bc			;9912
	ld (hl),a			;9913   ; a fila de donde sale
	pop af			;9914
	add a,a			;9915   ; por 16
	add a,a			;9916
	add a,a			;9917
	add a,a			;9918
	ld hl,00002h		;9919   ; +0x02 Y
	add hl,bc			;991c
	ld (hl),a			;991d   ; a Y
	ld a,(0cf18h)		;991e   ; 0xCF18 hacia donde mira
	dec a			;9921   ; 1?
	jp nz,L_992B		;9922
	ld hl,00008h		;9925   ; ocho por paso a la derecha
	jp L_992E		;9928
L_992B:
	ld hl,0fff8h		;992b   ; ocho a la izquierda
L_992E:
	ex de,hl			;992e
	ld hl,00010h		;992f   ; +0x10 lo que avanza
	add hl,bc			;9932
	ld (hl),e			;9933   ; a lo que avanza
	inc hl			;9934
	ld (hl),d			;9935
	ld a,(0d06fh)		;9936   ; 0xD06F casilla
	ld hl,00008h		;9939   ; +0x08 casilla
	add hl,bc			;993c
	ld (hl),a			;993d   ; a casilla
	and 020h		;993e
	jp z,L_9948		;9940   ; lleva algo dentro
	ld a,080h		;9943   ; la casilla de un bloque normal
	jp L_994B		;9945
L_9948:
	ld a,(0d06fh)		;9948   ; 0xD06F casilla
L_994B:
	and 03fh		;994b
	ld hl,00007h		;994d   ; +0x07 dibujo
	add hl,bc			;9950
	ld (hl),a			;9951   ; a dibujo
	ld hl,00004h		;9952   ; +0x04 lo que baja
	add hl,bc			;9955
	ld (hl),000h		;9956   ; lo que baja = 0x00
	ld hl,00005h		;9958   ; +0x05 cuenta
	add hl,bc			;995b
	ld (hl),000h		;995c   ; cuenta = 0x00
	ld a,001h		;995e   ; devuelve 0x1
	ret			;9960
mueve_bloques:		; Una pasada por los doce bloques
	ld hl,0ccf6h		;9961   ; 0xCCF6 los doce bloques, menos una ficha
	ld (0d070h),hl		;9964   ; 0xD070 bloque
L_9967:
	ld hl,(0d070h)		;9967   ; 0xD070 bloque
	ld bc,00012h		;996a   ; +0x12 la ficha siguiente
	add hl,bc			;996d
	ex de,hl			;996e
	ex de,hl			;996f
	ld (0d070h),hl		;9970   ; 0xD070 bloque
	ex de,hl			;9973
	ld a,(de)			;9974
	cp 0ffh		;9975   ; es 255?
	ret z			;9977
	or a			;9978   ; 0?
	jp z,L_9967		;9979   ; sitio libre
	ld hl,00005h		;997c   ; +0x05 cuenta
	add hl,de			;997f
	inc (hl)			;9980   ; uno mas: cuenta
	ld c,a			;9981
	ld a,(hl)			;9982
	dec a			;9983
	ld l,a			;9984
	and 001h		;9985   ; uno de cada dos pasos
	jp nz,L_99C4		;9987
	push hl			;998a
	ld hl,0000ch		;998b   ; +0x0C X
	add hl,de			;998e
	push bc			;998f
	ld c,(hl)			;9990   ; la palabra a la que apunta
	inc hl			;9991
	ld b,(hl)			;9992
	ld hl,0000eh		;9993   ; +0x0E X pintada
	add hl,de			;9996
	ld (hl),c			;9997   ; a X pintada
	inc hl			;9998
	ld (hl),b			;9999
	ld l,c			;999a
	ld h,b			;999b
	ld (0d077h),hl		;999c   ; 0xD077 X
	ld b,004h		;999f   ; 4 veces entre dos
	call entre_hl		;99a1   ; entre_hl: HL dividido por dos, B veces
	ld (0d075h),hl		;99a4   ; 0xD075 columna
	ld hl,00002h		;99a7   ; +0x02 Y
	add hl,de			;99aa
	ld a,(hl)			;99ab
	ld hl,00003h		;99ac   ; +0x03 Y pintada
	add hl,de			;99af
	ld (hl),a			;99b0   ; a Y pintada
	ld (0d073h),a		;99b1   ; 0xD073 Y
	rrca			;99b4   ; entre 16
	rrca			;99b5
	rrca			;99b6
	rrca			;99b7
	and 00fh		;99b8
	ld e,a			;99ba
	ld hl,0d072h		;99bb   ; 0xD072 fila
	ld (hl),e			;99be
	pop bc			;99bf
	pop hl			;99c0
	jp L_99CD		;99c1
L_99C4:
	ld a,c			;99c4
	cp 002h		;99c5   ; es 2?
	jp nz,L_9A81		;99c7   ; roto: espera
	jp L_9967		;99ca
L_99CD:
	ld a,c			;99cd
	dec a			;99ce   ; 1?
	jp nz,L_9B00		;99cf
	push de			;99d2   ; se guarda el segundo parametro
	push hl			;99d3
	ld hl,(0d070h)		;99d4   ; 0xD070 bloque
	ex de,hl			;99d7
	ld l,e			;99d8
	ld h,d			;99d9   ; choca con alguien?
	call bloque_choca		;99da   ; bloque_choca: El bloque contra los corredores y las cosas
	pop hl			;99dd
	pop de			;99de
	or a			;99df
	ret nz			;99e0   ; se ha roto al chocar
	inc l			;99e1   ; L es 0?
	dec l			;99e2
	jp z,L_9A11		;99e3   ; el primer paso
	push hl			;99e6
	ld a,e			;99e7
	inc a			;99e8
	ld e,a			;99e9
	ld hl,(0d075h)		;99ea   ; 0xD075 columna
	call 05befh		;99ed   ; hay suelo debajo?
	pop hl			;99f0
	or a			;99f1   ; 0?
	jp z,L_9A11		;99f2
	ld hl,(0d070h)		;99f5   ; 0xD070 bloque
	ex de,hl			;99f8
	ld hl,00004h		;99f9   ; +0x04 lo que baja
	add hl,de			;99fc
	ld (hl),008h		;99fd   ; sin suelo: baja 8 por paso
	ld hl,00005h		;99ff   ; +0x05 cuenta
	add hl,de			;9a02
	ld (hl),00dh		;9a03   ; cuenta = 0x0D
	ld hl,00010h		;9a05   ; +0x10 lo que avanza
	add hl,de			;9a08
	ld (hl),000h		;9a09   ; lo que avanza = 0x00
	inc hl			;9a0b
	ld (hl),000h		;9a0c
	jp L_9A81		;9a0e
L_9A11:
	ld a,l			;9a11
	cp 00ch		;9a12   ; menos de 12?
	jp nc,L_9A44		;9a14   ; cayendo
	push hl			;9a17
	ld a,(0d072h)		;9a18   ; 0xD072 fila
	ld e,a			;9a1b
	push de			;9a1c   ; se guarda el segundo parametro
	ld hl,(0d070h)		;9a1d   ; 0xD070 bloque
	ld bc,00010h		;9a20   ; +0x10 lo que avanza
	add hl,bc			;9a23
	ld a,(hl)			;9a24
	sub 008h		;9a25
	inc hl			;9a27
	or (hl)			;9a28   ; a la derecha?
	jp nz,L_9A32		;9a29
	ld hl,00001h		;9a2c   ; si se cumple, 0x0001
	jp L_9A35		;9a2f
L_9A32:
	ld hl,0ffffh		;9a32   ; si no, 0xffff
L_9A35:
	ex de,hl			;9a35
	ld hl,(0d075h)		;9a36   ; 0xD075 columna
	ex de,hl			;9a39
	add hl,de			;9a3a
	pop de			;9a3b
	call 05befh		;9a3c   ; hay sitio delante?
	pop hl			;9a3f
	or a			;9a40   ; 0?
	jp nz,L_9A81		;9a41
L_9A44:
	inc l			;9a44   ; L es 0?
	dec l			;9a45
	jp z,L_9A75		;9a46   ; no se ha movido
	ld hl,(0d070h)		;9a49   ; 0xD070 bloque
	push hl			;9a4c
	ld bc,00008h		;9a4d   ; +0x08 casilla
	add hl,bc			;9a50
	ld c,(hl)			;9a51
	ld a,(0d072h)		;9a52   ; 0xD072 fila
	ld e,a			;9a55
	ld hl,(0d075h)		;9a56   ; 0xD075 columna
	call 05ccch		;9a59   ; pon_mapa: Casilla
	pop de			;9a5c   ; se queda: otra vez en el mapa
	ld hl,00007h		;9a5d   ; +0x07 dibujo
	add hl,de			;9a60
	ld c,(hl)			;9a61
	push de			;9a62   ; se guarda el segundo parametro
	ld a,(0d073h)		;9a63   ; 0xD073 Y
	ld e,a			;9a66
	ld hl,(0d077h)		;9a67   ; 0xD077 X
	call 064e9h		;9a6a   ; se queda pintado
	pop de			;9a6d
	ex de,hl			;9a6e
	call cae_el_de_encima		;9a6f   ; y cae el de encima
	jp L_9967		;9a72
L_9A75:
	ld hl,(0d070h)		;9a75   ; choca: ahora cae
	ld bc,00010h		;9a78   ; +0x10 lo que avanza
	add hl,bc			;9a7b
	ld (hl),000h		;9a7c   ; lo que avanza = 0x00
	inc hl			;9a7e
	ld (hl),000h		;9a7f
L_9A81:
	ld hl,(0d070h)		;9a81   ; 0xD070 bloque
	ld (0d070h),hl		;9a84   ; 0xD070 bloque
	push hl			;9a87
	inc hl			;9a88   ; dos bytes mas alla
	inc hl			;9a89
	inc hl			;9a8a
	ld a,(hl)			;9a8b
	rrca			;9a8c   ; entre 16
	rrca			;9a8d
	rrca			;9a8e
	rrca			;9a8f
	and 00fh		;9a90
	ld e,a			;9a92
	ld hl,(0d070h)		;9a93   ; 0xD070 bloque
	ld (0d070h),hl		;9a96   ; 0xD070 bloque
	ld bc,0000eh		;9a99   ; +0x0E X pintada
	add hl,bc			;9a9c
	ld a,(hl)			;9a9d   ; la palabra a la que apunta
	inc hl			;9a9e
	ld h,(hl)			;9a9f
	ld l,a			;9aa0
	ld b,004h		;9aa1   ; 4 veces entre dos
	call entre_hl		;9aa3   ; entre_hl: HL dividido por dos, B veces
	call 05c6ah		;9aa6   ; el fondo donde estaba
	ld c,a			;9aa9
	push bc			;9aaa
	ld hl,(0d070h)		;9aab   ; 0xD070 bloque
	ld c,l			;9aae
	ld b,h			;9aaf
	ld hl,00003h		;9ab0   ; +0x03 Y pintada
	add hl,bc			;9ab3
	ld e,(hl)			;9ab4
	ld hl,0000eh		;9ab5   ; +0x0E X pintada
	add hl,bc			;9ab8
	ld a,(hl)			;9ab9   ; la palabra a la que apunta
	inc hl			;9aba
	ld h,(hl)			;9abb
	ld l,a			;9abc
	pop bc			;9abd
	call 064e9h		;9abe   ; lo borra
	pop de			;9ac1
	ld hl,00007h		;9ac2   ; +0x07 dibujo
	add hl,de			;9ac5
	ld c,(hl)			;9ac6
	push bc			;9ac7
	ld hl,00002h		;9ac8   ; +0x02 Y
	add hl,de			;9acb
	push hl			;9acc
	ld a,(hl)			;9acd
	ld hl,00004h		;9ace   ; +0x04 lo que baja
	add hl,de			;9ad1
	add a,(hl)			;9ad2   ; mas lo que baja
	pop hl			;9ad3
	ld (hl),a			;9ad4   ; baja
	ex de,hl			;9ad5
	ld (0d070h),hl		;9ad6   ; 0xD070 bloque
	ld e,a			;9ad9
	push de			;9ada   ; se guarda el segundo parametro
	ld hl,(0d070h)		;9adb   ; 0xD070 bloque
	ld c,l			;9ade
	ld b,h			;9adf
	ld hl,0000ch		;9ae0   ; +0x0C X
	add hl,bc			;9ae3
	ld e,(hl)			;9ae4   ; la palabra a la que apunta
	inc hl			;9ae5
	ld d,(hl)			;9ae6
	push hl			;9ae7
	ld hl,00010h		;9ae8   ; +0x10 lo que avanza
	add hl,bc			;9aeb
	ld a,(hl)			;9aec   ; la palabra a la que apunta
	inc hl			;9aed
	ld h,(hl)			;9aee
	ld l,a			;9aef
	add hl,de			;9af0
	ex de,hl			;9af1
	pop hl			;9af2
	ld (hl),d			;9af3   ; avanza
	dec hl			;9af4
	ld (hl),e			;9af5
	ld l,e			;9af6
	ld h,d			;9af7
	pop de			;9af8
	pop bc			;9af9
	call 064e9h		;9afa   ; y lo pinta donde esta ahora
	jp L_9967		;9afd
L_9B00:
	ld a,l			;9b00
	cp 004h		;9b01   ; es 4?
	jp nz,L_9B49		;9b03   ; a los cuatro pasos
	ld hl,0d072h		;9b06   ; 0xD072 fila
	ld (hl),e			;9b09
	ld hl,(0d070h)		;9b0a   ; 0xD070 bloque
	ex de,hl			;9b0d
	ld hl,00008h		;9b0e   ; +0x08 casilla
	add hl,de			;9b11
	push de			;9b12   ; se guarda el segundo parametro
	ld a,(hl)			;9b13
	ld (0d074h),a		;9b14   ; 0xD074 casilla
	and 020h		;9b17
	ld hl,0d072h		;9b19   ; 0xD072 fila
	ld e,(hl)			;9b1c
	or a			;9b1d   ; 0?
	jp z,L_9B42		;9b1e   ; no llevaba nada
	push de			;9b21   ; se guarda el segundo parametro
	ld a,(0d073h)		;9b22   ; 0xD073 Y
	ld c,a			;9b25
	push bc			;9b26
	ld hl,(0d077h)		;9b27   ; 0xD077 X
	ld c,l			;9b2a
	ld b,h			;9b2b
	ld a,(0d074h)		;9b2c   ; 0xD074 casilla
	and 03fh		;9b2f
	sub 020h		;9b31
	ld e,001h		;9b33   ; estado 0x01
	call 0755bh		;9b35   ; sale lo que llevaba dentro
	pop bc			;9b38
	pop de			;9b39
	ld hl,(0d075h)		;9b3a   ; 0xD075 columna
	ld c,000h		;9b3d   ; casilla 0x00
	call 05ccch		;9b3f   ; la casilla queda vacia
L_9B42:
	pop hl			;9b42
	call cae_el_de_encima		;9b43   ; y cae el de encima
	jp L_9967		;9b46
L_9B49:
	inc l			;9b49   ; L es 0?
	dec l			;9b4a
	jp nz,L_9B90		;9b4b   ; solo la primera vez
	ld hl,(0cf88h)		;9b4e   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;9b51
	or 040h		;9b52   ; el sonido de romperse
	ld l,a			;9b54
	ld (0cf88h),hl		;9b55   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,(0d073h)		;9b58   ; 0xD073 Y
	ld c,a			;9b5b
	push af			;9b5c
	push bc			;9b5d
	ld hl,(0d077h)		;9b5e   ; 0xD077 X
	ld c,l			;9b61
	ld b,h			;9b62
	ld e,00ah		;9b63   ; estado 0x0A
	ld a,01dh		;9b65   ; cosas 0x1D y 0x1E en estado 0x0A: los cascotes
	ld (0d077h),hl		;9b67   ; 0xD077 X
	call 0755bh		;9b6a   ; b01 nueva_cosa: Crea la cosa de tipo A en el estado E, en X = BC, con la Y en la pila
	pop bc			;9b6d   ; quita los parametros de la pila
	pop bc			;9b6e
	ld c,b			;9b6f
	push bc			;9b70
	push bc			;9b71
	ld hl,(0d077h)		;9b72   ; 0xD077 X
	ld c,l			;9b75
	ld b,h			;9b76
	ld e,00ah		;9b77   ; estado 0x0A
	ld a,01eh		;9b79   ; tipo 0x1E
	ld l,c			;9b7b
	ld h,b			;9b7c
	ld (0d077h),hl		;9b7d   ; 0xD077 X
	call 0755bh		;9b80   ; b01 nueva_cosa: Crea la cosa de tipo A en el estado E, en X = BC, con la Y en la pila
	pop bc			;9b83
	pop de			;9b84
	ld hl,(0d077h)		;9b85   ; 0xD077 X
	ld c,001h		;9b88
	call 064e9h		;9b8a   ; y pinta el fondo
	jp L_9967		;9b8d
L_9B90:
	ld hl,(0d075h)		;9b90   ; 0xD075 columna
	call 05c7eh		;9b93   ; dibujo_casilla: El dibujo que toca
	ld c,a			;9b96
	ld a,(0d073h)		;9b97   ; 0xD073 Y
	ld e,a			;9b9a
	ld hl,(0d077h)		;9b9b   ; 0xD077 X
	call 064e9h		;9b9e   ; b01 pinta_casilla: La casilla C en
	jp L_9967		;9ba1
cae_el_de_encima:		; Libera el sitio y suelta el bloque que habia encima
	ld c,l			;9ba4
	ld b,h			;9ba5
	ld hl,0cdf2h		;9ba6   ; 0xCDF2 bloques que se pueden mover aun
	inc (hl)			;9ba9
	xor a			;9baa
	ld (bc),a			;9bab
	ld hl,00001h		;9bac   ; +0x01 fila de donde sale
	add hl,bc			;9baf
	ld e,(hl)			;9bb0
	ld hl,0000ah		;9bb1   ; +0x0A columna de donde sale
	add hl,bc			;9bb4
	ld a,(hl)			;9bb5   ; la palabra a la que apunta
	inc hl			;9bb6
	ld h,(hl)			;9bb7
	ld l,a			;9bb8
	ld c,001h		;9bb9   ; 1: cae
	call suelta		;9bbb   ; suelta: Saca del mapa el bloque
	ret			;9bbe
bloque_choca:		; El bloque contra los corredores y las cosas; contra algo duro se rompe
	ld bc,0ccbah		;9bbf   ; 0xCCBA corredor 1
	push hl			;9bc2
	push bc			;9bc3
	ld (0d079h),hl		;9bc4   ; 0xD079 bloque
	ld bc,00010h		;9bc7   ; +0x10 lo que avanza
	add hl,bc			;9bca
	ld c,(hl)			;9bcb   ; la palabra a la que apunta
	inc hl			;9bcc
	ld b,(hl)			;9bcd
	push bc			;9bce
	ld hl,(0d079h)		;9bcf   ; 0xD079 bloque
	ld c,l			;9bd2
	ld b,h			;9bd3
	inc hl			;9bd4   ; dos bytes mas alla
	inc hl			;9bd5
	ld e,(hl)			;9bd6
	ld hl,0000ch		;9bd7   ; +0x0C X
	add hl,bc			;9bda
	ld a,(hl)			;9bdb   ; la palabra a la que apunta
	inc hl			;9bdc
	ld h,(hl)			;9bdd
	ld l,a			;9bde
	push hl			;9bdf
	ld l,c			;9be0
	ld h,b			;9be1
	ld (0d079h),hl		;9be2   ; 0xD079 bloque
	pop hl			;9be5
	pop bc			;9be6
	ld (0d07bh),hl		;9be7   ; 0xD07B X
	push hl			;9bea
	ld l,c			;9beb
	ld h,b			;9bec
	ld (0d07dh),hl		;9bed   ; 0xD07D lo que avanza
	pop hl			;9bf0
	ld a,e			;9bf1
	ld (0d07fh),a		;9bf2   ; 0xD07F Y
	call bloque_y_corredor		;9bf5   ; contra el corredor 1
	pop bc			;9bf8
	ld bc,0ccddh		;9bf9   ; 0xCCDD corredor 2
	push af			;9bfc
	push bc			;9bfd
	ld hl,(0d07dh)		;9bfe   ; 0xD07D lo que avanza
	ld c,l			;9c01
	ld b,h			;9c02
	ld hl,0d07fh		;9c03   ; 0xD07F Y
	ld e,(hl)			;9c06
	ld hl,(0d07bh)		;9c07   ; 0xD07B X
	ld (0d07bh),hl		;9c0a   ; 0xD07B X
	push hl			;9c0d
	ld l,c			;9c0e
	ld h,b			;9c0f
	ld (0d07dh),hl		;9c10   ; 0xD07D lo que avanza
	pop hl			;9c13
	ld a,e			;9c14
	ld (0d07fh),a		;9c15   ; 0xD07F Y
	call bloque_y_corredor		;9c18   ; contra el corredor 2
	pop bc			;9c1b
	pop hl			;9c1c
	ld l,h			;9c1d
	or l			;9c1e   ; algun bit de los dos
	push af			;9c1f
	ld hl,(0d079h)		;9c20   ; 0xD079 bloque
	ld c,l			;9c23
	ld b,h			;9c24
	ld hl,00009h		;9c25   ; +0x09 quien lo ha empujado
	add hl,bc			;9c28
	ld c,(hl)			;9c29
	push bc			;9c2a   ; por cuenta de quien lo empujo
	ld hl,0d07fh		;9c2b   ; 0xD07F Y
	ld e,(hl)			;9c2e
	ld hl,(0d07bh)		;9c2f   ; 0xD07B X
	push hl			;9c32
	ld hl,(0d07dh)		;9c33   ; 0xD07D lo que avanza
	ld c,l			;9c36
	ld b,h			;9c37
	pop hl			;9c38
	add hl,bc			;9c39
	pop bc			;9c3a
	call 07887h		;9c3b   ; contra las cosas
	pop hl			;9c3e
	ld l,h			;9c3f
	or l			;9c40
	pop bc			;9c41
	or a			;9c42   ; 0?
	jp z,L_9C60		;9c43   ; no ha chocado
	ld hl,00010h		;9c46   ; +0x10 lo que avanza
	add hl,bc			;9c49
	ld (hl),000h		;9c4a   ; lo que avanza = 0x00
	inc hl			;9c4c
	ld (hl),000h		;9c4d
	and 002h		;9c4f
	jp z,L_9C60		;9c51   ; no lo ha parado nada duro
	ld a,002h		;9c54   ; 2: roto
	ld (bc),a			;9c56
	ld hl,00005h		;9c57   ; +0x05 cuenta
	add hl,bc			;9c5a
	ld (hl),000h		;9c5b   ; cuenta = 0x00
	ld a,001h		;9c5d   ; devuelve 0x1
	ret			;9c5f
L_9C60:
	xor a			;9c60   ; devuelve 0
	ret			;9c61
bloque_y_corredor:		; 1 si solo lo para, 2 si lo golpea
	ld a,e			;9c62
	ld (0d082h),a		;9c63   ; 0xD082 Y
	ld (0d080h),hl		;9c66   ; 0xD080 X
	inc c			;9c69   ; c es 0?
	dec c			;9c6a
	jp z,L_9CD4		;9c6b   ; el bloque cae: no empuja
	push de			;9c6e   ; se guarda el segundo parametro
	call de_la_pila_6		;9c6f   ; de_la_pila_6: El de 6
	push bc			;9c72
	ld bc,0000ah		;9c73   ; +0x0A estado
	add hl,bc			;9c76
	ld a,(hl)			;9c77
	pop bc			;9c78
	pop de			;9c79
	cp 001h		;9c7a   ; es 1?
	jp z,L_9CD4		;9c7c
	cp 00bh		;9c7f   ; menos de 11?
	jp nc,L_9CD4		;9c81   ; agachado o caido
	push de			;9c84   ; se guarda el segundo parametro
	ld a,c			;9c85
	push bc			;9c86
	call de_la_pila_8		;9c87   ; de_la_pila_8: El parametro de 8 bytes mas arriba
	ld bc,0000eh		;9c8a   ; +0x0E hacia donde mira
	add hl,bc			;9c8d
	xor (hl)			;9c8e
	and 080h		;9c8f   ; le viene de frente?
	pop hl			;9c91
	pop de			;9c92
	or a			;9c93   ; 0?
	jp z,L_9CD4		;9c94
	push de			;9c97   ; se guarda el segundo parametro
	ld (0d083h),hl		;9c98   ; 0xD083 lo que avanza
	call de_la_pila_6		;9c9b   ; de_la_pila_6: El de 6
	ld e,(hl)			;9c9e   ; la palabra a la que apunta
	inc hl			;9c9f
	ld d,(hl)			;9ca0
	push de			;9ca1   ; se guarda el segundo parametro
	ld hl,(0d083h)		;9ca2   ; 0xD083 lo que avanza
	add hl,hl			;9ca5   ; por 2
	ex de,hl			;9ca6
	ld hl,(0d080h)		;9ca7   ; 0xD080 X
	ex de,hl			;9caa
	add hl,de			;9cab
	pop de			;9cac
	ld a,l			;9cad   ; resta de 16 bits
	sub e			;9cae
	ld e,a			;9caf
	ld a,h			;9cb0
	sbc a,d			;9cb1
	ld d,a			;9cb2
	ld hl,0000fh		;9cb3   ; +0x0F pasos con el brazo o el pie fuera
	add hl,de			;9cb6
	pop de			;9cb7
	ld a,l			;9cb8   ; compara HL con 0x001f
	sub 01fh		;9cb9
	ld a,h			;9cbb
	sbc a,000h		;9cbc
	jp nc,L_9CD4		;9cbe
	ld a,e			;9cc1
	call de_la_pila_4		;9cc2   ; de_la_pila_4: El de 4
	ld bc,00008h		;9cc5   ; +0x08 Y
	add hl,bc			;9cc8
	sub (hl)			;9cc9   ; menos Y
	add a,00fh		;9cca
	cp 02fh		;9ccc   ; menos de 47?
	jp nc,L_9CD4		;9cce   ; y a su altura
	ld a,001h		;9cd1   ; 1: lo para
	ret			;9cd3
L_9CD4:
	call de_la_pila_4		;9cd4   ; de_la_pila_4: El de 4
	ex de,hl			;9cd7
	ld hl,(0d080h)		;9cd8   ; 0xD080 X
	ex de,hl			;9cdb
	ld a,e			;9cdc   ; resta de 16 bits
	sub (hl)			;9cdd
	ld e,a			;9cde
	inc hl			;9cdf
	ld a,d			;9ce0
	sbc a,(hl)			;9ce1
	ld d,a			;9ce2
	ld hl,0000fh		;9ce3   ; +0x0F pasos con el brazo o el pie fuera
	add hl,de			;9ce6
	ld a,l			;9ce7   ; compara HL con 0x001f
	sub 01fh		;9ce8
	ld a,h			;9cea
	sbc a,000h		;9ceb
	jp nc,L_9D4C		;9ced   ; no lo toca
	ld a,(0d082h)		;9cf0   ; 0xD082 Y
	call de_la_pila_4		;9cf3   ; de_la_pila_4: El de 4
	ld bc,00008h		;9cf6   ; +0x08 Y
	add hl,bc			;9cf9
	sub (hl)			;9cfa   ; menos Y
	add a,00fh		;9cfb
	cp 02fh		;9cfd   ; menos de 47?
	jp nc,L_9D4C		;9cff   ; ni por la altura
	call de_la_pila_4		;9d02   ; de_la_pila_4: El de 4
	ld bc,00014h		;9d05   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,bc			;9d08
	ld a,(hl)			;9d09
	cp 003h		;9d0a   ; frasco azul
	jp z,L_9D49		;9d0c   ; con frasco azul, nada
	call de_la_pila_4		;9d0f   ; de_la_pila_4: El de 4
	ld bc,0000ah		;9d12   ; +0x0A estado
	add hl,bc			;9d15
	ld a,(hl)			;9d16
	cp 00bh		;9d17   ; golpeado
	jp nc,L_9D49		;9d19   ; ya esta caido
	call de_la_pila_4		;9d1c   ; de_la_pila_4: El de 4
	ld bc,0000ah		;9d1f   ; +0x0A estado
	add hl,bc			;9d22
	ld (hl),00bh		;9d23   ; golpeado
	call de_la_pila_4		;9d25   ; de_la_pila_4: El de 4
	ld bc,0000eh		;9d28   ; +0x0E hacia donde mira
	add hl,bc			;9d2b
	xor a			;9d2c   ; sale despedido hacia el otro lado
	sub (hl)			;9d2d   ; menos hacia donde mira
	call de_la_pila_4		;9d2e   ; de_la_pila_4: El de 4
	ld bc,0000eh		;9d31   ; +0x0E hacia donde mira
	add hl,bc			;9d34
	ld (hl),a			;9d35   ; a hacia donde mira
	call de_la_pila_4		;9d36   ; de_la_pila_4: El de 4
	ld bc,00010h		;9d39   ; +0x10 cuenta del estado
	add hl,bc			;9d3c
	ld (hl),000h		;9d3d   ; cuenta del estado = 0x00
	ld hl,(0cf88h)		;9d3f   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;9d42
	or 001h		;9d43   ; sonido: golpe
	ld l,a			;9d45
	ld (0cf88h),hl		;9d46   ; 0xCF88 sonidos pedidos, un bit cada uno
L_9D49:
	ld a,002h		;9d49   ; 2: le ha dado
	ret			;9d4b
L_9D4C:
	xor a			;9d4c   ; devuelve 0
	ret			;9d4d
bloque_debajo:		; 1 si un bloque en marcha sostiene (HL, E)
	ld a,e			;9d4e
	ld (0d087h),a		;9d4f   ; 0xD087 Y
	ld (0d085h),hl		;9d52   ; 0xD085 X
	ld de,0ccf6h		;9d55   ; 0xCCF6 los doce bloques, menos una ficha
L_9D58:
	ld hl,00012h		;9d58   ; +0x12 la ficha siguiente
	add hl,de			;9d5b
	ex de,hl			;9d5c
	ld a,(de)			;9d5d
	cp 0ffh		;9d5e   ; es 255?
	jp z,L_9D98		;9d60   ; miradas todas
	or a			;9d63   ; 0?
	jp z,L_9D58		;9d64
	ld hl,0000ch		;9d67   ; +0x0C X
	add hl,de			;9d6a
	push de			;9d6b   ; se guarda el segundo parametro
	ex de,hl			;9d6c
	ld hl,(0d085h)		;9d6d   ; 0xD085 X
	ex de,hl			;9d70
	ld a,e			;9d71   ; resta de 16 bits
	sub (hl)			;9d72
	ld c,a			;9d73
	inc hl			;9d74
	ld a,d			;9d75
	sbc a,(hl)			;9d76
	ld b,a			;9d77
	ld hl,0000fh		;9d78
	add hl,bc			;9d7b
	pop de			;9d7c
	ld a,l			;9d7d   ; compara HL con 0x001f
	sub 01fh		;9d7e
	ld a,h			;9d80
	sbc a,000h		;9d81
	jp nc,L_9D58		;9d83
	ld hl,00002h		;9d86   ; +0x02 Y
	add hl,de			;9d89
	ld a,(0d087h)		;9d8a   ; 0xD087 Y
	sub (hl)			;9d8d
	add a,00fh		;9d8e
	cp 01fh		;9d90   ; menos de 31?
	jp nc,L_9D58		;9d92   ; no esta debajo
	ld a,001h		;9d95   ; devuelve 0x1
	ret			;9d97
L_9D98:
	xor a			;9d98   ; devuelve 0
	ret			;9d99
bloque_delante:		; 1 si un bloque en marcha estorba en (HL, E)
	ld a,e			;9d9a
	ld (0d08ah),a		;9d9b   ; 0xD08A Y
	ld (0d088h),hl		;9d9e   ; 0xD088 X
	ld de,0ccf6h		;9da1   ; 0xCCF6 los doce bloques, menos una ficha
L_9DA4:
	ld hl,00012h		;9da4   ; +0x12 la ficha siguiente
	add hl,de			;9da7
	ex de,hl			;9da8
	ld a,(de)			;9da9
	cp 0ffh		;9daa   ; es 255?
	jp z,L_9DE1		;9dac   ; miradas todas
	or a			;9daf   ; 0?
	jp z,L_9DA4		;9db0
	ld hl,0000ch		;9db3   ; +0x0C X
	add hl,de			;9db6
	push de			;9db7   ; se guarda el segundo parametro
	ex de,hl			;9db8
	ld hl,(0d088h)		;9db9   ; 0xD088 X
	ex de,hl			;9dbc
	ld a,e			;9dbd   ; resta de 16 bits
	sub (hl)			;9dbe
	ld c,a			;9dbf
	inc hl			;9dc0
	ld a,d			;9dc1
	sbc a,(hl)			;9dc2
	ld b,a			;9dc3
	pop de			;9dc4
	ld a,c			;9dc5   ; compara BC con 0x0010
	sub 010h		;9dc6
	ld a,b			;9dc8
	sbc a,000h		;9dc9
	jp nc,L_9DA4		;9dcb   ; lejos a lo ancho
	ld hl,00002h		;9dce   ; +0x02 Y
	add hl,de			;9dd1
	ld a,(hl)			;9dd2
	ld hl,(0d08ah)		;9dd3   ; 0xD08A Y
	sub l			;9dd6
	add a,00fh		;9dd7
	cp 02fh		;9dd9   ; menos de 47?
	jp nc,L_9DA4		;9ddb   ; o a lo alto
	ld a,001h		;9dde   ; devuelve 0x1
	ret			;9de0
L_9DE1:
	xor a			;9de1   ; devuelve 0
	ret			;9de2

; ----------------------------------------------------------------------
; ===== ARITMETICA =====
; ----------------------------------------------------------------------
copia_corta:		; BC bytes de HL a DE
	ld a,c			;9de3
	or b			;9de4
	ret z			;9de5
	ld a,(hl)			;9de6
	inc hl			;9de7
	ld (de),a			;9de8
	inc de			;9de9
	dec bc			;9dea
	jp copia_corta		;9deb   ; copia_corta: BC bytes de HL a DE
entre_a:		; A dividido por dos, B veces
	inc b			;9dee   ; b es 0?
L_9DEF:
	dec b			;9def
	ret z			;9df0
	and a			;9df1
	rra			;9df2
	jp L_9DEF		;9df3
entre_hl:		; HL dividido por dos, B veces
	inc b			;9df6   ; b es 0?
L_9DF7:
	dec b			;9df7
	ret z			;9df8
	and a			;9df9
	ld a,h			;9dfa
	rra			;9dfb
	ld h,a			;9dfc
	ld a,l			;9dfd
	rra			;9dfe
	ld l,a			;9dff
	jp L_9DF7		;9e00
por_hl:		; HL por dos, B veces
	inc b			;9e03   ; b es 0?
L_9E04:
	dec b			;9e04
	ret z			;9e05
	add hl,hl			;9e06   ; por 2
	jp L_9E04		;9e07
divide_a:		; A entre B: cociente en A, resto en B
	ld l,a			;9e0a   ; A, a 16 bits
	ld h,000h		;9e0b
	ld c,008h		;9e0d
L_9E0F:
	add hl,hl			;9e0f   ; ocho bits, uno a uno
	ld a,h			;9e10
	jp c,L_9E18		;9e11
	cp b			;9e14   ; cabe?
	jp c,L_9E1B		;9e15
L_9E18:
	sub b			;9e18
	inc l			;9e19
	ld h,a			;9e1a
L_9E1B:
	dec c			;9e1b
	jp nz,L_9E0F		;9e1c   ; otro bit
	ld a,l			;9e1f
	ld b,h			;9e20
	ret			;9e21
divide:		; HL entre DE: cociente en HL, resto en DE
	ld b,d			;9e22
	ld c,e			;9e23
	ld de,00000h		;9e24
	ld a,010h		;9e27
L_9E29:
	push af			;9e29   ; dieciseis bits
	add hl,hl			;9e2a   ; por 2
	ld a,e			;9e2b
	rla			;9e2c   ; y al otro
	ld e,a			;9e2d
	ld a,d			;9e2e
	rla			;9e2f   ; y al otro
	ld d,a			;9e30
	jp c,L_9E3B		;9e31
	ld a,e			;9e34   ; compara dos numeros de 16 bits
	sub c			;9e35
	ld a,d			;9e36
	sbc a,b			;9e37
	jp c,L_9E42		;9e38   ; no cabe
L_9E3B:
	ld a,e			;9e3b   ; resta de 16 bits
	sub c			;9e3c
	ld e,a			;9e3d
	ld a,d			;9e3e
	sbc a,b			;9e3f
	ld d,a			;9e40
	inc l			;9e41
L_9E42:
	pop af			;9e42
	dec a			;9e43   ; 1?
	jp nz,L_9E29		;9e44   ; otro bit
	ret			;9e47
multiplica:		; HL por DE
	ld b,h			;9e48
	ld c,l			;9e49
	ld hl,00000h		;9e4a
	ld a,010h		;9e4d
L_9E4F:
	add hl,hl			;9e4f   ; por 2
	ex de,hl			;9e50
	add hl,hl			;9e51   ; el multiplicador, bit a bit
	ex de,hl			;9e52
	jp nc,L_9E57		;9e53
	add hl,bc			;9e56   ; suma
L_9E57:
	dec a			;9e57   ; 1?
	jp nz,L_9E4F		;9e58
	ret			;9e5b
de_la_pila_8:		; El parametro de 8 bytes mas arriba
	ld hl,00008h		;9e5c   ; si se cumple, 0x0008
	jp L_9E75		;9e5f
de_la_pila_6:		; El de 6
	ld hl,00006h		;9e62   ; si no, 0x0006
	jp L_9E75		;9e65
de_la_pila_4:		; El de 4
	ld hl,00004h		;9e68
	jp L_9E75		;9e6b
de_la_pila_n:		; El que diga la palabra de detras de la llamada (nadie la llama)
	pop hl			;9e6e
	ld e,(hl)			;9e6f   ; la palabra a la que apunta
	inc hl			;9e70
	ld d,(hl)			;9e71
	inc hl			;9e72
	push hl			;9e73
	ex de,hl			;9e74
L_9E75:
	add hl,sp			;9e75   ; el parametro, contando desde la pila
	ld e,(hl)			;9e76   ; la palabra a la que apunta
	inc hl			;9e77
	ld d,(hl)			;9e78
	ex de,hl			;9e79
	ret			;9e7a

; ----------------------------------------------------------------------
; DATOS suelto_b02: Un byte suelto entre dos objetos del enlazador
;   0x9e7b..0x9e7c  (1 bytes)
DATA_suelto_b02:
	defb 001h	; 9e7b

; ======================================================================
; CODIGO 0x9e7c..0x9f92  (278 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS TECLAS SECRETAS Y LOS FUNDIDOS =====
; ----------------------------------------------------------------------
teclas_secretas:		; En pausa: mira la fila 6 del teclado y devuelve 1 (etapa siguiente), 2 (el final) o 0
	ld a,006h		;9e7c   ; fila 6
	call 04186h		;9e7e   ; la fila 6 entera
	ld (0d08bh),a		;9e81   ; 0xD08B teclas de la fila 6
	cp 0ffh		;9e84   ; ninguna tecla
	jp nz,L_9E8B		;9e86
	xor a			;9e89   ; devuelve 0
	ret			;9e8a
L_9E8B:
	cp 06dh		;9e8b   ; CTRL + CODE + F3: energia para los dos
	jp nz,L_9EA3		;9e8d
	ld de,0ccbah		;9e90   ; 0xCCBA corredor 1
	ld a,020h		;9e93   ; suma 0x20, con signo
	call 05472h		;9e95   ; 32 mas al corredor 1
	ld de,0ccddh		;9e98   ; 0xCCDD corredor 2
	ld a,020h		;9e9b   ; suma 0x20, con signo
	call 05472h		;9e9d   ; y al 2
	jp L_9EEE		;9ea0
L_9EA3:
	cp 0beh		;9ea3   ; SHIFT + F2: un segundo mas de reloj, hasta 59
	jp nz,L_9ECC		;9ea5
	ld a,(0cf23h)		;9ea8   ; 0xCF23 segundos
	cp 03bh		;9eab   ; menos de 59?
	jp nc,L_9ECC		;9ead   ; ya esta a 59
	ld c,0f1h		;9eb0   ; blanco sobre negro
	push bc			;9eb2
	ld c,00ch		;9eb3
	push bc			;9eb5
	ld c,006h		;9eb6   ; columna 6
	ld e,002h		;9eb8   ; 2 cifras
	ld a,(0cf23h)		;9eba   ; 0xCF23 segundos
	inc a			;9ebd
	ld (0cf23h),a		;9ebe   ; 0xCF23 segundos
	ld l,a			;9ec1   ; A, a 16 bits
	ld h,000h		;9ec2
	call 04ad3h		;9ec4   ; y lo pinta
	pop bc			;9ec7   ; quita los parametros de la pila
	pop bc			;9ec8
	jp L_9EEE		;9ec9
L_9ECC:
	ld a,(0d08bh)		;9ecc   ; 0xD08B teclas de la fila 6
	cp 0cbh		;9ecf   ; GRAPH + CODE + F1: a la etapa siguiente
	jp nz,L_9EE3		;9ed1
	ld a,(0cf14h)		;9ed4   ; 0xCF14 etapa, desde 0
	cp 014h		;9ed7   ; ROMA
	jp nc,L_9EE3		;9ed9   ; en la ultima no
	ld hl,0cf14h		;9edc   ; una mas
	inc (hl)			;9edf
	ld a,001h		;9ee0   ; devuelve 0x1
	ret			;9ee2
L_9EE3:
	ld a,(0d08bh)		;9ee3   ; 0xD08B teclas de la fila 6
	cp 017h		;9ee6   ; CAPS + F1 + F2 + F3: al final del juego
	jp nz,L_9EEE		;9ee8
	ld a,002h		;9eeb   ; devuelve 0x2
	ret			;9eed
L_9EEE:
	xor a			;9eee   ; devuelve 0
	ret			;9eef
funde:		; A = 1, los colores suben desde el negro; A = 0, bajan
	ld l,a			;9ef0
	push hl			;9ef1
	inc l			;9ef2   ; L es 0?
	dec l			;9ef3
	jp z,L_9EFD		;9ef4
	ld hl,00000h		;9ef7   ; empieza apagado
	jp L_9F00		;9efa
L_9EFD:
	ld hl,0000fh		;9efd   ; 15
L_9F00:
	ld a,l			;9f00
	ld (0d08dh),a		;9f01   ; 0xD08D tope de cada color
	ld a,010h		;9f04   ; 16 pasos
	pop hl			;9f06
L_9F07:
	push af			;9f07
	ld a,l			;9f08
	ld (0d08ch),a		;9f09   ; 0xD08C aparece o se apaga
	pop af			;9f0c
	push af			;9f0d
L_9F0E:
	ld a,(0c88ch)		;9f0e   ; 0xC88C cuadros pasados
	cp 003h		;9f11   ; cada tres cuadros
	jp c,L_9F0E		;9f13
	xor a			;9f16
	ld (0c88ch),a		;9f17   ; 0xC88C cuadros pasados
	xor a			;9f1a
L_9F1B:
	cp 010h		;9f1b   ; menos de 16?
	jp nc,L_9F73		;9f1d   ; los dieciseis
	ld l,a			;9f20   ; A, a 16 bits
	ld h,000h		;9f21
	add hl,hl			;9f23   ; por 2: la tabla es de palabras
	ld bc,0c045h		;9f24   ; 0xC045 la paleta en uso
	add hl,bc			;9f27
	push af			;9f28
	ld a,(hl)			;9f29   ; la palabra a la que apunta
	inc hl			;9f2a
	ld h,(hl)			;9f2b
	ld l,a			;9f2c
	ld c,h			;9f2d
	ld e,c			;9f2e
	ld a,(0d08dh)		;9f2f   ; 0xD08D tope de cada color
	cp e			;9f32
	jp nc,L_9F37		;9f33   ; el verde ya es menor
	ld e,a			;9f36
L_9F37:
	push de			;9f37   ; el rojo y el azul, por separado
	push af			;9f38
	ld a,l			;9f39
	and 00fh		;9f3a
	ld b,a			;9f3c
	pop af			;9f3d
	push af			;9f3e
	cp b			;9f3f
	jp nc,L_9F49		;9f40   ; el azul ya es menor
	ld e,a			;9f43
	ld a,l			;9f44
	and 0f0h		;9f45
	or e			;9f47
	ld l,a			;9f48
L_9F49:
	ld a,l			;9f49
	rrca			;9f4a   ; entre 16
	rrca			;9f4b
	rrca			;9f4c
	rrca			;9f4d
	and 00fh		;9f4e
	and 00fh		;9f50
	ld b,a			;9f52
	pop de			;9f53
	ld e,d			;9f54
	ld a,e			;9f55
	cp b			;9f56
	jp nc,L_9F65		;9f57   ; y el rojo
	ld a,e			;9f5a
	add a,a			;9f5b   ; por 16
	add a,a			;9f5c
	add a,a			;9f5d
	add a,a			;9f5e
	ld b,a			;9f5f
	ld a,l			;9f60
	and 00fh		;9f61
	or b			;9f63
	ld l,a			;9f64
L_9F65:
	ld a,l			;9f65
	pop de			;9f66
	ld d,e			;9f67
	ld e,a			;9f68
	pop af			;9f69
	push af			;9f6a
	call 04e0bh		;9f6b   ; el color rebajado
	pop af			;9f6e
	inc a			;9f6f
	jp L_9F1B		;9f70
L_9F73:
	ld hl,(0d08ch)		;9f73   ; 0xD08C aparece o se apaga
	inc l			;9f76   ; L es 0?
	dec l			;9f77
	jp z,L_9F85		;9f78   ; apagandose
	ld a,(0d08dh)		;9f7b   ; 0xD08D tope de cada color
	inc a			;9f7e   ; un paso mas
	ld (0d08dh),a		;9f7f   ; 0xD08D tope de cada color
	jp L_9F8C		;9f82
L_9F85:
	ld a,(0d08dh)		;9f85   ; 0xD08D tope de cada color
	dec a			;9f88   ; un paso menos
	ld (0d08dh),a		;9f89   ; 0xD08D tope de cada color
L_9F8C:
	pop af			;9f8c
	dec a			;9f8d   ; 1?
	jp nz,L_9F07		;9f8e   ; faltan pasos
	ret			;9f91

; ----------------------------------------------------------------------
; DATOS modos_t: Las dos lineas del primer menu
;   0x9f92..0x9f96  (4 bytes)
DATA_modos_t:
	defw 09f96h,09faah	; 9f92  -> DATA_modos_txt 0x9faa

; ----------------------------------------------------------------------
; DATOS modos_txt: "PLAYER1 VS COMPUTER" y "PLAYER1 VS PLAYER2"
;   0x9f96..0x9fbd  (39 bytes)
DATA_modos_txt:
	defb 050h,04ch,041h,059h,045h,052h,031h,020h,056h,053h,020h,043h,04fh,04dh,050h,055h	; 9f96  PLAYER1 VS COMPU
	defb 054h,045h,052h,000h,050h,04ch,041h,059h,045h,052h,031h,020h,056h,053h,020h,050h	; 9fa6  TER.PLAYER1 VS P
	defb 04ch,041h,059h,045h,052h,032h,000h	; 9fb6

; ----------------------------------------------------------------------
; DATOS empezar_t: Las tres del segundo
;   0x9fbd..0x9fc3  (6 bytes)
DATA_empezar_t:
	defw 09fc3h,09fd0h,09fdfh	; 9fbd  -> DATA_empezar_txt 0x9fd0 0x9fdf

; ----------------------------------------------------------------------
; DATOS empezar_txt: "START", "CONTINUE" y "PASSWORD"
;   0x9fc3..0x9fee  (43 bytes)
DATA_empezar_txt:
	defb 020h,020h,020h,020h,020h,020h,020h,053h,054h,041h,052h,054h,000h,020h,020h,020h	; 9fc3         START.
	defb 020h,020h,020h,043h,04fh,04eh,054h,049h,04eh,055h,045h,000h,020h,020h,020h,020h	; 9fd3     CONTINUE.
	defb 020h,020h,050h,041h,053h,053h,057h,04fh,052h,044h,000h	; 9fe3    PASSWORD.

; ----------------------------------------------------------------------
; DATOS elige_txt: "SELECT MODE"
;   0x9fee..0x9ffa  (12 bytes)
DATA_elige_txt:
	defb 053h,045h,04ch,045h,043h,054h,020h,04dh,04fh,044h,045h,000h	; 9fee  SELECT MODE.

; ----------------------------------------------------------------------
; DATOS comillas_txt: Las comillas donde se escribe la clave; el 0 final es el
;   primer byte del banco 3
;   0x9ffa..0xa000  (6 bytes)
DATA_comillas_txt:
	defb 022h,020h,020h,020h,020h,022h	; 9ffa

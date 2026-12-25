; ==========================================================================
; Super Runner - Pony Canyon - MSX2 - MegaROM de 128 KB (ASCII 8 KB) - banco 00
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: Cabecera del cartucho: "AB", INIT = 0x4010, sin
;   STATEMENT/DEVICE/TEXT
;   0x4000..0x4010  (16 bytes)
DATA_cabecera:
	defb 041h,042h	; 4000
	defw 04010h,00000h,00000h,00000h	; 4002  -> arranque 0x0000 0x0000 0x0000
	defb 000h,000h,000h,000h,000h,000h	; 400a

; ======================================================================
; CODIGO 0x4010..0x41d9  (457 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE =====
; ----------------------------------------------------------------------
arranque:		; INIT: pila, ranuras, bancos y a la rutina principal
	di			;4010
	ld sp,0f380h		;4011   ; la pila, debajo de las variables de la BIOS
	jp arranque_c		;4014   ; arranque_c: Prepara la maquina y entra en el programa
arranque_c:		; Prepara la maquina y entra en el programa
	call prepara		;4017   ; prepara: Pagina 2 en la ranura del cartucho, H
	jp principal		;401a   ; principal: Presentacion, titulo, menu y etapas, para siempre
prepara:		; Pagina 2 en la ranura del cartucho, H.TIMI y los tres bancos
	di			;401d
	call 00138h		;401e   ; BIOS RSLREG - Reads the primary slot register | ranuras primarias
	rrca			;4021   ; los bits de la pagina 1
	rrca			;4022
	and 003h		;4023   ; la de la pagina 1, donde esta el cartucho
	ld c,a			;4025   ; A, a 16 bits
	ld b,000h		;4026
	ld hl,0fcc1h		;4028   ; EXPTBL
	add hl,bc			;402b
	or (hl)			;402c   ; con subranuras?
	jp p,L_4039		;402d   ; bit 7 a cero: ranura sin subranuras
	ld c,a			;4030
	inc hl			;4031   ; SLTTBL, cuatro mas alla
	inc hl			;4032
	inc hl			;4033   ; dos bytes mas alla
	inc hl			;4034
	ld a,(hl)			;4035   ; lo que hay en 0xFFFF de esa ranura
	and 00ch		;4036   ; la subranura de la pagina 1
	or c			;4038
L_4039:
	push af			;4039   ; la ranura de la pagina 1, para el gancho
	ld hl,08000h		;403a   ; la pagina 2 (0x8000)
	call 00024h		;403d   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: cambia la ranura de una pagina
	ld hl,0fd9fh		;4040   ; H.TIMI
	ld a,0f7h		;4043   ; un RST 30h: llamada entre ranuras
	di			;4045
	ld (hl),a			;4046   ; la escribe en el gancho
	pop af			;4047
	inc hl			;4048
	ld (hl),a			;4049   ; con la ranura del cartucho
	ld de,gancho		;404a   ; a b00:4198
	inc hl			;404d
	ld (hl),e			;404e   ; guarda la palabra
	inc hl			;404f
	ld (hl),d			;4050
	inc hl			;4051
	ld a,0c9h		;4052   ; y un `ret`
	ld (hl),a			;4054
	ld a,001h		;4055   ; banco 1
	ld (06800h),a		;4057   ; mapper: ventana 0x6000, para siempre
	inc a			;405a
	ld (07000h),a		;405b   ; mapper: ventana 0x8000 = 2, para siempre
	inc a			;405e
	ld (07800h),a		;405f   ; mapper: ventana 0xA000 = 3
	ei			;4062   ; a partir de aqui ya suena y cuenta cuadros
	ret			;4063
espera_vdp:		; Dos `ex (sp),hl`: tiempo para que el VDP atienda
	ex (sp),hl			;4064   ; tiempo para el VDP
	ex (sp),hl			;4065
	ret			;4066
pon_colores:		; Letra A, fondo E, borde C, SCREEN 2 y a vaciar la VRAM
	ld hl,0f3e9h		;4067   ; 0xF3E9 FORCLR
	ld (hl),a			;406a   ; FORCLR
	ld a,e			;406b
	ld hl,0f3eah		;406c   ; 0xF3EA BAKCLR
	ld (hl),a			;406f   ; BAKCLR
	ld a,c			;4070
	ld hl,0f3ebh		;4071   ; 0xF3EB BDRCLR
	ld (hl),a			;4074   ; BDRCLR
	ld a,002h		;4075   ; SCREEN 2
	call 00062h		;4077   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone los colores
	call vacia_pantalla		;407a   ; vacia_pantalla: 16 KB de VRAM a cero, sprites fuera y tablas de SCREEN 2
	ret			;407d
pon_colores_solo:		; Igual, solo con los colores (nadie la llama)
	ld hl,0f3e9h		;407e   ; 0xF3E9 FORCLR
	ld (hl),a			;4081
	ld a,e			;4082
	ld hl,0f3eah		;4083   ; 0xF3EA BAKCLR
	ld (hl),a			;4086
	ld a,c			;4087
	ld hl,0f3ebh		;4088   ; 0xF3EB BDRCLR
	ld (hl),a			;408b
	ld a,008h		;408c
	call 00062h		;408e   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone los colores
	ret			;4091
vacia_pantalla:		; 16 KB de VRAM a cero, sprites fuera y tablas de SCREEN 2
	ld hl,00000h		;4092
	ld de,04000h		;4095   ; cabecera: Cabecera del cartucho
	ld c,000h		;4098   ; con ceros
	call llena		;409a   ; llena: DE bytes de VRAM desde HL, con C
	call 0003bh		;409d   ; BIOS INITIO - Initialises the device | INITIO
	ld hl,0fcafh		;40a0   ; 0xFCAF SCRMOD
	ld a,002h		;40a3   ; SCREEN 2
	ld (hl),a			;40a5
	call 00069h		;40a6   ; BIOS CLRSPR - Initialises all sprites | CLRSPR: borra los sprites
	ld a,002h		;40a9
	call 0005fh		;40ab   ; BIOS CHGMOD - Switches to given screen mode | CHGMOD: cambia de SCREEN
	call 00072h		;40ae   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | INIGRP: SCREEN 2
	call 0007eh		;40b1   ; BIOS SETGRP - Switches VDP to SCREEN 2 mode | SETGRP: el VDP en SCREEN 2
	call 000c3h		;40b4   ; BIOS CLS - Clears the screen | CLS
	ret			;40b7

; ----------------------------------------------------------------------
; ===== VDP, TECLADO Y PSG =====
; ----------------------------------------------------------------------
lee_byte:		; A = VRAM (HL) (nadie la llama)
	di			;40b8
	ld a,l			;40b9   ; la direccion, al VDP
	out (099h),a		;40ba
	ld a,h			;40bc
	out (099h),a		;40bd
	call espera_vdp		;40bf   ; espera_vdp: Dos `ex
	in a,(098h)		;40c2   ; de la VRAM
	ei			;40c4
	ret			;40c5
pon_byte:		; VRAM (HL) = E
	di			;40c6
	ld a,l			;40c7   ; la direccion, al VDP
	out (099h),a		;40c8
	ld a,h			;40ca
	add a,040h		;40cb   ; bit 6: escribir
	out (099h),a		;40cd
	call espera_vdp		;40cf   ; espera_vdp: Dos `ex
	ld a,e			;40d2
	out (098h),a		;40d3   ; a la VRAM
	ei			;40d5
	ret			;40d6
llena:		; DE bytes de VRAM desde HL, con C
	di			;40d7
	ld a,l			;40d8   ; la direccion, al VDP
	out (099h),a		;40d9
	ld a,h			;40db
	add a,040h		;40dc   ; bit 6: escribir
	out (099h),a		;40de
	call espera_vdp		;40e0   ; espera_vdp: Dos `ex
L_40E3:
	ld a,c			;40e3
	out (098h),a		;40e4   ; a la VRAM
	dec de			;40e6
	ld a,d			;40e7
	or e			;40e8
	jp nz,L_40E3		;40e9
	ei			;40ec
	ret			;40ed
copia_a_vram:		; BC bytes de RAM (HL) a VRAM (DE) (nadie la llama)
	di			;40ee
	ld a,e			;40ef   ; la direccion, al VDP
	out (099h),a		;40f0
	ld a,d			;40f2
	add a,040h		;40f3   ; bit 6: para escribir
	out (099h),a		;40f5
	call espera_vdp		;40f7   ; espera_vdp: Dos `ex
L_40FA:
	ld a,(hl)			;40fa
	out (098h),a		;40fb   ; a la VRAM
	inc hl			;40fd
	dec bc			;40fe
	ld a,b			;40ff
	or c			;4100
	jp nz,L_40FA		;4101
	ei			;4104
	ret			;4105
copia_de_vram:		; BC bytes de VRAM (HL) a RAM (DE) (nadie la llama)
	di			;4106
	ld a,l			;4107   ; la direccion, al VDP
	out (099h),a		;4108
	ld a,h			;410a
	out (099h),a		;410b
	call espera_vdp		;410d   ; espera_vdp: Dos `ex
L_4110:
	in a,(098h)		;4110   ; de la VRAM
	ld (de),a			;4112
	inc de			;4113
	dec bc			;4114
	ld a,b			;4115
	or c			;4116
	jp nz,L_4110		;4117
	ei			;411a
	ret			;411b
mando:		; La direccion del mando 2, el 1 o los cursores: el primero que no este quieto
	ld a,002h		;411c   ; mando 2
	call 000d5h		;411e   ; BIOS GTSTCK - Returns the joystick status | GTSTCK: cursores o mando
	or a			;4121
	ret nz			;4122
	ld a,001h		;4123   ; mando 1
	call 000d5h		;4125   ; BIOS GTSTCK - Returns the joystick status | GTSTCK: cursores o mando
	or a			;4128
	ret nz			;4129
	ld a,000h		;412a   ; cursores
mando_de:		; GTSTCK de A: 0 cursores, 1 y 2 los mandos
	call 000d5h		;412c   ; BIOS GTSTCK - Returns the joystick status | GTSTCK: cursores o mando
	ret			;412f
mando_cualquiera:		; Igual que b00:411C, en un bucle (nadie la llama)
	ld b,002h		;4130
L_4132:
	ld a,b			;4132
	push bc			;4133
	call 000d5h		;4134   ; BIOS GTSTCK - Returns the joystick status | GTSTCK: cursores o mando
	pop bc			;4137
	or a			;4138   ; un mando que no este quieto manda
	ret nz			;4139
	dec b			;413a
	ret c			;413b
	jr L_4132		;413c
boton:		; El boton del mando 2, del 1 o el espacio
	ld a,002h		;413e   ; mando 2
	call 000d8h		;4140   ; BIOS GTTRIG - Returns current trigger status | GTTRIG: boton
	or a			;4143
	ret nz			;4144
	ld a,001h		;4145   ; mando 1
	call 000d8h		;4147   ; BIOS GTTRIG - Returns current trigger status | GTTRIG: boton
	or a			;414a
	ret nz			;414b
	ld a,000h		;414c   ; espacio
boton_de:		; GTTRIG de A
	call 000d8h		;414e   ; BIOS GTTRIG - Returns current trigger status | GTTRIG: boton
	ret			;4151
boton_cualquiera:		; Igual que b00:413E, en un bucle (nadie la llama)
	ld b,002h		;4152
L_4154:
	ld a,b			;4154
	push bc			;4155
	call 000d8h		;4156   ; BIOS GTTRIG - Returns current trigger status | GTTRIG: boton
	pop bc			;4159
	or a			;415a
	ret nz			;415b
	dec b			;415c
	ret c			;415d
	jr L_4154		;415e
calla_psg:		; GICINI y el mezclador en 0xB8: tres tonos, sin ruido
	call 00090h		;4160   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | GICINI: inicia el PSG
	di			;4163
	ld a,007h		;4164   ; R7 del PSG
	ld e,0b8h		;4166
	call 00093h		;4168   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG: registro A = E
	di			;416b
	ret			;416c
inicia_psg:		; GICINI
	call 00090h		;416d   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement | GICINI: inicia el PSG
	ret			;4170
psg:		; Registro A del PSG = E
	call 00093h		;4171   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG: registro A = E
	ret			;4174
lee_psg:		; Registro A del PSG
	call 00096h		;4175   ; BIOS RDPSG - Reads value from PSG-register | RDPSG: lee el registro A
	ret			;4178
psg_pon_y_lee:		; Escribe E en el registro A y lee el registro C
	di			;4179
	push bc			;417a
	call 00093h		;417b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG: registro A = E
	di			;417e
	pop bc			;417f
	ld a,c			;4180
	call 00096h		;4181   ; BIOS RDPSG - Reads value from PSG-register | RDPSG: lee el registro A
	ei			;4184
	ret			;4185
fila_teclas:		; La fila A de la matriz del teclado
	call 00141h		;4186   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT: una fila del teclado
	ret			;4189
tecla_pulsada:		; Vacia el bufer del teclado; devuelve la ultima tecla o 0
	xor a			;418a
L_418B:
	ld e,a			;418b
	call 0009ch		;418c   ; BIOS CHSNS - Tests the status of the keyboard buffer | CHSNS: hay tecla?
	ld a,e			;418f
	ret z			;4190   ; no queda ninguna
	call 0009fh		;4191   ; BIOS CHGET - One character input (waiting) | CHGET: la tecla
	jr L_418B		;4194
nada:		; Un `ret`
	ret			;4196
nada_2:		; Otro `ret` (solo lo llama b00:44F4, que no llama nadie)
	ret			;4197

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION =====
; ----------------------------------------------------------------------
gancho:		; H.TIMI: 60 veces por segundo
	call interrupcion		;4198   ; interrupcion: Cambia de tabla de sprites, cuenta el cuadro y toca la musica
	ret			;419b
abre_int:		; `ei`
	ei			;419c
	ret			;419d
cierra_int:		; `di`
	di			;419e
	ret			;419f
color_suelto:		; Color A de la paleta = E, C (nadie la llama)
	di			;41a0
	out (099h),a		;41a1
	ld a,090h		;41a3
	out (099h),a		;41a5
	ld a,e			;41a7
	out (09ah),a		;41a8
	ld a,c			;41aa
	out (09ah),a		;41ab
	ei			;41ad
	ret			;41ae
registro_vdp:		; R#E = A
	di			;41af
	out (099h),a		;41b0
	ld a,e			;41b2
	add a,080h		;41b3
	out (099h),a		;41b5
	ei			;41b7
	ret			;41b8
pon_modo:		; CHGMOD
	call 0005fh		;41b9   ; BIOS CHGMOD - Switches to given screen mode | CHGMOD: cambia de SCREEN
	ret			;41bc
banco_casa:		; Banco 3 en la ventana 0xA000
	ld a,003h		;41bd
pon_banco:		; Banco A en la ventana 0xA000, y apuntado
	ld (07800h),a		;41bf
	ld (0c88ah),a		;41c2   ; 0xC88A banco puesto en 0xA000
	ret			;41c5
bancos_14_15:		; Bancos 0x0E y 0x0F en 0x8000 y 0xA000 (nadie la llama)
	ld a,00eh		;41c6
	ld (07000h),a		;41c8
	inc a			;41cb
	ld (07800h),a		;41cc
	ret			;41cf
banco_y_casa:		; Banco A en 0xA000 y el 2 en 0x8000 (nadie la llama)
	ld (07800h),a		;41d0
	ld a,002h		;41d3
	ld (07000h),a		;41d5
	ret			;41d8

; ----------------------------------------------------------------------
; DATOS espejo_de: Figuras del banco 0x0F a las que se da la vuelta: pelota
;   inclinada (dos) y aro
;   0x41d9..0x41df  (6 bytes)
DATA_espejo_de:
	defw 0b5c0h,0b610h,0b750h	; 41d9

; ----------------------------------------------------------------------
; DATOS espejo_a: Donde quedan en RAM
;   0x41df..0x41e5  (6 bytes)
DATA_espejo_a:
	defw 0c76ah,0c7cah,0c82ah	; 41df

; ----------------------------------------------------------------------
; DATOS espejo_n: Trozos de 0x30 bytes de cada una
;   0x41e5..0x41e8  (3 bytes)
DATA_espejo_n:
	defb 002h,002h,002h	; 41e5

; ======================================================================
; CODIGO 0x41e8..0x461e  (1078 bytes)
; ======================================================================


interrupcion:		; Cambia de tabla de sprites, cuenta el cuadro y toca la musica
	ld e,00bh		;41e8   ; R#11: el bit alto de la tabla de sprites
	ld a,(0c88bh)		;41ea   ; 0xC88B tabla de sprites de este cuadro
	xor 001h		;41ed   ; una vez 0x1C00 y otra 0x9C00: con dos tablas caben el doble de sprites, a costa de parpadear
	ld (0c88bh),a		;41ef   ; 0xC88B tabla de sprites de este cuadro
	call registro_vdp		;41f2   ; R#11 decide de donde salen los atributos de los sprites
	ld hl,0c88ch		;41f5   ; 0xC88C cuadros pasados
	inc (hl)			;41f8
	xor a			;41f9
	ld (0c88dh),a		;41fa   ; 0xC88D a cero en cada interrupcion
	call 06787h		;41fd   ; el motor de sonido
	ret			;4200
espera:		; A cuadros (nadie la llama)
	ld l,a			;4201
	xor a			;4202
	ld (0c88ch),a		;4203   ; 0xC88C cuadros pasados
L_4206:
	ld a,(0c88ch)		;4206   ; 0xC88C cuadros pasados
	cp l			;4209
	jp c,L_4206		;420a
	ret			;420d
tecla_energia:		; Devuelve 1 si estan apretadas ESC y F5 a la vez
	ld a,007h		;420e   ; la fila 7
	call fila_teclas		;4210   ; fila_teclas: La fila A de la matriz del teclado
	cp 0f9h		;4213   ; a cero los bits 1 (F5) y 2 (ESC)
	jp nz,L_421B		;4215   ; si no son esas dos, 0
	ld a,001h		;4218   ; 1: las dos apretadas
	ret			;421a
L_421B:
	xor a			;421b   ; devuelve 0
	ret			;421c
boton_b:		; El segundo boton: GRAPH (A = 0) o el B del mando A
	or a			;421d   ; 0?
	jp nz,L_4230		;421e
	ld a,006h		;4221   ; la fila 6
	call fila_teclas		;4223   ; fila_teclas: La fila A de la matriz del teclado
	and 004h		;4226   ; bit 2: GRAPH
	jp nz,L_422E		;4228
	ld a,001h		;422b   ; 1: apretado
	ret			;422d
L_422E:
	xor a			;422e   ; devuelve 0
	ret			;422f
L_4230:
	dec a			;4230   ; mando 1 o 2
	add a,a			;4231   ; por 16
	add a,a			;4232
	add a,a			;4233
	add a,a			;4234
	add a,a			;4235   ; por 4
	add a,a			;4236   ; el valor de R15 que elige ese mando
	sub 071h		;4237
	ld e,a			;4239
	ld c,00eh		;423a   ; R14
	ld a,00fh		;423c
	call psg_pon_y_lee		;423e   ; psg_pon_y_lee: Escribe E en el registro A y lee el registro C
	and 020h		;4241   ; bit 5: el boton B
	jp nz,L_4249		;4243
	ld a,001h		;4246   ; 1: apretado
	ret			;4248
L_4249:
	xor a			;4249   ; devuelve 0
	ret			;424a
algun_boton_b:		; GRAPH o el B de cualquiera de los dos mandos
	xor a			;424b   ; 0: 0 GRAPH, 1 y 2 mandos
	call boton_b		;424c   ; boton_b: El segundo boton
	or a			;424f   ; 0?
	jp nz,L_4265		;4250
	ld a,001h		;4253   ; 1: 0 GRAPH, 1 y 2 mandos
	call boton_b		;4255   ; boton_b: El segundo boton
	or a			;4258   ; 0?
	jp nz,L_4265		;4259
	ld a,002h		;425c   ; 2: 0 GRAPH, 1 y 2 mandos
	call boton_b		;425e   ; boton_b: El segundo boton
	or a			;4261   ; 0?
	jp z,L_4268		;4262
L_4265:
	ld a,001h		;4265   ; devuelve 0x1
	ret			;4267
L_4268:
	xor a			;4268   ; devuelve 0
	ret			;4269

; ----------------------------------------------------------------------
; ===== SPRITES Y COLORES =====
; ----------------------------------------------------------------------
media_figura:		; Un cuadro de 16 x 16 de una cosa: dos sprites, en la tabla 1 (bit 0), en la 2 (bit 1) o en las dos
	add a,a			;426a   ; por 4
	add a,a			;426b
	push af			;426c
	dec c			;426d
	ld hl,00006h		;426e   ; el parametro de la pila, 0x0006
	add hl,sp			;4271
	ld a,(hl)			;4272
	and 001h		;4273   ; la tabla 1
	pop hl			;4275
	ld l,h			;4276
	push de			;4277   ; se guarda el segundo parametro
	push bc			;4278
	push hl			;4279
	or a			;427a   ; 0?
	jp z,L_4291		;427b
	push hl			;427e
	ld a,c			;427f   ; la Y, en su registro
	ld d,e			;4280
	ld e,a			;4281
	ld hl,0000ah		;4282   ; el parametro de la pila, 0x000a
	add hl,sp			;4285
	ld c,(hl)			;4286
	pop hl			;4287
	ld h,000h		;4288
	ld a,h			;428a
	or 01eh		;428b   ; la tabla de atributos, 0x1E00
	ld h,a			;428d
	call dos_sprites		;428e   ; escribe Y, X y patron de los dos sprites
L_4291:
	ld hl,0000ah		;4291   ; el parametro de la pila, 0x000a
	add hl,sp			;4294
	ld a,(hl)			;4295
	and 002h		;4296   ; la tabla 2
	pop hl			;4298
	pop bc			;4299
	pop de			;429a
	or a			;429b
	ret z			;429c
	push de			;429d   ; se guarda el segundo parametro
	push bc			;429e
	ld a,l			;429f
	ld (0c88eh),a		;42a0   ; se guarda, que el VDP va a otra parte
	ld e,00eh		;42a3   ; R#14
	ld a,002h		;42a5   ; R#14 = 2: a partir de 0x8000
	call registro_vdp		;42a7   ; registro_vdp: R#E = A
	pop bc			;42aa
	ld a,c			;42ab
	pop de			;42ac
	ld d,e			;42ad
	ld e,a			;42ae
	ld hl,00002h		;42af   ; el parametro de la pila, 0x0002
	add hl,sp			;42b2
	ld c,(hl)			;42b3
	ld hl,(0c88eh)		;42b4   ; 0xC88E sprite
	ld h,000h		;42b7
	ld a,h			;42b9
	or 01eh		;42ba   ; la tabla de atributos, 0x1E00
	ld h,a			;42bc
	call dos_sprites		;42bd   ; y lo mismo en la segunda tabla
	ld e,00eh		;42c0   ; R#14
	xor a			;42c2   ; = 0x00
	call registro_vdp		;42c3   ; y vuelve a R#14 = 0
	ret			;42c6
esconde_media:		; Los dos sprites a la linea 0xBF, fuera de la vista
	add a,a			;42c7   ; por 4
	add a,a			;42c8
	ld c,a			;42c9   ; A, a 16 bits
	ld b,000h		;42ca
	ld a,b			;42cc
	or 01eh		;42cd   ; la tabla de atributos, 0x1E00
	ld b,a			;42cf
	ld l,c			;42d0
	ld h,b			;42d1
	ld a,e			;42d2
	and 001h		;42d3
	push hl			;42d5
	push de			;42d6   ; se guarda el segundo parametro
	or a			;42d7   ; 0?
	jp z,L_42EB		;42d8
	ld e,0bfh		;42db   ; debajo de la pantalla
	push hl			;42dd
	call pon_byte		;42de   ; pon_byte: VRAM
	pop hl			;42e1
	inc hl			;42e2   ; dos bytes mas alla
	inc hl			;42e3
	inc hl			;42e4   ; dos bytes mas alla
	inc hl			;42e5
	ld e,0bfh		;42e6
	call pon_byte		;42e8   ; pon_byte: VRAM
L_42EB:
	dec sp			;42eb   ; recupera A de la pila
	pop af			;42ec
	inc sp			;42ed
	and 002h		;42ee
	pop hl			;42f0
	or a			;42f1
	ret z			;42f2
	push hl			;42f3
	ld e,00eh		;42f4   ; R#14
	ld a,002h		;42f6   ; = 0x02
	call registro_vdp		;42f8   ; registro_vdp: R#E = A
	pop hl			;42fb
	ld e,0bfh		;42fc
	push hl			;42fe
	call pon_byte		;42ff   ; pon_byte: VRAM
	pop hl			;4302
	inc hl			;4303   ; dos bytes mas alla
	inc hl			;4304
	inc hl			;4305   ; dos bytes mas alla
	inc hl			;4306
	ld e,0bfh		;4307
	call pon_byte		;4309   ; pon_byte: VRAM
	ld e,00eh		;430c   ; R#14
	xor a			;430e   ; = 0x00
	call registro_vdp		;430f   ; y vuelve a R#14 = 0
	ret			;4312
colores_figura:		; Los 16 colores por linea de un sprite (patron + 0x20), en la tabla 1, la 2 o las dos
	ex de,hl			;4313
	ld (0c88fh),hl		;4314   ; 0xC88F dibujo
	ld e,c			;4317
	ld l,a			;4318   ; A, a 16 bits
	ld h,000h		;4319
	add hl,hl			;431b   ; por 16
	add hl,hl			;431c
	add hl,hl			;431d
	add hl,hl			;431e
	ld bc,01c00h		;431f   ; la tabla de colores de los sprites, 16 bytes por sprite
	add hl,bc			;4322
	ld a,e			;4323
	and 001h		;4324
	push hl			;4326
	ld d,e			;4327
	push de			;4328   ; se guarda el segundo parametro
	or a			;4329   ; 0?
	jp z,L_433A		;432a
	ex de,hl			;432d
	ld hl,(0c88fh)		;432e   ; 0xC88F dibujo
	ld bc,00020h		;4331   ; los colores van detras de los 32 bytes del dibujo
	add hl,bc			;4334
	ld c,010h		;4335   ; 16 bytes
	call pon_c		;4337   ; 16 bytes
L_433A:
	pop af			;433a
	and 002h		;433b
	pop hl			;433d
	or a			;433e
	ret z			;433f
	push hl			;4340
	ld e,00eh		;4341   ; R#14
	ld a,002h		;4343   ; = 0x02
	call registro_vdp		;4345   ; registro_vdp: R#E = A
	pop hl			;4348
	ex de,hl			;4349
	ld hl,(0c88fh)		;434a   ; 0xC88F dibujo
	ld bc,00020h		;434d
	add hl,bc			;4350
	ld c,010h		;4351   ; 16 bytes
	call pon_c		;4353   ; los mismos 16
	ld e,00eh		;4356   ; R#14
	xor a			;4358   ; = 0x00
	call registro_vdp		;4359   ; y vuelve a R#14 = 0
	ret			;435c
corredor_sprites:		; Los cuatro sprites del corredor, en las dos tablas
	push de			;435d   ; se guarda el segundo parametro
	ld e,00eh		;435e   ; R#14
	push af			;4360
	ld a,002h		;4361   ; = 0x02
	ld hl,0c892h		;4363   ; 0xC892 Y
	ld (hl),c			;4366
	call registro_vdp		;4367   ; registro_vdp: R#E = A
	pop af			;436a
	ld (0c891h),a		;436b   ; 0xC891 primer sprite
	add a,a			;436e   ; por 4
	add a,a			;436f
	ld c,a			;4370   ; A, a 16 bits
	ld b,000h		;4371
	ld a,b			;4373
	or 01eh		;4374   ; la tabla de atributos, 0x1E00
	ld b,a			;4376
	ld l,c			;4377
	ld h,b			;4378
	ld a,(0c892h)		;4379   ; 0xC892 Y
	dec a			;437c
	pop de			;437d
	ld d,e			;437e
	push de			;437f   ; se guarda el segundo parametro
	ld e,a			;4380
	push af			;4381
	ld a,(0c891h)		;4382   ; 0xC891 primer sprite
	and 004h		;4385   ; en la segunda tabla, el patron del otro juego
	add a,a			;4387   ; por 4
	add a,a			;4388
	ld c,a			;4389
	push af			;438a
	ld (0c893h),hl		;438b   ; 0xC893 atributos
	call cuatro_sprites		;438e   ; la segunda tabla
	ld e,00eh		;4391   ; R#14
	xor a			;4393   ; = 0x00
	call registro_vdp		;4394   ; registro_vdp: R#E = A
	pop bc			;4397
	ld c,b			;4398
	pop af			;4399
	pop de			;439a
	ld d,e			;439b
	ld e,a			;439c
	ld hl,(0c893h)		;439d   ; 0xC893 atributos
	call cuatro_sprites		;43a0   ; y la primera
	ret			;43a3
esconde_corredor:		; Dos sprites fuera, en las dos tablas
	ld e,00eh		;43a4   ; R#14
	push af			;43a6
	ld a,002h		;43a7   ; = 0x02
	call registro_vdp		;43a9   ; registro_vdp: R#E = A
	pop af			;43ac
	add a,a			;43ad   ; por 4
	add a,a			;43ae
	ld c,a			;43af   ; A, a 16 bits
	ld b,000h		;43b0
	ld a,b			;43b2
	or 01eh		;43b3   ; la tabla de atributos, 0x1E00
	ld b,a			;43b5
	ld l,c			;43b6
	ld h,b			;43b7
	ld e,0bfh		;43b8   ; debajo de la pantalla
	push hl			;43ba
	call pon_byte		;43bb   ; pon_byte: VRAM
	pop hl			;43be
	push hl			;43bf
	inc hl			;43c0   ; dos bytes mas alla
	inc hl			;43c1
	inc hl			;43c2   ; dos bytes mas alla
	inc hl			;43c3
	ld e,0bfh		;43c4
	call pon_byte		;43c6   ; pon_byte: VRAM
	ld e,00eh		;43c9   ; R#14
	xor a			;43cb   ; = 0x00
	call registro_vdp		;43cc   ; y vuelve a R#14 = 0
	pop hl			;43cf
	ld e,0bfh		;43d0
	push hl			;43d2
	call pon_byte		;43d3   ; pon_byte: VRAM
	pop hl			;43d6
	inc hl			;43d7   ; dos bytes mas alla
	inc hl			;43d8
	inc hl			;43d9   ; dos bytes mas alla
	inc hl			;43da
	ld e,0bfh		;43db
	call pon_byte		;43dd   ; pon_byte: VRAM
	ret			;43e0
colores_corredor:		; Los dos colores del corredor A en sus cuatro sprites, en las dos tablas
	push de			;43e1   ; se guarda el segundo parametro
	ld e,00eh		;43e2   ; R#14
	push af			;43e4
	ld a,002h		;43e5
	push af			;43e7
	ld a,c			;43e8
	ld (0c896h),a		;43e9   ; el segundo color
	pop af			;43ec
	call registro_vdp		;43ed   ; registro_vdp: R#E = A
	pop hl			;43f0
	ld l,h			;43f1
	ld h,000h		;43f2
	add hl,hl			;43f4   ; 64 bytes de color por corredor
	add hl,hl			;43f5
	add hl,hl			;43f6
	add hl,hl			;43f7
	add hl,hl			;43f8
	add hl,hl			;43f9
	ld bc,01c00h		;43fa
	add hl,bc			;43fd
	pop de			;43fe
	ld a,(0c896h)		;43ff   ; 0xC896 color de la segunda
	ld c,a			;4402
	ld (0c897h),hl		;4403   ; 0xC897 colores en la VRAM
	push bc			;4406
	ld a,e			;4407   ; y el primero
	ld (0c895h),a		;4408   ; 0xC895 color de la primera capa
	call colores_4		;440b   ; los sprites 0 a 3 del corredor
	pop bc			;440e
	push bc			;440f
	ld hl,0c895h		;4410   ; 0xC895 color de la primera capa
	ld e,(hl)			;4413
	ld hl,(0c897h)		;4414   ; 0xC897 colores en la VRAM
	ld (0c897h),hl		;4417   ; 0xC897 colores en la VRAM
	ld bc,00080h		;441a
	add hl,bc			;441d
	pop bc			;441e
	push bc			;441f
	ld a,e			;4420
	ld (0c895h),a		;4421   ; 0xC895 color de la primera capa
	call colores_4		;4424   ; y los cuatro que usa en la otra ventana
	ld e,00eh		;4427   ; R#14
	xor a			;4429   ; = 0x00
	call registro_vdp		;442a   ; registro_vdp: R#E = A
	pop bc			;442d
	ld hl,0c895h		;442e   ; 0xC895 color de la primera capa
	ld e,(hl)			;4431
	ld hl,(0c897h)		;4432   ; 0xC897 colores en la VRAM
	ld (0c897h),hl		;4435   ; 0xC897 colores en la VRAM
	push bc			;4438
	ld a,e			;4439
	ld (0c895h),a		;443a   ; 0xC895 color de la primera capa
	call colores_4		;443d   ; colores_4: 16 lineas de E, 16 de C, otra vez E y otra C
	pop bc			;4440
	push bc			;4441
	ld hl,0c895h		;4442   ; 0xC895 color de la primera capa
	ld e,(hl)			;4445
	ld hl,(0c897h)		;4446   ; 0xC897 colores en la VRAM
	ld bc,00080h		;4449
	add hl,bc			;444c
	pop bc			;444d
	call colores_4		;444e   ; colores_4: 16 lineas de E, 16 de C, otra vez E y otra C
	ret			;4451
patrones_corredor:		; Los 128 bytes del dibujo DE del corredor A, a la VRAM
	or a			;4452   ; 0?
	jp z,L_445C		;4453
	ld hl,03880h		;4456   ; los del segundo
	jp L_445F		;4459
L_445C:
	ld hl,03800h		;445c   ; los del primero
L_445F:
	push hl			;445f
	ex de,hl			;4460
	ld c,080h		;4461   ; 128 bytes
	pop de			;4463
	call pon_c		;4464   ; 128 bytes: cuatro sprites de 32
	ret			;4467
patrones_figura:		; Los dos sprites de un cuadro: dibujo y, 0x30 mas alla, contorno
	ld l,a			;4468   ; A, a 16 bits
	ld h,000h		;4469
	add hl,hl			;446b   ; por 8
	add hl,hl			;446c
	add hl,hl			;446d
	ld bc,03800h		;446e
	add hl,bc			;4471
	push af			;4472
	push hl			;4473
	ld l,e			;4474
	ld h,d			;4475
	ld c,020h		;4476   ; 32 bytes
	ex de,hl			;4478
	ld (0c899h),hl		;4479   ; 0xC899 dibujo
	ex de,hl			;447c
	pop de			;447d
	call pon_c		;447e   ; pon_c: C bytes de HL a VRAM
	pop af			;4481
	add a,004h		;4482
	ld l,a			;4484   ; A, a 16 bits
	ld h,000h		;4485
	add hl,hl			;4487   ; por 8
	add hl,hl			;4488
	add hl,hl			;4489
	ld bc,03800h		;448a
	add hl,bc			;448d
	push hl			;448e
	ld hl,(0c899h)		;448f   ; 0xC899 dibujo
	ex de,hl			;4492
	ld hl,00030h		;4493
	add hl,de			;4496
	ld c,020h		;4497   ; 32 bytes
	pop de			;4499
	call pon_c		;449a   ; pon_c: C bytes de HL a VRAM
	ret			;449d
inicio:		; Clic del teclado fuera, sonido callado y las tres figuras vueltas
	xor a			;449e
	ld (0f3dbh),a		;449f   ; CLIKSW: sin clic
	xor a			;44a2
	ld (0c88bh),a		;44a3   ; 0xC88B tabla de sprites de este cuadro
	call nada		;44a6   ; nada: Un `ret`
	call 0685dh		;44a9   ; b01 apaga_sonido: Todo a cero, y a tocar la musica 0x0A, que es silencio
	call banco_casa		;44ac   ; banco_casa: Banco 3 en la ventana 0xA000
	call prepara_espejos		;44af   ; prepara_espejos: Da la vuelta a tres figuras del banco 0x0F
	ret			;44b2
prepara_espejos:		; Da la vuelta a tres figuras del banco 0x0F
	call inicia_psg		;44b3   ; inicia_psg: GICINI
	ld e,080h		;44b6   ; = 0x80
	ld a,007h		;44b8   ; R7
	call psg		;44ba   ; psg: Registro A del PSG = E
	ld a,00fh		;44bd   ; banco 0x0F
	call pon_banco		;44bf   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	xor a			;44c2
L_44C3:
	cp 003h		;44c3   ; menos de 3?
	ret nc			;44c5   ; hechas las tres
	ld c,030h		;44c6   ; trozos de 0x30: 32 de dibujo y 16 de color
	push af			;44c8
	push bc			;44c9
	ld l,a			;44ca   ; A, a 16 bits
	ld h,000h		;44cb
	add hl,hl			;44cd   ; por 2: la tabla es de palabras
	ld bc,041dfh		;44ce   ; espejo_a: Donde quedan en RAM
	add hl,bc			;44d1
	ld e,(hl)			;44d2   ; la palabra a la que apunta
	inc hl			;44d3
	ld d,(hl)			;44d4
	ld l,a			;44d5   ; A, a 16 bits
	ld h,000h		;44d6
	ld bc,041e5h		;44d8   ; espejo_n: Trozos de 0x30 bytes de cada una
	add hl,bc			;44db
	ld c,(hl)			;44dc
	push bc			;44dd
	ld l,a			;44de   ; A, a 16 bits
	ld h,000h		;44df
	add hl,hl			;44e1   ; por 2: la tabla es de palabras
	ld bc,041d9h		;44e2   ; espejo_de: Figuras del banco 0x0F a las que se da la vuelta
	add hl,bc			;44e5
	ld a,(hl)			;44e6   ; la palabra a la que apunta
	inc hl			;44e7
	ld h,(hl)			;44e8
	ld l,a			;44e9
	pop bc			;44ea
	call da_la_vuelta		;44eb   ; del banco 0x0F a la RAM
	pop bc			;44ee
	pop af			;44ef
	inc a			;44f0   ; la siguiente
	jp L_44C3		;44f1
calla:		; (nadie la llama)
	call nada_2		;44f4   ; nada_2: Otro `ret`
	call inicia_psg		;44f7   ; inicia_psg: GICINI
	ret			;44fa
espera_2:		; Espera a que pasen dos interrupciones: la carrera va a 30 pasos por segundo
	ld a,(0c88ch)		;44fb   ; 0xC88C cuadros pasados
	cp 002h		;44fe   ; dos cuadros
	jp c,espera_2		;4500   ; aun no
	xor a			;4503
	ld (0c88ch),a		;4504   ; y a contar otra vez
	ret			;4507
cicla_colores:		; Los colores que cambian solos (hasta ocho pasos, ida y vuelta) y, cada cuatro, las letras animadas
	ld (0c89bh),a		;4508   ; 0xC89B paso de los colores
	push af			;450b
	and 003h		;450c
	jp nz,L_451D		;450e
	ld a,(0c89bh)		;4511   ; 0xC89B paso de los colores
	rrca			;4514   ; entre 4
	rrca			;4515
	and 03fh		;4516   ; cambia cada cuatro pasos
	and 001h		;4518   ; par o impar: cual de los dos dibujos
	call cicla_letras		;451a   ; cicla_letras: Turna los juegos de cuatro letras animados entre sus dos dibujos
L_451D:
	pop hl			;451d
	ld l,h			;451e
	ld a,l			;451f
	cp 008h		;4520   ; del 8 al 15 vuelve hacia atras
	jp c,L_452D		;4522
	ld a,00fh		;4525
	sub l			;4527   ; 15 menos el paso
	ld l,a			;4528
	ld a,l			;4529
	ld (0c89bh),a		;452a   ; 0xC89B paso de los colores
L_452D:
	ld hl,0bfefh		;452d   ; la lista de la etapa, copiada en 0xC000, menos 17
L_4530:
	ld bc,00011h		;4530   ; 17 bytes por color: numero y ocho palabras
	add hl,bc			;4533
	ex de,hl			;4534
	ld a,(de)			;4535
	cp 0ffh		;4536   ; 0xFF: no hay mas
	ret z			;4538
	ld hl,(0c89bh)		;4539   ; 0xC89B paso de los colores
	ld h,000h		;453c
	add hl,hl			;453e   ; por 2
	add hl,de			;453f
	inc hl			;4540
	push de			;4541   ; se guarda el segundo parametro
	ld e,(hl)			;4542   ; la palabra a la que apunta
	inc hl			;4543
	ld d,(hl)			;4544
	ld l,a			;4545   ; A, a 16 bits
	ld h,000h		;4546
	add hl,hl			;4548   ; por 2: la tabla es de palabras
	ld bc,0c045h		;4549   ; 0xC045 la paleta en uso
	add hl,bc			;454c
	ld (hl),e			;454d   ; tambien en la copia de la paleta
	inc hl			;454e
	ld (hl),d			;454f
	call color		;4550   ; el color, a la paleta
	pop hl			;4553
	jp L_4530		;4554
cicla_letras:		; Turna los juegos de cuatro letras animados entre sus dos dibujos
	ld e,a			;4557
	ld a,(0c89ch)		;4558   ; 0xC89C cuantos juegos animados
	or a			;455b
	ret z			;455c   ; sin animadas
	ld hl,0c89bh		;455d   ; 0xC89B paso de los colores
	ld (0cb29h),hl		;4560   ; 0xCB29 letras: la lista
	inc e			;4563   ; e es 0?
	dec e			;4564
	jp z,L_456E		;4565
	ld hl,0c9a7h		;4568   ; el segundo dibujo
	jp L_4571		;456b
L_456E:
	ld hl,0c867h		;456e   ; el primero
L_4571:
	ld (0cb27h),hl		;4571   ; 0xCB27 letras: de donde
	push af			;4574
	ld hl,(0cb29h)		;4575   ; 0xCB29 letras: la lista
	inc hl			;4578   ; dos bytes mas alla
	inc hl			;4579
	ld (0cb29h),hl		;457a   ; 0xCB29 letras: la lista
	push hl			;457d
	ld e,(hl)			;457e   ; la palabra a la que apunta
	inc hl			;457f
	ld d,(hl)			;4580
	ld hl,(0cb27h)		;4581   ; 0xCB27 letras: de donde
	ld bc,00040h		;4584   ; 64 bytes por juego: 32 de dibujo y 32 de color
	add hl,bc			;4587
	ld (0cb27h),hl		;4588   ; 0xCB27 letras: de donde
	call letras_tercios		;458b   ; letras_tercios: 32 bytes de HL a VRAM DE y a los otros dos tercios
	pop hl			;458e
	ld c,(hl)			;458f   ; la palabra a la que apunta
	inc hl			;4590
	ld b,(hl)			;4591
	ld hl,02000h		;4592   ; los colores, 0x2000 mas alla
	add hl,bc			;4595
	ex de,hl			;4596
	ld hl,(0cb27h)		;4597   ; 0xCB27 letras: de donde
	ld bc,00020h		;459a
	add hl,bc			;459d
	call letras_tercios		;459e   ; letras_tercios: 32 bytes de HL a VRAM DE y a los otros dos tercios
	pop af			;45a1
	dec a			;45a2
	ld hl,(0cb27h)		;45a3   ; 0xCB27 letras: de donde
	or a			;45a6   ; 0?
	jp nz,L_4571		;45a7   ; otro juego
	ret			;45aa
descomprime:		; BC bytes desde HL, a DE: 0x80 + n, el siguiente n + 3 veces; n, los n siguientes. Devuelve el largo en HL
	push hl			;45ab
	ld l,c			;45ac
	ld h,b			;45ad
	ld (0cb2dh),hl		;45ae   ; 0xCB2D cuantos bytes
	pop hl			;45b1
	ld c,l			;45b2
	ld b,h			;45b3
	ld l,c			;45b4
	ld h,b			;45b5
	ld (0cb2bh),hl		;45b6   ; 0xCB2B por donde va
	ld l,c			;45b9   ; el principio, para saber cuanto lleva leido
	ld h,b			;45ba
	ld (0cb2fh),hl		;45bb   ; 0xCB2F donde empieza
	push de			;45be   ; se guarda el segundo parametro
L_45BF:
	ld hl,(0cb2bh)		;45bf   ; 0xCB2B por donde va
	ld c,l			;45c2
	ld b,h			;45c3
	ld hl,(0cb2fh)		;45c4   ; 0xCB2F donde empieza
	ld a,c			;45c7   ; resta de 16 bits
	sub l			;45c8
	ld c,a			;45c9
	ld a,b			;45ca
	sbc a,h			;45cb
	ld b,a			;45cc
	ld hl,(0cb2dh)		;45cd   ; 0xCB2D cuantos bytes
	ld a,c			;45d0   ; son la misma ficha?
	cp l			;45d1
	jp nz,L_45D7		;45d2
	ld a,b			;45d5
	cp h			;45d6
L_45D7:
	jp z,L_4616		;45d7   ; leidos los BC bytes: fin
	ld hl,(0cb2bh)		;45da   ; 0xCB2B por donde va
	ld c,l			;45dd
	ld b,h			;45de
	ld a,(bc)			;45df
	inc bc			;45e0
	ld l,a			;45e1
	ld a,l			;45e2
	and 080h		;45e3   ; bit 7: repeticion
	jp z,L_4604		;45e5
	ld a,l			;45e8
	and 07fh		;45e9
	add a,003h		;45eb   ; n + 3 veces
	ld l,a			;45ed
	ld a,(bc)			;45ee   ; el byte que se repite
	inc bc			;45ef
	push hl			;45f0
	ld l,c			;45f1
	ld h,b			;45f2
	ld (0cb2bh),hl		;45f3   ; 0xCB2B por donde va
	pop hl			;45f6
	ld c,a			;45f7
L_45F8:
	dec l			;45f8   ; n + 3 veces el mismo
	ld a,l			;45f9
	inc a			;45fa
	jp z,L_45BF		;45fb
	ld a,c			;45fe
	ld (de),a			;45ff
	inc de			;4600
	jp L_45F8		;4601
L_4604:
	ld a,(bc)			;4604   ; n bytes tal cual
	inc bc			;4605
	push hl			;4606
	ld l,c			;4607
	ld h,b			;4608
	ld (0cb2bh),hl		;4609   ; 0xCB2B por donde va
	pop hl			;460c
	ld (de),a			;460d
	inc de			;460e
	dec l			;460f
	jp z,L_45BF		;4610
	jp L_4604		;4613
L_4616:
	pop hl			;4616   ; largo de lo que ha salido
	ld a,e			;4617   ; resta de 16 bits
	sub l			;4618
	ld l,a			;4619
	ld a,d			;461a
	sbc a,h			;461b
	ld h,a			;461c
	ret			;461d

; ----------------------------------------------------------------------
; DATOS decorado_t: De cada decorado (etapa entre 10, el resto): banco y
;   direccion de su lista de figuras
;   0x461e..0x463c  (30 bytes)

; ----------------------------------------------------------------------
; ===== MONTAR LA ETAPA =====
; ----------------------------------------------------------------------
DATA_decorado_t:
	defb 00ah,000h,0a0h	; 461e
	defb 00ah,038h,0a0h	; 4621
	defb 00ah,070h,0a0h	; 4624
	defb 00ah,0a8h,0a0h	; 4627
	defb 00ah,0e0h,0a0h	; 462a
	defb 00bh,000h,0a0h	; 462d
	defb 00bh,038h,0a0h	; 4630
	defb 00bh,070h,0a0h	; 4633
	defb 00bh,0a8h,0a0h	; 4636
	defb 00bh,0e0h,0a0h	; 4639

; ----------------------------------------------------------------------
; DATOS disparan_t: De cada decorado: 1 si sus rodadores (cosa 2) disparan
;   0x463c..0x4646  (10 bytes)
DATA_disparan_t:
	defb 001h,000h,000h,000h,001h,000h,000h,001h,000h,000h	; 463c  ..........

; ----------------------------------------------------------------------
; DATOS espejo_0: Donde quedan, vueltos, los cuatro dibujos de la cosa 0
;   0x4646..0x464e  (8 bytes)
DATA_espejo_0:
	defw 0c2eah,0c3aah,0c46ah,0c52ah	; 4646

; ----------------------------------------------------------------------
; DATOS espejo_1: Y los de la cosa 1
;   0x464e..0x4656  (8 bytes)
DATA_espejo_1:
	defw 0c5eah,0c64ah,0c6aah,0c70ah	; 464e

; ======================================================================
; CODIGO 0x4656..0x4b59  (1283 bytes)
; ======================================================================


monta_mapa:		; Descomprime el mapa de la etapa A en 0xD0CE y calcula la meta
	ld l,a			;4656   ; A, a 16 bits
	ld h,000h		;4657
	ld c,l			;4659
	ld b,h			;465a
	add hl,hl			;465b   ; por 4
	add hl,hl			;465c
	add hl,bc			;465d
	ld bc,04b59h		;465e   ; cinco bytes por etapa: banco, direccion y largo
	add hl,bc			;4661
	ld a,(hl)			;4662
	push hl			;4663
	call pon_banco		;4664   ; el banco del mapa
	pop de			;4667
	ld hl,00003h		;4668
	add hl,de			;466b
	ld c,(hl)			;466c   ; la palabra a la que apunta
	inc hl			;466d
	ld b,(hl)			;466e
	ld hl,00001h		;466f
	add hl,de			;4672
	ld a,(hl)			;4673   ; la palabra a la que apunta
	inc hl			;4674
	ld h,(hl)			;4675
	ld l,a			;4676
	ld de,0d0ceh		;4677   ; el mapa, a la RAM: se cambia mientras se juega
	call descomprime		;467a   ; descomprime: BC bytes desde HL, a DE
	add hl,hl			;467d   ; ocho casillas por columna de 16 puntos: el doble del largo es el ancho
	ld bc,0ff50h		;467e   ; menos 176: la meta
	add hl,bc			;4681
	ld (0cf12h),hl		;4682   ; 0xCF12 X de la meta
	ret			;4685
monta_etapa:		; Dibujos, fondo, paleta, colores que cambian, mapa y cosas de la etapa A
	push af			;4686
	cp 015h		;4687   ; la pantalla del final
	jp z,L_4692		;4689
	ld b,00ah		;468c   ; el decorado es el resto de dividir entre diez
	call 09e0ah		;468e   ; b02 divide_a: A entre B
	ld a,b			;4691
L_4692:
	ld (0cb31h),a		;4692   ; 0xCB31 decorado
	pop af			;4695
	push af			;4696
	call monta_letras		;4697   ; los dibujos de la etapa
	ld a,004h		;469a   ; banco 0x04
	call pon_banco		;469c   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	pop hl			;469f
	ld l,h			;46a0
	ld h,000h		;46a1
	push hl			;46a3
	add hl,hl			;46a4   ; por 2: la tabla es de palabras
	ld bc,04bc2h		;46a5   ; el fondo: paleta de 32 bytes y 32 columnas de 16 casillas
	add hl,bc			;46a8
	ld a,(hl)			;46a9   ; la palabra a la que apunta
	inc hl			;46aa
	ld h,(hl)			;46ab
	ld l,a			;46ac
	ld de,0c045h		;46ad   ; 0xC045 la paleta en uso
	ld bc,00220h		;46b0   ; 0x0220 bytes
	call copia		;46b3   ; copia: `ldir`
	pop hl			;46b6
	ld h,000h		;46b7
	push hl			;46b9
	add hl,hl			;46ba   ; por 2: la tabla es de palabras
	ld bc,04c30h		;46bb   ; los colores que cambian
	add hl,bc			;46be
	ld a,(hl)			;46bf   ; la palabra a la que apunta
	inc hl			;46c0
	ld h,(hl)			;46c1
	ld l,a			;46c2
	ld de,0c000h		;46c3   ; 0xC000 colores que cambian: la lista de la etapa
	ld bc,00045h		;46c6   ; 0x0045 bytes
	call copia		;46c9   ; copia: `ldir`
	dec sp			;46cc   ; recupera A de la pila
	pop af			;46cd
	inc sp			;46ce
	push af			;46cf
	call prepara_animadas		;46d0   ; las letras animadas
	pop af			;46d3
	ld hl,(0cb31h)		;46d4   ; 0xCB31 decorado
	cp 015h		;46d7   ; la pantalla del final no lleva mapa ni cosas
	ret z			;46d9
	push hl			;46da
	call monta_mapa		;46db   ; el mapa y la meta
	ld a,003h		;46de   ; banco 0x03
	call pon_banco		;46e0   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	pop hl			;46e3
	ld h,000h		;46e4
	push hl			;46e6
	ld bc,0463ch		;46e7   ; disparan_t: De cada decorado
	add hl,bc			;46ea
	ld a,(hl)			;46eb
	ld (0c265h),a		;46ec   ; solo SIND, KANO y PADAN tienen un 1
	ld bc,0001ch		;46ef   ; 0x001C bytes
	ld de,0c286h		;46f2   ; las catorce cosas comunes
	ld hl,0ac55h		;46f5
	call copia		;46f8   ; copia: `ldir`
	pop hl			;46fb
	ld h,000h		;46fc
	push hl			;46fe
	add hl,hl			;46ff   ; por 4
	add hl,hl			;4700
	ld c,l			;4701
	ld b,h			;4702
	add hl,hl			;4703   ; por 2
	add hl,bc			;4704
	ld bc,0ac71h		;4705   ; las seis del decorado
	add hl,bc			;4708
	ld de,0c266h		;4709   ; 0xC266 rutina de cada tipo de cosa
	ld bc,0000ch		;470c   ; 0x000C bytes
	call copia		;470f   ; copia: `ldir`
	pop hl			;4712
	ld h,000h		;4713
	push hl			;4715
	ld c,l			;4716
	ld b,h			;4717
	add hl,hl			;4718   ; por 2
	add hl,bc			;4719
	ld bc,0461eh		;471a   ; donde estan sus figuras
	add hl,bc			;471d
	ld a,(hl)			;471e
	call pon_banco		;471f   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	pop hl			;4722
	ld h,000h		;4723
	ld c,l			;4725
	ld b,h			;4726
	add hl,hl			;4727   ; por 2
	add hl,bc			;4728
	ld bc,0461fh		;4729
	add hl,bc			;472c
	ld a,(hl)			;472d   ; la palabra a la que apunta
	inc hl			;472e
	ld h,(hl)			;472f
	ld l,a			;4730
	ld bc,00008h		;4731   ; 0x0008 bytes
	push hl			;4734
	ld de,0c2aah		;4735   ; 0xC2AA dibujos de la cosa 0, vueltos
	ld hl,04646h		;4738   ; espejo_0: Donde quedan, vueltos, los cuatro dibujos de la cosa 0
	call copia		;473b   ; copia: `ldir`
	ld bc,00008h		;473e   ; 0x0008 bytes
	ld de,0c2bah		;4741   ; 0xC2BA dibujos de la cosa 1, vueltos
	ld hl,0464eh		;4744   ; espejo_1: Y los de la cosa 1
	call copia		;4747   ; copia: `ldir`
	pop hl			;474a   ; la lista de dibujos del decorado
	ld de,0c2a2h		;474b   ; 0xC2A2 dibujos de la cosa 0
	ld c,004h		;474e
	push hl			;4750
	call direcciones		;4751   ; los cuatro de la cosa 0
	pop hl			;4754
	push hl			;4755
	ld bc,00008h		;4756
	add hl,bc			;4759
	ld de,0c2b2h		;475a   ; 0xC2B2 dibujos de la cosa 1
	ld c,004h		;475d
	call direcciones		;475f   ; los cuatro de la cosa 1
	pop hl			;4762
	ld bc,00010h		;4763
	add hl,bc			;4766
	ld de,0c2c2h		;4767   ; 0xC2C2 dibujos de la cosa 2
	ld c,014h		;476a
	call direcciones		;476c   ; y veinte mas
	call da_vuelta_decorado		;476f   ; los que hacen falta vueltos
	ret			;4772
direcciones:		; C desplazamientos desde HL, mas 0xA000, a DE
	push hl			;4773
	ld a,c			;4774
	ex de,hl			;4775
	ld (0cb34h),hl		;4776   ; 0xCB34 a donde
	pop hl			;4779
	ld (0cb32h),hl		;477a   ; 0xCB32 de donde
	ld hl,(0cb34h)		;477d   ; 0xCB34 a donde
L_4780:
	push hl			;4780
	ld hl,(0cb32h)		;4781   ; 0xCB32 de donde
	ld c,(hl)			;4784   ; la palabra a la que apunta
	inc hl			;4785
	ld b,(hl)			;4786
	inc hl			;4787
	ld (0cb32h),hl		;4788   ; 0xCB32 de donde
	ld hl,0a000h		;478b   ; corre_izq_1: El corredor, 16 x 32
	add hl,bc			;478e   ; el desplazamiento, dentro del banco
	ex de,hl			;478f
	pop hl			;4790
	ld (hl),e			;4791   ; guarda la palabra
	inc hl			;4792
	ld (hl),d			;4793
	inc hl			;4794
	dec a			;4795   ; 1?
	jp nz,L_4780		;4796
	ret			;4799
monta_letras:		; Descomprime dibujos y colores de las letras y los pone en los tres tercios
	ld l,a			;479a   ; A, a 16 bits
	ld h,000h		;479b
	ld c,l			;479d
	ld b,h			;479e
	add hl,hl			;479f   ; por 2
	add hl,bc			;47a0
	ld bc,04beeh		;47a1   ; letras_t: De cada etapa y del final
	add hl,bc			;47a4
	push af			;47a5
	ld a,(hl)			;47a6
	call pon_banco		;47a7   ; el banco de los dibujos
	pop hl			;47aa
	ld l,h			;47ab
	ld h,000h		;47ac
	ld c,l			;47ae
	ld b,h			;47af
	add hl,hl			;47b0   ; por 2
	add hl,bc			;47b1
	ld bc,04befh		;47b2
	add hl,bc			;47b5
	ld a,(hl)			;47b6   ; la palabra a la que apunta
	inc hl			;47b7
	ld h,(hl)			;47b8
	ld l,a			;47b9
	push hl			;47ba
	ld c,(hl)			;47bb   ; la palabra a la que apunta
	inc hl			;47bc
	ld b,(hl)			;47bd
	pop hl			;47be
	inc hl			;47bf   ; dos bytes mas alla
	inc hl			;47c0
	push hl			;47c1
	push bc			;47c2
	ld c,(hl)			;47c3   ; la palabra a la que apunta
	inc hl			;47c4
	ld b,(hl)			;47c5
	ld l,c			;47c6
	ld h,b			;47c7
	ld (0cb3ah),hl		;47c8   ; 0xCB3A largo de los colores
	pop bc			;47cb
	pop hl			;47cc
	inc hl			;47cd   ; dos bytes mas alla
	inc hl			;47ce
	ld de,0d0ceh		;47cf   ; 0xD0CE el mapa, por columnas de ocho casillas
	ld (0cb36h),hl		;47d2   ; 0xCB36 dibujos sueltos
	push hl			;47d5
	ld l,c			;47d6
	ld h,b			;47d7
	ld (0cb38h),hl		;47d8   ; 0xCB38 largo de los dibujos
	pop hl			;47db
	call descomprime		;47dc   ; primero los dibujos
	ld hl,(0cb3ah)		;47df   ; 0xCB3A largo de los colores
	ld c,l			;47e2
	ld b,h			;47e3
	push bc			;47e4
	ld hl,(0cb36h)		;47e5   ; 0xCB36 dibujos sueltos
	push hl			;47e8
	ld hl,(0cb38h)		;47e9   ; 0xCB38 largo de los dibujos
	ld c,l			;47ec
	ld b,h			;47ed
	pop hl			;47ee
	add hl,bc			;47ef
	ld de,0e0ceh		;47f0   ; 0xE0CE memoria de trabajo: colores
	pop bc			;47f3
	call descomprime		;47f4   ; y luego los colores
	ld bc,00800h		;47f7   ; dibujos, primer tercio
	ld de,00000h		;47fa   ; a la VRAM 0x0000
	ld hl,0d0ceh		;47fd   ; 0xD0CE el mapa, por columnas de ocho casillas
	call pon_bc		;4800   ; pon_bc: BC bytes de HL a VRAM
	ld bc,00800h		;4803   ; segundo
	ld de,00800h		;4806   ; a la VRAM 0x0800
	ld hl,0d0ceh		;4809   ; 0xD0CE el mapa, por columnas de ocho casillas
	call pon_bc		;480c   ; pon_bc: BC bytes de HL a VRAM
	ld bc,00800h		;480f   ; tercero
	ld de,01000h		;4812   ; a la VRAM 0x1000
	ld hl,0d0ceh		;4815   ; 0xD0CE el mapa, por columnas de ocho casillas
	call pon_bc		;4818   ; pon_bc: BC bytes de HL a VRAM
	ld bc,00800h		;481b   ; colores, primer tercio
	ld de,02000h		;481e   ; a la VRAM 0x2000
	ld hl,0e0ceh		;4821   ; 0xE0CE memoria de trabajo: colores
	call pon_bc		;4824   ; pon_bc: BC bytes de HL a VRAM
	ld bc,00800h		;4827   ; segundo
	ld de,02800h		;482a   ; a la VRAM 0x2800
	ld hl,0e0ceh		;482d   ; 0xE0CE memoria de trabajo: colores
	call pon_bc		;4830   ; pon_bc: BC bytes de HL a VRAM
	ld bc,00800h		;4833   ; tercero
	ld de,03000h		;4836   ; a la VRAM 0x3000
	ld hl,0e0ceh		;4839   ; 0xE0CE memoria de trabajo: colores
	call pon_bc		;483c   ; pon_bc: BC bytes de HL a VRAM
	ret			;483f
prepara_animadas:		; Guarda en RAM los dos dibujos de cada juego animado
	ld l,a			;4840   ; A, a 16 bits
	ld h,000h		;4841
	add hl,hl			;4843   ; por 2: la tabla es de palabras
	ld bc,04c5ch		;4844   ; animadas_t: Letras animadas, en el banco 4
	add hl,bc			;4847
	ld e,(hl)			;4848   ; la palabra a la que apunta
	inc hl			;4849
	ld d,(hl)			;484a
	ld l,000h		;484b
L_484D:
	ld a,(de)			;484d
	cp 0ffh		;484e   ; es 255?
	jp z,L_48C1		;4850   ; no hay mas
	push af			;4853
	ld a,l			;4854
	ld (0cb3eh),a		;4855   ; 0xCB3E cuantos van
	pop af			;4858
	ld l,a			;4859   ; A, a 16 bits
	ld h,000h		;485a
	add hl,hl			;485c   ; por 32
	add hl,hl			;485d
	add hl,hl			;485e
	add hl,hl			;485f
	add hl,hl			;4860
	push hl			;4861
	ld (0cb3fh),a		;4862   ; 0xCB3F juego
	ld hl,(0cb3eh)		;4865   ; 0xCB3E cuantos van
	ld h,000h		;4868
	ld a,l			;486a
	ld (0cb3eh),a		;486b   ; 0xCB3E cuantos van
	add hl,hl			;486e   ; por 2: la tabla es de palabras
	ld bc,0c89dh		;486f   ; 0xC89D letras animadas: donde van
	add hl,bc			;4872
	ex de,hl			;4873
	ld (0cb3ch),hl		;4874   ; 0xCB3C la lista
	ex de,hl			;4877
	pop de			;4878
	ld (hl),e			;4879   ; guarda la palabra
	inc hl			;487a
	ld (hl),d			;487b
	ld a,(0cb3eh)		;487c   ; 0xCB3E cuantos van
	ld l,a			;487f   ; 64 bytes para cada una
	ld h,000h		;4880
	add hl,hl			;4882   ; por 64
	add hl,hl			;4883
	add hl,hl			;4884
	add hl,hl			;4885
	add hl,hl			;4886
	add hl,hl			;4887
	ld bc,0c8a7h		;4888   ; 0xC8A7 letras animadas: el primer dibujo
	add hl,bc			;488b
	push af			;488c
	ld e,l			;488d
	ld d,h			;488e
	ld a,(0cb3fh)		;488f   ; 0xCB3F juego
	call guarda_casilla		;4892   ; el primer dibujo
	pop hl			;4895
	ld l,h			;4896
	ld h,000h		;4897
	push hl			;4899
	add hl,hl			;489a   ; por 64
	add hl,hl			;489b
	add hl,hl			;489c
	add hl,hl			;489d
	add hl,hl			;489e
	add hl,hl			;489f
	ld bc,0c9e7h		;48a0   ; 0xC9E7 letras animadas: el segundo
	add hl,bc			;48a3
	push hl			;48a4
	ld hl,(0cb3ch)		;48a5   ; 0xCB3C la lista
	ex de,hl			;48a8
	ld hl,00001h		;48a9
	add hl,de			;48ac
	ld a,(hl)			;48ad
	ex de,hl			;48ae
	ld (0cb3ch),hl		;48af   ; 0xCB3C la lista
	pop de			;48b2
	call guarda_casilla		;48b3   ; y el segundo
	ld hl,(0cb3ch)		;48b6   ; 0xCB3C la lista
	ex de,hl			;48b9
	inc de			;48ba
	inc de			;48bb
	pop hl			;48bc
	inc l			;48bd
	jp L_484D		;48be
L_48C1:
	ld a,l			;48c1
	ld (0c89ch),a		;48c2   ; cuantos juegos hay
	ret			;48c5
guarda_casilla:		; Las cuatro letras de la casilla A: 32 bytes de dibujo y 32 de color
	ld l,a			;48c6   ; A, a 16 bits
	ld h,000h		;48c7
	add hl,hl			;48c9   ; por 32
	add hl,hl			;48ca
	add hl,hl			;48cb
	add hl,hl			;48cc
	add hl,hl			;48cd
	push hl			;48ce
	ld bc,0d0ceh		;48cf   ; 0xD0CE el mapa, por columnas de ocho casillas
	add hl,bc			;48d2
	ld bc,00020h		;48d3   ; 0x0020 bytes
	push de			;48d6   ; se guarda el segundo parametro
	call copia		;48d7   ; las cuatro letras seguidas
	pop de			;48da
	ld hl,00020h		;48db
	add hl,de			;48de
	ex de,hl			;48df
	pop hl			;48e0
	ld bc,0e0ceh		;48e1   ; 0xE0CE memoria de trabajo: colores
	add hl,bc			;48e4
	ld bc,00020h		;48e5   ; 0x0020 bytes
	call copia		;48e8   ; y sus colores
	ret			;48eb
da_vuelta_decorado:		; Da la vuelta a los cuatro dibujos de la cosa 0 (alta) y a los de la 1
	xor a			;48ec
L_48ED:
	cp 004h		;48ed   ; menos de 4?
	ret nc			;48ef   ; hechos los cuatro
	ld c,030h		;48f0
	push af			;48f2
	push bc			;48f3
	ld l,a			;48f4   ; A, a 16 bits
	ld h,000h		;48f5
	add hl,hl			;48f7   ; por 64
	add hl,hl			;48f8
	add hl,hl			;48f9
	add hl,hl			;48fa
	add hl,hl			;48fb
	add hl,hl			;48fc
	ld c,l			;48fd
	ld b,h			;48fe
	add hl,hl			;48ff   ; por 2
	add hl,bc			;4900
	ld bc,0c2eah		;4901   ; 0xC2EA la cosa 0, vuelta
	add hl,bc			;4904
	ld e,l			;4905
	ld d,h			;4906
	ld (0cb43h),hl		;4907   ; 0xCB43 a donde
	ld l,a			;490a   ; A, a 16 bits
	ld h,000h		;490b
	add hl,hl			;490d   ; por 2: la tabla es de palabras
	ld bc,0c2a2h		;490e   ; 0xC2A2 dibujos de la cosa 0
	add hl,bc			;4911
	ld (0cb40h),a		;4912   ; 0xCB40 dibujo
	ld a,(hl)			;4915   ; la palabra a la que apunta
	inc hl			;4916
	ld h,(hl)			;4917
	ld l,a			;4918
	ld c,002h		;4919   ; 2 trozos
	ld (0cb41h),hl		;491b   ; 0xCB41 de donde
	call da_la_vuelta		;491e   ; la mitad de arriba
	pop bc			;4921
	ld c,030h		;4922
	push bc			;4924
	ld hl,(0cb43h)		;4925   ; 0xCB43 a donde
	ld bc,00050h		;4928
	add hl,bc			;492b
	ex de,hl			;492c
	ld hl,(0cb41h)		;492d   ; 0xCB41 de donde
	ld bc,00050h		;4930
	add hl,bc			;4933
	ld c,002h		;4934   ; 2 trozos
	call da_la_vuelta		;4936   ; y la de abajo
	pop bc			;4939
	ld c,030h		;493a
	push bc			;493c
	ld a,(0cb40h)		;493d   ; 0xCB40 dibujo
	ld l,a			;4940   ; A, a 16 bits
	ld h,000h		;4941
	add hl,hl			;4943   ; por 32
	add hl,hl			;4944
	add hl,hl			;4945
	add hl,hl			;4946
	add hl,hl			;4947
	ld c,l			;4948
	ld b,h			;4949
	add hl,hl			;494a   ; por 2
	add hl,bc			;494b
	ld bc,0c5eah		;494c   ; 0xC5EA la cosa 1, vuelta
	add hl,bc			;494f
	ex de,hl			;4950
	ld l,a			;4951   ; A, a 16 bits
	ld h,000h		;4952
	add hl,hl			;4954   ; por 2: la tabla es de palabras
	ld bc,0c2b2h		;4955   ; 0xC2B2 dibujos de la cosa 1
	add hl,bc			;4958
	ld a,(hl)			;4959   ; la palabra a la que apunta
	inc hl			;495a
	ld h,(hl)			;495b
	ld l,a			;495c
	ld c,002h		;495d   ; 2 trozos
	call da_la_vuelta		;495f   ; la cosa 1 solo tiene un cuadro
	pop bc			;4962
	pop af			;4963
	inc a			;4964
	jp L_48ED		;4965
da_la_vuelta:		; C trozos de HL a DE, cada uno a la distancia de la pila, con los puntos al reves
	ld (0cb45h),hl		;4968   ; 0xCB45 de donde
	ld hl,00002h		;496b   ; el parametro de la pila, 0x0002
	add hl,sp			;496e
	ex de,hl			;496f
	ld (0cb47h),hl		;4970   ; 0xCB47 distancia
	ex de,hl			;4973
	push de			;4974   ; se guarda el segundo parametro
	ld e,(hl)			;4975
	ld d,000h		;4976
	ld l,c			;4978
	ld h,000h		;4979
	push bc			;497b
	call 09e48h		;497c   ; b02 multiplica: HL por DE
	ld c,l			;497f
	ld b,h			;4980
	ld hl,(0cb47h)		;4981   ; 0xCB47 distancia
	ex de,hl			;4984
	ld hl,(0cb45h)		;4985   ; 0xCB45 de donde
	call copia		;4988   ; lo copia entero, colores incluidos
	pop bc			;498b
	pop de			;498c
L_498D:
	push bc			;498d
	ld hl,(0cb45h)		;498e   ; 0xCB45 de donde
	push de			;4991   ; se guarda el segundo parametro
	push hl			;4992
	call da_vuelta_sprite		;4993   ; y luego da la vuelta al dibujo
	ld hl,00008h		;4996   ; el parametro de la pila, 0x0008
	add hl,sp			;4999
	ld l,(hl)			;499a
	ld h,000h		;499b
	pop de			;499d
	add hl,de			;499e
	ld (0cb45h),hl		;499f   ; 0xCB45 de donde
	ld hl,00006h		;49a2   ; el parametro de la pila, 0x0006
	add hl,sp			;49a5
	ld l,(hl)			;49a6
	ld h,000h		;49a7
	pop de			;49a9
	add hl,de			;49aa
	ex de,hl			;49ab
	pop bc			;49ac
	dec c			;49ad
	jp nz,L_498D		;49ae
	ret			;49b1
da_vuelta_sprite:		; Las 16 lineas de un sprite, de izquierda a derecha
	ld a,010h		;49b2
L_49B4:
	push af			;49b4
	push hl			;49b5
	push de			;49b6   ; se guarda el segundo parametro
	ld bc,00010h		;49b7   ; la mitad derecha pasa a la izquierda
	add hl,bc			;49ba
	ld a,(hl)			;49bb
	call al_reves		;49bc   ; la de la derecha, al reves
	pop de			;49bf
	ld (de),a			;49c0   ; a la izquierda
	ex de,hl			;49c1
	ld (0cb4bh),hl		;49c2   ; 0xCB4B a donde
	pop hl			;49c5
	ld a,(hl)			;49c6
	inc hl			;49c7
	ld (0cb49h),hl		;49c8   ; 0xCB49 de donde
	call al_reves		;49cb   ; la de la izquierda, al reves
	ld hl,(0cb4bh)		;49ce   ; 0xCB4B a donde
	ex de,hl			;49d1
	inc de			;49d2
	ld hl,0000fh		;49d3
	add hl,de			;49d6
	ld (hl),a			;49d7   ; a la derecha
	pop af			;49d8
	dec a			;49d9
	ld hl,(0cb49h)		;49da   ; 0xCB49 de donde
	or a			;49dd   ; 0?
	jp nz,L_49B4		;49de
	ret			;49e1

; ----------------------------------------------------------------------
; ===== TEXTO Y DESPLAZAMIENTO =====
; ----------------------------------------------------------------------
desplaza:		; Mueve ocho puntos la ventana del corredor A: lee sus nombres de la VRAM, pinta lo nuevo y los escribe corridos
	ld (0ccaeh),a		;49e2   ; 0xCCAE ventana
	ld a,e			;49e5
	and 021h		;49e6   ; a la izquierda o hacia arriba
	ld c,a			;49e8   ; A, a 16 bits
	ld b,000h		;49e9
	ld hl,0cb4dh		;49eb   ; 0xCB4D bufer de nombres de una ventana
	add hl,bc			;49ee
	push de			;49ef   ; se guarda el segundo parametro
	push hl			;49f0
	ld a,e			;49f1
	and 060h		;49f2   ; en vertical
	jp z,L_49FD		;49f4
	ld hl,00041h		;49f7   ; si se cumple, 0x0041
	jp L_4A00		;49fa
L_49FD:
	ld hl,00060h		;49fd   ; si no, 0x0060
L_4A00:
	push hl			;4a00
	ld a,(0ccaeh)		;4a01   ; 0xCCAE ventana
	or a			;4a04   ; 0?
	jp z,L_4A0E		;4a05
	ld hl,019a0h		;4a08   ; la ventana de abajo
	jp L_4A11		;4a0b
L_4A0E:
	ld hl,01800h		;4a0e   ; la de arriba
L_4A11:
	ld c,l			;4a11
	ld b,h			;4a12
	ld a,e			;4a13
	rrca			;4a14   ; entre 2
	and 07fh		;4a15
	and 021h		;4a17
	ld l,a			;4a19   ; A, a 16 bits
	ld h,000h		;4a1a
	add hl,bc			;4a1c
	push hl			;4a1d
	ld l,c			;4a1e
	ld h,b			;4a1f
	ld (0ccafh),hl		;4a20   ; 0xCCAF nombres en la VRAM
	pop hl			;4a23
	pop bc			;4a24
	pop de			;4a25
	call lee_256		;4a26   ; 288 nombres
	dec sp			;4a29   ; recupera A de la pila
	pop af			;4a2a
	inc sp			;4a2b
	and 003h		;4a2c
	jp z,L_4A35		;4a2e
	dec a			;4a31
	call columna_nueva		;4a32   ; la columna o la fila nueva, en su sitio
L_4A35:
	ld a,(0c88dh)		;4a35   ; espera a la interrupcion para que no se vea a medias
	or a			;4a38   ; 0?
	jp nz,L_4A35		;4a39
	ld hl,(0ccafh)		;4a3c   ; 0xCCAF nombres en la VRAM
	ex de,hl			;4a3f
	ld c,061h		;4a40
	ld hl,0cb4dh		;4a42   ; 0xCB4D bufer de nombres de una ventana
	call pon_256		;4a45   ; y los 288 nombres, a la VRAM
	ret			;4a48
texto:		; Escribe HL (acaba en 0) en la columna E, linea C, con los colores de la pila
	ld (0ccb1h),hl		;4a49   ; 0xCCB1 por donde va el texto
	ld a,e			;4a4c
	add a,a			;4a4d   ; ocho bytes por letra
	add a,a			;4a4e
	add a,a			;4a4f
	ld b,c			;4a50
	push bc			;4a51
	ld c,a			;4a52   ; A, a 16 bits
	ld b,000h		;4a53
	pop af			;4a55
	ld h,a			;4a56
	ld l,000h		;4a57
	add hl,bc			;4a59
	ld (0ccb4h),hl		;4a5a   ; 0xCCB4 letra en la VRAM
	ld c,e			;4a5d
	ld b,000h		;4a5e
	ld l,a			;4a60   ; A, a 16 bits
	ld h,000h		;4a61
	add hl,hl			;4a63   ; por 32
	add hl,hl			;4a64
	add hl,hl			;4a65
	add hl,hl			;4a66
	add hl,hl			;4a67
	add hl,bc			;4a68
	ld bc,01800h		;4a69   ; la tabla de nombres
	add hl,bc			;4a6c
	ld (0ccb6h),hl		;4a6d   ; 0xCCB6 su nombre
	ld a,(0c88ah)		;4a70   ; 0xC88A banco puesto en 0xA000
	ld (0ccb3h),a		;4a73   ; 0xCCB3 banco de antes
L_4A76:
	ld a,(0ccb3h)		;4a76   ; el texto esta en el banco de antes
	call pon_banco		;4a79   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ld hl,(0ccb1h)		;4a7c   ; 0xCCB1 por donde va el texto
	ld a,(hl)			;4a7f
	inc hl			;4a80
	ld (0ccb1h),hl		;4a81   ; 0xCCB1 por donde va el texto
	or a			;4a84
	ret z			;4a85   ; fin
	push af			;4a86
	ld a,00fh		;4a87   ; banco 0x0F
	call pon_banco		;4a89   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ld hl,(0ccb4h)		;4a8c   ; 0xCCB4 letra en la VRAM
	ex de,hl			;4a8f
	pop af			;4a90
	sub 020h		;4a91   ; el juego de letras empieza en el espacio
	ld l,a			;4a93   ; A, a 16 bits
	ld h,000h		;4a94
	add hl,hl			;4a96   ; por 8
	add hl,hl			;4a97
	add hl,hl			;4a98
	ld bc,0bd40h		;4a99   ; el juego de letras del banco 0x0F
	add hl,bc			;4a9c
	ld c,008h		;4a9d   ; 8 bytes
	ex de,hl			;4a9f
	ld (0ccb4h),hl		;4aa0   ; 0xCCB4 letra en la VRAM
	ex de,hl			;4aa3
	push de			;4aa4   ; se guarda el segundo parametro
	call pon_c		;4aa5   ; la letra se dibuja en su casilla de la pantalla
	ld hl,00004h		;4aa8   ; el parametro de la pila, 0x0004
	add hl,sp			;4aab
	ld c,(hl)			;4aac
	ld hl,(0ccb4h)		;4aad   ; 0xCCB4 letra en la VRAM
	ex de,hl			;4ab0
	ld hl,02000h		;4ab1   ; los colores
	add hl,de			;4ab4
	ld de,00008h		;4ab5   ; 0x0008 bytes
	call llena		;4ab8   ; sus ocho lineas de color
	ld hl,(0ccb6h)		;4abb   ; 0xCCB6 su nombre
	ld e,l			;4abe
	push hl			;4abf
	call pon_byte		;4ac0   ; el nombre es siempre el mismo numero que la casilla
	pop hl			;4ac3
	inc hl			;4ac4
	ld (0ccb6h),hl		;4ac5   ; 0xCCB6 su nombre
	pop de			;4ac8
	ld hl,00008h		;4ac9
	add hl,de			;4acc
	ld (0ccb4h),hl		;4acd   ; 0xCCB4 letra en la VRAM
	jp L_4A76		;4ad0
numero:		; HL en decimal con E cifras, en la columna C, linea y colores en la pila
	push bc			;4ad3
	push bc			;4ad4
	push bc			;4ad5
	push bc			;4ad6
	push bc			;4ad7
	ld a,e			;4ad8
	ld (0ccb8h),a		;4ad9   ; 0xCCB8 cifras que faltan
	ld a,l			;4adc   ; 65.001 o mas
	sub 0e9h		;4add
	ld a,h			;4adf
	sbc a,0fdh		;4ae0
	jp c,L_4AE8		;4ae2
	ld hl,00000h		;4ae5   ; sale cero
L_4AE8:
	ld a,c			;4ae8
	ld (0ccb9h),a		;4ae9   ; 0xCCB9 columna
	ld c,e			;4aec
	ld b,000h		;4aed
	push hl			;4aef
	ld hl,00002h		;4af0   ; el parametro de la pila, 0x0002
	add hl,sp			;4af3
	add hl,bc			;4af4
	ld (hl),000h		;4af5
	pop hl			;4af7
L_4AF8:
	ld de,0000ah		;4af8   ; cifra a cifra, por la derecha
	push hl			;4afb
	call 09e22h		;4afc   ; b02 divide: HL entre DE
	ld a,e			;4aff   ; el resto es la cifra
	add a,030h		;4b00
	push af			;4b02
	ld a,(0ccb8h)		;4b03   ; 0xCCB8 cifras que faltan
	dec a			;4b06
	ld (0ccb8h),a		;4b07   ; 0xCCB8 cifras que faltan
	ld c,a			;4b0a   ; A, a 16 bits
	ld b,000h		;4b0b
	ld hl,00004h		;4b0d   ; el parametro de la pila, 0x0004
	add hl,sp			;4b10
	add hl,bc			;4b11
	pop af			;4b12
	ld (hl),a			;4b13
	pop hl			;4b14
	ld de,0000ah		;4b15   ; entre 0x000A
	call 09e22h		;4b18   ; y el cociente sigue
	ld a,l			;4b1b   ; compara HL con 0x0001
	sub 001h		;4b1c
	ld a,h			;4b1e
	sbc a,000h		;4b1f
	jp nc,L_4AF8		;4b21   ; quedan cifras
L_4B24:
	ld a,(0ccb8h)		;4b24   ; 0xCCB8 cifras que faltan
	or a			;4b27   ; 0?
	jp z,L_4B3C		;4b28
	dec a			;4b2b
	ld (0ccb8h),a		;4b2c   ; 0xCCB8 cifras que faltan
	ld c,a			;4b2f   ; A, a 16 bits
	ld b,000h		;4b30
	ld hl,00000h		;4b32   ; el parametro de la pila, 0x0000
	add hl,sp			;4b35
	add hl,bc			;4b36
	ld (hl),030h		;4b37   ; ceros a la izquierda
	jp L_4B24		;4b39
L_4B3C:
	ld hl,0000eh		;4b3c   ; el parametro de la pila, 0x000e
	add hl,sp			;4b3f
	ld l,(hl)			;4b40
	push hl			;4b41
	ld hl,0ccb9h		;4b42   ; 0xCCB9 columna
	ld e,(hl)			;4b45
	ld hl,0000eh		;4b46   ; el parametro de la pila, 0x000e
	add hl,sp			;4b49
	ld c,(hl)			;4b4a
	ld hl,00002h		;4b4b   ; el parametro de la pila, 0x0002
	add hl,sp			;4b4e
	call texto		;4b4f   ; y a escribirlas
	pop bc			;4b52   ; quita los parametros de la pila
	pop bc			;4b53
	pop bc			;4b54   ; quita los parametros de la pila
	pop bc			;4b55
	pop bc			;4b56   ; quita los parametros de la pila
	pop bc			;4b57
	ret			;4b58

; ----------------------------------------------------------------------
; DATOS mapas_t: De cada etapa, 21: banco del mapa, direccion y bytes
;   comprimidos
;   0x4b59..0x4bc2  (105 bytes)
DATA_mapas_t:
	defb 00ch,000h,0a0h,00eh,001h	; 4b59
	defb 009h,04bh,0aeh,0a8h,001h	; 4b5e
	defb 00ch,032h,0a2h,0c5h,005h	; 4b63
	defb 00ch,0f7h,0a7h,017h,001h	; 4b68
	defb 00ch,00eh,0a9h,01dh,002h	; 4b6d
	defb 00ch,02bh,0abh,028h,002h	; 4b72
	defb 00ch,053h,0adh,0f5h,000h	; 4b77
	defb 00ch,048h,0aeh,080h,002h	; 4b7c
	defb 00ch,0c8h,0b0h,010h,001h	; 4b81
	defb 00ch,0d8h,0b1h,0c3h,001h	; 4b86
	defb 007h,000h,0a0h,0ebh,005h	; 4b8b
	defb 007h,0ebh,0a5h,0a2h,001h	; 4b90
	defb 007h,08dh,0a7h,0c3h,00ch	; 4b95
	defb 007h,050h,0b4h,0e2h,005h	; 4b9a
	defb 008h,000h,0a0h,05bh,007h	; 4b9f
	defb 008h,05bh,0a7h,086h,003h	; 4ba4
	defb 008h,0e1h,0aah,00eh,007h	; 4ba9
	defb 008h,0efh,0b1h,046h,008h	; 4bae
	defb 009h,000h,0a0h,07bh,007h	; 4bb3
	defb 009h,07bh,0a7h,047h,005h	; 4bb8
	defb 009h,0f3h,0afh,009h,009h	; 4bbd

; ----------------------------------------------------------------------
; DATOS fondos_t: De cada etapa y de la pantalla del final: paleta y fondo, en
;   el banco 4
;   0x4bc2..0x4bee  (44 bytes)
DATA_fondos_t:
	defw 0a000h,0a220h,0a440h,0a660h,0b700h,0b920h,0acc0h,0aee0h	; 4bc2
	defw 0b100h,0b320h,0a000h,0a220h,0a440h,0a660h,0a880h,0aaa0h	; 4bd2
	defw 0acc0h,0bb40h,0b100h,0b320h,0a000h,0b540h	; 4be2

; ----------------------------------------------------------------------
; DATOS letras_t: De cada etapa y del final: banco y direccion de los dibujos
;   0x4bee..0x4c30  (66 bytes)
DATA_letras_t:
	defb 005h,000h,0a0h	; 4bee
	defb 005h,0a7h,0a5h	; 4bf1
	defb 005h,05bh,0abh	; 4bf4
	defb 005h,00ah,0b0h	; 4bf7
	defb 005h,0c0h,0b9h	; 4bfa
	defb 006h,0bah,0bah	; 4bfd
	defb 006h,02ch,0a6h	; 4c00
	defb 006h,00ah,0ach	; 4c03
	defb 006h,0b9h,0b0h	; 4c06
	defb 006h,00fh,0b5h	; 4c09
	defb 005h,000h,0a0h	; 4c0c
	defb 005h,0a7h,0a5h	; 4c0f
	defb 005h,05bh,0abh	; 4c12
	defb 005h,00ah,0b0h	; 4c15
	defb 005h,0bfh,0b5h	; 4c18
	defb 006h,000h,0a0h	; 4c1b
	defb 006h,02ch,0a6h	; 4c1e
	defb 006h,00ah,0ach	; 4c21
	defb 006h,0b9h,0b0h	; 4c24
	defb 006h,00fh,0b5h	; 4c27
	defb 005h,000h,0a0h	; 4c2a
	defb 00dh,000h,0a0h	; 4c2d

; ----------------------------------------------------------------------
; DATOS ciclos_t: Colores que cambian, en el banco 4
;   0x4c30..0x4c5c  (44 bytes)
DATA_ciclos_t:
	defw 0bd60h,0bd84h,0bda8h,0bdbbh,0bf27h,0bf39h,0be22h,0be3fh	; 4c30
	defw 0be56h,0be7ah,0bd60h,0bd84h,0bf5dh,0bdbbh,0bdc1h,0bdd4h	; 4c40
	defw 0be22h,0bf4bh,0bfa3h,0be7ah,0bd60h,0be8dh	; 4c50

; ----------------------------------------------------------------------
; DATOS animadas_t: Letras animadas, en el banco 4
;   0x4c5c..0x4c88  (44 bytes)
DATA_animadas_t:
	defw 0bd83h,0bda7h,0bdbah,0bdbch,0bd83h,0bd83h,0be34h,0be51h	; 4c5c
	defw 0be79h,0be8ch,0bd83h,0bda7h,0bdbah,0bdbch,0bdd3h,0be19h	; 4c6c
	defw 0be34h,0be51h,0be79h,0be8ch,0bd83h,0bd83h	; 4c7c

; ----------------------------------------------------------------------
; DATOS minutos_t: Minutos de cada etapa
;   0x4c88..0x4c9d  (21 bytes)
DATA_minutos_t:
	defb 001h,003h,003h,001h,002h,002h,001h,002h,001h,002h,003h,002h,004h,004h,005h,003h	; 4c88  ................
	defb 005h,006h,005h,005h,006h	; 4c98

; ======================================================================
; CODIGO 0x4c9d..0x5465  (1992 bytes)
; ======================================================================


cuatro_sprites:		; Cuatro sprites: dos en (D, E) y dos 16 lineas mas abajo, desde el patron C
	di			;4c9d
	ld a,l			;4c9e   ; la direccion, al VDP
	out (099h),a		;4c9f
	ld a,h			;4ca1
	add a,040h		;4ca2   ; bit 6: para escribir
	out (099h),a		;4ca4
	ex (sp),hl			;4ca6   ; tiempo para el VDP
	ex (sp),hl			;4ca7
	ld a,e			;4ca8
	out (098h),a		;4ca9   ; a la VRAM
	add a,000h		;4cab   ; hace tiempo para el VDP
	ld a,d			;4cad
	out (098h),a		;4cae   ; a la VRAM
	add a,000h		;4cb0
	ld a,c			;4cb2
	out (098h),a		;4cb3   ; a la VRAM
	add a,000h		;4cb5
	xor a			;4cb7
	out (098h),a		;4cb8   ; a la VRAM
	add a,000h		;4cba
	ld a,e			;4cbc
	out (098h),a		;4cbd   ; a la VRAM
	add a,000h		;4cbf
	ld a,d			;4cc1
	out (098h),a		;4cc2   ; a la VRAM
	ld a,c			;4cc4
	add a,004h		;4cc5   ; el segundo patron, encima
	out (098h),a		;4cc7   ; a la VRAM
	add a,000h		;4cc9
	xor a			;4ccb
	out (098h),a		;4ccc   ; a la VRAM
	ld a,e			;4cce
	add a,010h		;4ccf   ; 16 lineas mas abajo
	out (098h),a		;4cd1   ; a la VRAM
	add a,000h		;4cd3
	ld a,d			;4cd5
	out (098h),a		;4cd6   ; a la VRAM
	ld a,c			;4cd8
	add a,008h		;4cd9   ; los dos de abajo
	out (098h),a		;4cdb   ; a la VRAM
	add a,000h		;4cdd
	xor a			;4cdf
	out (098h),a		;4ce0   ; a la VRAM
	ld a,e			;4ce2
	add a,010h		;4ce3
	out (098h),a		;4ce5   ; a la VRAM
	add a,000h		;4ce7
	ld a,d			;4ce9
	out (098h),a		;4cea   ; a la VRAM
	ld a,c			;4cec
	add a,00ch		;4ced
	out (098h),a		;4cef   ; a la VRAM
	ei			;4cf1
	ret			;4cf2
dos_sprites:		; Dos sprites en (D, E), patrones C y C + 4
	di			;4cf3
	ld a,l			;4cf4   ; la direccion, al VDP
	out (099h),a		;4cf5
	ld a,h			;4cf7
	add a,040h		;4cf8   ; bit 6: para escribir
	out (099h),a		;4cfa
	ex (sp),hl			;4cfc   ; tiempo para el VDP
	ex (sp),hl			;4cfd
	ld a,e			;4cfe
	out (098h),a		;4cff   ; a la VRAM
	add a,000h		;4d01
	ld a,d			;4d03
	out (098h),a		;4d04   ; a la VRAM
	add a,000h		;4d06
	ld a,c			;4d08
	out (098h),a		;4d09   ; a la VRAM
	add a,000h		;4d0b
	xor a			;4d0d
	out (098h),a		;4d0e   ; a la VRAM
	add a,000h		;4d10
	ld a,e			;4d12
	out (098h),a		;4d13   ; a la VRAM
	add a,000h		;4d15
	ld a,d			;4d17
	out (098h),a		;4d18   ; a la VRAM
	ld a,c			;4d1a
	add a,004h		;4d1b
	out (098h),a		;4d1d   ; a la VRAM
	ei			;4d1f
	ret			;4d20
lee_256:		; C + 255 bytes de VRAM (HL) a DE
	di			;4d21
	ld a,l			;4d22   ; la direccion, al VDP
	out (099h),a		;4d23
	ld a,h			;4d25
	out (099h),a		;4d26
	ex (sp),hl			;4d28   ; tiempo para el VDP
	ex (sp),hl			;4d29
	ex de,hl			;4d2a
	ld b,c			;4d2b
	ld c,098h		;4d2c   ; el puerto de datos
	inir		;4d2e
	ld b,0ffh		;4d30
	inir		;4d32
	ei			;4d34
	ret			;4d35
pon_256:		; C + 255 bytes de HL a VRAM (DE)
	di			;4d36
	ld a,e			;4d37   ; la direccion, al VDP
	out (099h),a		;4d38
	ld a,d			;4d3a
	add a,040h		;4d3b   ; bit 6: para escribir
	out (099h),a		;4d3d
	ex (sp),hl			;4d3f   ; tiempo para el VDP
	ex (sp),hl			;4d40
	ld b,c			;4d41
	ld c,098h		;4d42   ; el puerto de datos
	otir		;4d44   ; todos de golpe
	ld b,0ffh		;4d46
	otir		;4d48   ; todos de golpe
	ei			;4d4a
	ret			;4d4b
pon_c:		; C bytes de HL a VRAM (DE)
	di			;4d4c
	ld a,e			;4d4d   ; la direccion, al VDP
	out (099h),a		;4d4e
	ld a,d			;4d50
	add a,040h		;4d51   ; bit 6: para escribir
	out (099h),a		;4d53
	ex (sp),hl			;4d55   ; tiempo para el VDP
	ex (sp),hl			;4d56
	ld b,c			;4d57
	ld c,098h		;4d58   ; el puerto de datos
	otir		;4d5a   ; todos de golpe
	ei			;4d5c
	ret			;4d5d
pon_bc:		; BC bytes de HL a VRAM (DE)
	di			;4d5e
	ld a,e			;4d5f   ; la direccion, al VDP
	out (099h),a		;4d60
	ld a,d			;4d62
	add a,040h		;4d63   ; bit 6: para escribir
	out (099h),a		;4d65
	ex (sp),hl			;4d67   ; tiempo para el VDP
	ex (sp),hl			;4d68
	ld a,b			;4d69
	ld b,c			;4d6a
	ld c,098h		;4d6b   ; el puerto de datos
	inc b			;4d6d   ; b es 0?
	dec b			;4d6e
	jr z,L_4D76		;4d6f
	otir		;4d71   ; todos de golpe
	or a			;4d73
	jr z,L_4D7B		;4d74
L_4D76:
	otir		;4d76   ; todos de golpe
	dec a			;4d78
	jr nz,L_4D76		;4d79
L_4D7B:
	ei			;4d7b
	ret			;4d7c
colores_4:		; 16 lineas de E, 16 de C, otra vez E y otra C
	di			;4d7d
	ld a,l			;4d7e   ; la direccion, al VDP
	out (099h),a		;4d7f
	ld a,h			;4d81
	add a,040h		;4d82   ; bit 6: para escribir
	out (099h),a		;4d84
	ex (sp),hl			;4d86   ; tiempo para el VDP
	ex (sp),hl			;4d87
	ld b,010h		;4d88
	ld a,e			;4d8a
L_4D8B:
	out (098h),a		;4d8b   ; a la VRAM
	djnz L_4D8B		;4d8d
	ld b,010h		;4d8f
	ld a,c			;4d91
L_4D92:
	out (098h),a		;4d92   ; a la VRAM
	djnz L_4D92		;4d94
	ld b,010h		;4d96
	ld a,e			;4d98
L_4D99:
	out (098h),a		;4d99   ; a la VRAM
	djnz L_4D99		;4d9b
	ld b,010h		;4d9d
	ld a,c			;4d9f
L_4DA0:
	out (098h),a		;4da0   ; a la VRAM
	djnz L_4DA0		;4da2
	ei			;4da4
	ret			;4da5
pon_casilla:		; Las cuatro letras de una casilla desde C; los bits de E dicen cuales se ven
	ld a,h			;4da6
	add a,040h		;4da7   ; bit 6: para escribir
	ld h,a			;4da9
	ld a,e			;4daa
	ld d,c			;4dab
	rra			;4dac
	jr nc,L_4DBD		;4dad   ; bit 0: la de arriba a la izquierda no se ve
	di			;4daf
	ld c,099h		;4db0   ; el puerto de control
	out (c),l		;4db2   ; al VDP
	out (c),h		;4db4   ; al VDP
	ex (sp),hl			;4db6   ; tiempo para el VDP
	ex (sp),hl			;4db7
	ld c,098h		;4db8   ; el puerto de datos
	out (c),d		;4dba   ; al VDP
	ei			;4dbc
L_4DBD:
	inc d			;4dbd
	inc hl			;4dbe
	rra			;4dbf
	jr nc,L_4DD0		;4dc0   ; bit 1: la de arriba a la derecha
	di			;4dc2
	ld c,099h		;4dc3   ; el puerto de control
	out (c),l		;4dc5   ; al VDP
	out (c),h		;4dc7   ; al VDP
	ex (sp),hl			;4dc9   ; tiempo para el VDP
	ex (sp),hl			;4dca
	ld c,098h		;4dcb   ; el puerto de datos
	out (c),d		;4dcd   ; al VDP
	ei			;4dcf
L_4DD0:
	inc d			;4dd0
	ld bc,0001fh		;4dd1   ; la linea siguiente
	add hl,bc			;4dd4
	rra			;4dd5
	jr nc,L_4DE6		;4dd6   ; bit 2: la de abajo a la izquierda
	di			;4dd8
	ld c,099h		;4dd9   ; el puerto de control
	out (c),l		;4ddb   ; al VDP
	out (c),h		;4ddd   ; al VDP
	ex (sp),hl			;4ddf   ; tiempo para el VDP
	ex (sp),hl			;4de0
	ld c,098h		;4de1   ; el puerto de datos
	out (c),d		;4de3   ; al VDP
	ei			;4de5
L_4DE6:
	rra			;4de6
	ret nc			;4de7   ; bit 3: la de abajo a la derecha
	inc hl			;4de8
	inc d			;4de9
	di			;4dea
	ld c,099h		;4deb   ; el puerto de control
	out (c),l		;4ded   ; al VDP
	out (c),h		;4def   ; al VDP
	ex (sp),hl			;4df1   ; tiempo para el VDP
	ex (sp),hl			;4df2
	ld c,098h		;4df3   ; el puerto de datos
	out (c),d		;4df5   ; al VDP
	ei			;4df7
	ret			;4df8
colores_c:		; C colores seguidos desde el E (nadie la llama)
	di			;4df9
	ld a,c			;4dfa
	ld c,099h		;4dfb   ; el puerto de control
	out (c),e		;4dfd   ; al VDP
	ld e,090h		;4dff
	out (c),e		;4e01   ; al VDP
	ld c,09ah		;4e03   ; el de la paleta
	add a,a			;4e05   ; por 2
	ld b,a			;4e06
	otir		;4e07   ; todos de golpe
	ei			;4e09
	ret			;4e0a
color:		; Color A de la paleta = DE
	di			;4e0b
	ld c,099h		;4e0c   ; el puerto de control
	out (c),a		;4e0e   ; al VDP
	ld a,090h		;4e10   ; R#16: que color
	out (c),a		;4e12   ; al VDP
	ld c,09ah		;4e14   ; el de la paleta
	out (c),e		;4e16   ; al VDP
	out (c),d		;4e18   ; al VDP
	ei			;4e1a
	ret			;4e1b
letras_tercios:		; 32 bytes de HL a VRAM DE y a los otros dos tercios
	di			;4e1c
	ld a,e			;4e1d   ; la direccion, al VDP
	out (099h),a		;4e1e
	ld a,d			;4e20
	add a,040h		;4e21   ; bit 6: para escribir
	out (099h),a		;4e23
	ex (sp),hl			;4e25   ; tiempo para el VDP
	ex (sp),hl			;4e26
	ld b,020h		;4e27   ; 32 bytes
	ld c,098h		;4e29   ; el puerto de datos
	push hl			;4e2b
	otir		;4e2c   ; todos de golpe
	pop hl			;4e2e
	ld a,d			;4e2f   ; el tercio siguiente
	add a,008h		;4e30
	ld d,a			;4e32
	ld a,e			;4e33   ; la direccion, al VDP
	out (099h),a		;4e34
	ld a,d			;4e36
	add a,040h		;4e37   ; bit 6: para escribir
	out (099h),a		;4e39
	ex (sp),hl			;4e3b   ; tiempo para el VDP
	ex (sp),hl			;4e3c
	ld b,020h		;4e3d   ; 32 bytes
	push hl			;4e3f
	otir		;4e40   ; todos de golpe
	pop hl			;4e42
	ld a,d			;4e43   ; y el ultimo
	add a,008h		;4e44
	ld d,a			;4e46
	ld a,e			;4e47   ; la direccion, al VDP
	out (099h),a		;4e48
	ld a,d			;4e4a
	add a,040h		;4e4b   ; bit 6: para escribir
	out (099h),a		;4e4d
	ex (sp),hl			;4e4f   ; tiempo para el VDP
	ex (sp),hl			;4e50
	ld b,020h		;4e51   ; 32 bytes
	otir		;4e53   ; todos de golpe
	ei			;4e55
	ret			;4e56
descomprime_vram:		; Descomprime directamente en la VRAM (nadie la llama)
	di			;4e57
	ld a,e			;4e58   ; la direccion, al VDP
	out (099h),a		;4e59
	ld a,d			;4e5b
	add a,040h		;4e5c   ; bit 6: para escribir
	out (099h),a		;4e5e
	ex (sp),hl			;4e60   ; tiempo para el VDP
	ex (sp),hl			;4e61
	ld d,b			;4e62
	ld e,c			;4e63
	ld c,098h		;4e64   ; el puerto de datos
L_4E66:
	ld a,d			;4e66
	or e			;4e67
	jr z,L_4E87		;4e68
	ld b,(hl)			;4e6a
	inc hl			;4e6b
	dec de			;4e6c
	ld a,b			;4e6d
	rlca			;4e6e
	jr nc,L_4E7E		;4e6f
	rra			;4e71
	add a,083h		;4e72
	ld b,a			;4e74
	ld a,(hl)			;4e75
	inc hl			;4e76
	dec de			;4e77
L_4E78:
	out (c),a		;4e78   ; al VDP
	djnz L_4E78		;4e7a
	jr L_4E66		;4e7c
L_4E7E:
	ld a,(hl)			;4e7e
	inc hl			;4e7f
	dec de			;4e80
	out (c),a		;4e81   ; al VDP
	djnz L_4E7E		;4e83
	jr L_4E66		;4e85
L_4E87:
	ei			;4e87
	ret			;4e88
al_reves:		; Los ocho bits de A, al reves
	ld c,a			;4e89
	ld a,001h		;4e8a
L_4E8C:
	rr c		;4e8c
	rla			;4e8e   ; y al otro
	jp nc,L_4E8C		;4e8f
	ret			;4e92
copia:		; `ldir`
	ldir		;4e93
	ret			;4e95
copia_atras:		; `lddr` (nadie la llama)
	lddr		;4e96
	ret			;4e98
dos:		; Llamada al DOS (0x0005) de la biblioteca de C: no pinta nada en un cartucho (nadie la llama)
	ld h,b			;4e99
	ld l,c			;4e9a
	ld c,a			;4e9b
	call 00005h		;4e9c   ; la entrada del DOS
	ret			;4e9f

; ----------------------------------------------------------------------
; ===== EL PROGRAMA =====
; ----------------------------------------------------------------------
principal:		; Presentacion, titulo, menu y etapas, para siempre
	call inicio		;4ea0   ; inicio: Clic del teclado fuera, sonido callado y las tres figuras vueltas
	ld a,00eh		;4ea3   ; las escenas estan en el banco 0x0E
	call pon_banco		;4ea5   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ld bc,0cf88h		;4ea8   ; 0xCF88 sonidos pedidos, un bit cada uno
	push bc			;4eab
	ld bc,0cf91h		;4eac   ; 0xCF91 musica pedida
	ld de,0c88ch		;4eaf   ; 0xC88C cuadros pasados
	xor a			;4eb2   ; 0: las dos pantallas de presentacion
	call 0a000h		;4eb3   ; b0E escena: Segun A
	pop bc			;4eb6
	xor a			;4eb7   ; la primera demostracion
	ld (0d0a1h),a		;4eb8   ; 0xD0A1 demostracion que toca
al_titulo:		; El titulo; si nadie pulsa, sale una demostracion
	xor a			;4ebb
	ld (0cf14h),a		;4ebc   ; etapa 1
	ld (0cf25h),a		;4ebf   ; 0xCF25 ya se ha jugado
	call 0685dh		;4ec2   ; calla lo que sonara
	ld a,00eh		;4ec5   ; banco 0x0E
	call pon_banco		;4ec7   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ld bc,0cf88h		;4eca   ; 0xCF88 sonidos pedidos, un bit cada uno
	push bc			;4ecd
	ld bc,0cf91h		;4ece   ; 0xCF91 musica pedida
	ld de,0c88ch		;4ed1   ; 0xC88C cuadros pasados
	ld a,002h		;4ed4   ; 2: el titulo
	call 0a000h		;4ed6   ; b0E escena: Segun A
	pop bc			;4ed9
	ld (0cf21h),a		;4eda   ; 1 si se ha cansado de esperar
	call 0685dh		;4edd   ; b01 apaga_sonido: Todo a cero, y a tocar la musica 0x0A, que es silencio
al_menu:		; El menu (o la etapa de la demostracion)
	ld a,003h		;4ee0   ; banco 0x03
	call pon_banco		;4ee2   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	call 0a439h		;4ee5   ; deja los datos de los corredores
otra_etapa:		; Una etapa detras de otra
	call etapa		;4ee8   ; vuelve con lo que ha pasado
	push af			;4eeb
	ld a,003h		;4eec   ; banco 0x03
	call pon_banco		;4eee   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	xor a			;4ef1   ; 0: se apaga
	call 09ef0h		;4ef2   ; b02 funde: A = 1, los colores suben desde el negro
	call 0685dh		;4ef5   ; y sin musica
	pop hl			;4ef8
	ld l,h			;4ef9
	ld a,l			;4efa
	cp 003h		;4efb   ; 3: el juego acabado
	jp nz,sigue		;4efd   ; sigue: Que hacer con lo que ha devuelto la etapa
	ld a,015h		;4f00   ; la pantalla del final
	ld (0cf14h),a		;4f02   ; 0xCF14 etapa, desde 0
	push hl			;4f05
	call monta_etapa		;4f06   ; los dibujos de la sala
	ld a,003h		;4f09   ; banco 0x03
	call pon_banco		;4f0b   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	call 0acf9h		;4f0e   ; la escena
	ld a,00eh		;4f11   ; banco 0x0E
	call pon_banco		;4f13   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ld bc,0cf88h		;4f16   ; 0xCF88 sonidos pedidos, un bit cada uno
	push bc			;4f19
	ld bc,0cf91h		;4f1a   ; 0xCF91 musica pedida
	ld de,0c88ch		;4f1d   ; 0xC88C cuadros pasados
	ld a,001h		;4f20   ; 1: los creditos
	call 0a000h		;4f22   ; no vuelve nunca: los creditos acaban en un bucle
	pop bc			;4f25
	pop hl			;4f26
	jp L_4F45		;4f27
sigue:		; Que hacer con lo que ha devuelto la etapa: 0 ganada o perdida, 1 repite, 2 fin de la partida, 3 final, 4 han pulsado
	ld a,(0cf21h)		;4f2a   ; 0xCF21 es una demostracion
	or a			;4f2d   ; 0?
	jp nz,L_4F45		;4f2e
	ld a,l			;4f31   ; 2 o mas: se acabo
	cp 002h		;4f32   ; menos de 2?
	jp nc,L_4F45		;4f34
	inc l			;4f37   ; L es 0?
	dec l			;4f38
	jp nz,otra_etapa		;4f39   ; otra_etapa: Una etapa detras de otra
	ld hl,(0cd06h)		;4f3c   ; el ganador
	call 0aa6fh		;4f3f   ; b03 pasa_de_etapa: Si ha ganado una persona, la siguiente
	jp otra_etapa		;4f42   ; otra_etapa: Una etapa detras de otra
L_4F45:
	ld a,l			;4f45
	cp 003h		;4f46   ; menos de 3?
	jp nc,al_titulo		;4f48   ; 3 o 4: al titulo
	ld a,(0cf21h)		;4f4b   ; 0xCF21 es una demostracion
	or a			;4f4e   ; 0?
	jp nz,al_titulo		;4f4f   ; y tras una demostracion, tambien
	jp al_menu		;4f52   ; al_menu: El menu
etapa:		; Juega la etapa 0xCF14
	ld a,(0cf14h)		;4f55   ; 0xCF14 etapa, desde 0
	call monta_mapa		;4f58   ; para saber la distancia
	ld a,003h		;4f5b   ; banco 0x03
	call pon_banco		;4f5d   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ld a,(0cf14h)		;4f60   ; 0xCF14 etapa, desde 0
	call 0a6f5h		;4f63   ; el letrero de la etapa
	call 0a4b2h		;4f66   ; todo a su sitio
	ld a,(0cf14h)		;4f69   ; 0xCF14 etapa, desde 0
	call monta_etapa		;4f6c   ; y ahora los dibujos, con la pantalla apagada
	ld a,(0c88ah)		;4f6f   ; 0xC88A banco puesto en 0xA000
	ld (0cf2ah),a		;4f72   ; 0xCF2A banco de antes
	push af			;4f75
	ld a,003h		;4f76   ; banco 0x03
	call pon_banco		;4f78   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	call 0a8cch		;4f7b   ; las dos lineas de en medio
	call 0a9dch		;4f7e   ; los dos campos
	pop af			;4f81
	call pon_banco		;4f82   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
paso:		; Un paso de uno de los dos corredores: se turnan
	ld a,(0cf2bh)		;4f85   ; 0xCF2B tecla
	cp 01bh		;4f88   ; ESC
	jp nz,L_4FC1		;4f8a
pausa:		; Parado hasta ESC o RETURN; aqui valen las teclas secretas
	call tecla_pulsada		;4f8d   ; tecla_pulsada: Vacia el bufer del teclado
	ld (0cf2bh),a		;4f90   ; 0xCF2B tecla
	cp 00dh		;4f93   ; RETURN
	jp z,L_4FC7		;4f95
	cp 01bh		;4f98   ; ESC
	jp z,L_4FC7		;4f9a
	ld a,003h		;4f9d   ; banco 0x03
	call pon_banco		;4f9f   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	call 09e7ch		;4fa2   ; las teclas secretas
	or a			;4fa5   ; 0?
	jp z,L_4FB8		;4fa6   ; nada: sigue parado
	dec a			;4fa9   ; 1?
	jp nz,L_4FB3		;4faa
	ld hl,00001h		;4fad   ; 1: a la etapa siguiente
	jp L_4FB6		;4fb0
L_4FB3:
	ld hl,00003h		;4fb3   ; 3: al final
L_4FB6:
	ld a,l			;4fb6
	ret			;4fb7
L_4FB8:
	ld a,(0cf2ah)		;4fb8   ; 0xCF2A banco de antes
	call pon_banco		;4fbb   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	jp pausa		;4fbe   ; pausa: Parado hasta ESC o RETURN
L_4FC1:
	call tecla_pulsada		;4fc1   ; la ultima tecla que se haya pulsado
	ld (0cf2bh),a		;4fc4   ; 0xCF2B tecla
L_4FC7:
	ld a,(0cf21h)		;4fc7   ; la demostracion la corta el boton
	or a			;4fca   ; 0?
	jp z,paso_corredor		;4fcb   ; paso_corredor: Cambia los papeles
	call boton		;4fce   ; boton: El boton del mando 2, del 1 o el espacio
	or a			;4fd1   ; 0?
	jp z,paso_corredor		;4fd2   ; paso_corredor: Cambia los papeles
	ld a,004h		;4fd5   ; 4: han pulsado
	ret			;4fd7
paso_corredor:		; Cambia los papeles: el que era el otro es ahora el que se mueve
	ld hl,(0cd02h)		;4fd8   ; 0xCD02 el otro
	ld (0cf2ch),hl		;4fdb   ; 0xCF2C el corredor de este paso
	push hl			;4fde
	ld hl,(0cd00h)		;4fdf   ; 0xCD00 el corredor que se mueve
	ld (0cd02h),hl		;4fe2   ; 0xCD02 el otro
	pop hl			;4fe5
	ld (0cd00h),hl		;4fe6   ; 0xCD00 el corredor que se mueve
	ld bc,0000ah		;4fe9   ; +0x0A estado
	add hl,bc			;4fec
	ld a,(hl)			;4fed
	ld (0cf16h),a		;4fee   ; 0xCF16 estado del corredor
	ld a,(0cf91h)		;4ff1   ; 0xCF91 musica pedida
	or a			;4ff4   ; 0?
	jp nz,L_504B		;4ff5   ; suena algo todavia
	ld a,(0cf1fh)		;4ff8   ; 0xCF1F 1 alguien ha ganado, 2 se acabo el letrero
	cp 002h		;4ffb   ; 2: la musica del ganador ha acabado
	jp nz,sin_ganador		;4ffd   ; sin_ganador: Acabada la musica, mira si queda alguien
	ld a,003h		;5000   ; banco 0x03
	call pon_banco		;5002   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ld hl,(0cd06h)		;5005   ; 0xCD06 el que ha ganado
	call 0ab02h		;5008   ; los segundos que sobran, a puntos
	ld a,(0cf14h)		;500b   ; 0xCF14 etapa, desde 0
	cp 013h		;500e   ; SOFIA
	jp nc,L_5019		;5010   ; SOFIA o ROMA
	ld hl,00000h		;5013   ; 0: a la siguiente
	jp L_502E		;5016
L_5019:
	ld hl,(0cd06h)		;5019   ; 0xCD06 el que ha ganado
	ld bc,0001ch		;501c   ; +0x1C es del ordenador
	add hl,bc			;501f
	ld a,(hl)			;5020
	or a			;5021   ; 0?
	jp z,L_502B		;5022
	ld hl,00001h		;5025   ; 1: la ha ganado el ordenador; se repite
	jp L_502E		;5028
L_502B:
	ld hl,00003h		;502b   ; 3: el final
L_502E:
	ld a,l			;502e
	ret			;502f
sin_ganador:		; Acabada la musica, mira si queda alguien
	ld a,(0cf1eh)		;5030   ; 0xCF1E corredores en pie, un bit cada uno
	or a			;5033   ; 0?
	jp nz,L_503A		;5034
	ld a,002h		;5037   ; 2: fin de la partida
	ret			;5039
L_503A:
	ld a,(0cf20h)		;503a   ; 0xCF20 se esta corriendo
	or a			;503d   ; 0?
	jp z,L_504B		;503e   ; aun no se corre: que no suene la musica de la carrera
	ld a,(0cf14h)		;5041   ; 0xCF14 etapa, desde 0
	and 001h		;5044
	add a,005h		;5046   ; musica 5 en las etapas impares y 6 en las pares
	ld (0cf91h),a		;5048   ; 0xCF91 musica pedida
L_504B:
	ld a,(0cf15h)		;504b   ; 0xCF15 a que corredor le toca
	xor 001h		;504e   ; el otro corredor
	ld (0cf15h),a		;5050   ; 0xCF15 a que corredor le toca
	call tecla_energia		;5053   ; tecla_energia: Devuelve 1 si estan apretadas ESC y F5 a la vez
	or a			;5056   ; 0?
	jp z,L_5063		;5057
	ld hl,(0cf2ch)		;505a   ; 0xCF2C el corredor de este paso
	ex de,hl			;505d
	ld a,01fh		;505e   ; energia, 31 mas
	call energia		;5060   ; energia: Suma A
L_5063:
	ld hl,(0cf2ch)		;5063   ; 0xCF2C el corredor de este paso
	ex de,hl			;5066
	ld hl,0001ch		;5067   ; +0x1C es del ordenador
	add hl,de			;506a
	push de			;506b   ; se guarda el segundo parametro
	ld a,(hl)			;506c
	or a			;506d   ; 0?
	jp z,L_507D		;506e   ; lo lleva el ordenador
	ld l,e			;5071
	ld h,d			;5072
	ld a,(0cf17h)		;5073   ; 0xCF17 cuenta de pasos
	rrca			;5076   ; entre 2
	and 07fh		;5077
	ld e,a			;5079
	call 09405h		;507a   ; el ordenador piensa la mitad de veces
L_507D:
	pop de			;507d
	ld l,e			;507e
	ld h,d			;507f
	push de			;5080   ; se guarda el segundo parametro
	ld a,(0cf15h)		;5081   ; 0xCF15 a que corredor le toca
	ld e,a			;5084
	call 064adh		;5085   ; su boton 2
	ld e,a			;5088
	inc e			;5089   ; e es 0?
	dec e			;508a
	jp z,L_509F		;508b
	ld hl,(0cf2ch)		;508e   ; 0xCF2C el corredor de este paso
	ld bc,0000dh		;5091   ; +0x0D boton 2 apretado
	add hl,bc			;5094
	ld a,(hl)			;5095
	or a			;5096   ; 0?
	jp nz,L_509F		;5097
	ld a,001h		;509a   ; acaba de apretar el boton 2
	jp L_50A0		;509c
L_509F:
	xor a			;509f   ; 0 si no
L_50A0:
	ld (0cf27h),a		;50a0   ; 0xCF27 acaba de apretar el boton 2
	pop hl			;50a3
	push hl			;50a4
	ld bc,0000dh		;50a5   ; +0x0D boton 2 apretado
	add hl,bc			;50a8
	ld (hl),e			;50a9   ; a boton 2 apretado
	pop hl			;50aa
	ld a,(0cf15h)		;50ab   ; 0xCF15 a que corredor le toca
	ld e,a			;50ae
	push hl			;50af
	call 06471h		;50b0   ; su boton 1
	ld e,a			;50b3
	inc e			;50b4   ; e es 0?
	dec e			;50b5
	jp z,L_50CA		;50b6
	ld hl,(0cf2ch)		;50b9   ; 0xCF2C el corredor de este paso
	ld bc,0000ch		;50bc   ; +0x0C boton 1 apretado
	add hl,bc			;50bf
	ld a,(hl)			;50c0
	or a			;50c1   ; 0?
	jp nz,L_50CA		;50c2
	ld a,001h		;50c5   ; acaba de apretar el boton 1
	jp L_50CB		;50c7
L_50CA:
	xor a			;50ca   ; 0 si no
L_50CB:
	ld (0cf26h),a		;50cb   ; 0xCF26 acaba de apretar el boton 1
	pop hl			;50ce
	push hl			;50cf
	ld bc,0000ch		;50d0   ; +0x0C boton 1 apretado
	add hl,bc			;50d3
	ld (hl),e			;50d4   ; a boton 1 apretado
	pop hl			;50d5
	ld a,(0cf15h)		;50d6   ; 0xCF15 a que corredor le toca
	push de			;50d9   ; se guarda el segundo parametro
	ld e,a			;50da
	push hl			;50db
	call 0642bh		;50dc   ; su mando
	ld (0cf1ah),a		;50df   ; 0xCF1A estado que pide el mando
	ld e,a			;50e2
	pop hl			;50e3
	push hl			;50e4
	call acelera		;50e5   ; la velocidad depende de hacia donde quiere ir
	ld a,(0cf16h)		;50e8   ; 0xCF16 estado del corredor
	pop de			;50eb
	pop hl			;50ec
	cp 004h		;50ed   ; quieto, corriendo o posandose
	jp nc,L_517A		;50ef
	push hl			;50f2
	ld hl,00008h		;50f3   ; +0x08 Y
	add hl,de			;50f6
	ld a,(hl)			;50f7
	ld hl,00009h		;50f8   ; +0x09 Y de su ventana
	add hl,de			;50fb
	sub (hl)			;50fc   ; menos Y de su ventana
	pop hl			;50fd
	cp 020h		;50fe   ; a menos de 32 lineas del borde no se salta
	jp c,L_517A		;5100
	inc l			;5103   ; L es 0?
	dec l			;5104
	jp z,L_514E		;5105   ; no ha apretado el boton 1
	ld hl,(0cd02h)		;5108   ; 0xCD02 el otro
	ld bc,00008h		;510b   ; +0x08 Y
	add hl,bc			;510e
	ld a,(hl)			;510f
	ld hl,00008h		;5110   ; +0x08 Y
	add hl,de			;5113
	sub (hl)			;5114   ; menos Y
	cp 020h		;5115   ; justo encima de la cabeza del otro
	jp nz,L_513C		;5117
	ld hl,(0cd02h)		;511a   ; 0xCD02 el otro
	ld c,(hl)			;511d   ; la palabra a la que apunta
	inc hl			;511e
	ld b,(hl)			;511f
	ld l,e			;5120
	ld h,d			;5121
	ld a,c			;5122   ; resta de 16 bits
	sub (hl)			;5123
	ld c,a			;5124
	inc hl			;5125
	ld a,b			;5126
	sbc a,(hl)			;5127
	ld b,a			;5128
	ld hl,0000ch		;5129   ; +0x0C boton 1 apretado
	add hl,bc			;512c
	ld a,l			;512d   ; compara HL con 0x0019
	sub 019h		;512e   ; y a menos de 13 puntos
	ld a,h			;5130
	sbc a,000h		;5131
	jp nc,L_513C		;5133
	ld hl,00009h		;5136   ; 9: salto doble
	jp L_513F		;5139
L_513C:
	ld hl,00008h		;513c   ; 8: salto
L_513F:
	ld a,l			;513f
	ld hl,0000ah		;5140   ; +0x0A estado
	add hl,de			;5143
	ld (hl),a			;5144   ; a estado
	ld hl,00010h		;5145   ; +0x10 cuenta del estado
	add hl,de			;5148
	ld (hl),000h		;5149   ; cuenta del estado = 0x00
	jp L_517A		;514b
L_514E:
	ld a,(0cf27h)		;514e   ; 0xCF27 acaba de apretar el boton 2
	or a			;5151   ; 0?
	jp z,L_5164		;5152
	ld hl,0000ah		;5155   ; +0x0A estado
	add hl,de			;5158
	ld (hl),007h		;5159   ; 7: patada con fuerza
	ld hl,00010h		;515b   ; +0x10 cuenta del estado
	add hl,de			;515e
	ld (hl),000h		;515f   ; cuenta del estado = 0x00
	jp L_517A		;5161
L_5164:
	ld a,(0cf1ah)		;5164   ; 0xCF1A estado que pide el mando
	ld c,a			;5167
	ld a,(0cf16h)		;5168   ; 0xCF16 estado del corredor
	cp c			;516b
	jp z,L_517A		;516c   ; lo mismo que ya hacia
	ld hl,0000ah		;516f   ; +0x0A estado
	add hl,de			;5172
	ld (hl),c			;5173   ; a estado
	ld hl,00010h		;5174   ; +0x10 cuenta del estado
	add hl,de			;5177
	ld (hl),000h		;5178   ; cuenta del estado = 0x00
L_517A:
	ex de,hl			;517a
	push hl			;517b
	call mueve_corredor		;517c   ; lo mueve y lo pinta
	pop de			;517f
	ld hl,00013h		;5180   ; +0x13 lleva la pelota
	add hl,de			;5183
	push de			;5184   ; se guarda el segundo parametro
	ld a,(hl)			;5185
	or a			;5186   ; 0?
	jp z,L_518E		;5187   ; no lleva la pelota
	ex de,hl			;518a
	call lleva_pelota		;518b   ; la pelota, con el
L_518E:
	ld hl,(0cd02h)		;518e   ; 0xCD02 el otro
	ld c,(hl)			;5191   ; la palabra a la que apunta
	inc hl			;5192
	ld b,(hl)			;5193
	pop de			;5194
	ld l,e			;5195
	ld h,d			;5196
	ld a,c			;5197   ; compara dos numeros de 16 bits
	sub (hl)			;5198
	inc hl			;5199
	ld a,b			;519a
	sbc a,(hl)			;519b
	jp nc,L_51B0		;519c
	ld hl,(0cd04h)		;519f   ; 0xCD04 el que va el primero
	ld a,l			;51a2
	cp e			;51a3
	jp nz,L_51A9		;51a4
	ld a,h			;51a7
	cp d			;51a8
L_51A9:
	jp z,L_51B0		;51a9
	ex de,hl			;51ac
	ld (0cd04h),hl		;51ad   ; el que va el primero
L_51B0:
	ld a,(0cf17h)		;51b0   ; 0xCF17 cuenta de pasos
	ld l,a			;51b3
	ld a,l			;51b4
	and 001h		;51b5
	jp z,L_51D2		;51b7
	ld a,l			;51ba
	and 00fh		;51bb
	cp 00fh		;51bd   ; una de cada ocho pasadas, el recuadro
	jp nz,L_51CC		;51bf
	ld a,(0cf20h)		;51c2   ; 0xCF20 se esta corriendo
	or a			;51c5   ; 0?
	jp z,L_51CC		;51c6
	call recuadro		;51c9   ; recuadro: Los tres puntos de abajo a la derecha
L_51CC:
	call 07615h		;51cc   ; las cosas, en los pasos impares
	jp L_51DE		;51cf
L_51D2:
	ld a,l			;51d2
	and 03fh		;51d3   ; una de cada 64, un segundo menos
	jp nz,L_51DB		;51d5
	call segundo		;51d8   ; el reloj
L_51DB:
	call 09961h		;51db   ; los bloques, en los pares
L_51DE:
	ld hl,0cf17h		;51de   ; 0xCF17 cuenta de pasos
	inc (hl)			;51e1
	jp paso		;51e2   ; paso: Un paso de uno de los dos corredores
borra_puntos:		; Los tres puntos del recuadro, sin poner
	xor a			;51e5
	ld (0cf30h),a		;51e6   ; 0xCF30 recuadro: corredor 2
	ld (0cf2fh),a		;51e9   ; 0xCF2F recuadro: corredor 1
	ld (0cf2eh),a		;51ec   ; 0xCF2E recuadro: la pelota
	ret			;51ef
recuadro:		; Los tres puntos de abajo a la derecha: la pelota y los dos corredores, a escala de la etapa
	ld hl,0cf2eh		;51f0   ; 0xCF2E recuadro: la pelota
	ld l,(hl)			;51f3
	ld h,000h		;51f4
	ld bc,00cb9h		;51f6   ; linea 5 de la letra de arriba: la pelota
	add hl,bc			;51f9
	ld de,00003h		;51fa   ; 0x0003 bytes
	ld c,000h		;51fd   ; con 0x00
	call llena		;51ff   ; borra el punto de antes
	ld hl,0cf2fh		;5202   ; 0xCF2F recuadro: corredor 1
	ld l,(hl)			;5205
	ld h,000h		;5206
	ld bc,00bbdh		;5208   ; la de en medio: el corredor 1
	add hl,bc			;520b
	ld de,00003h		;520c   ; 0x0003 bytes
	ld c,000h		;520f   ; con 0x00
	call llena		;5211   ; llena: DE bytes de VRAM desde HL, con C
	ld hl,0cf30h		;5214   ; 0xCF30 recuadro: corredor 2
	ld l,(hl)			;5217
	ld h,000h		;5218
	ld bc,00cbdh		;521a   ; la de abajo: el corredor 2
	add hl,bc			;521d
	ld de,00003h		;521e   ; 0x0003 bytes
	ld c,000h		;5221   ; con 0x00
	call llena		;5223   ; llena: DE bytes de VRAM desde HL, con C
	ld hl,(0cf12h)		;5226   ; 0xCF12 X de la meta
	ld b,004h		;5229   ; la meta entre 16
	call 09df6h		;522b   ; b02 entre_hl: HL dividido por dos, B veces
	ld e,l			;522e
	ld d,h			;522f
	push hl			;5230
	ld hl,(0ce0ah)		;5231   ; 0xCE0A la pelota: X
	add hl,hl			;5234   ; por 4
	add hl,hl			;5235
	call 09e22h		;5236   ; el recorrido, en 64 puntos
	ld a,l			;5239
	and 007h		;523a
	ld b,a			;523c
	ld a,0c0h		;523d
	call 09deeh		;523f   ; el punto, dentro de su letra
	ld e,a			;5242
	ld a,l			;5243
	and 0f8h		;5244
	ld (0cf2eh),a		;5246   ; 0xCF2E recuadro: la pelota
	ld c,a			;5249   ; A, a 16 bits
	ld b,000h		;524a
	ld hl,00cb9h		;524c
	add hl,bc			;524f
	call punto		;5250   ; y a pintarlo
	pop de			;5253
	ld hl,(0ccbah)		;5254   ; 0xCCBA corredor 1
	add hl,hl			;5257   ; por 4
	add hl,hl			;5258
	push de			;5259   ; se guarda el segundo parametro
	call 09e22h		;525a   ; b02 divide: HL entre DE
	ld a,l			;525d
	and 007h		;525e
	ld b,a			;5260
	ld a,0c0h		;5261
	call 09deeh		;5263   ; b02 entre_a: A dividido por dos, B veces
	ld e,a			;5266
	ld a,l			;5267
	and 0f8h		;5268
	ld (0cf2fh),a		;526a   ; 0xCF2F recuadro: corredor 1
	ld c,a			;526d   ; A, a 16 bits
	ld b,000h		;526e
	ld hl,00bbdh		;5270
	add hl,bc			;5273
	call punto		;5274   ; punto: Tres lineas de un punto de dos de ancho
	pop de			;5277
	ld hl,(0ccddh)		;5278   ; 0xCCDD corredor 2
	add hl,hl			;527b   ; por 4
	add hl,hl			;527c
	call 09e22h		;527d   ; b02 divide: HL entre DE
	ld a,l			;5280
	and 007h		;5281
	ld b,a			;5283
	ld a,0c0h		;5284
	call 09deeh		;5286   ; b02 entre_a: A dividido por dos, B veces
	ld e,a			;5289
	ld a,l			;528a
	and 0f8h		;528b
	ld (0cf30h),a		;528d   ; 0xCF30 recuadro: corredor 2
	ld c,a			;5290   ; A, a 16 bits
	ld b,000h		;5291
	ld hl,00cbdh		;5293
	add hl,bc			;5296
	call punto		;5297   ; punto: Tres lineas de un punto de dos de ancho
	ret			;529a
punto:		; Tres lineas de un punto de dos de ancho; pegado al borde se arregla con 3
	ld a,e			;529b
	cp 001h		;529c   ; es 1?
	jp nz,L_52A3		;529e
	ld a,003h		;52a1
L_52A3:
	ld c,a			;52a3
	ld de,00003h		;52a4   ; 0x0003 bytes
	call llena		;52a7   ; llena: DE bytes de VRAM desde HL, con C
	ret			;52aa
lleva_pelota:		; La pelota va pegada al que la lleva; diez puntos por segundo, y si llega a la meta, gana
	ex de,hl			;52ab
	ex de,hl			;52ac
	ld (0cf31h),hl		;52ad   ; 0xCF31 corredor
	ex de,hl			;52b0
	ld l,e			;52b1
	ld h,d			;52b2
	ld c,(hl)			;52b3   ; la palabra a la que apunta
	inc hl			;52b4
	ld b,(hl)			;52b5
	ld a,(0cf18h)		;52b6   ; 0xCF18 hacia donde mira
	dec a			;52b9   ; 1?
	jp nz,L_52C3		;52ba
	ld hl,0fffch		;52bd   ; a la espalda: 4 puntos atras
	jp L_52C6		;52c0
L_52C3:
	ld hl,00004h		;52c3   ; +0x04 puntos
L_52C6:
	add hl,bc			;52c6
	ld (0ce0ah),hl		;52c7   ; 0xCE0A la pelota: X
	ld a,(0cf16h)		;52ca   ; 0xCF16 estado del corredor
	cp 00ah		;52cd   ; agachado
	jp nz,L_52D8		;52cf
	ld hl,0000ch		;52d2   ; si se cumple, 0x000c
	jp L_52DB		;52d5
L_52D8:
	ld hl,00008h		;52d8   ; si no, 0x0008
L_52DB:
	ld a,l			;52db
	ld hl,00008h		;52dc   ; +0x08 Y
	add hl,de			;52df
	add a,(hl)			;52e0   ; mas Y
	ld (0cdf4h),a		;52e1   ; 0xCDF4 la pelota: Y
	ld a,(0cf20h)		;52e4   ; 0xCF20 se esta corriendo
	or a			;52e7
	ret z			;52e8
	ld a,(0cf17h)		;52e9   ; 0xCF17 cuenta de pasos
	and 03eh		;52ec
	push de			;52ee   ; se guarda el segundo parametro
	or a			;52ef   ; 0?
	jp nz,L_52F9		;52f0   ; uno de cada 32 pasos suyos
	ld hl,00001h		;52f3   ; suma 0x0001
	call puntos		;52f6   ; diez puntos (el cero de la derecha es fijo)
L_52F9:
	pop hl			;52f9
	ld c,(hl)			;52fa   ; la palabra a la que apunta
	inc hl			;52fb
	ld b,(hl)			;52fc
	ld hl,(0cf12h)		;52fd   ; 0xCF12 X de la meta
	ld a,c			;5300   ; son la misma ficha?
	cp l			;5301
	jp nz,L_5307		;5302   ; en la meta?
	ld a,b			;5305
	cp h			;5306
L_5307:
	ret nz			;5307   ; aun no ha llegado
	ld a,(0c88ah)		;5308   ; 0xC88A banco puesto en 0xA000
	push af			;530b
	ld a,003h		;530c   ; banco 0x03
	call pon_banco		;530e   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ld hl,(0cf31h)		;5311   ; 0xCF31 corredor
	call 0aa35h		;5314   ; llega
	pop af			;5317
	call pon_banco		;5318   ; pon_banco: Banco A en la ventana 0xA000, y apuntado
	ret			;531b
segundo:		; Un segundo menos de reloj, y la energia
	ld a,(0cf20h)		;531c   ; 0xCF20 se esta corriendo
	or a			;531f   ; 0?
	jp nz,L_5326		;5320   ; sin salir todavia no corre el reloj
	ld a,001h		;5323   ; devuelve 0x1
	ret			;5325
L_5326:
	ld a,(0cf23h)		;5326   ; 0xCF23 segundos
	dec a			;5329
	ld (0cf23h),a		;532a   ; 0xCF23 segundos
	cp 0ffh		;532d   ; es 255?
	jp nz,L_536D		;532f
	ld a,(0cf22h)		;5332   ; un minuto menos
	dec a			;5335
	ld (0cf22h),a		;5336   ; 0xCF22 minutos
	inc a			;5339
	jp nz,L_5351		;533a
	ld hl,(0cd00h)		;533d   ; 0xCD00 el corredor que se mueve
	ex de,hl			;5340
	ld a,0c0h		;5341   ; se acabo el tiempo: energia a cero a los dos
	call energia		;5343   ; energia: Suma A
	ld hl,(0cd02h)		;5346   ; 0xCD02 el otro
	ex de,hl			;5349
	ld a,0c0h		;534a   ; suma 0xC0, con signo
	call energia		;534c   ; energia: Suma A
	xor a			;534f   ; devuelve 0
	ret			;5350
L_5351:
	ld a,03bh		;5351   ; 59 segundos
	ld (0cf23h),a		;5353   ; 0xCF23 segundos
	ld c,0f1h		;5356
	push af			;5358
	push bc			;5359
	ld c,00ch		;535a
	push bc			;535c
	ld c,003h		;535d   ; columna 3
	ld e,002h		;535f   ; 2 cifras
	ld hl,0cf22h		;5361   ; 0xCF22 minutos
	ld l,(hl)			;5364
	ld h,000h		;5365
	call numero		;5367   ; los minutos
	pop bc			;536a   ; quita los parametros de la pila
	pop bc			;536b
	pop af			;536c
L_536D:
	ld c,0f1h		;536d
	push af			;536f
	push bc			;5370
	ld c,00ch		;5371
	push bc			;5373
	ld l,a			;5374   ; A, a 16 bits
	ld h,000h		;5375
	ld e,002h		;5377   ; 2 cifras
	ld c,006h		;5379   ; columna 6
	call numero		;537b   ; los segundos
	pop bc			;537e   ; quita los parametros de la pila
	pop bc			;537f
	pop de			;5380
	ld e,d			;5381
	ld a,e			;5382
	and 001h		;5383   ; un segundo si y otro no
	jp z,L_53BE		;5385
	ld a,(0cf22h)		;5388   ; 0xCF22 minutos
	or a			;538b   ; 0?
	jp nz,L_53A5		;538c   ; solo en el ultimo minuto
	ld a,e			;538f
	cp 01dh		;5390   ; a 29 segundos del final la musica corre mas
	jp nz,L_53A5		;5392
	ld hl,0cf85h		;5395   ; 0xCF85 compas de esta
	dec (hl)			;5398   ; un cuadro menos por tiempo
	ld a,(0cf91h)		;5399   ; 0xCF91 musica pedida
	dec a			;539c
	ld l,a			;539d   ; A, a 16 bits
	ld h,000h		;539e
	ld bc,0cf7bh		;53a0   ; 0xCF7B compas de cada musica
	add hl,bc			;53a3
	dec (hl)			;53a4   ; y tambien en la tabla, para lo que venga despues
L_53A5:
	ld a,(0ccf9h)		;53a5   ; contra el ordenador, cada dos segundos; entre dos, cada cuatro
	or a			;53a8   ; 0?
	jp nz,L_53B2		;53a9
	ld a,e			;53ac
	and 002h		;53ad
	jp z,L_53BE		;53af
L_53B2:
	ld hl,(0cd00h)		;53b2   ; 0xCD00 el corredor que se mueve
	call energia_segundo		;53b5   ; uno
	ld hl,(0cd02h)		;53b8   ; 0xCD02 el otro
	call energia_segundo		;53bb   ; y el otro
L_53BE:
	ld a,001h		;53be   ; devuelve 0x1
	ret			;53c0
energia_segundo:		; Uno mas al que lleva la pelota, uno menos al que no
	ld e,l			;53c1
	ld d,h			;53c2
	ld bc,00013h		;53c3   ; +0x13 lleva la pelota
	add hl,bc			;53c6
	ld a,(hl)			;53c7
	or a			;53c8   ; 0?
	jp z,L_53D2		;53c9
	ld hl,00001h		;53cc   ; si se cumple, 0x0001
	jp L_53D5		;53cf
L_53D2:
	ld hl,0ffffh		;53d2   ; si no, 0xffff
L_53D5:
	ld a,l			;53d5
	call energia		;53d6   ; energia: Suma A
	ret			;53d9
acelera:		; Sube o baja la velocidad: de tope 4 puntos por paso el primero, 5 el que va detras, 6 el ordenador en las etapas de nivel 1
	ld c,e			;53da
	ex de,hl			;53db
	ld a,c			;53dc
	dec a			;53dd
	dec a			;53de
	cp 002h		;53df   ; corriendo
	jp nc,frena		;53e1   ; frena: Quieto o en el aire
	ld hl,0000eh		;53e4   ; +0x0E hacia donde mira
	add hl,de			;53e7
	ld a,c			;53e8
	add a,a			;53e9   ; por 2
	sub 005h		;53ea
	cp (hl)			;53ec
	jp nz,L_5437		;53ed
	ld a,(0cf17h)		;53f0   ; 0xCF17 cuenta de pasos
	and 002h		;53f3   ; cada dos pasadas
	ret nz			;53f5
	ld l,e			;53f6
	ld h,d			;53f7
	ld c,(hl)			;53f8   ; la palabra a la que apunta
	inc hl			;53f9
	ld b,(hl)			;53fa
	ld hl,(0cd02h)		;53fb   ; 0xCD02 el otro
	ld a,c			;53fe   ; compara dos numeros de 16 bits
	sub (hl)			;53ff
	inc hl			;5400
	ld a,b			;5401
	sbc a,(hl)			;5402
	jp nc,L_5426		;5403   ; quien va detras
	ld bc,0ccddh		;5406   ; 0xCCDD corredor 2
	ld a,e			;5409   ; son la misma ficha?
	cp c			;540a
	jp nz,L_5410		;540b
	ld a,d			;540e
	cp b			;540f
L_5410:
	jp nz,L_5420		;5410
	ld a,(0cf24h)		;5413   ; 0xCF24 nivel del ordenador
	dec a			;5416   ; 1?
	jp nz,L_5420		;5417
	ld hl,00006h		;541a   ; si se cumple, 0x0006
	jp L_5429		;541d
L_5420:
	ld hl,00005h		;5420   ; si no, 0x0005
	jp L_5429		;5423
L_5426:
	ld hl,00004h		;5426
L_5429:
	ld a,l			;5429
	ld hl,00011h		;542a   ; +0x11 velocidad
	add hl,de			;542d
	inc (hl)			;542e   ; uno mas: velocidad
	cp (hl)			;542f
	ret nc			;5430   ; ya va al tope
	ld hl,00011h		;5431   ; +0x11 velocidad
	add hl,de			;5434
	ld (hl),a			;5435   ; a velocidad
	ret			;5436
L_5437:
	ld hl,00011h		;5437   ; mira al otro lado: primero frena
	add hl,de			;543a
	ld a,(hl)			;543b
	or a			;543c   ; 0?
	jp z,media_vuelta		;543d   ; media_vuelta: Parado, se da la vuelta
	ld hl,00011h		;5440   ; +0x11 velocidad
	add hl,de			;5443
	dec (hl)			;5444   ; uno menos: velocidad
	ret			;5445
media_vuelta:		; Parado, se da la vuelta
	ld hl,0000eh		;5446   ; +0x0E hacia donde mira
	add hl,de			;5449
	xor a			;544a   ; 0
	sub (hl)			;544b   ; menos hacia donde mira
	ld hl,0000eh		;544c   ; +0x0E hacia donde mira
	add hl,de			;544f
	ld (hl),a			;5450   ; a hacia donde mira
	ret			;5451
frena:		; Quieto o en el aire: uno menos cada dos pasadas
	ld a,(0cf17h)		;5452   ; 0xCF17 cuenta de pasos
	and 002h		;5455
	ret nz			;5457
	ld hl,00011h		;5458   ; +0x11 velocidad
	add hl,de			;545b
	ld a,(hl)			;545c
	or a			;545d
	ret z			;545e
	ld hl,00011h		;545f   ; +0x11 velocidad
	add hl,de			;5462
	dec (hl)			;5463   ; uno menos: velocidad
	ret			;5464

; ----------------------------------------------------------------------
; DATOS barra_t: Los ocho puntos de una letra de la barra
;   0x5465..0x546d  (8 bytes)
DATA_barra_t:
	defb 000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; 5465  ........

; ----------------------------------------------------------------------
; DATOS dead_t: "DEAD"
;   0x546d..0x5472  (5 bytes)
DATA_dead_t:
	defb 044h,045h,041h,044h,000h	; 546d

; ======================================================================
; CODIGO 0x5472..0x5528  (182 bytes)
; ======================================================================


energia:		; Suma A (con signo) a la energia del corredor DE, de 0 a 31, y repinta su barra; al ordenador no se le quita
	ld (0cf33h),a		;5472   ; 0xCF33 energia
	and 080h		;5475   ; quitar
	jp z,L_5488		;5477
	ld a,(0cf21h)		;547a   ; en la demostracion si
	or a			;547d   ; 0?
	jp nz,L_5488		;547e
	ld hl,0001ch		;5481   ; +0x1C es del ordenador
	add hl,de			;5484
	ld a,(hl)			;5485   ; el ordenador no pierde
	or a			;5486
	ret nz			;5487   ; ni le duele
L_5488:
	ld hl,0001ah		;5488   ; +0x1A energia
	add hl,de			;548b
	ld a,(0cf33h)		;548c   ; 0xCF33 energia
	add a,(hl)			;548f
	ld (0cf33h),a		;5490   ; 0xCF33 energia
	dec a			;5493
	and 080h		;5494   ; el signo
	jp z,L_54E5		;5496
	ld hl,0001ah		;5499   ; +0x1A energia
	add hl,de			;549c
	ld (hl),000h		;549d   ; a cero
	ld hl,0000ah		;549f   ; +0x0A estado
	add hl,de			;54a2
	ld a,(hl)			;54a3
	cp 00bh		;54a4   ; ni golpeado ni tumbado ya
	jp nc,L_54B5		;54a6
	ld hl,0000ah		;54a9   ; +0x0A estado
	add hl,de			;54ac
	ld (hl),00eh		;54ad   ; tumbado
	ld hl,00010h		;54af   ; +0x10 cuenta del estado
	add hl,de			;54b2
	ld (hl),000h		;54b3   ; cuenta del estado = 0x00
L_54B5:
	ld hl,00017h		;54b5   ; +0x17 numero
	add hl,de			;54b8
	ld a,(hl)			;54b9
	inc a			;54ba   ; el que queda en pie
	cpl			;54bb
	ld hl,0cf1eh		;54bc   ; 0xCF1E corredores en pie, un bit cada uno
	and (hl)			;54bf
	ld (0cf1eh),a		;54c0   ; 0xCF1E corredores en pie, un bit cada uno
	or a			;54c3   ; 0?
	jp nz,L_54D0		;54c4
	ld a,003h		;54c7   ; musica 3: fin de la partida
	ld (0cf91h),a		;54c9   ; 0xCF91 musica pedida
	xor a			;54cc
	ld (0cf20h),a		;54cd   ; se para la carrera
L_54D0:
	ld c,041h		;54d0   ; rojo sobre negro: color 4
	push bc			;54d2
	ld hl,00017h		;54d3   ; +0x17 numero
	add hl,de			;54d6
	ld a,(hl)			;54d7
	add a,00bh		;54d8
	ld c,a			;54da
	ld e,00ch		;54db   ; columna 12
	ld hl,0546dh		;54dd   ; dead_t: "DEAD"
	call texto		;54e0   ; DEAD donde estaba la barra
	pop bc			;54e3
	ret			;54e4
L_54E5:
	ld a,(0cf33h)		;54e5   ; 0xCF33 energia
	cp 020h		;54e8   ; tope, 31
	jp c,L_54EF		;54ea
	ld a,01fh		;54ed
L_54EF:
	ld (0cf33h),a		;54ef   ; 0xCF33 energia
	and 007h		;54f2
	ld l,a			;54f4   ; A, a 16 bits
	ld h,000h		;54f5
	ld bc,05465h		;54f7   ; barra_t: Los ocho puntos de una letra de la barra
	add hl,bc			;54fa
	ld c,(hl)			;54fb
	push bc			;54fc
	ld a,(0cf33h)		;54fd   ; 0xCF33 energia
	ld hl,0001ah		;5500   ; +0x1A energia
	add hl,de			;5503
	ld (hl),a			;5504   ; a energia
	rrca			;5505   ; entre 8
	rrca			;5506
	rrca			;5507
	and 01fh		;5508
	ld c,e			;550a
	ld b,d			;550b
	ld e,a			;550c
	ld hl,00017h		;550d   ; +0x17 numero
	add hl,bc			;5510
	ld a,(hl)			;5511
	add a,00bh		;5512
	ld l,a			;5514   ; A, a 16 bits
	ld h,000h		;5515
	add hl,hl			;5517   ; por 256
	add hl,hl			;5518
	add hl,hl			;5519
	add hl,hl			;551a
	add hl,hl			;551b
	add hl,hl			;551c
	add hl,hl			;551d
	add hl,hl			;551e
	ld bc,00060h		;551f
	add hl,bc			;5522
	pop bc			;5523
	call barra		;5524   ; y a pintarla
	ret			;5527

; ----------------------------------------------------------------------
; DATOS barra_color: Los colores de la barra, segun por que cuarta parte vaya
;   0x5528..0x552c  (4 bytes)
DATA_barra_color:
	defb 041h,0a1h,0b1h,0b1h	; 5528

; ======================================================================
; CODIGO 0x552c..0x55bd  (145 bytes)
; ======================================================================


barra:		; Cuatro letras de barra; su color, segun lo que quede
	push de			;552c   ; se guarda el segundo parametro
	ex de,hl			;552d
	pop hl			;552e
	ld a,l			;552f
	ld (0cf34h),a		;5530   ; 0xCF34 letras llenas
	ld h,000h		;5533
	push bc			;5535
	push de			;5536   ; se guarda el segundo parametro
	push hl			;5537
	ld bc,05528h		;5538   ; barra_color: Los colores de la barra, segun por que cuarta parte vaya
	add hl,bc			;553b
	ld c,(hl)			;553c
	ld hl,02000h		;553d
	add hl,de			;5540
	ld de,00020h		;5541   ; 0x0020 bytes
	call llena		;5544   ; los colores de las cuatro letras
	pop hl			;5547
	ld a,l			;5548
	ld (0cf35h),a		;5549   ; 0xCF35 cuantas eran
	pop hl			;554c
L_554D:
	ld a,(0cf34h)		;554d   ; 0xCF34 letras llenas
	dec a			;5550
	ld (0cf34h),a		;5551   ; 0xCF34 letras llenas
	inc a			;5554
	jp z,L_5569		;5555
	ld de,00007h		;5558   ; 0x0007 bytes
	ld c,0ffh		;555b   ; con 0xFF
	push hl			;555d
	call llena		;555e   ; las llenas
	pop hl			;5561
	ld bc,00008h		;5562   ; +0x08 Y
	add hl,bc			;5565
	jp L_554D		;5566
L_5569:
	ld a,(0cf35h)		;5569   ; 0xCF35 cuantas eran
	pop bc			;556c
	cp 004h		;556d   ; es 4?
	ret z			;556f
	ld (0cf35h),a		;5570   ; 0xCF35 cuantas eran
	ld de,00007h		;5573   ; 0x0007 bytes
	push hl			;5576
	call llena		;5577   ; la que esta a medias
	ld a,(0cf35h)		;557a   ; 0xCF35 cuantas eran
	pop hl			;557d
	cp 003h		;557e   ; es 3?
	ret z			;5580
	ld bc,00008h		;5581   ; +0x08 Y
	add hl,bc			;5584
	ld de,00008h		;5585   ; 0x0008 bytes
	ld c,000h		;5588   ; con 0x00
	call llena		;558a   ; y las vacias
	ret			;558d
puntos:		; Suma HL a los puntos del corredor DE y los pinta (el cero de la derecha es fijo)
	ld c,0b1h		;558e   ; gris sobre negro: color 0x0B
	push bc			;5590
	ld (0cf36h),hl		;5591   ; 0xCF36 puntos que suma
	ld hl,00017h		;5594   ; +0x17 numero
	add hl,de			;5597
	ld a,(hl)			;5598
	add a,00bh		;5599
	ld l,a			;559b
	push hl			;559c
	ld hl,00004h		;559d   ; +0x04 puntos
	add hl,de			;55a0
	ld e,(hl)			;55a1   ; la palabra a la que apunta
	inc hl			;55a2
	ld d,(hl)			;55a3
	push hl			;55a4
	ex de,hl			;55a5
	ex de,hl			;55a6
	ld hl,(0cf36h)		;55a7   ; 0xCF36 puntos que suma
	ex de,hl			;55aa
	add hl,de			;55ab
	ex de,hl			;55ac
	pop hl			;55ad
	ld (hl),d			;55ae   ; guarda la palabra
	dec hl			;55af
	ld (hl),e			;55b0
	ld l,e			;55b1
	ld h,d			;55b2
	ld e,005h		;55b3   ; 5 cifras
	ld c,010h		;55b5   ; columna 16
	call numero		;55b7   ; numero: HL en decimal con E cifras, en la columna C, linea y colores en la pil
	pop bc			;55ba   ; quita los parametros de la pila
	pop bc			;55bb
	ret			;55bc

; ----------------------------------------------------------------------
; DATOS estados_t: Lo que hace el corredor en cada estado, del 1 al 0x12
;   0x55bd..0x55e1  (36 bytes)
DATA_estados_t:
	defw 0615ah,060e4h,060e4h,05fd4h,05fb4h,06066h	; 55bd
	defw 06066h,0619ah,0619ah,05ff1h,06320h,0628eh	; 55c9
	defw 06374h,063a0h,05e93h,05ec5h,05efbh,05f29h	; 55d5

; ======================================================================
; CODIGO 0x55e1..0x5e83  (2210 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL CORREDOR =====
; ----------------------------------------------------------------------
mueve_corredor:		; Ejecuta el estado del corredor HL, corre su ventana y lo pinta
	ex de,hl			;55e1
	ex de,hl			;55e2
	ld (0cf38h),hl		;55e3   ; 0xCF38 corredor
	ex de,hl			;55e6
	ld hl,00021h		;55e7   ; +0x21 dibujo puesto
	add hl,de			;55ea
	ld a,(hl)			;55eb   ; la palabra a la que apunta
	inc hl			;55ec
	ld h,(hl)			;55ed
	ld l,a			;55ee
	ld (0cf28h),hl		;55ef   ; 0xCF28 dibujo del corredor
	ld hl,0000eh		;55f2   ; +0x0E hacia donde mira
	add hl,de			;55f5
	ld a,(hl)			;55f6
	ld (0cf18h),a		;55f7   ; 0xCF18 hacia donde mira
	ld hl,00011h		;55fa   ; +0x11 velocidad
	add hl,de			;55fd
	ld a,(hl)			;55fe
	ld (0cf19h),a		;55ff   ; 0xCF19 velocidad
	ld hl,(0cd02h)		;5602   ; 0xCD02 el otro
	push de			;5605   ; se guarda el segundo parametro
	ex de,hl			;5606
	ld hl,00008h		;5607   ; +0x08 Y
	add hl,de			;560a
	ld a,(hl)			;560b
	ld hl,0000ah		;560c   ; +0x0A estado
	add hl,de			;560f
	ld (0cf3bh),a		;5610   ; 0xCF3B Y del otro, guardada
	ld a,(hl)			;5613
	cp 00ah		;5614   ; los estados bajos (agachado, golpeado, tumbado...) miden 16 lineas menos
	jp c,L_5621		;5616
	ld hl,00008h		;5619   ; +0x08 Y
	add hl,de			;561c
	ld a,(hl)			;561d
	add a,010h		;561e
	ld (hl),a			;5620
L_5621:
	xor a			;5621
	ld (0cf1ch),a		;5622   ; 0xCF1C lleva el frasco azul
	ex de,hl			;5625
	ld (0cf3ch),hl		;5626   ; 0xCF3C el otro
	pop de			;5629
	ld hl,00014h		;562a   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;562d
	push de			;562e   ; se guarda el segundo parametro
	ld c,(hl)			;562f
	ld hl,0cf3ah		;5630   ; 0xCF3A poder
	ld (hl),c			;5633
	inc c			;5634   ; c es 0?
	dec c			;5635
	jp z,estado		;5636   ; estado: Salta al estado
	ld hl,00015h		;5639   ; +0x15 lo que le queda al poder
	add hl,de			;563c
	dec (hl)			;563d   ; se va gastando
	jp nz,L_564A		;563e
	ld hl,00014h		;5641   ; +0x14 poder: 1 a salvo, 2 leche, 3 frasco azul
	add hl,de			;5644
	ld (hl),000h		;5645   ; se acabo
	jp estado		;5647   ; estado: Salta al estado
L_564A:
	ld a,c			;564a
	cp 003h		;564b   ; con el frasco azul rompe lo que toca
	jp nz,L_5655		;564d
	ld a,001h		;5650   ; 1 si se cumple
	jp L_5656		;5652
L_5655:
	xor a			;5655   ; 0 si no
L_5656:
	ld (0cf1ch),a		;5656   ; 0xCF1C lleva el frasco azul
	ld a,(0cf17h)		;5659   ; 0xCF17 cuenta de pasos
	and 004h		;565c   ; parpadea
	jp z,estado		;565e   ; estado: Salta al estado
	ld c,000h		;5661
	ld hl,0cf3ah		;5663   ; 0xCF3A poder
	ld (hl),c			;5666
estado:		; Salta al estado; si devuelve otro, vuelve a entrar con el nuevo
	ld hl,estado_vuelta		;5667   ; la vuelta
	push hl			;566a
	ld hl,0000ah		;566b   ; +0x0A estado
	add hl,de			;566e
	ld a,(hl)			;566f
	dec a			;5670
	ld l,a			;5671   ; A, a 16 bits
	ld h,000h		;5672
	add hl,hl			;5674   ; por 2: la tabla es de palabras
	ld bc,055bdh		;5675   ; estados_t: Lo que hace el corredor en cada estado, del 1 al 0x12
	add hl,bc			;5678
	ld c,(hl)			;5679   ; la palabra a la que apunta
	inc hl			;567a
	ld b,(hl)			;567b
	push bc			;567c   ; la rutina del estado
	ld hl,00010h		;567d   ; +0x10 cuenta del estado
	add hl,de			;5680
	ld a,(hl)			;5681
	ret			;5682
estado_vuelta:		; 0: sigue en el; si no, cambia y repite
	or a			;5683   ; 0?
	jp z,L_5699		;5684
	ld hl,(0cf38h)		;5687   ; 0xCF38 corredor
	ex de,hl			;568a
	ld hl,0000ah		;568b   ; +0x0A estado
	add hl,de			;568e
	ld (hl),a			;568f   ; a estado
	ld hl,00010h		;5690   ; +0x10 cuenta del estado
	add hl,de			;5693
	ld (hl),000h		;5694   ; cuenta del estado = 0x00
	jp estado		;5696   ; estado: Salta al estado
L_5699:
	pop de			;5699
	ld hl,00010h		;569a   ; +0x10 cuenta del estado
	add hl,de			;569d   ; la cuenta sube cada paso
	inc (hl)			;569e   ; uno mas: cuenta del estado
	ld hl,0000ah		;569f   ; +0x0A estado
	add hl,de			;56a2
	ld a,(hl)			;56a3
	ld (0cf16h),a		;56a4   ; 0xCF16 estado del corredor
	ld l,e			;56a7
	ld h,d			;56a8
	push de			;56a9   ; se guarda el segundo parametro
	call mueve_ventana		;56aa   ; la ventana
	ld a,001h		;56ad
	ld (0c88dh),a		;56af   ; 0xC88D a cero en cada interrupcion
	ld a,(0cf27h)		;56b2   ; 0xCF27 acaba de apretar el boton 2
	pop bc			;56b5
	or a			;56b6   ; 0?
	jp z,L_56FE		;56b7   ; sin el boton 2 no hay tiro
	ld hl,00018h		;56ba   ; +0x18 pelotas blancas
	add hl,bc			;56bd
	ld a,(hl)			;56be   ; con pelotas blancas y el boton 2, lanza una
	or a			;56bf   ; 0?
	jp z,L_56FE		;56c0   ; sin pelotas tampoco
	ld hl,00019h		;56c3   ; +0x19 tiene una en el aire
	add hl,bc			;56c6
	ld a,(hl)			;56c7
	or a			;56c8   ; 0?
	jp nz,L_56FE		;56c9   ; una cada vez
	ld a,(0cf16h)		;56cc   ; 0xCF16 estado del corredor
	cp 00ah		;56cf   ; agachado
	jp c,L_56DE		;56d1
	ld hl,00008h		;56d4   ; +0x08 Y
	add hl,bc			;56d7
	ld a,(hl)			;56d8
	add a,010h		;56d9
	jp L_56E3		;56db
L_56DE:
	ld hl,00008h		;56de   ; +0x08 Y
	add hl,bc			;56e1
	ld a,(hl)			;56e2
L_56E3:
	ld l,a			;56e3
	push bc			;56e4
	push hl			;56e5
	ld l,c			;56e6
	ld h,b			;56e7
	ld c,(hl)			;56e8   ; la palabra a la que apunta
	inc hl			;56e9
	ld b,(hl)			;56ea
	ld e,002h		;56eb   ; estado 0x02
	ld a,017h		;56ed   ; cosa 0x17
	call 0755bh		;56ef   ; b01 nueva_cosa: Crea la cosa de tipo A en el estado E, en X = BC, con la Y en la pila
	pop bc			;56f2   ; quita los parametros de la pila
	pop bc			;56f3
	ld hl,00018h		;56f4   ; +0x18 pelotas blancas
	add hl,bc			;56f7
	dec (hl)			;56f8   ; una menos
	ld hl,00019h		;56f9   ; +0x19 tiene una en el aire
	add hl,bc			;56fc
	inc (hl)			;56fd   ; uno mas: tiene una en el aire
L_56FE:
	ld l,c			;56fe
	ld h,b			;56ff
	ld a,(0cf3ah)		;5700   ; 0xCF3A poder
	ld e,a			;5703
	call 065d3h		;5704   ; y a pintarlo
	ld hl,(0cf3ch)		;5707   ; 0xCF3C el otro
	ex de,hl			;570a
	ld hl,00008h		;570b   ; +0x08 Y
	add hl,de			;570e
	ld a,(0cf3bh)		;570f   ; 0xCF3B Y del otro, guardada
	ld (hl),a			;5712   ; la altura de verdad del otro, otra vez
	ret			;5713
mueve_ventana:		; Corre la ventana detras del corredor, espera el cuadro y mueve los colores
	ld (0cf3eh),hl		;5714   ; 0xCF3E corredor
	call camara_x		;5717   ; camara_x: Deja al corredor entre los puntos 0x40 y 0x70 de la pantalla
	push af			;571a
	ld hl,(0cf3eh)		;571b   ; 0xCF3E corredor
	ex de,hl			;571e
	ld hl,00002h		;571f   ; +0x02 X de su ventana
	add hl,de			;5722
	ld a,(hl)			;5723   ; la palabra a la que apunta
	inc hl			;5724
	ld h,(hl)			;5725
	ld l,a			;5726
	ld (0cf10h),hl		;5727   ; 0xCF10 X de la ventana
	ld l,e			;572a
	ld h,d			;572b
	call camara_y		;572c   ; camara_y: Lo mismo en vertical
	pop hl			;572f
	ld l,h			;5730
	or l			;5731
	push af			;5732
	ld a,(0cf17h)		;5733   ; 0xCF17 cuenta de pasos
	ld l,a			;5736
	and 001h		;5737
	jp nz,L_5752		;5739
	push hl			;573c
	call espera_2		;573d   ; el ritmo de la carrera sale de aqui
	pop hl			;5740
	ld a,l			;5741
	and 007h		;5742
	jp nz,L_5752		;5744
	ld a,l			;5747
	rrca			;5748   ; entre 8
	rrca			;5749
	rrca			;574a
	and 01fh		;574b
	and 00fh		;574d
	call cicla_colores		;574f   ; los colores y las letras que se mueven
L_5752:
	pop de			;5752
	ld e,d			;5753
	inc e			;5754   ; e es 0?
	dec e			;5755
	ret z			;5756   ; no hay nada que correr
	ld a,(0cf15h)		;5757   ; 0xCF15 a que corredor le toca
	call desplaza		;575a   ; desplaza: Mueve ocho puntos la ventana del corredor A
	ret			;575d
camara_x:		; Deja al corredor entre los puntos 0x40 y 0x70 de la pantalla; devuelve 2 derecha, 1 izquierda
	ex de,hl			;575e
	ld l,e			;575f
	ld h,d			;5760
	ld c,(hl)			;5761   ; la palabra a la que apunta
	inc hl			;5762
	ld b,(hl)			;5763
	ld hl,00002h		;5764   ; +0x02 X de su ventana
	add hl,de			;5767
	ld a,c			;5768   ; resta de 16 bits
	sub (hl)			;5769
	ld c,a			;576a
	inc hl			;576b
	ld a,b			;576c
	sbc a,(hl)			;576d
	ld b,a			;576e
	ld a,c			;576f
	cp 071h		;5770   ; hasta 0x70 no se mueve
	jp c,L_5796		;5772
	ld hl,00016h		;5775   ; +0x16 X en la pantalla
	add hl,de			;5778
	ld (hl),070h		;5779   ; X en la pantalla = 0x70
	cp 078h		;577b   ; menos de 120?
	jp nc,L_5782		;577d   ; se ha pasado del borde
	xor a			;5780   ; devuelve 0
	ret			;5781
L_5782:
	ld hl,00002h		;5782   ; +0x02 X de su ventana
	add hl,de			;5785
	ld e,(hl)			;5786   ; la palabra a la que apunta
	inc hl			;5787
	ld d,(hl)			;5788
	push hl			;5789
	ld hl,00008h		;578a   ; +0x08 Y
	add hl,de			;578d
	ex de,hl			;578e
	pop hl			;578f
	ld (hl),d			;5790   ; la ventana, ocho puntos mas a la derecha
	dec hl			;5791
	ld (hl),e			;5792
	ld a,002h		;5793   ; devuelve 0x2
	ret			;5795
L_5796:
	cp 040h		;5796   ; menos de 64?
	jp nc,L_57BC		;5798
	ld hl,00016h		;579b   ; +0x16 X en la pantalla
	add hl,de			;579e
	ld (hl),040h		;579f   ; X en la pantalla = 0x40
	cp 039h		;57a1   ; menos de 57?
	jp c,L_57A8		;57a3   ; no se ha pasado
	xor a			;57a6   ; devuelve 0
	ret			;57a7
L_57A8:
	ld hl,00002h		;57a8   ; +0x02 X de su ventana
	add hl,de			;57ab
	ld e,(hl)			;57ac   ; la palabra a la que apunta
	inc hl			;57ad
	ld d,(hl)			;57ae
	push hl			;57af
	ld hl,0fff8h		;57b0
	add hl,de			;57b3
	ex de,hl			;57b4
	pop hl			;57b5
	ld (hl),d			;57b6   ; ocho a la izquierda
	dec hl			;57b7
	ld (hl),e			;57b8
	ld a,001h		;57b9   ; devuelve 0x1
	ret			;57bb
L_57BC:
	ld hl,00016h		;57bc   ; +0x16 X en la pantalla
	add hl,de			;57bf
	ld (hl),a			;57c0   ; a X en la pantalla
	xor a			;57c1   ; devuelve 0
	ret			;57c2
columna_nueva:		; Pinta en el bufer la columna que entra, y suelta las cosas del mapa que haya en ella
	ld hl,(0cf10h)		;57c3   ; 0xCF10 X de la ventana
	push af			;57c6
	ld b,004h		;57c7   ; 4 veces entre dos
	ld (0cf48h),hl		;57c9   ; 0xCF48 X
	call 09df6h		;57cc   ; b02 entre_hl: HL dividido por dos, B veces
	ex de,hl			;57cf
	ex de,hl			;57d0
	ld (0cf46h),hl		;57d1   ; 0xCF46 columna
	ex de,hl			;57d4
	pop af			;57d5
	ld hl,(0cf48h)		;57d6   ; 0xCF48 X
	ld c,l			;57d9
	ld b,h			;57da
	or a			;57db   ; 0?
	jp z,L_5806		;57dc
	ld hl,0cb4ch		;57df   ; entra por la derecha
	ld (0cf44h),hl		;57e2   ; 0xCF44 bufer
	ld a,c			;57e5
	and 008h		;57e6
	jp nz,L_57F0		;57e8
	ld a,001h		;57eb   ; 1 si se cumple
	jp L_57F1		;57ed
L_57F0:
	xor a			;57f0   ; 0 si no
L_57F1:
	ld l,a			;57f1
	ld a,l			;57f2
	ld (0cf40h),a		;57f3   ; 0xCF40 mitad de la casilla
	ld a,010h		;57f6
	sub l			;57f8
	ld l,a			;57f9   ; A, a 16 bits
	ld h,000h		;57fa
	add hl,de			;57fc   ; la columna 16, si la ventana esta a medias
	ex de,hl			;57fd
	ex de,hl			;57fe
	ld (0cf46h),hl		;57ff   ; 0xCF46 columna
	ex de,hl			;5802
	jp L_5819		;5803
L_5806:
	ld hl,0cb2dh		;5806   ; por la izquierda
	ld (0cf44h),hl		;5809   ; 0xCF44 bufer
	ld a,c			;580c
	rrca			;580d   ; entre 8
	rrca			;580e
	rrca			;580f
	and 01fh		;5810
	and 001h		;5812
	ld l,a			;5814
	ld a,l			;5815
	ld (0cf40h),a		;5816   ; 0xCF40 mitad de la casilla
L_5819:
	ld a,c			;5819
	and 008h		;581a
	jp nz,L_5824		;581c
	ld l,e			;581f
	ld h,d			;5820
	call 074efh		;5821   ; las cosas de esa columna
L_5824:
	ld e,006h		;5824
	ld hl,0cf43h		;5826   ; 0xCF43 filas que faltan
	ld (hl),e			;5829
	ld hl,(0cd00h)		;582a   ; 0xCD00 el corredor que se mueve
	ld bc,00009h		;582d   ; +0x09 Y de su ventana
	add hl,bc			;5830
	ld a,(hl)			;5831
	push af			;5832
	rrca			;5833   ; entre 16
	rrca			;5834
	rrca			;5835
	rrca			;5836
	and 00fh		;5837
	ld (0cf41h),a		;5839   ; 0xCF41 fila
	pop af			;583c
	and 008h		;583d
	jp nz,L_587C		;583f   ; empieza a media casilla
L_5842:
	ld a,(0cf41h)		;5842   ; 0xCF41 fila
	inc a			;5845
	ld (0cf41h),a		;5846   ; 0xCF41 fila
	dec a			;5849
	ld e,a			;584a
	ld hl,(0cf46h)		;584b   ; 0xCF46 columna
	call dibujo_casilla		;584e   ; que se ve ahi
	add a,a			;5851   ; por 4
	add a,a			;5852
	ld hl,0cf40h		;5853   ; 0xCF40 mitad de la casilla
	ld e,(hl)			;5856
	add a,e			;5857
	ld (0cf42h),a		;5858   ; 0xCF42 letra
	ld hl,(0cf44h)		;585b   ; 0xCF44 bufer
	ld bc,00020h		;585e   ; +0x20 boton 2 del ordenador
	add hl,bc			;5861
	ld (hl),a			;5862   ; a boton 2 del ordenador
	ld a,(0cf43h)		;5863   ; 0xCF43 filas que faltan
	dec a			;5866
	ld (0cf43h),a		;5867   ; 0xCF43 filas que faltan
	or a			;586a
	ret z			;586b   ; seis casillas, doce letras
	ld a,(0cf42h)		;586c   ; 0xCF42 letra
	inc a			;586f
	inc a			;5870
	ld bc,00020h		;5871   ; +0x20 boton 2 del ordenador
	add hl,bc			;5874
	ld (0cf44h),hl		;5875   ; 0xCF44 bufer
	ld (hl),a			;5878   ; a boton 2 del ordenador
	jp L_5842		;5879
L_587C:
	ld a,(0cf41h)		;587c   ; 0xCF41 fila
	inc a			;587f
	ld (0cf41h),a		;5880   ; 0xCF41 fila
	dec a			;5883
	ld e,a			;5884
	ld hl,(0cf46h)		;5885   ; 0xCF46 columna
	call dibujo_casilla		;5888   ; dibujo_casilla: El dibujo que toca
	add a,a			;588b   ; por 4
	add a,a			;588c
	ld hl,(0cf40h)		;588d   ; 0xCF40 mitad de la casilla
	add a,l			;5890
	ld e,a			;5891
	ld a,(0cf43h)		;5892   ; 0xCF43 filas que faltan
	push af			;5895
	cp 006h		;5896   ; es 6?
	jp z,L_58A7		;5898
	ld a,e			;589b
	ld hl,(0cf44h)		;589c   ; 0xCF44 bufer
	ld bc,00020h		;589f   ; +0x20 boton 2 del ordenador
	add hl,bc			;58a2
	ld (0cf44h),hl		;58a3   ; 0xCF44 bufer
	ld (hl),a			;58a6   ; a boton 2 del ordenador
L_58A7:
	ld a,e			;58a7
	inc a			;58a8
	inc a			;58a9
	ld hl,(0cf44h)		;58aa   ; 0xCF44 bufer
	ld bc,00020h		;58ad   ; +0x20 boton 2 del ordenador
	add hl,bc			;58b0
	ld (0cf44h),hl		;58b1   ; 0xCF44 bufer
	ld (hl),a			;58b4   ; a boton 2 del ordenador
	pop de			;58b5
	ld e,d			;58b6
	dec e			;58b7
	ld hl,0cf43h		;58b8   ; 0xCF43 filas que faltan
	ld (hl),e			;58bb
	inc e			;58bc   ; e es 0?
	dec e			;58bd
	jp nz,L_587C		;58be
	ret			;58c1
camara_y:		; Lo mismo en vertical; devuelve 0x20 arriba, 0x40 abajo
	push hl			;58c2
	ld bc,00009h		;58c3   ; +0x09 Y de su ventana
	add hl,bc			;58c6
	ld e,(hl)			;58c7
	pop hl			;58c8
	ld bc,00008h		;58c9   ; +0x08 Y
	add hl,bc			;58cc
	ld a,(hl)			;58cd
	sub e			;58ce
	add a,008h		;58cf
	cp 030h		;58d1   ; menos de 48?
	jp c,L_58F1		;58d3   ; entre 8 lineas por arriba y 40 por abajo
	and 080h		;58d6   ; el signo
	jp z,L_58E3		;58d8
	ld a,0f8h		;58db   ; 0xF8: 0xF8 arriba, 8 abajo
	call fila_nueva		;58dd   ; sube
	ld a,020h		;58e0   ; devuelve 0x20
	ret			;58e2
L_58E3:
	ld a,e			;58e3
	cp 0a0h		;58e4   ; el tope de abajo
	jp nc,L_5911		;58e6
	ld a,008h		;58e9   ; 0x08: 0xF8 arriba, 8 abajo
	call fila_nueva		;58eb   ; baja
	ld a,040h		;58ee   ; devuelve 0x40
	ret			;58f0
L_58F1:
	cp 021h		;58f1   ; menos de 33?
	jp nc,L_5904		;58f3
	ld a,e			;58f6
	cp 001h		;58f7   ; menos de 1?
	jp c,L_5904		;58f9
	ld a,(0cf16h)		;58fc   ; 0xCF16 estado del corredor
	cp 005h		;58ff   ; en el aire
	jp c,L_5909		;5901
L_5904:
	cp 00eh		;5904   ; es 14?
	jp nz,L_5911		;5906
L_5909:
	ld a,0f8h		;5909   ; 0xF8: 0xF8 arriba, 8 abajo
	call fila_nueva		;590b   ; fila_nueva: Pinta en el bufer la fila que entra
	ld a,020h		;590e   ; devuelve 0x20
	ret			;5910
L_5911:
	xor a			;5911   ; devuelve 0
	ret			;5912
fila_nueva:		; Pinta en el bufer la fila que entra
	ld e,a			;5913
	ld hl,(0cd00h)		;5914   ; 0xCD00 el corredor que se mueve
	ld bc,00009h		;5917   ; +0x09 Y de su ventana
	add hl,bc			;591a
	ld a,(hl)			;591b
	add a,e			;591c
	ld (hl),a			;591d   ; la ventana, ocho lineas
	ld (0cf4bh),a		;591e   ; 0xCF4B fila
	ld a,e			;5921
	and 080h		;5922   ; el signo
	jp nz,L_5938		;5924
	ld a,(0cf4bh)		;5927   ; 0xCF4B fila
	add a,050h		;592a
	ld (0cf4bh),a		;592c   ; 0xCF4B fila
	ld hl,0cc8ch		;592f   ; 0xCC8C bufer: la ultima fila
	ld (0cf4ch),hl		;5932   ; 0xCF4C bufer
	jp L_593E		;5935
L_5938:
	ld hl,0cb4ch		;5938   ; 0xCB4C bufer de nombres, menos uno
	ld (0cf4ch),hl		;593b   ; 0xCF4C bufer
L_593E:
	ld a,(0cf4bh)		;593e   ; 0xCF4B fila
	push af			;5941
	and 008h		;5942
	rrca			;5944   ; entre 4
	rrca			;5945
	and 03fh		;5946
	ld c,a			;5948
	ld hl,0cf4ah		;5949   ; 0xCF4A mitad de la casilla
	ld (hl),c			;594c
	pop af			;594d
	rrca			;594e   ; entre 16
	rrca			;594f
	rrca			;5950
	rrca			;5951
	and 00fh		;5952
	ld (0cf4bh),a		;5954   ; 0xCF4B fila
	ld hl,(0cf10h)		;5957   ; 0xCF10 X de la ventana
	ld b,004h		;595a   ; 4 veces entre dos
	push bc			;595c
	call 09df6h		;595d   ; b02 entre_hl: HL dividido por dos, B veces
	ld (0cf4eh),hl		;5960   ; 0xCF4E columna
	ld e,010h		;5963   ; 16 casillas
	ld hl,(0cf10h)		;5965   ; 0xCF10 X de la ventana
	ld a,l			;5968
	and 008h		;5969
	pop bc			;596b
	or a			;596c   ; 0?
	jp nz,L_599C		;596d   ; a media casilla
L_5970:
	ld hl,0cf4ah		;5970   ; 0xCF4A mitad de la casilla
	ld (hl),c			;5973
	push de			;5974   ; se guarda el segundo parametro
	ld a,(0cf4bh)		;5975   ; 0xCF4B fila
	ld e,a			;5978
	ld hl,(0cf4eh)		;5979   ; 0xCF4E columna
	inc hl			;597c
	ld (0cf4eh),hl		;597d   ; 0xCF4E columna
	dec hl			;5980
	call dibujo_casilla		;5981   ; dibujo_casilla: El dibujo que toca
	add a,a			;5984   ; por 4
	add a,a			;5985
	ld hl,0cf4ah		;5986   ; 0xCF4A mitad de la casilla
	ld c,(hl)			;5989
	add a,c			;598a
	ld hl,(0cf4ch)		;598b   ; 0xCF4C bufer
	inc hl			;598e
	ld (hl),a			;598f
	inc a			;5990
	inc hl			;5991
	ld (0cf4ch),hl		;5992   ; 0xCF4C bufer
	ld (hl),a			;5995
	pop de			;5996
	dec e			;5997
	ret z			;5998
	jp L_5970		;5999
L_599C:
	push de			;599c   ; se guarda el segundo parametro
	ld a,(0cf4bh)		;599d   ; 0xCF4B fila
	ld e,a			;59a0
	ld hl,(0cf4eh)		;59a1   ; 0xCF4E columna
	inc hl			;59a4
	ld (0cf4eh),hl		;59a5   ; 0xCF4E columna
	dec hl			;59a8
	call dibujo_casilla		;59a9   ; dibujo_casilla: El dibujo que toca
	add a,a			;59ac   ; por 4
	add a,a			;59ad
	ld hl,(0cf4ah)		;59ae   ; 0xCF4A mitad de la casilla
	add a,l			;59b1
	ld c,a			;59b2
	pop de			;59b3
	ld a,e			;59b4
	cp 010h		;59b5   ; menos de 16?
	jp nc,L_59C6		;59b7
	ld a,c			;59ba
	ld hl,(0cf4ch)		;59bb   ; 0xCF4C bufer
	inc hl			;59be
	ld (0cf4ch),hl		;59bf   ; 0xCF4C bufer
	ld (hl),a			;59c2
	inc e			;59c3   ; e es 0?
	dec e			;59c4
	ret z			;59c5
L_59C6:
	ld a,c			;59c6
	inc a			;59c7
	ld hl,(0cf4ch)		;59c8   ; 0xCF4C bufer
	inc hl			;59cb
	ld (0cf4ch),hl		;59cc   ; 0xCF4C bufer
	ld (hl),a			;59cf
	dec e			;59d0
	jp L_599C		;59d1
patada:		; Lo que tiene delante: rompe bloques, mata bichos y tumba al otro corredor
	push hl			;59d4
	ld hl,(0cf88h)		;59d5   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;59d8
	or 010h		;59d9   ; sonido: patada
	ld l,a			;59db
	ld (0cf88h),hl		;59dc   ; 0xCF88 sonidos pedidos, un bit cada uno
	pop hl			;59df
	push hl			;59e0
	ld bc,00008h		;59e1   ; +0x08 Y
	add hl,bc			;59e4
	ld a,(hl)			;59e5
	add a,018h		;59e6
	ld (0cf50h),a		;59e8   ; 0xCF50 Y del pie
	rrca			;59eb   ; entre 16
	rrca			;59ec
	rrca			;59ed
	rrca			;59ee
	and 00fh		;59ef
	ld (0cf51h),a		;59f1   ; 0xCF51 fila
	ld e,a			;59f4
	pop hl			;59f5
	ld c,(hl)			;59f6   ; la palabra a la que apunta
	inc hl			;59f7
	ld b,(hl)			;59f8
	ld a,(0cf18h)		;59f9   ; 0xCF18 hacia donde mira
	dec a			;59fc   ; 1?
	jp nz,L_5A06		;59fd
	ld hl,00017h		;5a00   ; si se cumple, 0x0017
	jp L_5A09		;5a03
L_5A06:
	ld hl,0fff8h		;5a06   ; si no, 0xfff8
L_5A09:
	add hl,bc			;5a09
	ld (0cf52h),hl		;5a0a   ; 0xCF52 X
	ld b,004h		;5a0d   ; 4 veces entre dos
	call 09df6h		;5a0f   ; b02 entre_hl: HL dividido por dos, B veces
	ld c,002h		;5a12   ; 0x02: 1 cae, 2 roto, 0x81 empujado
	push hl			;5a14
	call 0989dh		;5a15   ; rompe el bloque
	pop hl			;5a18
	or a			;5a19
	ret nz			;5a1a
	ld a,(0cf51h)		;5a1b   ; 0xCF51 fila
	dec a			;5a1e
	ld e,a			;5a1f
	ld c,002h		;5a20   ; 0x02: 1 cae, 2 roto, 0x81 empujado
	call 0989dh		;5a22   ; o el de encima
	or a			;5a25
	ret nz			;5a26
	ld hl,(0cd02h)		;5a27   ; 0xCD02 el otro
	ex de,hl			;5a2a
	ex de,hl			;5a2b
	ld (0cf54h),hl		;5a2c   ; 0xCF54 el otro
	ex de,hl			;5a2f
	ld hl,0000ah		;5a30   ; +0x0A estado
	add hl,de			;5a33
	ld a,(hl)			;5a34
	cp 00bh		;5a35   ; el otro, de pie
	jp nc,L_5A9C		;5a37
	ld hl,00008h		;5a3a   ; +0x08 Y
	add hl,de			;5a3d
	ld a,(0cf50h)		;5a3e   ; 0xCF50 Y del pie
	sub (hl)			;5a41
	cp 019h		;5a42   ; a su altura
	jp nc,L_5A9C		;5a44   ; no esta a su altura
	ex de,hl			;5a47
	ex de,hl			;5a48
	ld hl,(0cf52h)		;5a49   ; 0xCF52 X
	ex de,hl			;5a4c
	ld a,e			;5a4d   ; resta de 16 bits
	sub (hl)			;5a4e
	ld c,a			;5a4f
	inc hl			;5a50
	ld a,d			;5a51
	sbc a,(hl)			;5a52
	ld b,a			;5a53
	ld a,c			;5a54   ; compara BC con 0x0011
	sub 011h		;5a55   ; y a menos de 17 puntos
	ld a,b			;5a57
	sbc a,000h		;5a58
	jp nc,L_5A9C		;5a5a
	ex de,hl			;5a5d
	ld (0cf52h),hl		;5a5e   ; 0xCF52 X
	ld hl,(0cf54h)		;5a61   ; 0xCF54 el otro
	ex de,hl			;5a64
	ld hl,0000ah		;5a65   ; +0x0A estado
	add hl,de			;5a68
	ld (hl),00bh		;5a69   ; golpeado
	ld hl,00010h		;5a6b   ; +0x10 cuenta del estado
	add hl,de			;5a6e
	ld (hl),000h		;5a6f   ; cuenta del estado = 0x00
	ld hl,0000eh		;5a71   ; +0x0E hacia donde mira
	add hl,de			;5a74
	ld a,(0cf18h)		;5a75   ; 0xCF18 hacia donde mira
	ld (hl),a			;5a78
	ld hl,(0cf88h)		;5a79   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,l			;5a7c
	or 001h		;5a7d   ; sonido: golpe
	ld l,a			;5a7f
	ld (0cf88h),hl		;5a80   ; 0xCF88 sonidos pedidos, un bit cada uno
	ld a,(0cf50h)		;5a83   ; 0xCF50 Y del pie
	sub 010h		;5a86
	ld c,a			;5a88
	push bc			;5a89
	ld hl,(0cf52h)		;5a8a   ; 0xCF52 X
	ex de,hl			;5a8d
	ld hl,0fff8h		;5a8e
	add hl,de			;5a91
	ld c,l			;5a92
	ld b,h			;5a93
	ld e,00ch		;5a94   ; estado 0x0C
	ld a,001h		;5a96   ; una cosa que nace ya en el estado 0x0C: la nube del golpe
	call 0755bh		;5a98   ; donde ha dado
	pop bc			;5a9b
L_5A9C:
	ld a,(0cf50h)		;5a9c   ; 0xCF50 Y del pie
	sub 008h		;5a9f
	ld e,a			;5aa1
	push de			;5aa2   ; se guarda el segundo parametro
	ld a,(0cf18h)		;5aa3   ; 0xCF18 hacia donde mira
	dec a			;5aa6   ; 1?
	jp nz,L_5AB0		;5aa7
	ld hl,0fffdh		;5aaa   ; si se cumple, 0xfffd
	jp L_5AB3		;5aad
L_5AB0:
	ld hl,0fff4h		;5ab0   ; si no, 0xfff4
L_5AB3:
	ex de,hl			;5ab3
	ld hl,(0cf52h)		;5ab4   ; 0xCF52 X
	ex de,hl			;5ab7
	add hl,de			;5ab8
	ld a,(0cf15h)		;5ab9   ; 0xCF15 a que corredor le toca
	inc a			;5abc
	ld c,a			;5abd
	pop de			;5abe
	call 07887h		;5abf   ; y a los enemigos
	ret			;5ac2
cabe:		; Mira las dos o tres casillas de delante; 1 si se puede pasar
	ld (0cf56h),hl		;5ac3   ; 0xCF56 X
	ld a,(0cf1ch)		;5ac6   ; 0xCF1C lleva el frasco azul
	or a			;5ac9   ; 0?
	jp z,L_5B0E		;5aca   ; con el frasco azul rompe y pasa
	ld a,e			;5acd
	rrca			;5ace   ; entre 16
	rrca			;5acf
	rrca			;5ad0
	rrca			;5ad1
	and 00fh		;5ad2
	ld (0cf58h),a		;5ad4   ; 0xCF58 fila
	push de			;5ad7   ; se guarda el segundo parametro
	ld e,a			;5ad8
	ld b,004h		;5ad9   ; 4 veces entre dos
	call 09df6h		;5adb   ; b02 entre_hl: HL dividido por dos, B veces
	push hl			;5ade
	call libre_o_rompe		;5adf   ; el pie
	pop hl			;5ae2
	pop de			;5ae3
	or a			;5ae4   ; 0?
	jp z,L_5B0C		;5ae5
	push de			;5ae8   ; se guarda el segundo parametro
	ld a,(0cf58h)		;5ae9   ; 0xCF58 fila
	inc a			;5aec
	ld e,a			;5aed
	push hl			;5aee
	call libre_o_rompe		;5aef   ; la cintura
	pop hl			;5af2
	pop de			;5af3
	or a			;5af4   ; 0?
	jp z,L_5B0C		;5af5
	ld a,e			;5af8
	add a,01fh		;5af9
	rrca			;5afb   ; entre 16
	rrca			;5afc
	rrca			;5afd
	rrca			;5afe
	and 00fh		;5aff
	ld e,a			;5b01
	call libre_o_rompe		;5b02   ; la cabeza
	or a			;5b05   ; 0?
	jp z,L_5B0C		;5b06
	ld a,001h		;5b09   ; devuelve 0x1
	ret			;5b0b
L_5B0C:
	xor a			;5b0c   ; devuelve 0
	ret			;5b0d
L_5B0E:
	ld a,e			;5b0e
	rrca			;5b0f   ; entre 16
	rrca			;5b10
	rrca			;5b11
	rrca			;5b12
	and 00fh		;5b13
	ld (0cf58h),a		;5b15   ; 0xCF58 fila
	push de			;5b18   ; se guarda el segundo parametro
	ld e,a			;5b19
	ld b,004h		;5b1a   ; 4 veces entre dos
	call 09df6h		;5b1c   ; b02 entre_hl: HL dividido por dos, B veces
	push hl			;5b1f
	call libre		;5b20   ; el pie
	pop hl			;5b23
	pop de			;5b24
	or a			;5b25   ; 0?
	jp z,L_5B59		;5b26
	push de			;5b29   ; se guarda el segundo parametro
	ld a,(0cf58h)		;5b2a   ; 0xCF58 fila
	inc a			;5b2d
	ld e,a			;5b2e
	push hl			;5b2f
	call libre		;5b30   ; la cintura
	pop hl			;5b33
	pop de			;5b34
	or a			;5b35   ; 0?
	jp z,L_5B59		;5b36
	ld a,e			;5b39
	add a,01fh		;5b3a
	rrca			;5b3c   ; entre 16
	rrca			;5b3d
	rrca			;5b3e
	rrca			;5b3f
	and 00fh		;5b40
	push de			;5b42   ; se guarda el segundo parametro
	ld e,a			;5b43
	call libre		;5b44   ; la cabeza
	pop de			;5b47
	or a			;5b48   ; 0?
	jp z,L_5B59		;5b49
	ld hl,(0cf56h)		;5b4c   ; 0xCF56 X
	call 09d9ah		;5b4f   ; ni un bloque en marcha
	or a			;5b52   ; 0?
	jp nz,L_5B59		;5b53
	ld a,001h		;5b56   ; devuelve 0x1
	ret			;5b58
L_5B59:
	xor a			;5b59   ; devuelve 0
	ret			;5b5a
cabe_abajo:		; Igual con las dos casillas de debajo o de encima
	ld a,(0cf1ch)		;5b5b   ; 0xCF1C lleva el frasco azul
	or a			;5b5e   ; 0?
	jp z,L_5B8F		;5b5f
	ld a,e			;5b62
	rrca			;5b63   ; entre 16
	rrca			;5b64
	rrca			;5b65
	rrca			;5b66
	and 00fh		;5b67
	ld e,a			;5b69
	push hl			;5b6a
	ld b,004h		;5b6b   ; 4 veces entre dos
	call 09df6h		;5b6d   ; b02 entre_hl: HL dividido por dos, B veces
	push de			;5b70   ; se guarda el segundo parametro
	call libre_o_rompe		;5b71   ; libre_o_rompe: 1 si la casilla esta libre
	pop de			;5b74
	pop hl			;5b75
	or a			;5b76   ; 0?
	jp z,L_5B8D		;5b77
	ld bc,0000fh		;5b7a   ; +0x0F pasos con el brazo o el pie fuera
	add hl,bc			;5b7d
	ld b,004h		;5b7e   ; 4 veces entre dos
	call 09df6h		;5b80   ; b02 entre_hl: HL dividido por dos, B veces
	call libre_o_rompe		;5b83   ; libre_o_rompe: 1 si la casilla esta libre
	or a			;5b86   ; 0?
	jp z,L_5B8D		;5b87
	ld a,001h		;5b8a   ; devuelve 0x1
	ret			;5b8c
L_5B8D:
	xor a			;5b8d   ; devuelve 0
	ret			;5b8e
L_5B8F:
	ld a,e			;5b8f
	rrca			;5b90   ; entre 16
	rrca			;5b91
	rrca			;5b92
	rrca			;5b93
	and 00fh		;5b94
	ld e,a			;5b96
	push hl			;5b97
	ld b,004h		;5b98   ; 4 veces entre dos
	call 09df6h		;5b9a   ; b02 entre_hl: HL dividido por dos, B veces
	push de			;5b9d   ; se guarda el segundo parametro
	call libre		;5b9e   ; libre: 1 si en la casilla
	pop de			;5ba1
	pop hl			;5ba2
	or a			;5ba3   ; 0?
	jp z,L_5BBA		;5ba4
	ld bc,0000fh		;5ba7   ; +0x0F pasos con el brazo o el pie fuera
	add hl,bc			;5baa
	ld b,004h		;5bab   ; 4 veces entre dos
	call 09df6h		;5bad   ; b02 entre_hl: HL dividido por dos, B veces
	call libre		;5bb0   ; libre: 1 si en la casilla
	or a			;5bb3   ; 0?
	jp z,L_5BBA		;5bb4
	ld a,001h		;5bb7   ; devuelve 0x1
	ret			;5bb9
L_5BBA:
	xor a			;5bba   ; devuelve 0
	ret			;5bbb
libre_o_rompe:		; 1 si la casilla esta libre; si es un bloque, lo rompe y da 2
	push hl			;5bbc
	push de			;5bbd   ; se guarda el segundo parametro
	call libre		;5bbe   ; libre: 1 si en la casilla
	pop de			;5bc1
	pop hl			;5bc2
	or a			;5bc3   ; 0?
	jp z,L_5BCA		;5bc4   ; hay algo
	ld a,001h		;5bc7   ; devuelve 0x1
	ret			;5bc9
L_5BCA:
	ld c,002h		;5bca   ; 0x02: 1 cae, 2 roto, 0x81 empujado
	call 0989dh		;5bcc   ; lo rompe
	add a,a			;5bcf   ; por 2
	ret			;5bd0
libre:		; 1 si en la casilla (columna HL, fila E) no hay nada solido
	ld a,e			;5bd1
	cp 007h		;5bd2   ; menos de 7?
	jp c,L_5BEA		;5bd4   ; por encima de la fila 7 no hay mapa: libre
	sub 007h		;5bd7
	ld c,a			;5bd9   ; A, a 16 bits
	ld b,000h		;5bda
	add hl,hl			;5bdc   ; por 8
	add hl,hl			;5bdd
	add hl,hl			;5bde
	add hl,bc			;5bdf
	ld bc,0d0ceh		;5be0   ; 0xD0CE el mapa, por columnas de ocho casillas
	add hl,bc			;5be3
	ld a,(hl)			;5be4
	and 0c0h		;5be5   ; bits 6 y 7: solido
	jp nz,L_5BED		;5be7
L_5BEA:
	ld a,001h		;5bea   ; devuelve 0x1
	ret			;5bec
L_5BED:
	xor a			;5bed   ; devuelve 0
	ret			;5bee
libre_bloque:		; Igual, pero mas alla de la fila 14 no esta libre
	ld a,e			;5bef
	cp 007h		;5bf0   ; menos de 7?
	jp c,L_5C0D		;5bf2
	cp 00fh		;5bf5   ; menos de 15?
	jp nc,L_5C10		;5bf7
	sub 007h		;5bfa
	ld c,a			;5bfc   ; A, a 16 bits
	ld b,000h		;5bfd
	add hl,hl			;5bff   ; por 8
	add hl,hl			;5c00
	add hl,hl			;5c01
	add hl,bc			;5c02
	ld bc,0d0ceh		;5c03   ; 0xD0CE el mapa, por columnas de ocho casillas
	add hl,bc			;5c06
	ld a,(hl)			;5c07
	and 0c0h		;5c08   ; bits 6 y 7: solido
	jp nz,L_5C10		;5c0a
L_5C0D:
	ld a,001h		;5c0d   ; devuelve 0x1
	ret			;5c0f
L_5C10:
	xor a			;5c10   ; devuelve 0
	ret			;5c11
es_bloque:		; La casilla, si es un bloque de los que se rompen y se empujan (bits 7 y 6 = 10)
	ld a,e			;5c12
	sub 007h		;5c13
	cp 008h		;5c15   ; menos de 8?
	jp nc,L_5C30		;5c17
	ld c,a			;5c1a   ; A, a 16 bits
	ld b,000h		;5c1b
	add hl,hl			;5c1d   ; por 8
	add hl,hl			;5c1e
	add hl,hl			;5c1f
	add hl,bc			;5c20
	ld bc,0d0ceh		;5c21   ; 0xD0CE el mapa, por columnas de ocho casillas
	add hl,bc			;5c24
	ld l,(hl)			;5c25
	ld a,l			;5c26
	and 0c0h		;5c27   ; bits 6 y 7: solido
	cp 080h		;5c29   ; es 128?
	jp nz,L_5C30		;5c2b
	ld a,l			;5c2e
	ret			;5c2f
L_5C30:
	xor a			;5c30   ; devuelve 0
	ret			;5c31
casilla:		; La casilla tal cual; fuera del mapa, 1
	ld a,e			;5c32
	sub 007h		;5c33
	cp 008h		;5c35   ; menos de 8?
	jp nc,L_5C47		;5c37
	ld c,a			;5c3a   ; A, a 16 bits
	ld b,000h		;5c3b
	add hl,hl			;5c3d   ; por 8
	add hl,hl			;5c3e
	add hl,hl			;5c3f
	add hl,bc			;5c40
	ld bc,0d0ceh		;5c41   ; 0xD0CE el mapa, por columnas de ocho casillas
	add hl,bc			;5c44
	ld a,(hl)			;5c45
	ret			;5c46
L_5C47:
	ld a,001h		;5c47   ; devuelve 0x1
	ret			;5c49
casilla_cosa:		; La casilla, si es una cosa puesta en el mapa (0x20 mas el tipo)
	ld a,e			;5c4a
	sub 007h		;5c4b
	cp 008h		;5c4d   ; menos de 8?
	jp nc,L_5C68		;5c4f
	ld c,a			;5c52   ; A, a 16 bits
	ld b,000h		;5c53
	add hl,hl			;5c55   ; por 8
	add hl,hl			;5c56
	add hl,hl			;5c57
	add hl,bc			;5c58
	ld bc,0d0ceh		;5c59   ; 0xD0CE el mapa, por columnas de ocho casillas
	add hl,bc			;5c5c
	ld l,(hl)			;5c5d
	ld a,l			;5c5e
	and 0e0h		;5c5f
	cp 020h		;5c61   ; es 32?
	jp nz,L_5C68		;5c63
	ld a,l			;5c66
	ret			;5c67
L_5C68:
	xor a			;5c68   ; devuelve 0
	ret			;5c69
dibujo_fondo:		; El dibujo del fondo en (columna HL, fila E): se repite cada 32 columnas
	ld c,e			;5c6a
	ld b,000h		;5c6b
	ld a,l			;5c6d
	and 01fh		;5c6e
	ld l,a			;5c70   ; A, a 16 bits
	ld h,000h		;5c71
	add hl,hl			;5c73   ; por 16
	add hl,hl			;5c74
	add hl,hl			;5c75
	add hl,hl			;5c76
	add hl,bc			;5c77
	ld bc,0c065h		;5c78   ; 0xC065 el fondo, por columnas de 16 casillas
	add hl,bc			;5c7b
	ld a,(hl)			;5c7c
	ret			;5c7d
dibujo_casilla:		; El dibujo que toca: el del mapa o, si no hay, el del fondo
	ld (0cf59h),hl		;5c7e   ; 0xCF59 columna
	ld a,e			;5c81
	sub 007h		;5c82
	cp 008h		;5c84   ; menos de 8?
	jp nc,L_5CB5		;5c86   ; fuera del mapa, fondo
	ld a,e			;5c89
	sub 007h		;5c8a
	ld c,a			;5c8c   ; A, a 16 bits
	ld b,000h		;5c8d
	add hl,hl			;5c8f   ; por 8
	add hl,hl			;5c90
	add hl,hl			;5c91
	add hl,bc			;5c92
	ld bc,0d0ceh		;5c93   ; 0xD0CE el mapa, por columnas de ocho casillas
	add hl,bc			;5c96
	ld l,(hl)			;5c97
	inc l			;5c98   ; L es 0?
	dec l			;5c99
	jp z,L_5CB5		;5c9a   ; casilla vacia
	ld a,l			;5c9d
	and 020h		;5c9e   ; con cosa dentro
	jp nz,L_5CAC		;5ca0   ; 0x20 a 0x3F: una cosa; se ve el fondo
	ld a,l			;5ca3
	and 03fh		;5ca4
	cp 018h		;5ca6   ; de 0x18 en adelante, 16 mas
	ret c			;5ca8
	add a,010h		;5ca9
	ret			;5cab
L_5CAC:
	ld a,l			;5cac
	and 080h		;5cad   ; el signo
	jp z,L_5CB5		;5caf
	ld a,080h		;5cb2   ; un bloque con algo dentro se ve como los demas
	ret			;5cb4
L_5CB5:
	ld c,e			;5cb5
	ld b,000h		;5cb6
	ld hl,(0cf59h)		;5cb8   ; 0xCF59 columna
	ld a,l			;5cbb
	and 01fh		;5cbc
	ld l,a			;5cbe   ; A, a 16 bits
	ld h,000h		;5cbf
	add hl,hl			;5cc1   ; por 16
	add hl,hl			;5cc2
	add hl,hl			;5cc3
	add hl,hl			;5cc4
	add hl,bc			;5cc5
	ld bc,0c065h		;5cc6   ; 0xC065 el fondo, por columnas de 16 casillas
	add hl,bc			;5cc9
	ld a,(hl)			;5cca
	ret			;5ccb
pon_mapa:		; Casilla (columna HL, fila E) = C
	ld a,e			;5ccc
	ld e,c			;5ccd
	sub 007h		;5cce
	ld c,a			;5cd0   ; A, a 16 bits
	ld b,000h		;5cd1
	add hl,hl			;5cd3   ; por 8
	add hl,hl			;5cd4
	add hl,hl			;5cd5
	add hl,bc			;5cd6
	ld bc,0d0ceh		;5cd7   ; 0xD0CE el mapa, por columnas de ocho casillas
	add hl,bc			;5cda
	ld (hl),e			;5cdb
	ret			;5cdc
mueve_y:		; Sube o baja A puntos al corredor si cabe; 1 si se ha movido
	ld e,a			;5cdd
	ld hl,0cf5bh		;5cde   ; 0xCF5B lo que sube o baja
	ld (hl),e			;5ce1
	ld hl,(0cd00h)		;5ce2   ; 0xCD00 el corredor que se mueve
	ld (0cf5ch),hl		;5ce5   ; 0xCF5C corredor
	push de			;5ce8   ; se guarda el segundo parametro
	push hl			;5ce9
	ld bc,00008h		;5cea   ; +0x08 Y
	add hl,bc			;5ced
	ld a,(hl)			;5cee
	add a,e			;5cef
	ld e,a			;5cf0
	ld a,e			;5cf1
	pop hl			;5cf2
	pop bc			;5cf3
	cp 0d1h		;5cf4   ; el fondo del mundo
	jp c,L_5CFB		;5cf6
	xor a			;5cf9   ; devuelve 0
	ret			;5cfa
L_5CFB:
	ld a,c			;5cfb
	and 080h		;5cfc   ; el signo
	jp z,L_5D0E		;5cfe
	ld a,(hl)			;5d01   ; la palabra a la que apunta
	inc hl			;5d02
	ld h,(hl)			;5d03
	ld l,a			;5d04
	call cabe_abajo		;5d05   ; hacia arriba solo mira la cabeza
	or a			;5d08   ; 0?
	jp nz,L_5D54		;5d09
	xor a			;5d0c   ; devuelve 0
	ret			;5d0d
L_5D0E:
	ld a,e			;5d0e
	add a,01fh		;5d0f
	ld e,a			;5d11
	ld a,(hl)			;5d12   ; la palabra a la que apunta
	inc hl			;5d13
	ld h,(hl)			;5d14
	ld l,a			;5d15
	push de			;5d16   ; se guarda el segundo parametro
	call cabe_abajo		;5d17   ; hacia abajo, los pies
	pop de			;5d1a
	or a			;5d1b   ; 0?
	jp z,L_5D52		;5d1c
	ld a,(0cf16h)		;5d1f   ; 0xCF16 estado del corredor
	cp 00bh		;5d22   ; golpeado
	jp nc,L_5D54		;5d24   ; caido: los hombros del otro no cuentan
	ld a,e			;5d27
	ld hl,(0cd02h)		;5d28   ; 0xCD02 el otro
	ld bc,00008h		;5d2b   ; +0x08 Y
	add hl,bc			;5d2e
	sub (hl)			;5d2f   ; menos Y
	cp 008h		;5d30   ; encima de los hombros del otro tampoco cae
	jp nc,L_5D54		;5d32   ; no esta justo debajo
	ld hl,(0cd02h)		;5d35   ; 0xCD02 el otro
	ld c,(hl)			;5d38   ; la palabra a la que apunta
	inc hl			;5d39
	ld b,(hl)			;5d3a
	ld hl,(0cf5ch)		;5d3b   ; 0xCF5C corredor
	ld a,c			;5d3e   ; resta de 16 bits
	sub (hl)			;5d3f
	ld c,a			;5d40
	inc hl			;5d41
	ld a,b			;5d42
	sbc a,(hl)			;5d43
	ld b,a			;5d44
	ld hl,0000ch		;5d45   ; +0x0C boton 1 apretado
	add hl,bc			;5d48
	ld a,l			;5d49   ; compara HL con 0x0019
	sub 019h		;5d4a
	ld a,h			;5d4c
	sbc a,000h		;5d4d
	jp nc,L_5D54		;5d4f   ; ni en su vertical
L_5D52:
	xor a			;5d52   ; devuelve 0
	ret			;5d53
L_5D54:
	ld hl,(0cf5ch)		;5d54   ; 0xCF5C corredor
	ld bc,00008h		;5d57   ; +0x08 Y
	add hl,bc			;5d5a
	push hl			;5d5b
	ld a,(hl)			;5d5c
	ld hl,(0cf5bh)		;5d5d   ; 0xCF5B lo que sube o baja
	add a,l			;5d60
	pop hl			;5d61
	ld (hl),a			;5d62   ; se mueve
	ld a,001h		;5d63   ; devuelve 0x1
	ret			;5d65
mueve_x:		; Avanza A puntos hacia donde mira, punto a punto hasta que quepa
	ld hl,(0cd00h)		;5d66   ; 0xCD00 el corredor que se mueve
	ld (0cf5eh),hl		;5d69   ; 0xCF5E corredor
	push af			;5d6c
	push hl			;5d6d
	ld bc,00008h		;5d6e   ; +0x08 Y
	add hl,bc			;5d71
	ld a,(hl)			;5d72
	ld (0cf62h),a		;5d73   ; 0xCF62 Y
	pop hl			;5d76
	push hl			;5d77
	ld a,(hl)			;5d78   ; la palabra a la que apunta
	inc hl			;5d79
	ld h,(hl)			;5d7a
	ld l,a			;5d7b
	ld (0cf60h),hl		;5d7c   ; 0xCF60 X de antes
	ld a,(0cf18h)		;5d7f   ; 0xCF18 hacia donde mira
	pop hl			;5d82
	pop bc			;5d83
	ld c,b			;5d84
	dec a			;5d85   ; 1?
	jp nz,L_5DDE		;5d86
	ld e,(hl)			;5d89   ; la palabra a la que apunta
	inc hl			;5d8a
	ld d,(hl)			;5d8b
	push hl			;5d8c
	ld l,c			;5d8d
	ld h,000h		;5d8e
	add hl,de			;5d90
	ex de,hl			;5d91
	pop hl			;5d92
	ld (hl),d			;5d93   ; guarda la palabra
	dec hl			;5d94
	ld (hl),e			;5d95
	ld hl,(0cf12h)		;5d96   ; no pasa de la meta
	ld a,l			;5d99   ; compara dos numeros de 16 bits
	sub e			;5d9a
	ld a,h			;5d9b
	sbc a,d			;5d9c
	jp nc,L_5DAD		;5d9d
	ld hl,(0cf12h)		;5da0   ; 0xCF12 X de la meta
	ex de,hl			;5da3
	ld hl,(0cf5eh)		;5da4   ; 0xCF5E corredor
	ld (hl),e			;5da7   ; guarda la palabra
	inc hl			;5da8
	ld (hl),d			;5da9
	ld a,001h		;5daa   ; devuelve 0x1
	ret			;5dac
L_5DAD:
	push bc			;5dad
	ld a,(0cf62h)		;5dae   ; 0xCF62 Y
	ld e,a			;5db1
	ld hl,(0cf5eh)		;5db2   ; 0xCF5E corredor
	push hl			;5db5
	ld c,(hl)			;5db6   ; la palabra a la que apunta
	inc hl			;5db7
	ld b,(hl)			;5db8
	ld hl,0000fh		;5db9   ; +0x0F pasos con el brazo o el pie fuera
	add hl,bc			;5dbc
	call cabe		;5dbd   ; cabe?
	pop hl			;5dc0
	pop bc			;5dc1
	or a			;5dc2   ; 0?
	jp z,L_5DCE		;5dc3
	ld bc,0001bh		;5dc6   ; +0x1B ha chocado
	add hl,bc			;5dc9
	ld a,001h		;5dca   ; apunta que ha chocado
	ld (hl),a			;5dcc
	ret			;5dcd
L_5DCE:
	ld a,(hl)			;5dce
	add a,0ffh		;5dcf
	ld (hl),a			;5dd1
	inc hl			;5dd2
	ld a,(hl)			;5dd3
	adc a,0ffh		;5dd4
	ld (hl),a			;5dd6
	dec c			;5dd7
	jp z,L_5E2B		;5dd8   ; probados todos: no se mueve
	jp L_5DAD		;5ddb
L_5DDE:
	push hl			;5dde
	ld e,(hl)			;5ddf   ; la palabra a la que apunta
	inc hl			;5de0
	ld d,(hl)			;5de1
	push hl			;5de2
	ld l,c			;5de3
	ld h,000h		;5de4
	ld a,e			;5de6   ; resta de 16 bits
	sub l			;5de7
	ld e,a			;5de8
	ld a,d			;5de9
	sbc a,h			;5dea
	ld d,a			;5deb
	pop hl			;5dec
	ld (hl),d			;5ded   ; guarda la palabra
	dec hl			;5dee
	ld (hl),e			;5def
	pop hl			;5df0
	ld a,e			;5df1   ; compara DE con 0x0040
	sub 040h		;5df2   ; ni de la columna 4
	ld a,d			;5df4
	sbc a,000h		;5df5
	jp nc,L_5E02		;5df7
	ld (hl),040h		;5dfa
	inc hl			;5dfc
	ld (hl),000h		;5dfd
	ld a,001h		;5dff   ; devuelve 0x1
	ret			;5e01
L_5E02:
	push bc			;5e02
	ld a,(0cf62h)		;5e03   ; 0xCF62 Y
	ld e,a			;5e06
	ld hl,(0cf5eh)		;5e07   ; 0xCF5E corredor
	push hl			;5e0a
	ld a,(hl)			;5e0b   ; la palabra a la que apunta
	inc hl			;5e0c
	ld h,(hl)			;5e0d
	ld l,a			;5e0e
	call cabe		;5e0f   ; cabe?
	pop hl			;5e12
	pop bc			;5e13
	or a			;5e14   ; 0?
	jp z,L_5E20		;5e15
	ld bc,0001bh		;5e18   ; +0x1B ha chocado
	add hl,bc			;5e1b
	ld a,001h		;5e1c
	ld (hl),a			;5e1e
	ret			;5e1f
L_5E20:
	ld e,(hl)			;5e20   ; la palabra a la que apunta
	inc hl			;5e21
	ld d,(hl)			;5e22
	inc de			;5e23
	ld (hl),d			;5e24   ; guarda la palabra
	dec hl			;5e25
	ld (hl),e			;5e26
	dec c			;5e27
	jp nz,L_5E02		;5e28
L_5E2B:
	ld hl,(0cf5eh)		;5e2b   ; 0xCF5E corredor
	push hl			;5e2e
	ex de,hl			;5e2f
	ld hl,(0cf60h)		;5e30   ; 0xCF60 X de antes
	ex de,hl			;5e33
	ld (hl),e			;5e34   ; la X de antes
	inc hl			;5e35
	ld (hl),d			;5e36
	pop hl			;5e37
	ld bc,0001bh		;5e38   ; +0x1B ha chocado
	add hl,bc			;5e3b
	xor a			;5e3c
	ld (hl),a			;5e3d   ; a ha chocado
	ret			;5e3e
cae:		; Baja 8 puntos, o lo que quepa; 0 si no puede
	ld a,008h		;5e3f   ; 0x08 puntos, con signo
	push hl			;5e41
	call mueve_y		;5e42   ; ocho lineas
	pop de			;5e45
	or a			;5e46   ; 0?
	jp z,L_5E4D		;5e47
	ld a,001h		;5e4a   ; devuelve 0x1
	ret			;5e4c
L_5E4D:
	ld hl,00008h		;5e4d   ; +0x08 Y
	add hl,de			;5e50
	ld a,(hl)			;5e51
	and 00fh		;5e52
	cp 008h		;5e54   ; menos de 8?
	jp nc,L_5E5B		;5e56   ; no esta encajado en la rejilla
	xor a			;5e59   ; devuelve 0
	ret			;5e5a
L_5E5B:
	ld hl,00008h		;5e5b   ; +0x08 Y
	add hl,de			;5e5e
	ld a,(hl)			;5e5f
	and 0feh		;5e60   ; a linea par
	ld (hl),a			;5e62   ; a Y
	ld a,006h		;5e63   ; 0x06 puntos, con signo
	call mueve_y		;5e65   ; y ajusta de dos en dos: seis
	or a			;5e68   ; 0?
	jp nz,L_5E7E		;5e69
	ld a,004h		;5e6c   ; 0x04 puntos, con signo
	call mueve_y		;5e6e   ; cuatro
	or a			;5e71   ; 0?
	jp nz,L_5E7E		;5e72
	ld a,002h		;5e75   ; 0x02 puntos, con signo
	call mueve_y		;5e77   ; dos
	or a			;5e7a   ; 0?
	jp z,L_5E81		;5e7b
L_5E7E:
	ld a,001h		;5e7e   ; devuelve 0x1
	ret			;5e80
L_5E81:
	xor a			;5e81   ; devuelve 0
	ret			;5e82

; ----------------------------------------------------------------------
; DATOS calienta_t: Los dibujos del que espera la salida
;   0x5e83..0x5e93  (16 bytes)

; ----------------------------------------------------------------------
; ===== LOS ESTADOS =====
; ----------------------------------------------------------------------
DATA_calienta_t:
	defw 0ab00h,0ab80h,0ab00h,0ab80h,0ab00h,0ac00h,0ab00h,0ac00h	; 5e83

; ======================================================================
; CODIGO 0x5e93..0x5f1e  (139 bytes)
; ======================================================================


espera_salida:		; Estado 0x0F: calienta hasta que acaba la musica de la salida
	ld (0cf63h),a		;5e93   ; 0xCF63 cuenta del estado
	ld a,(0cf91h)		;5e96   ; 0xCF91 musica pedida
	or a			;5e99   ; 0?
	jp z,L_5EA2		;5e9a
	cp 007h		;5e9d   ; es 7?
	jp nz,L_5EAA		;5e9f   ; aun suena la salida
L_5EA2:
	ld a,007h		;5ea2   ; musica 7
	ld (0cf91h),a		;5ea4   ; 0xCF91 musica pedida
	ld a,010h		;5ea7   ; devuelve 0x10
	ret			;5ea9
L_5EAA:
	ld a,(0cf63h)		;5eaa   ; 0xCF63 cuenta del estado
	rrca			;5ead   ; entre 8
	rrca			;5eae
	rrca			;5eaf
	and 01fh		;5eb0
	and 007h		;5eb2
	ld l,a			;5eb4   ; A, a 16 bits
	ld h,000h		;5eb5
	add hl,hl			;5eb7   ; por 2: la tabla es de palabras
	ld bc,05e83h		;5eb8   ; calienta_t: Los dibujos del que espera la salida
	add hl,bc			;5ebb
	ld a,(hl)			;5ebc   ; la palabra a la que apunta
	inc hl			;5ebd
	ld h,(hl)			;5ebe
	ld l,a			;5ebf
	ld (0cf28h),hl		;5ec0   ; 0xCF28 dibujo del corredor
	xor a			;5ec3   ; devuelve 0
	ret			;5ec4
salida:		; Estado 0x10: preparado; la primera vez deja la pelota en el campo
	ld a,(0cf91h)		;5ec5   ; 0xCF91 musica pedida
	or a			;5ec8   ; 0?
	jp z,L_5ED1		;5ec9
	cp 008h		;5ecc   ; es 8?
	jp nz,L_5EF3		;5ece   ; ya suena otra: sale
L_5ED1:
	ld a,(0cdf3h)		;5ed1   ; 0xCDF3 la pelota: estado (0 no esta, 1 bota, 2 cae, 3 salta, 4 la lleva un corredor, 5 un enemigo)
	or a			;5ed4   ; 0?
	jp nz,L_5EE6		;5ed5   ; la pelota ya esta
	ld c,0a0h		;5ed8   ; a 160 puntos de alto
	push bc			;5eda
	ld bc,000f0h		;5edb   ; en la X 240
	ld e,001h		;5ede   ; estado 0x01
	ld a,014h		;5ee0   ; cosa 0x14: la pelota
	call 0755bh		;5ee2   ; b01 nueva_cosa: Crea la cosa de tipo A en el estado E, en X = BC, con la Y en la pila
	pop bc			;5ee5
L_5EE6:
	ld a,008h		;5ee6   ; musica 8
	ld (0cf91h),a		;5ee8   ; 0xCF91 musica pedida
	ld a,001h		;5eeb
	ld (0cf20h),a		;5eed   ; ya se corre
	ld a,001h		;5ef0   ; quieto, y a correr
	ret			;5ef2
L_5EF3:
	ld hl,0a680h		;5ef3   ; corre_der_3: El corredor, 16 x 32
	ld (0cf28h),hl		;5ef6   ; 0xCF28 dibujo del corredor
	xor a			;5ef9   ; devuelve 0
	ret			;5efa
pierde:		; Estado 0x11: el que ha perdido
	ex de,hl			;5efb
	push hl			;5efc
	call cae		;5efd   ; cae: Baja 8 puntos, o lo que quepa
	pop hl			;5f00
	or a			;5f01   ; mientras cae
	jp nz,L_5F16		;5f02
	push hl			;5f05
	ld c,(hl)			;5f06   ; la palabra a la que apunta
	inc hl			;5f07
	ld b,(hl)			;5f08
	ld hl,00008h		;5f09   ; +0x08 Y
	add hl,bc			;5f0c
	ld a,l			;5f0d
	and 0f0h		;5f0e
	ld c,a			;5f10
	ld b,h			;5f11
	pop hl			;5f12
	ld (hl),c			;5f13   ; y se cuadra en su casilla
	inc hl			;5f14
	ld (hl),b			;5f15
L_5F16:
	ld hl,0ae00h		;5f16   ; pierde: El corredor, 16 x 32
	ld (0cf28h),hl		;5f19   ; 0xCF28 dibujo del corredor
	xor a			;5f1c   ; devuelve 0
	ret			;5f1d

; ----------------------------------------------------------------------
; DATOS winner_t: "<WINNER   "
;   0x5f1e..0x5f29  (11 bytes)
DATA_winner_t:
	defb 03ch,057h,049h,04eh,04eh,045h,052h,020h,020h,020h,000h	; 5f1e  <WINNER   .

; ======================================================================
; CODIGO 0x5f29..0x5ffe  (213 bytes)
; ======================================================================


gana:		; Estado 0x12: brinca en la meta y parpadea <WINNER
	ld (0cf64h),a		;5f29   ; 0xCF64 cuenta del estado
	ld a,(0cf91h)		;5f2c   ; 0xCF91 musica pedida
	or a			;5f2f   ; 0?
	jp nz,L_5F3B		;5f30
	ld a,002h		;5f33   ; musica 2
	ld (0cf91h),a		;5f35   ; 0xCF91 musica pedida
	ld (0cf1fh),a		;5f38   ; y avisa: ya se puede contar el tiempo que sobra
L_5F3B:
	ld l,e			;5f3b
	ld h,d			;5f3c
	ex de,hl			;5f3d
	ld (0cf65h),hl		;5f3e   ; 0xCF65 corredor
	ex de,hl			;5f41
	ld e,(hl)			;5f42   ; la palabra a la que apunta
	inc hl			;5f43
	ld d,(hl)			;5f44
	push hl			;5f45
	ld a,(0cf64h)		;5f46   ; 0xCF64 cuenta del estado
	and 01fh		;5f49
	cp 010h		;5f4b   ; menos de 16?
	jp nc,L_5F56		;5f4d
	ld hl,0fffeh		;5f50   ; dos a la izquierda
	jp L_5F59		;5f53
L_5F56:
	ld hl,00002h		;5f56   ; dos a la derecha
L_5F59:
	add hl,de			;5f59
	ex de,hl			;5f5a
	pop hl			;5f5b
	ld (hl),d			;5f5c   ; guarda la palabra
	dec hl			;5f5d
	ld (hl),e			;5f5e
	cp 010h		;5f5f   ; menos de 16?
	jp nc,L_5F6A		;5f61
	ld hl,0ad00h		;5f64   ; gana_1: El corredor, 16 x 32
	jp L_5F6D		;5f67
L_5F6A:
	ld hl,0ae80h		;5f6a   ; gana_3: El corredor, 16 x 32
L_5F6D:
	ld (0cf28h),hl		;5f6d   ; 0xCF28 dibujo del corredor
	push af			;5f70
	ld hl,(0cf65h)		;5f71   ; 0xCF65 corredor
	ex de,hl			;5f74
	ld hl,00008h		;5f75   ; +0x08 Y
	add hl,de			;5f78
	push hl			;5f79
	ex de,hl			;5f7a
	ld (0cf65h),hl		;5f7b   ; 0xCF65 corredor
	ex de,hl			;5f7e
	ld d,(hl)			;5f7f
	and 00fh		;5f80
	ld l,a			;5f82   ; A, a 16 bits
	ld h,000h		;5f83
	ld bc,06189h		;5f85   ; salto_t: El salto
	add hl,bc			;5f88
	ld a,(hl)			;5f89   ; sube y baja
	add a,d			;5f8a
	pop hl			;5f8b
	ld (hl),a			;5f8c
	pop af			;5f8d
	and 008h		;5f8e
	jp z,L_5F99		;5f90
	ld hl,00041h		;5f93   ; si se cumple, 0x0041
	jp L_5F9C		;5f96
L_5F99:
	ld hl,000f1h		;5f99   ; si no, 0x00f1
L_5F9C:
	push hl			;5f9c
	ld hl,(0cf65h)		;5f9d   ; 0xCF65 corredor
	ex de,hl			;5fa0
	ld hl,00017h		;5fa1   ; +0x17 numero
	add hl,de			;5fa4
	ld a,(hl)			;5fa5
	add a,00bh		;5fa6
	ld c,a			;5fa8
	ld e,016h		;5fa9   ; columna 22
	ld hl,05f1eh		;5fab   ; winner_t: "<WINNER   "
	call texto		;5fae   ; el letrero, encendido o apagado
	pop bc			;5fb1
	xor a			;5fb2   ; devuelve 0
	ret			;5fb3
en_el_aire:		; Estado 5: cae hasta tocar suelo
	ex de,hl			;5fb4
	call cae		;5fb5   ; cae: Baja 8 puntos, o lo que quepa
	or a			;5fb8   ; 0?
	jp nz,L_5FBF		;5fb9
	ld a,004h		;5fbc   ; 4: se posa
	ret			;5fbe
L_5FBF:
	ld a,(0cf18h)		;5fbf   ; 0xCF18 hacia donde mira
	dec a			;5fc2   ; 1?
	jp nz,L_5FCC		;5fc3
	ld hl,0a580h		;5fc6   ; corre_der_1: El corredor, 16 x 32
	jp L_5FCF		;5fc9
L_5FCC:
	ld hl,0a000h		;5fcc   ; corre_izq_1: El corredor, 16 x 32
L_5FCF:
	ld (0cf28h),hl		;5fcf   ; 0xCF28 dibujo del corredor
	xor a			;5fd2   ; devuelve 0
	ret			;5fd3
se_posa:		; Estado 4: dos pasadas y quieto
	cp 002h		;5fd4   ; menos de 2?
	jp c,L_5FDC		;5fd6
	ld a,001h		;5fd9   ; devuelve 0x1
	ret			;5fdb
L_5FDC:
	ld a,(0cf18h)		;5fdc   ; 0xCF18 hacia donde mira
	dec a			;5fdf   ; 1?
	jp nz,L_5FE9		;5fe0
	ld hl,0a700h		;5fe3   ; quieto_der: El corredor, 16 x 32
	jp L_5FEC		;5fe6
L_5FE9:
	ld hl,0a180h		;5fe9   ; quieto_izq: El corredor, 16 x 32
L_5FEC:
	ld (0cf28h),hl		;5fec   ; 0xCF28 dibujo del corredor
	xor a			;5fef   ; devuelve 0
	ret			;5ff0
agachado:		; Estado 0x0A: mientras el mando este abajo
	ld l,e			;5ff1
	ld h,d			;5ff2
	ld a,(0cf1ah)		;5ff3   ; 0xCF1A estado que pide el mando
	cp 00ah		;5ff6   ; abajo?
	jp z,L_5FFE		;5ff8
	ld a,001h		;5ffb   ; devuelve 0x1
	ret			;5ffd

; ----------------------------------------------------------------------
; DATOS corte_01: Los dos primeros bytes de un `ld a,(0CF19h)`; el tercero es
;   el primero del banco 1
;   0x5ffe..0x6000  (2 bytes)
L_5FFE:
	defb 03ah,019h	; 5ffe

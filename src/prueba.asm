; ==========================================================================
; CHICAGO 30'S - MSX (Topo Soft) - el cargador, la busqueda de RAM
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c350


; ======================================================================
; CODIGO 0xc350..0xc3d2  (130 bytes)
; ======================================================================


busca_la_ram:		; En las paginas 1, 2 y 0, y apunta las ranuras
	di			;c350   ; sin interrupciones mientras: el byte que la prueba va a estropear
	ld a,(08000h)		;c351   ; el byte que la prueba va a estropear
	push af			;c354   ; guarda A y banderas mientras llama a apunta_las_de_antes y prueba_una_pagina
	call apunta_las_de_antes		;c355   ; como estaban las ranuras al empezar
	ld hl,00024h		;c358   ; ENASLT, en la BIOS
	ld (0c3b3h),hl		;c35b   ; lo escribe dentro de la instruccion de 0xC3B2
	ld hl,04000h		;c35e   ; la pagina 1: el BASIC
	call prueba_una_pagina		;c361   ; las dieciseis ranuras, hasta que lo escrito se lee
	ld hl,08000h		;c364   ; la pagina 2
	call prueba_una_pagina		;c367   ; las dieciseis ranuras, hasta que lo escrito se lee
	ld hl,0c3d2h		;c36a   ; la copia de esa misma rutina
	ld de,0afc8h		;c36d   ; en RAM alta, para cuando no haya BIOS
	ld bc,0007ah		;c370   ; 122 bytes
	ldir		;c373   ; copia la copia de esa misma rutina en: en RAM alta
	ld hl,0afc8h		;c375   ; desde aqui se llama a la copia
	ld (0c3b3h),hl		;c378   ; lo escribe dentro de la instruccion de 0xC3B2
	ld hl,00000h		;c37b   ; la pagina 0: la BIOS
	call prueba_una_pagina		;c37e   ; las dieciseis ranuras, hasta que lo escrito se lee
	call apunta_las_de_la_ram		;c381   ; como quedan
	ld a,(0e290h)		;c384   ; deja las ranuras como estaban
	out (0a8h),a		;c387   ; las ranuras de las cuatro paginas
	ld a,(0e291h)		;c389
	ld (0ffffh),a		;c38c
	pop af			;c38f   ; A y banderas otra vez: y el byte, en su sitio
	ld (08000h),a		;c390   ; y el byte, en su sitio
	ei			;c393   ; vuelven las interrupciones, y con ellas la musica
	ret			;c394   ; fin de busca_la_ram
apunta_las_de_antes:		; Como estaban las ranuras al empezar
	ld hl,0e290h		;c395
	jr apunta_las_ranuras		;c398   ; primarias y secundarias
apunta_las_de_la_ram:		; Como quedan
	ld hl,0e292h		;c39a
apunta_las_ranuras:		; Primarias y secundarias
	in a,(0a8h)		;c39d   ; las ranuras de las cuatro paginas
	ld (hl),a			;c39f   ; lo guarda donde apunta HL: las ranuras de las cuatro paginas
	inc hl			;c3a0   ; HL al byte siguiente, que es el que toca
	ld a,(0ffffh)		;c3a1
	cpl			;c3a4   ; se lee del reves
	ld (hl),a			;c3a5   ; lo guarda donde apunta HL: se lee del reves
	ret			;c3a6   ; fin de apunta_las_ranuras
prueba_una_pagina:		; Las dieciseis ranuras, hasta que lo escrito se lee
	ld a,080h		;c3a7   ; ranura con expansor
	ld c,004h		;c3a9
prueba_una_ranura:		; Las cuatro de dentro
	and 083h		;c3ab   ; ranura 0 de dentro
	ld b,004h		;c3ad   ; 4 vueltas
prueba_una_de_dentro:		; Escribe 0x20 y 0xFA, y mira si se quedan
	push af			;c3af   ; guarda A y banderas mientras llama a la BIOS
	push bc			;c3b0   ; guarda BC mientras llama a la BIOS
	push hl			;c3b1   ; guarda HL mientras llama a la BIOS
	call 00024h		;c3b2   ; BIOS ENASLT - Switches to specified slot and page definitively | pone esa ranura; la direccion cambia de la BIOS a la copia
	pop hl			;c3b5   ; HL otra vez: si es ROM, no se queda
	ld (hl),020h		;c3b6   ; si es ROM, no se queda
	ld a,(hl)			;c3b8   ; lee el byte que toca
	cp 020h		;c3b9
	jr nz,no_es_ram		;c3bb   ; no: A la siguiente
	ld (hl),0fah		;c3bd   ; y otro valor, por si acaso
	ld a,(hl)			;c3bf   ; lee el byte que toca
	cp 0fah		;c3c0
	jr z,es_ram		;c3c2   ; si: la deja puesta
no_es_ram:		; A la siguiente
	pop bc			;c3c4   ; BC otra vez: la ranura de dentro siguiente
	pop af			;c3c5   ; A y banderas otra vez: la ranura de dentro siguiente
	add a,004h		;c3c6   ; la ranura de dentro siguiente
	djnz prueba_una_de_dentro		;c3c8   ; repite desde 0xC3AF, 4 vueltas: pone esa ranura
	inc a			;c3ca   ; la ranura primaria siguiente
	dec c			;c3cb
	jr nz,prueba_una_ranura		;c3cc   ; no: las cuatro de dentro
	ret			;c3ce   ; fin de no_es_ram
es_ram:		; La deja puesta
	pop bc			;c3cf   ; saca BC, que se guardo antes de llegar aqui
	pop af			;c3d0   ; saca A y banderas, que se guardo antes de llegar aqui
	ret			;c3d1   ; fin de es_ram

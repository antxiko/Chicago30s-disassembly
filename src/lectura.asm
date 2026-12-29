; ==========================================================================
; CHICAGO 30'S - MSX (Topo Soft) - el cargador, lo que lee la cinta
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x02710


; ======================================================================
; CODIGO 0x2710..0x2812  (258 bytes)
; ======================================================================


lee_los_cinco_bloques:		; La pantalla, la ensenia, los graficos y el programa
	ld sp,04e20h		;2710   ; la pila, en RAM que nadie va a pisar
	ld ix,087f0h		;2713   ; la pantalla de carga y la rutina que la pinta
	ld de,01b98h		;2717   ; 7064 bytes
	ld a,0ffh		;271a
	scf			;271c   ; con acarreo: cargar, y no comprobar
	call lee_un_bloque		;271d   ; la LD-BYTES del Spectrum, con los puertos del MSX
	call 087f0h		;2720   ; se ensenia mientras se lee lo demas
	ld ix,05c5fh		;2723   ; el teatro y el mapa
	ld de,023a1h		;2727   ; 9121 bytes
	ld a,0ffh		;272a
	scf			;272c   ; con acarreo: cargar
	call lee_un_bloque		;272d   ; la LD-BYTES del Spectrum, con los puertos del MSX
	ld ix,08000h		;2730   ; la primera parte del programa
	ld de,02860h		;2734   ; 10336 bytes
	ld a,0ffh		;2737
	scf			;2739   ; con acarreo: cargar
	call lee_un_bloque		;273a   ; la LD-BYTES del Spectrum, con los puertos del MSX
	ld ix,0a860h		;273d   ; la segunda, justo detras
	ld de,02840h		;2741   ; 10304 bytes
	ld a,0ffh		;2744
	scf			;2746   ; con acarreo: cargar
	call lee_un_bloque		;2747   ; la LD-BYTES del Spectrum, con los puertos del MSX
	ld ix,0d0a0h		;274a   ; la tercera, hasta 0xF900
	ld de,02860h		;274e   ; 10336 bytes
	ld a,0ffh		;2751
	scf			;2753   ; con acarreo: cargar
	call lee_un_bloque		;2754   ; la LD-BYTES del Spectrum, con los puertos del MSX
	jp 08000h		;2757   ; nadie ha mirado si las cinco lecturas han ido bien
lee_un_bloque:		; La LD-BYTES del Spectrum, con los puertos del MSX: IX donde y DE cuantos
	ld hl,fin_de_lectura		;275a   ; la rutina: para el motor y pone el borde negro
	push hl			;275d   ; guarda HL: se saca mas adelante, en otra parte
	push af			;275e   ; guarda A y banderas: hace falta para otra cosa (el bit 4, a cero: en marcha el motor)
	ld a,008h		;275f   ; el bit 4, a cero: en marcha el motor
	out (0abh),a		;2761   ; el motor de la cinta y la tecla de mayusculas
	ld a,00eh		;2763   ; por ese registro llega la senial de la cinta
	out (0a0h),a		;2765   ; elige el registro del PSG
	pop af			;2767   ; A y banderas otra vez: asi queda sin Z
	inc d			;2768   ; asi queda sin Z, que quiere decir "falta la marca"
	ex af,af'			;2769   ; guarda A en el otro juego: el color y el bit que se espera
	dec d			;276a
	di			;276b   ; sin interrupciones mientras: el color y el bit que se espera
	ld a,005h		;276c   ; el color y el bit que se espera
	ld c,a			;276e
	cp a			;276f   ; con Z y sin acarreo
busca_el_tono:		; Espera un cambio en la senial
	call mide_un_cambio		;2770   ; cuenta hasta que cambia la senial y mueve el color del borde
	jr nc,busca_el_tono		;2773   ; no: espera un cambio en la senial
	ld hl,00415h		;2775   ; un segundo largo de espera, por si es ruido
busca_el_tono_1:
	djnz busca_el_tono_1		;2778   ; repite desde 0x2778, B vueltas
	dec hl			;277a
	ld a,h			;277b   ; queda algo en HL?
	or l			;277c   ; cero si los dos bytes de HL lo son
	jr nz,busca_el_tono_1		;277d   ; no: atras, a 0x2778
	call mide_dos_cambios		;277f   ; para un bit entero
	jr nc,busca_el_tono		;2782   ; no: espera un cambio en la senial
cuenta_el_tono:		; 256 cambios seguidos
	ld b,09ch		;2784   ; lo que tarda el tono
	call mide_dos_cambios		;2786   ; para un bit entero
	jr nc,busca_el_tono		;2789   ; no: espera un cambio en la senial
	ld a,0c6h		;278b   ; si los cambios van muy seguidos, no es el tono
	cp b			;278d
	jr nc,busca_el_tono		;278e   ; no: espera un cambio en la senial
	inc h			;2790
	jr nz,cuenta_el_tono		;2791   ; no: 256 cambios seguidos
espera_la_sincronia:		; El pulso corto que acaba el tono
	ld b,0c9h		;2793   ; el pulso corto es mucho mas breve
	call mide_un_cambio		;2795   ; cuenta hasta que cambia la senial y mueve el color del borde
	jr nc,busca_el_tono		;2798   ; no: espera un cambio en la senial
	ld a,b			;279a
	cp 0d4h		;279b   ; todavia es el tono
	jr nc,espera_la_sincronia		;279d   ; no: el pulso corto que acaba el tono
	call mide_un_cambio		;279f   ; cuenta hasta que cambia la senial y mueve el color del borde
	ret nc			;27a2   ; sale de espera_la_sincronia si mide_un_cambio vuelve con NC
	ld h,000h		;27a3   ; la suma de comprobacion empieza en cero
	ld b,0b0h		;27a5
	jr cuenta_un_byte_1		;27a7   ; adelante, a 0x27C1: un uno que saldra por arriba al octavo bit
un_byte_leido:		; El primero es la marca y los demas van a la memoria
	ex af,af'			;27a9   ; guarda A en el otro juego: el byte leido, a la memoria
	jr nz,un_byte_leido_1		;27aa   ; no: adelante, a 0x27B1: la marca tiene que ser 255
	ld (ix+000h),l		;27ac   ; el byte leido, a la memoria
	jr un_byte_leido_2		;27af   ; adelante, a 0x27BB: un uno que saldra por arriba al octavo bit
un_byte_leido_1:
	rr c		;27b1
	xor l			;27b3   ; la marca tiene que ser 255
	ret nz			;27b4   ; sale de un_byte_leido si no es cero: la marca tiene que ser 255
	ld a,c			;27b5
	rla			;27b6
	ld c,a			;27b7
	inc de			;27b8   ; DE al byte siguiente, para la proxima
	jr cuenta_un_byte		;27b9   ; uno menos por leer
un_byte_leido_2:
	inc ix		;27bb   ; IX al byte siguiente
cuenta_un_byte:		; Uno menos por leer
	dec de			;27bd
	ex af,af'			;27be   ; guarda A en el otro juego: un uno que saldra por arriba al octavo bit
	ld b,0b2h		;27bf
cuenta_un_byte_1:
	ld l,001h		;27c1   ; un uno que saldra por arriba al octavo bit
un_bit:		; Dos pulsos largos son un 1 y dos cortos un 0
	call mide_dos_cambios		;27c3   ; para un bit entero
	ret nc			;27c6   ; sale de un_bit si mide_dos_cambios vuelve con NC
	ld a,0cbh		;27c7   ; mas largo que esto es un uno
	cp b			;27c9
	rl l		;27ca   ; el bit entra por abajo
	ld b,0b0h		;27cc
	jp nc,un_bit		;27ce   ; no: dos pulsos largos son un 1 y dos cortos un 0
	ld a,h			;27d1
	xor l			;27d2   ; se suma a la comprobacion
	ld h,a			;27d3
	ld a,d			;27d4   ; DE es cero? (se suma a la comprobacion)
	or e			;27d5   ; cero si los dos bytes de DE lo son
	jr nz,un_byte_leido		;27d6   ; no: el primero es la marca y los demas van a la memoria
	ld a,h			;27d8
	cp 001h		;27d9   ; bien leido, si la suma da cero
	ret			;27db   ; sale con las banderas de esa comparacion de un_bit
mide_dos_cambios:		; Para un bit entero
	call mide_un_cambio		;27dc   ; cuenta hasta que cambia la senial y mueve el color del borde
	ret nc			;27df   ; sale de mide_dos_cambios si mide_un_cambio vuelve con NC
mide_un_cambio:		; Cuenta hasta que cambia la senial y mueve el color del borde
	ld a,016h		;27e0   ; una espera fija antes de empezar a contar
mide_un_cambio_1:
	dec a			;27e2
	jr nz,mide_un_cambio_1		;27e3   ; no: atras, a 0x27E2: cuenta una vuelta
	and a			;27e5   ; mira si A es cero
mide_un_cambio_2:
	inc b			;27e6   ; cuenta una vuelta
	nop			;27e7
	ret z			;27e8   ; sale de mide_un_cambio si es cero: cuenta una vuelta
	ld a,000h		;27e9   ; donde el Spectrum lee la fila de la tecla de parar
	in a,(0a2h)		;27eb   ; lo que lee el PSG
	cpl			;27ed
	xor c			;27ee
	and 080h		;27ef
	jp z,mide_un_cambio_2		;27f1   ; no ha cambiado: otra vuelta
	ld a,c			;27f4
	cpl			;27f5   ; el bit que se espera ahora es el contrario
	ld c,a			;27f6
	ld a,r		;27f7   ; el borde, de un color cualquiera: el registro R
	and 00fh		;27f9
	out (099h),a		;27fb   ; al VDP
	ld a,087h		;27fd   ; registro 7, el color del borde
	out (099h),a		;27ff   ; al VDP
	scf			;2801   ; acarreo: mide_un_cambio dice que no
	ret			;2802   ; sale con acarreo de mide_un_cambio
fin_de_lectura:		; Para el motor y pone el borde negro
	ld e,013h		;2803   ; un resto: E no se usa
	ld a,009h		;2805   ; para el motor
	out (0abh),a		;2807   ; el motor de la cinta y la tecla de mayusculas
	ld a,001h		;2809   ; borde negro
	out (099h),a		;280b   ; al VDP
	ld a,087h		;280d   ; registro 7
	out (099h),a		;280f   ; al VDP
	ret			;2811   ; fin de fin_de_lectura

; ==========================================================================
; CHICAGO 30'S - MSX (Topo Soft) - el cargador
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c738


; ======================================================================
; CODIGO 0xc738..0xc752  (26 bytes)
; ======================================================================


carga_y_ejecuta:		; RAM en las cuatro paginas, y a la lectura
	call 0c350h		;c738   ; apunta como estan las ranuras y deja RAM en las tres primeras paginas
	call 0c863h		;c73b   ; RAM donde estaba la BIOS
	call 0c868h		;c73e   ; RAM donde estaba el BASIC
	call 0c86dh		;c741   ; RAM en 0x8000
	ld hl,0c752h		;c744   ; lo que viene detras de este programa
	ld de,02710h		;c747   ; a la pagina 0, donde estorba menos
	ld bc,00102h		;c74a   ; 258 bytes
	ldir		;c74d   ; la lectura, a su sitio
	jp 02710h		;c74f   ; y sigue alli

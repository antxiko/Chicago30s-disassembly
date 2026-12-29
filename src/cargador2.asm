; ==========================================================================
; CHICAGO 30'S - MSX (Topo Soft) - el cargador, las ranuras de la memoria
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c854


; ======================================================================
; CODIGO 0xc854..0xc89a  (70 bytes)
; ======================================================================


ranura_de_antes_en_la_0:		; Como 0xC863, con lo que habia al empezar; nadie la llama
	ld hl,0e291h		;c854   ; las que habia al empezar
	jr mascaras_de_la_0		;c857   ; los dos bits de la pagina 0
ranura_de_antes_en_la_1:		; Lo mismo para la pagina 1; nadie la llama
	ld hl,0e291h		;c859   ; las que habia al empezar
	jr mascaras_de_la_1		;c85c   ; los dos bits de la pagina 1
ranura_de_antes_en_la_2:		; Lo mismo para la pagina 2; nadie la llama
	ld hl,0e291h		;c85e   ; las que habia al empezar
	jr mascaras_de_la_2		;c861   ; los dos bits de la pagina 2
ram_en_la_0:		; La RAM que ha encontrado la prueba, en 0x0000
	ld hl,0e293h		;c863   ; las que ha dejado la prueba
	jr mascaras_de_la_0		;c866   ; los dos bits de la pagina 0
ram_en_la_1:		; En 0x4000
	ld hl,0e293h		;c868   ; las que ha dejado la prueba
	jr mascaras_de_la_1		;c86b   ; los dos bits de la pagina 1
ram_en_la_2:		; En 0x8000
	ld hl,0e293h		;c86d   ; las que ha dejado la prueba
	jr mascaras_de_la_2		;c870   ; los dos bits de la pagina 2
mascaras_de_la_0:		; Los dos bits de la pagina 0
	ld d,003h		;c872   ; los dos bits de esa pagina
	ld e,0fch		;c874   ; y los otros seis
	jr cambia_la_ranura		;c876   ; primero la secundaria y luego la primaria
mascaras_de_la_1:		; Los dos bits de la pagina 1
	ld d,00ch		;c878   ; los dos bits de esa pagina
	ld e,0f3h		;c87a   ; y los otros seis
	jr cambia_la_ranura		;c87c   ; primero la secundaria y luego la primaria
mascaras_de_la_2:		; Los dos bits de la pagina 2
	ld d,030h		;c87e   ; los dos bits de esa pagina
	ld e,0cfh		;c880   ; y los otros seis
cambia_la_ranura:		; Primero la secundaria y luego la primaria
	di			;c882   ; sin interrupciones mientras: la secundaria se lee del reves
	ld a,(hl)			;c883   ; lee las que ha dejado la prueba
	and d			;c884
	ld b,a			;c885
	ld a,(0ffffh)		;c886   ; la secundaria se lee del reves
	cpl			;c889
	and e			;c88a
	or b			;c88b   ; lo de las otras paginas no se toca
	ld (0ffffh),a		;c88c
	dec hl			;c88f   ; delante esta la primaria
	ld a,(hl)			;c890   ; lee las que ha dejado la prueba
	and d			;c891
	ld b,a			;c892
	in a,(0a8h)		;c893   ; las ranuras de las cuatro paginas
	and e			;c895
	or b			;c896
	out (0a8h),a		;c897   ; las ranuras de las cuatro paginas
	ret			;c899   ; fin de cambia_la_ranura

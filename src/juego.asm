; ==========================================================================
; CHICAGO 30'S - MSX (Topo Soft) - el programa
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ======================================================================
; CODIGO 0x8000..0x9cab  (7339 bytes)
; ======================================================================


arranque:		; La musica con la pantalla de carga, el modo de video, el teatro y a la demostracion
	di			;8000   ; sin interrupciones mientras: la toca hasta que se pulse una tecla
	call musica_del_principio		;8001   ; la toca hasta que se pulse una tecla
	di			;8004   ; sin interrupciones mientras: debajo
	ld sp,07fffh		;8005   ; debajo de 0x8000, donde sobran unos bytes detras del mapa
	call pon_la_pantalla		;8008   ; registros, puntos y colores a cero, nombres, y la enciende
	call pinta_el_teatro		;800b   ; telon, escenario y butacas
	call direcciones_de_las_piezas		;800e   ; las 52, de 128 en 128
	xor a			;8011   ; A a cero, para si se juega con palanca
	ld (0a47dh),a		;8012   ; guarda si se juega con palanca
demostracion:		; Una calle al azar que anda sola, con los letreros encima
	ld sp,07fffh		;8015   ; la pila, desde el principio
	ld a,001h		;8018   ; empieza la demostracion
	ld (0a48bh),a		;801a   ; guarda si es la demostracion
	ld a,0ffh		;801d   ; 255 vueltas antes de cambiar de calle
	ld (0a446h),a		;801f   ; guarda lo que le queda a la demostracion
	call al_azar		;8022   ; tres lecturas de R y un byte de la memoria
	and 003h		;8025   ; A: solo los bits de 3
	cp 001h		;8027   ; 1?
	jr z,demuestra_la_segunda		;8029   ; si: prepara la segunda calle
	cp 002h		;802b   ; 2?
	jr z,demuestra_la_tercera		;802d   ; si: prepara la tercera calle
	cp 003h		;802f   ; 3?
	jr z,demuestra_la_cuarta		;8031   ; si: prepara la cuarta calle
	ld hl,07a20h		;8033   ; la primera calle
	ld (0a44ch),hl		;8036   ; guarda por donde va el mapa
	xor a			;8039   ; A a cero, para que calle es
	ld (0a43bh),a		;803a   ; guarda que calle es
	call colores_de_la_calle		;803d   ; tres franjas
demuestra_desde_un_sitio_al_azar:		; Entre 1 y 32 columnas mas alla del principio de la calle
	call al_azar		;8040   ; tres lecturas de R y un byte de la memoria
	and 01fh		;8043   ; A: solo los bits de 0x1F
	ld b,a			;8045   ; de 1 a 32
	inc b			;8046
	ld hl,(0a44ch)		;8047   ; por donde va el mapa
	ld de,00004h		;804a   ; cuatro casillas por columna
demuestra_desde_un_sitio_al_azar_1:
	add hl,de			;804d   ; por donde va el mapa + cuatro casillas por columna
	djnz demuestra_desde_un_sitio_al_azar_1		;804e   ; repite desde 0x804D, B vueltas: por donde va el mapa
	ld (0a44ch),hl		;8050   ; guarda por donde va el mapa
	jr empieza_la_calle		;8053   ; corre las piezas, vacia las fichas y repone las ventanas
demuestra_la_segunda:		; Prepara la segunda calle
	call calle_segunda		;8055   ; prepara la segunda, con coche
	jr demuestra_desde_un_sitio_al_azar		;8058   ; entre 1 y 32 columnas mas alla del principio de la calle
demuestra_la_tercera:		; Prepara la tercera calle
	call calle_tercera		;805a   ; prepara la tercera, con coche
	jr demuestra_desde_un_sitio_al_azar		;805d   ; entre 1 y 32 columnas mas alla del principio de la calle
demuestra_la_cuarta:		; Prepara la cuarta calle
	call calle_cuarta		;805f   ; prepara la cuarta, a pie
	jr demuestra_desde_un_sitio_al_azar		;8062   ; entre 1 y 32 columnas mas alla del principio de la calle
partida_nueva:		; Quita la demostracion y empieza en la primera calle
	xor a			;8064   ; A a cero, para si es la demostracion
	ld (0a48bh),a		;8065   ; guarda si es la demostracion
	ld (0a43bh),a		;8068   ; empieza en la primera calle
	ld a,0c8h		;806b   ; y los letreros, desde el principio
	ld (0a48ch),a		;806d   ; guarda la cuenta de los letreros
	ld hl,07a20h		;8070
	ld (0a44ch),hl		;8073   ; guarda por donde va el mapa
	call colores_de_la_calle		;8076   ; tres franjas
empieza_la_calle:		; Corre las piezas, vacia las fichas y repone las ventanas
	ld hl,00bb8h		;8079   ; la RAM de la pagina 0, donde estaba la BIOS
	ld hl,00bb8h		;807c   ; otra vez lo mismo
	ld (0a444h),hl		;807f   ; guarda donde va la copia siguiente
	call corre_las_piezas		;8082   ; de cada pieza de la calle hace tres copias corridas 2, 4 y 6 puntos
	ld a,00fh		;8085   ; 0x0F, para lo que falta para probar a sacar otro
	ld (0a488h),a		;8087   ; guarda lo que falta para probar a sacar otro
	ld hl,0a516h		;808a   ; la ficha del protagonista
	ld d,h			;808d   ; la ficha del protagonista, byte alto, a D
	ld e,l			;808e   ; la ficha del protagonista, byte bajo, a E
	inc de			;808f   ; DE al byte siguiente, para la proxima
	ld bc,00157h		;8090   ; las fichas de todos y las de las balas
	ld (hl),000h		;8093   ; 0, en la ficha del protagonista
	ldir		;8095   ; copia la ficha del protagonista
	call ventanas_al_azar		;8097   ; cada ventana del mapa sale cerrada, a medio abrir o abierta
	jr pon_al_protagonista		;809a   ; cuatro vidas, de pie y mirando a la derecha
ventanas_al_azar:		; Cada ventana del mapa sale cerrada, a medio abrir o abierta
	ld hl,07a18h		;809c   ; desde dos columnas antes de la primera calle
	ld bc,0052ch		;809f   ; 1324 casillas: las cuatro calles
ventanas_al_azar_1:
	ld a,(hl)			;80a2   ; lee desde dos columnas antes de la primera calle
	and 03fh		;80a3   ; quita las marcas de la partida anterior
	cp 014h		;80a5   ; de la 0x14 a la 0x16 son ventanas
	jr c,ventanas_al_azar_3		;80a7   ; si: adelante, a 0x80B7
	cp 017h		;80a9   ; desde dos columnas antes de la primera calle: 0x17?
	jr nc,ventanas_al_azar_3		;80ab   ; no: adelante, a 0x80B7
	call al_azar		;80ad   ; tres lecturas de R y un byte de la memoria
	and 003h		;80b0   ; cerrada sale el doble de veces que cada una de las otras
	jr z,ventanas_al_azar_2		;80b2   ; si: adelante, a 0x80B5
	dec a			;80b4
ventanas_al_azar_2:
	add a,014h		;80b5   ; A + 0x14
ventanas_al_azar_3:
	ld (hl),a			;80b7   ; lo guarda donde apunta HL
	inc hl			;80b8   ; HL al byte siguiente, para la proxima
	dec bc			;80b9   ; BC, al byte de antes
	ld a,c			;80ba
	and a			;80bb   ; mira si A es cero
	jr nz,ventanas_al_azar_1		;80bc   ; no: atras, a 0x80A2: quita las marcas de la partida anterior
	or b			;80be
	jr nz,ventanas_al_azar_1		;80bf   ; no: atras, a 0x80A2: quita las marcas de la partida anterior
	ret			;80c1   ; fin de ventanas_al_azar
pon_al_protagonista:		; Cuatro vidas, de pie y mirando a la derecha
	ld a,001h		;80c2   ; 1, para que figura es
	ld ix,0a516h		;80c4   ; la ficha del protagonista
	ld (ix+00fh),a		;80c8   ; guarda que figura es
	call sin_coche_enemigo		;80cb   ; Y entre 100 y 195 vueltas hasta el siguiente
	xor a			;80ce   ; A a cero, para la cuenta de deshacer la escena
	ld (0a48dh),a		;80cf   ; guarda la cuenta de deshacer la escena
	ld (ix+01dh),a		;80d2   ; guarda si esta en el muro
	ld (0a448h),a		;80d5   ; guarda hacia donde corre el decorado
	ld (0a480h),a		;80d8   ; guarda si va en su coche
	ld (ix+006h),010h		;80db   ; hacia donde mira: 0x10
	ld (ix+013h),020h		;80df   ; si va corrido un punto: 0x20
	ld a,004h		;80e3   ; 4, para los puntos que lleva corridos la casilla
	ld (0a449h),a		;80e5   ; guarda los puntos que lleva corridos la casilla
	ld (0a364h),a		;80e8   ; guarda las vidas
	ld hl,0a451h		;80eb   ; los dibujos andando a la derecha
	ld (0a479h),hl		;80ee   ; guarda por donde va la animacion a la derecha
	ld hl,0a45bh		;80f1   ; los dibujos andando a la izquierda
	ld (0a47bh),hl		;80f4   ; guarda por donde va la animacion a la izquierda
	call pinta_al_publico		;80f7   ; cada vida es un espectador en su butaca
una_vuelta:		; La vuelta entera: mando, decorado, enemigos, dibujar y a la pantalla
	call mira_si_es_el_principio		;80fa   ; al principio de cada calle no se deja andar a la izquierda
	call mueve_al_protagonista		;80fd   ; teclas, saltos, disparos y postura
	call mira_si_acaba_la_calle		;8100   ; compara la posicion con la salida de cada calle
	call pinta_el_decorado		;8103   ; corre el mapa y elige las piezas en su sitio o corridas
	ld hl,0bc34h		;8106   ; dieciseis lineas de 32 puntos
	call mueve_el_suelo		;8109   ; el adoquinado, que corre el doble que las casas, y lo llena
	call saca_enemigos		;810c   ; cada cinco vueltas prueba a poner uno
	call mueve_a_los_enemigos		;810f   ; las seis fichas
	ld a,(0a48bh)		;8112   ; si es la demostracion
	and a			;8115   ; es cero? (si es la demostracion)
	jr nz,una_vuelta_1		;8116   ; no: adelante, a 0x811B: enemigos y balas que han salido de la escena
	call choques		;8118   ; en la demostracion no se llega aqui: nadie choca
una_vuelta_1:
	call quita_los_que_se_van		;811b   ; enemigos y balas que han salido de la escena
	call pinta_a_todos		;811e   ; primero los asomados, luego los demas, el protagonista y las balas
	call suena_el_disparo		;8121   ; durante siete vueltas repite los mismos registros
	call cierra_la_escena		;8124   ; al morir o acabar
	call letreros		;8127   ; solo en la demostracion
	call a_la_pantalla		;812a   ; la copia, a la VRAM
	ld a,(0a48bh)		;812d   ; si es la demostracion
	and a			;8130   ; es cero? (si es la demostracion)
	jr z,una_vuelta		;8131   ; si: la vuelta entera
	ld a,(0a446h)		;8133   ; lo que le queda a la demostracion
	dec a			;8136   ; lo que le queda a la demostracion - 1
	ld (0a446h),a		;8137   ; guarda lo que le queda a la demostracion
	jr nz,una_vuelta		;813a   ; no: la vuelta entera
	jp demostracion		;813c   ; una calle al azar que anda sola, con los letreros encima
mira_si_acaba_la_calle:		; Compara la posicion con la salida de cada calle
	ld a,(0a366h)		;813f   ; que calle ha acabado
	and a			;8142   ; ya se ha dado por acabada: se esta deshaciendo la escena
	ret nz			;8143   ; sale de mira_si_acaba_la_calle si no es cero: ya se ha dado por acabada
	ld hl,(0a44ch)		;8144   ; por donde va el mapa
	ld de,0001ch		;8147   ; el borde derecho de la escena: siete columnas mas alla
	add hl,de			;814a   ; por donde va el mapa + el borde derecho de la escena
	ld a,(0a43bh)		;814b   ; que calle es
	and a			;814e   ; es cero? (que calle es)
	jr z,mira_la_salida_de_la_primera		;814f   ; si: el borde derecho en 0x7B10
	cp 002h		;8151   ; 2?
	jp z,mira_la_salida_de_la_tercera		;8153   ; si: el borde derecho en 0x7E14
	jr c,mira_la_salida_de_la_segunda		;8156   ; si: el borde derecho en 0x7C7C
	ld a,h			;8158   ; por donde va el mapa, byte alto, a A
	cp 07fh		;8159   ; por donde va el mapa, byte alto: 0x7F?
	ret nz			;815b   ; sale de mira_si_acaba_la_calle si no es igual
	ld a,l			;815c   ; por donde va el mapa, byte bajo, a A
	cp 044h		;815d   ; por donde va el mapa, byte bajo: 0x44?
	ret nz			;815f   ; el borde derecho, en 0x7F44: se acabo la cuarta calle
	ld a,004h		;8160
	jr calle_acabada		;8162   ; suena, una vida mas si no hay cuatro, y a cerrar la escena
calle_primera:		; La misma preparacion para la primera; nadie salta aqui
	xor a			;8164   ; A a cero, para que calle es
	ld (0a43bh),a		;8165   ; guarda que calle es
	call corre_las_piezas		;8168   ; de cada pieza de la calle hace tres copias corridas 2, 4 y 6 puntos
	call ventanas_al_azar		;816b   ; cada ventana del mapa sale cerrada, a medio abrir o abierta
	ld hl,07a20h		;816e
	xor a			;8171   ; A a cero, y sin acarreo
	jr deja_puesta_la_calle		;8172   ; posicion, coche, colores y espectadores
mira_la_salida_de_la_primera:		; El borde derecho en 0x7B10
	ld a,h			;8174   ; por donde va el mapa, byte alto, a A
	cp 07bh		;8175   ; por donde va el mapa, byte alto: 0x7B?
	ret nz			;8177   ; sale de mira_la_salida_de_la_primera si no es igual
	ld a,l			;8178   ; por donde va el mapa, byte bajo, a A
	cp 010h		;8179   ; por donde va el mapa, byte bajo: 0x10?
	ret nz			;817b   ; sale de mira_la_salida_de_la_primera si no es igual
	ld a,001h		;817c   ; 1, para que calle ha acabado
calle_acabada:		; Suena, una vida mas si no hay cuatro, y a cerrar la escena
	ld (0a366h),a		;817e   ; guarda que calle ha acabado
	ld a,009h		;8181   ; 9, para la cuenta de deshacer la escena
	ld (0a48dh),a		;8183   ; guarda la cuenta de deshacer la escena
	ld (0a365h),a		;8186   ; guarda si ha acabado la calle
	ld hl,0a533h		;8189   ; si esta en el muro
	ld (hl),000h		;818c   ; 0, en si esta en el muro
	ld a,(0a364h)		;818e   ; las vidas
	cp 004h		;8191   ; cuatro como mucho: las butacas que hay
	ret nc			;8193   ; sale de calle_acabada si es mayor o igual (cuatro como mucho: las butacas que hay)
	inc a			;8194   ; las vidas + 1
	ld (0a364h),a		;8195   ; guarda las vidas
	ret			;8198   ; fin de calle_acabada
calle_segunda:		; Prepara la segunda, con coche
	ld a,001h		;8199   ; 1, para que calle es
	ld (0a43bh),a		;819b   ; guarda que calle es
	call corre_las_piezas		;819e   ; de cada pieza de la calle hace tres copias corridas 2, 4 y 6 puntos
	ld hl,07b20h		;81a1
	ld a,001h		;81a4   ; en esta calle va en coche
deja_puesta_la_calle:		; Posicion, coche, colores y espectadores
	ld (0a44ch),hl		;81a6   ; guarda por donde va el mapa
	ld (0a480h),a		;81a9   ; guarda si va en su coche
	ld hl,001aeh		;81ac   ; 430 vueltas: unos 38 segundos
	ld (0a481h),hl		;81af   ; guarda lo que le queda al coche
	call colores_de_la_calle		;81b2   ; tres franjas
	xor a			;81b5   ; A a cero, para que calle ha acabado
	ld (0a366h),a		;81b6   ; guarda que calle ha acabado
	call sin_coche_enemigo		;81b9   ; Y entre 100 y 195 vueltas hasta el siguiente
	call pinta_al_publico		;81bc   ; cada vida es un espectador en su butaca
	ret			;81bf   ; fin de deja_puesta_la_calle
mira_la_salida_de_la_segunda:		; El borde derecho en 0x7C7C
	ld a,h			;81c0   ; por donde va el mapa, byte alto, a A
	cp 07ch		;81c1   ; por donde va el mapa, byte alto: 0x7C?
	ret nz			;81c3   ; sale de mira_la_salida_de_la_segunda si no es igual
	ld a,l			;81c4   ; por donde va el mapa, byte bajo, a A
	cp 07ch		;81c5   ; por donde va el mapa, byte bajo: 0x7C?
	ret nz			;81c7   ; sale de mira_la_salida_de_la_segunda si no es igual
	ld a,002h		;81c8
	jr calle_acabada		;81ca   ; suena, una vida mas si no hay cuatro, y a cerrar la escena
calle_tercera:		; Prepara la tercera, con coche
	ld a,002h		;81cc   ; 2, para que calle es
	ld (0a43bh),a		;81ce   ; guarda que calle es
	call corre_las_piezas		;81d1   ; de cada pieza de la calle hace tres copias corridas 2, 4 y 6 puntos
	ld hl,07c88h		;81d4
	ld a,001h		;81d7
	jr deja_puesta_la_calle		;81d9   ; en esta calle va en coche
mira_la_salida_de_la_tercera:		; El borde derecho en 0x7E14
	ld a,h			;81db   ; por donde va el mapa, byte alto, a A
	cp 07eh		;81dc   ; por donde va el mapa, byte alto: 0x7E?
	ret nz			;81de   ; sale de mira_la_salida_de_la_tercera si no es igual
	ld a,l			;81df   ; por donde va el mapa, byte bajo, a A
	cp 014h		;81e0   ; por donde va el mapa, byte bajo: 0x14?
	ret nz			;81e2   ; sale de mira_la_salida_de_la_tercera si no es igual
	ld a,003h		;81e3
	jr calle_acabada		;81e5   ; suena, una vida mas si no hay cuatro, y a cerrar la escena
calle_cuarta:		; Prepara la cuarta, a pie
	ld a,003h		;81e7   ; 3, para que calle es
	ld (0a43bh),a		;81e9   ; guarda que calle es
	call corre_las_piezas		;81ec   ; de cada pieza de la calle hace tres copias corridas 2, 4 y 6 puntos
	ld hl,07e28h		;81ef
	xor a			;81f2   ; en esta calle va a pie
	jr deja_puesta_la_calle		;81f3   ; posicion, coche, colores y espectadores
resto_del_spectrum:		; Lee los colores en 0x5800, donde los tiene el Spectrum; nadie lo llama y esta cortado
	ld hl,05800h		;81f5   ; donde el Spectrum tiene los colores de la pantalla
	ld e,008h		;81f8   ; ocho vueltas: hasta apagarse
	dec e			;81fa   ; ocho vueltas: hasta apagarse - 1
	ret z			;81fb   ; sale de resto_del_spectrum si es cero: ocho vueltas: hasta apagarse
	ld b,0ffh		;81fc   ; 767 casillas
	ld c,003h		;81fe
	ld a,(hl)			;8200   ; lee donde el Spectrum tiene los colores de la pantalla
	ld d,a			;8201   ; el papel de esa casilla
	and 038h		;8202   ; donde el Spectrum tiene los colores de la pantalla: solo los bits de 0x38
	ret z			;8204   ; sale de resto_del_spectrum si es cero: el papel de esa casilla
mira_si_es_el_principio:		; Al principio de cada calle no se deja andar a la izquierda
	xor a			;8205   ; A a cero, para si esta al principio de la calle
	ld (0a367h),a		;8206   ; guarda si esta al principio de la calle
	ld hl,(0a44ch)		;8209   ; por donde va el mapa
	ld a,(0a43bh)		;820c   ; que calle es
	and a			;820f   ; es cero? (que calle es)
	jr z,principio_de_la_primera		;8210   ; si: 0x7A20
	cp 002h		;8212   ; 2?
	jr z,principio_de_la_tercera		;8214   ; si: 0x7C88
	jr c,principio_de_la_segunda		;8216   ; si: 0x7B20
	ld a,h			;8218   ; por donde va el mapa, byte alto, a A
	cp 07eh		;8219   ; por donde va el mapa, byte alto: 0x7E?
	ret nz			;821b   ; sale de mira_si_es_el_principio si no es igual
	ld a,l			;821c   ; por donde va el mapa, byte bajo, a A
	cp 028h		;821d   ; por donde va el mapa, byte bajo: 0x28?
	ret nz			;821f   ; sale de mira_si_es_el_principio si no es igual
es_el_principio:		; Lo apunta
	ld a,001h		;8220   ; 1, para si esta al principio de la calle
	ld (0a367h),a		;8222   ; guarda si esta al principio de la calle
	ret			;8225   ; fin de es_el_principio
principio_de_la_tercera:		; 0x7C88
	ld a,h			;8226   ; por donde va el mapa, byte alto, a A
	cp 07ch		;8227   ; por donde va el mapa, byte alto: 0x7C?
	ret nz			;8229   ; sale de principio_de_la_tercera si no es igual
	ld a,l			;822a   ; por donde va el mapa, byte bajo, a A
	cp 088h		;822b   ; por donde va el mapa, byte bajo: 0x88?
	ret nz			;822d   ; sale de principio_de_la_tercera si no es igual
	jr es_el_principio		;822e   ; lo apunta
principio_de_la_segunda:		; 0x7B20
	ld a,h			;8230   ; por donde va el mapa, byte alto, a A
	cp 07bh		;8231   ; por donde va el mapa, byte alto: 0x7B?
	ret nz			;8233   ; sale de principio_de_la_segunda si no es igual
	ld a,l			;8234   ; por donde va el mapa, byte bajo, a A
	cp 020h		;8235   ; por donde va el mapa, byte bajo: 0x20?
	ret nz			;8237   ; sale de principio_de_la_segunda si no es igual
	jr es_el_principio		;8238   ; lo apunta
principio_de_la_primera:		; 0x7A20
	ld a,h			;823a   ; por donde va el mapa, byte alto, a A
	cp 07ah		;823b   ; por donde va el mapa, byte alto: 0x7A?
	ret nz			;823d   ; sale de principio_de_la_primera si no es igual
	ld a,l			;823e   ; por donde va el mapa, byte bajo, a A
	cp 020h		;823f   ; por donde va el mapa, byte bajo: 0x20?
	ret nz			;8241   ; sale de principio_de_la_primera si no es igual
	jr es_el_principio		;8242   ; lo apunta
corre_las_piezas:		; De cada pieza de la calle hace tres copias corridas 2, 4 y 6 puntos
	ld a,(0a43bh)		;8244   ; que calle es
	and a			;8247   ; es cero? (que calle es)
	jr nz,corre_las_piezas_1		;8248   ; de la quinta y la sexta solo queda la lista
	ld hl,0a48eh		;824a   ; las 22 que se corren
	jp veintidos_piezas		;824d   ; las de la lista de la calle
corre_las_piezas_1:
	cp 002h		;8250   ; 2?
	jr z,corre_las_piezas_3		;8252   ; si: adelante, a 0x8266: las 22 que se corren
	jr c,corre_las_piezas_2		;8254   ; si: adelante, a 0x8261: las 22 que se corren
	cp 004h		;8256   ; 4?
	jr z,corre_las_piezas_5		;8258   ; si: adelante, a 0x8270: dos listas de dos bytes
	jr c,corre_las_piezas_4		;825a   ; si: adelante, a 0x826B: las 22 que se corren
	ld hl,0a4e8h		;825c
	jr veintidos_piezas		;825f   ; las de la lista de la calle
corre_las_piezas_2:
	ld hl,0a4a4h		;8261   ; las 22 que se corren
	jr veintidos_piezas		;8264   ; las de la lista de la calle
corre_las_piezas_3:
	ld hl,0a4bah		;8266   ; las 22 que se corren
	jr veintidos_piezas		;8269   ; las de la lista de la calle
corre_las_piezas_4:
	ld hl,0a4d0h		;826b   ; las 22 que se corren
	jr veintidos_piezas		;826e   ; las de la lista de la calle
corre_las_piezas_5:
	ld hl,0a4e6h		;8270   ; dos listas de dos bytes, para una quinta y una sexta calle
	jr veintidos_piezas		;8273   ; las de la lista de la calle
veintidos_piezas:		; Las de la lista de la calle
	ld a,015h		;8275   ; 22 piezas, contando la cero
	ld (0a440h),a		;8277   ; guarda otra cuenta de paso
	ld de,00bb8h		;827a
	ld (0a444h),de		;827d   ; guarda donde va la copia siguiente
	ld (0a43eh),hl		;8281   ; guarda una cuenta de paso
una_pieza:		; Apunta donde van a estar sus copias y la pone con un byte de mas a cada linea
	ld hl,(0a43eh)		;8284   ; una cuenta de paso
	ld a,(hl)			;8287   ; lee una cuenta de paso
	dec a			;8288   ; una cuenta de paso - 1
	inc hl			;8289   ; HL al byte siguiente de una cuenta de paso
	ld (0a43eh),hl		;828a   ; guarda una cuenta de paso
	ld de,0a3d1h		;828d   ; dos bytes por direccion
	ld l,a			;8290   ; una cuenta de paso, a L
	ld h,000h		;8291   ; H a cero, para multiplicar solo L
	add hl,hl			;8293   ; x 2: dos bytes por direccion
	ld b,h			;8294   ; H a cero, para multiplicar solo L, a B
	ld c,l			;8295   ; una cuenta de paso, a C
	add hl,de			;8296   ; HL + donde esta cada pieza corrida
	ld de,(0a444h)		;8297   ; donde va la copia siguiente
	ld (hl),e			;829b   ; guarda donde va la copia siguiente, byte bajo en donde esta cada pieza corrida
	inc hl			;829c   ; HL al byte siguiente, que es el que toca
	ld (hl),d			;829d   ; guarda donde va la copia siguiente, byte alto en donde esta cada pieza corrida
	ld hl,0a369h		;829e   ; donde esta cada pieza
	add hl,bc			;82a1   ; donde esta cada pieza + BC
	ld c,(hl)			;82a2   ; C, byte bajo de donde esta cada pieza
	inc hl			;82a3   ; HL al byte siguiente de donde esta cada pieza
	ld b,(hl)			;82a4   ; B, byte alto de donde esta cada pieza
	ld h,b			;82a5   ; donde esta cada pieza, a H
	ld l,c			;82a6   ; donde esta cada pieza, a L
	ld (0a442h),de		;82a7   ; 32 lineas
	ld a,020h		;82ab
una_pieza_1:
	ex de,hl			;82ad   ; HL pasa a DE, y al reves
	ld (hl),000h		;82ae   ; el quinto byte, negro, para lo que se salga
	inc hl			;82b0   ; HL al byte siguiente, para la proxima
	ex de,hl			;82b1   ; HL pasa a DE: el quinto byte, negro, para lo que se salga
	ldi		;82b2   ; copia un byte a donde va la copia siguiente
	ldi		;82b4   ; copia un byte a donde va la copia siguiente
	ldi		;82b6   ; copia un byte a donde va la copia siguiente
	ldi		;82b8   ; copia un byte a donde va la copia siguiente
	dec a			;82ba
	jr nz,una_pieza_1		;82bb   ; no: atras, a 0x82AD: el quinto byte, negro, para lo que se salga
	call corre_dos_puntos		;82bd   ; dos veces
	call copia_la_pieza_corrida		;82c0   ; otra copia detras, para correrla dos puntos mas
	call corre_dos_puntos		;82c3   ; dos veces
	call copia_la_pieza_corrida		;82c6   ; otra copia detras, para correrla dos puntos mas
	call corre_dos_puntos		;82c9   ; dos veces
	ld hl,(0a442h)		;82cc   ; donde va la copia
	ld de,000a0h		;82cf   ; 160 bytes: una copia de 32 lineas de cinco bytes
	add hl,de			;82d2   ; donde va la copia + 160 bytes
	ld (0a444h),hl		;82d3   ; guarda donde va la copia siguiente
	ld a,(0a440h)		;82d6   ; otra cuenta de paso
	and a			;82d9   ; es cero? (otra cuenta de paso)
	ret z			;82da   ; sale de una_pieza si es cero: otra cuenta de paso
	dec a			;82db
	ld (0a440h),a		;82dc   ; guarda otra cuenta de paso
	jp una_pieza		;82df   ; apunta donde van a estar sus copias y la pone con un byte de mas a cada linea
copia_la_pieza_corrida:		; Otra copia detras, para correrla dos puntos mas
	ld hl,(0a442h)		;82e2   ; donde va la copia
	ld d,h			;82e5   ; donde va la copia, byte alto, a D
	ld e,l			;82e6   ; donde va la copia, byte bajo, a E
	ld bc,000a0h		;82e7   ; 160: para sumarlo
	add hl,bc			;82ea   ; donde va la copia + 160: para sumarlo
	ex de,hl			;82eb   ; HL pasa a DE: donde va la copia
	ldir		;82ec   ; copia BC bytes de HL a DE
	ld (0a442h),hl		;82ee   ; guarda donde va la copia
	ret			;82f1   ; fin de copia_la_pieza_corrida
corre_dos_puntos:		; Dos veces
	call corre_un_punto		;82f2   ; las 32 lineas, de cinco bytes, a la izquierda del borde
corre_un_punto:		; Las 32 lineas, de cinco bytes, a la izquierda del borde
	ld hl,(0a442h)		;82f5   ; donde va la copia
	ld b,020h		;82f8   ; 32 lineas
	ld de,00004h		;82fa   ; 4: para sumarlo
corre_un_punto_1:
	add hl,de			;82fd   ; al ultimo byte de la linea
	and a			;82fe   ; mira si A es cero
	rl (hl)		;82ff   ; donde va la copia: a la izquierda, con el acarreo
	dec hl			;8301   ; HL, al byte de antes de donde va la copia
	rl (hl)		;8302   ; donde va la copia: a la izquierda, con el acarreo
	dec hl			;8304   ; HL, al byte de antes de donde va la copia
	rl (hl)		;8305   ; donde va la copia: a la izquierda, con el acarreo
	dec hl			;8307   ; HL, al byte de antes de donde va la copia
	rl (hl)		;8308   ; donde va la copia: a la izquierda, con el acarreo
	dec hl			;830a   ; HL, al byte de antes de donde va la copia
	rl (hl)		;830b   ; donde va la copia: a la izquierda, con el acarreo
	add hl,de			;830d   ; donde va la copia + 4: para sumarlo
	inc hl			;830e   ; HL al byte siguiente de donde va la copia
	djnz corre_un_punto_1		;830f   ; repite desde 0x82FD, 32 vueltas: al ultimo byte de la linea
	ret			;8311   ; fin de corre_un_punto
suelto_8312:		; Un RET que nadie usa
	ret			;8312   ; un RET que nadie usa
pieza_en_su_sitio:		; 32 lineas de cuatro bytes, sin bucle: con los LDI seguidos
	ld (0a439h),sp		;8313   ; SP hace de numero que sumar: no se usa la pila mientras
	ld sp,0001ch		;8317   ; 28: de un trozo al de la linea siguiente
	ldi		;831a   ; linea 1, byte 1
	ldi		;831c   ; linea 1, byte 2
	ldi		;831e   ; linea 1, byte 3
	ldi		;8320   ; linea 1, byte 4
	ex de,hl			;8322   ; HL, en el destino
	add hl,sp			;8323   ; una linea mas abajo en la copia
	ex de,hl			;8324   ; HL, otra vez en la pieza
	ldi		;8325   ; linea 2, byte 1
	ldi		;8327   ; linea 2, byte 2
	ldi		;8329   ; linea 2, byte 3
	ldi		;832b   ; linea 2, byte 4
	ex de,hl			;832d   ; HL, en el destino
	add hl,sp			;832e   ; una linea mas abajo en la copia
	ex de,hl			;832f   ; HL, otra vez en la pieza
	ldi		;8330   ; linea 3, byte 1
	ldi		;8332   ; linea 3, byte 2
	ldi		;8334   ; linea 3, byte 3
	ldi		;8336   ; linea 3, byte 4
	ex de,hl			;8338   ; HL, en el destino
	add hl,sp			;8339   ; una linea mas abajo en la copia
	ex de,hl			;833a   ; HL, otra vez en la pieza
	ldi		;833b   ; linea 4, byte 1
	ldi		;833d   ; linea 4, byte 2
	ldi		;833f   ; linea 4, byte 3
	ldi		;8341   ; linea 4, byte 4
	ex de,hl			;8343   ; HL, en el destino
	add hl,sp			;8344   ; una linea mas abajo en la copia
	ex de,hl			;8345   ; HL, otra vez en la pieza
	ldi		;8346   ; linea 5, byte 1
	ldi		;8348   ; linea 5, byte 2
	ldi		;834a   ; linea 5, byte 3
	ldi		;834c   ; linea 5, byte 4
	ex de,hl			;834e   ; HL, en el destino
	add hl,sp			;834f   ; una linea mas abajo en la copia
	ex de,hl			;8350   ; HL, otra vez en la pieza
	ldi		;8351   ; linea 6, byte 1
	ldi		;8353   ; linea 6, byte 2
	ldi		;8355   ; linea 6, byte 3
	ldi		;8357   ; linea 6, byte 4
	ex de,hl			;8359   ; HL, en el destino
	add hl,sp			;835a   ; una linea mas abajo en la copia
	ex de,hl			;835b   ; HL, otra vez en la pieza
	ldi		;835c   ; linea 7, byte 1
	ldi		;835e   ; linea 7, byte 2
	ldi		;8360   ; linea 7, byte 3
	ldi		;8362   ; linea 7, byte 4
	ex de,hl			;8364   ; HL, en el destino
	add hl,sp			;8365   ; una linea mas abajo en la copia
	ex de,hl			;8366   ; HL, otra vez en la pieza
	ldi		;8367   ; linea 8, byte 1
	ldi		;8369   ; linea 8, byte 2
	ldi		;836b   ; linea 8, byte 3
	ldi		;836d   ; linea 8, byte 4
	ex de,hl			;836f   ; HL, en el destino
	add hl,sp			;8370   ; una linea mas abajo en la copia
	ex de,hl			;8371   ; HL, otra vez en la pieza
	ldi		;8372   ; linea 9, byte 1
	ldi		;8374   ; linea 9, byte 2
	ldi		;8376   ; linea 9, byte 3
	ldi		;8378   ; linea 9, byte 4
	ex de,hl			;837a   ; HL, en el destino
	add hl,sp			;837b   ; una linea mas abajo en la copia
	ex de,hl			;837c   ; HL, otra vez en la pieza
	ldi		;837d   ; linea 10, byte 1
	ldi		;837f   ; linea 10, byte 2
	ldi		;8381   ; linea 10, byte 3
	ldi		;8383   ; linea 10, byte 4
	ex de,hl			;8385   ; HL, en el destino
	add hl,sp			;8386   ; una linea mas abajo en la copia
	ex de,hl			;8387   ; HL, otra vez en la pieza
	ldi		;8388   ; linea 11, byte 1
	ldi		;838a   ; linea 11, byte 2
	ldi		;838c   ; linea 11, byte 3
	ldi		;838e   ; linea 11, byte 4
	ex de,hl			;8390   ; HL, en el destino
	add hl,sp			;8391   ; una linea mas abajo en la copia
	ex de,hl			;8392   ; HL, otra vez en la pieza
	ldi		;8393   ; linea 12, byte 1
	ldi		;8395   ; linea 12, byte 2
	ldi		;8397   ; linea 12, byte 3
	ldi		;8399   ; linea 12, byte 4
	ex de,hl			;839b   ; HL, en el destino
	add hl,sp			;839c   ; una linea mas abajo en la copia
	ex de,hl			;839d   ; HL, otra vez en la pieza
	ldi		;839e   ; linea 13, byte 1
	ldi		;83a0   ; linea 13, byte 2
	ldi		;83a2   ; linea 13, byte 3
	ldi		;83a4   ; linea 13, byte 4
	ex de,hl			;83a6   ; HL, en el destino
	add hl,sp			;83a7   ; una linea mas abajo en la copia
	ex de,hl			;83a8   ; HL, otra vez en la pieza
	ldi		;83a9   ; linea 14, byte 1
	ldi		;83ab   ; linea 14, byte 2
	ldi		;83ad   ; linea 14, byte 3
	ldi		;83af   ; linea 14, byte 4
	ex de,hl			;83b1   ; HL, en el destino
	add hl,sp			;83b2   ; una linea mas abajo en la copia
	ex de,hl			;83b3   ; HL, otra vez en la pieza
	ldi		;83b4   ; linea 15, byte 1
	ldi		;83b6   ; linea 15, byte 2
	ldi		;83b8   ; linea 15, byte 3
	ldi		;83ba   ; linea 15, byte 4
	ex de,hl			;83bc   ; HL, en el destino
	add hl,sp			;83bd   ; una linea mas abajo en la copia
	ex de,hl			;83be   ; HL, otra vez en la pieza
	ldi		;83bf   ; linea 16, byte 1
	ldi		;83c1   ; linea 16, byte 2
	ldi		;83c3   ; linea 16, byte 3
	ldi		;83c5   ; linea 16, byte 4
	ex de,hl			;83c7   ; HL, en el destino
	add hl,sp			;83c8   ; una linea mas abajo en la copia
	ex de,hl			;83c9   ; HL, otra vez en la pieza
	ldi		;83ca   ; linea 17, byte 1
	ldi		;83cc   ; linea 17, byte 2
	ldi		;83ce   ; linea 17, byte 3
	ldi		;83d0   ; linea 17, byte 4
	ex de,hl			;83d2   ; HL, en el destino
	add hl,sp			;83d3   ; una linea mas abajo en la copia
	ex de,hl			;83d4   ; HL, otra vez en la pieza
	ldi		;83d5   ; linea 18, byte 1
	ldi		;83d7   ; linea 18, byte 2
	ldi		;83d9   ; linea 18, byte 3
	ldi		;83db   ; linea 18, byte 4
	ex de,hl			;83dd   ; HL, en el destino
	add hl,sp			;83de   ; una linea mas abajo en la copia
	ex de,hl			;83df   ; HL, otra vez en la pieza
	ldi		;83e0   ; linea 19, byte 1
	ldi		;83e2   ; linea 19, byte 2
	ldi		;83e4   ; linea 19, byte 3
	ldi		;83e6   ; linea 19, byte 4
	ex de,hl			;83e8   ; HL, en el destino
	add hl,sp			;83e9   ; una linea mas abajo en la copia
	ex de,hl			;83ea   ; HL, otra vez en la pieza
	ldi		;83eb   ; linea 20, byte 1
	ldi		;83ed   ; linea 20, byte 2
	ldi		;83ef   ; linea 20, byte 3
	ldi		;83f1   ; linea 20, byte 4
	ex de,hl			;83f3   ; HL, en el destino
	add hl,sp			;83f4   ; una linea mas abajo en la copia
	ex de,hl			;83f5   ; HL, otra vez en la pieza
	ldi		;83f6   ; linea 21, byte 1
	ldi		;83f8   ; linea 21, byte 2
	ldi		;83fa   ; linea 21, byte 3
	ldi		;83fc   ; linea 21, byte 4
	ex de,hl			;83fe   ; HL, en el destino
	add hl,sp			;83ff   ; una linea mas abajo en la copia
	ex de,hl			;8400   ; HL, otra vez en la pieza
	ldi		;8401   ; linea 22, byte 1
	ldi		;8403   ; linea 22, byte 2
	ldi		;8405   ; linea 22, byte 3
	ldi		;8407   ; linea 22, byte 4
	ex de,hl			;8409   ; HL, en el destino
	add hl,sp			;840a   ; una linea mas abajo en la copia
	ex de,hl			;840b   ; HL, otra vez en la pieza
	ldi		;840c   ; linea 23, byte 1
	ldi		;840e   ; linea 23, byte 2
	ldi		;8410   ; linea 23, byte 3
	ldi		;8412   ; linea 23, byte 4
	ex de,hl			;8414   ; HL, en el destino
	add hl,sp			;8415   ; una linea mas abajo en la copia
	ex de,hl			;8416   ; HL, otra vez en la pieza
	ldi		;8417   ; linea 24, byte 1
	ldi		;8419   ; linea 24, byte 2
	ldi		;841b   ; linea 24, byte 3
	ldi		;841d   ; linea 24, byte 4
	ex de,hl			;841f   ; HL, en el destino
	add hl,sp			;8420   ; una linea mas abajo en la copia
	ex de,hl			;8421   ; HL, otra vez en la pieza
	ldi		;8422   ; linea 25, byte 1
	ldi		;8424   ; linea 25, byte 2
	ldi		;8426   ; linea 25, byte 3
	ldi		;8428   ; linea 25, byte 4
	ex de,hl			;842a   ; HL, en el destino
	add hl,sp			;842b   ; una linea mas abajo en la copia
	ex de,hl			;842c   ; HL, otra vez en la pieza
	ldi		;842d   ; linea 26, byte 1
	ldi		;842f   ; linea 26, byte 2
	ldi		;8431   ; linea 26, byte 3
	ldi		;8433   ; linea 26, byte 4
	ex de,hl			;8435   ; HL, en el destino
	add hl,sp			;8436   ; una linea mas abajo en la copia
	ex de,hl			;8437   ; HL, otra vez en la pieza
	ldi		;8438   ; linea 27, byte 1
	ldi		;843a   ; linea 27, byte 2
	ldi		;843c   ; linea 27, byte 3
	ldi		;843e   ; linea 27, byte 4
	ex de,hl			;8440   ; HL, en el destino
	add hl,sp			;8441   ; una linea mas abajo en la copia
	ex de,hl			;8442   ; HL, otra vez en la pieza
	ldi		;8443   ; linea 28, byte 1
	ldi		;8445   ; linea 28, byte 2
	ldi		;8447   ; linea 28, byte 3
	ldi		;8449   ; linea 28, byte 4
	ex de,hl			;844b   ; HL, en el destino
	add hl,sp			;844c   ; una linea mas abajo en la copia
	ex de,hl			;844d   ; HL, otra vez en la pieza
	ldi		;844e   ; linea 29, byte 1
	ldi		;8450   ; linea 29, byte 2
	ldi		;8452   ; linea 29, byte 3
	ldi		;8454   ; linea 29, byte 4
	ex de,hl			;8456   ; HL, en el destino
	add hl,sp			;8457   ; una linea mas abajo en la copia
	ex de,hl			;8458   ; HL, otra vez en la pieza
	ldi		;8459   ; linea 30, byte 1
	ldi		;845b   ; linea 30, byte 2
	ldi		;845d   ; linea 30, byte 3
	ldi		;845f   ; linea 30, byte 4
	ex de,hl			;8461   ; HL, en el destino
	add hl,sp			;8462   ; una linea mas abajo en la copia
	ex de,hl			;8463   ; HL, otra vez en la pieza
	ldi		;8464   ; linea 31, byte 1
	ldi		;8466   ; linea 31, byte 2
	ldi		;8468   ; linea 31, byte 3
	ldi		;846a   ; linea 31, byte 4
	ex de,hl			;846c   ; HL, en el destino
	add hl,sp			;846d   ; una linea mas abajo en la copia
	ex de,hl			;846e   ; HL, otra vez en la pieza
	ldi		;846f   ; linea 32, byte 1
	ldi		;8471   ; linea 32, byte 2
	ldi		;8473   ; linea 32, byte 3
	ldi		;8475   ; linea 32, byte 4
	ex de,hl			;8477   ; HL, en el destino
	add hl,sp			;8478   ; una linea mas abajo en la copia
	ex de,hl			;8479   ; HL, otra vez en la pieza
	ld sp,(0a439h)		;847a   ; la pila, guardada
	ret			;847e   ; fin de pieza_en_su_sitio
pieza_corrida:		; 32 lineas de cinco bytes; el primero se junta con lo que haya
	ld (0a439h),sp		;847f   ; SP hace de numero que sumar: no se usa la pila mientras
	ld sp,0001bh		;8483   ; 27: con el INC de antes, una linea entera
	ld a,(de)			;8486   ; linea 1: el primer byte ya tiene algo
	or (hl)			;8487   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8488   ; lo deja en la copia
	inc e			;8489   ; el byte siguiente de la pieza
	inc l			;848a   ; el byte siguiente de la copia
	ex de,hl			;848b   ; HL pasa a DE: el byte siguiente de la copia
	ldi		;848c   ; linea 1, byte 2
	ldi		;848e   ; linea 1, byte 3
	ldi		;8490   ; linea 1, byte 4
	ldi		;8492   ; linea 1, byte 5
	ex de,hl			;8494   ; HL, en el destino
	add hl,sp			;8495   ; una linea mas abajo en la copia
	ld a,(de)			;8496   ; linea 2: el primer byte ya tiene algo
	or (hl)			;8497   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8498   ; lo deja en la copia
	inc de			;8499   ; el byte siguiente de la pieza
	inc l			;849a   ; el byte siguiente de la copia
	ex de,hl			;849b   ; HL, otra vez en la pieza
	ldi		;849c   ; linea 2, byte 2
	ldi		;849e   ; linea 2, byte 3
	ldi		;84a0   ; linea 2, byte 4
	ldi		;84a2   ; linea 2, byte 5
	ex de,hl			;84a4   ; HL, en el destino
	add hl,sp			;84a5   ; una linea mas abajo en la copia
	ld a,(de)			;84a6   ; linea 3: el primer byte ya tiene algo
	or (hl)			;84a7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;84a8   ; lo deja en la copia
	inc e			;84a9   ; el byte siguiente de la pieza
	inc l			;84aa   ; el byte siguiente de la copia
	ex de,hl			;84ab   ; HL, otra vez en la pieza
	ldi		;84ac   ; linea 3, byte 2
	ldi		;84ae   ; linea 3, byte 3
	ldi		;84b0   ; linea 3, byte 4
	ldi		;84b2   ; linea 3, byte 5
	ex de,hl			;84b4   ; HL, en el destino
	add hl,sp			;84b5   ; una linea mas abajo en la copia
	ld a,(de)			;84b6   ; linea 4: el primer byte ya tiene algo
	or (hl)			;84b7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;84b8   ; lo deja en la copia
	inc de			;84b9   ; el byte siguiente de la pieza
	inc l			;84ba   ; el byte siguiente de la copia
	ex de,hl			;84bb   ; HL, otra vez en la pieza
	ldi		;84bc   ; linea 4, byte 2
	ldi		;84be   ; linea 4, byte 3
	ldi		;84c0   ; linea 4, byte 4
	ldi		;84c2   ; linea 4, byte 5
	ex de,hl			;84c4   ; HL, en el destino
	add hl,sp			;84c5   ; una linea mas abajo en la copia
	ld a,(de)			;84c6   ; linea 5: el primer byte ya tiene algo
	or (hl)			;84c7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;84c8   ; lo deja en la copia
	inc e			;84c9   ; el byte siguiente de la pieza
	inc l			;84ca   ; el byte siguiente de la copia
	ex de,hl			;84cb   ; HL, otra vez en la pieza
	ldi		;84cc   ; linea 5, byte 2
	ldi		;84ce   ; linea 5, byte 3
	ldi		;84d0   ; linea 5, byte 4
	ldi		;84d2   ; linea 5, byte 5
	ex de,hl			;84d4   ; HL, en el destino
	add hl,sp			;84d5   ; una linea mas abajo en la copia
	ld a,(de)			;84d6   ; linea 6: el primer byte ya tiene algo
	or (hl)			;84d7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;84d8   ; lo deja en la copia
	inc de			;84d9   ; el byte siguiente de la pieza
	inc l			;84da   ; el byte siguiente de la copia
	ex de,hl			;84db   ; HL, otra vez en la pieza
	ldi		;84dc   ; linea 6, byte 2
	ldi		;84de   ; linea 6, byte 3
	ldi		;84e0   ; linea 6, byte 4
	ldi		;84e2   ; linea 6, byte 5
	ex de,hl			;84e4   ; HL, en el destino
	add hl,sp			;84e5   ; una linea mas abajo en la copia
	ld a,(de)			;84e6   ; linea 7: el primer byte ya tiene algo
	or (hl)			;84e7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;84e8   ; lo deja en la copia
	inc e			;84e9   ; el byte siguiente de la pieza
	inc l			;84ea   ; el byte siguiente de la copia
	ex de,hl			;84eb   ; HL, otra vez en la pieza
	ldi		;84ec   ; linea 7, byte 2
	ldi		;84ee   ; linea 7, byte 3
	ldi		;84f0   ; linea 7, byte 4
	ldi		;84f2   ; linea 7, byte 5
	ex de,hl			;84f4   ; HL, en el destino
	add hl,sp			;84f5   ; una linea mas abajo en la copia
	ld a,(de)			;84f6   ; linea 8: el primer byte ya tiene algo
	or (hl)			;84f7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;84f8   ; lo deja en la copia
	inc de			;84f9   ; el byte siguiente de la pieza
	inc l			;84fa   ; el byte siguiente de la copia
	ex de,hl			;84fb   ; HL, otra vez en la pieza
	ldi		;84fc   ; linea 8, byte 2
	ldi		;84fe   ; linea 8, byte 3
	ldi		;8500   ; linea 8, byte 4
	ldi		;8502   ; linea 8, byte 5
	ex de,hl			;8504   ; HL, en el destino
	add hl,sp			;8505   ; una linea mas abajo en la copia
	ld a,(de)			;8506   ; linea 9: el primer byte ya tiene algo
	or (hl)			;8507   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8508   ; lo deja en la copia
	inc e			;8509   ; el byte siguiente de la pieza
	inc l			;850a   ; el byte siguiente de la copia
	ex de,hl			;850b   ; HL, otra vez en la pieza
	ldi		;850c   ; linea 9, byte 2
	ldi		;850e   ; linea 9, byte 3
	ldi		;8510   ; linea 9, byte 4
	ldi		;8512   ; linea 9, byte 5
	ex de,hl			;8514   ; HL, en el destino
	add hl,sp			;8515   ; una linea mas abajo en la copia
	ld a,(de)			;8516   ; linea 10: el primer byte ya tiene algo
	or (hl)			;8517   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8518   ; lo deja en la copia
	inc de			;8519   ; el byte siguiente de la pieza
	inc l			;851a   ; el byte siguiente de la copia
	ex de,hl			;851b   ; HL, otra vez en la pieza
	ldi		;851c   ; linea 10, byte 2
	ldi		;851e   ; linea 10, byte 3
	ldi		;8520   ; linea 10, byte 4
	ldi		;8522   ; linea 10, byte 5
	ex de,hl			;8524   ; HL, en el destino
	add hl,sp			;8525   ; una linea mas abajo en la copia
	ld a,(de)			;8526   ; linea 11: el primer byte ya tiene algo
	or (hl)			;8527   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8528   ; lo deja en la copia
	inc e			;8529   ; el byte siguiente de la pieza
	inc l			;852a   ; el byte siguiente de la copia
	ex de,hl			;852b   ; HL, otra vez en la pieza
	ldi		;852c   ; linea 11, byte 2
	ldi		;852e   ; linea 11, byte 3
	ldi		;8530   ; linea 11, byte 4
	ldi		;8532   ; linea 11, byte 5
	ex de,hl			;8534   ; HL, en el destino
	add hl,sp			;8535   ; una linea mas abajo en la copia
	ld a,(de)			;8536   ; linea 12: el primer byte ya tiene algo
	or (hl)			;8537   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8538   ; lo deja en la copia
	inc de			;8539   ; el byte siguiente de la pieza
	inc l			;853a   ; el byte siguiente de la copia
	ex de,hl			;853b   ; HL, otra vez en la pieza
	ldi		;853c   ; linea 12, byte 2
	ldi		;853e   ; linea 12, byte 3
	ldi		;8540   ; linea 12, byte 4
	ldi		;8542   ; linea 12, byte 5
	ex de,hl			;8544   ; HL, en el destino
	add hl,sp			;8545   ; una linea mas abajo en la copia
	ld a,(de)			;8546   ; linea 13: el primer byte ya tiene algo
	or (hl)			;8547   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8548   ; lo deja en la copia
	inc e			;8549   ; el byte siguiente de la pieza
	inc l			;854a   ; el byte siguiente de la copia
	ex de,hl			;854b   ; HL, otra vez en la pieza
	ldi		;854c   ; linea 13, byte 2
	ldi		;854e   ; linea 13, byte 3
	ldi		;8550   ; linea 13, byte 4
	ldi		;8552   ; linea 13, byte 5
	ex de,hl			;8554   ; HL, en el destino
	add hl,sp			;8555   ; una linea mas abajo en la copia
	ld a,(de)			;8556   ; linea 14: el primer byte ya tiene algo
	or (hl)			;8557   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8558   ; lo deja en la copia
	inc de			;8559   ; el byte siguiente de la pieza
	inc l			;855a   ; el byte siguiente de la copia
	ex de,hl			;855b   ; HL, otra vez en la pieza
	ldi		;855c   ; linea 14, byte 2
	ldi		;855e   ; linea 14, byte 3
	ldi		;8560   ; linea 14, byte 4
	ldi		;8562   ; linea 14, byte 5
	ex de,hl			;8564   ; HL, en el destino
	add hl,sp			;8565   ; una linea mas abajo en la copia
	ld a,(de)			;8566   ; linea 15: el primer byte ya tiene algo
	or (hl)			;8567   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8568   ; lo deja en la copia
	inc e			;8569   ; el byte siguiente de la pieza
	inc l			;856a   ; el byte siguiente de la copia
	ex de,hl			;856b   ; HL, otra vez en la pieza
	ldi		;856c   ; linea 15, byte 2
	ldi		;856e   ; linea 15, byte 3
	ldi		;8570   ; linea 15, byte 4
	ldi		;8572   ; linea 15, byte 5
	ex de,hl			;8574   ; HL, en el destino
	add hl,sp			;8575   ; una linea mas abajo en la copia
	ld a,(de)			;8576   ; linea 16: el primer byte ya tiene algo
	or (hl)			;8577   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8578   ; lo deja en la copia
	inc de			;8579   ; el byte siguiente de la pieza
	inc l			;857a   ; el byte siguiente de la copia
	ex de,hl			;857b   ; HL, otra vez en la pieza
	ldi		;857c   ; linea 16, byte 2
	ldi		;857e   ; linea 16, byte 3
	ldi		;8580   ; linea 16, byte 4
	ldi		;8582   ; linea 16, byte 5
	ex de,hl			;8584   ; HL, en el destino
	add hl,sp			;8585   ; una linea mas abajo en la copia
	ld a,(de)			;8586   ; linea 17: el primer byte ya tiene algo
	or (hl)			;8587   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8588   ; lo deja en la copia
	inc e			;8589   ; el byte siguiente de la pieza
	inc l			;858a   ; el byte siguiente de la copia
	ex de,hl			;858b   ; HL, otra vez en la pieza
	ldi		;858c   ; linea 17, byte 2
	ldi		;858e   ; linea 17, byte 3
	ldi		;8590   ; linea 17, byte 4
	ldi		;8592   ; linea 17, byte 5
	ex de,hl			;8594   ; HL, en el destino
	add hl,sp			;8595   ; una linea mas abajo en la copia
	ld a,(de)			;8596   ; linea 18: el primer byte ya tiene algo
	or (hl)			;8597   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8598   ; lo deja en la copia
	inc de			;8599   ; el byte siguiente de la pieza
	inc l			;859a   ; el byte siguiente de la copia
	ex de,hl			;859b   ; HL, otra vez en la pieza
	ldi		;859c   ; linea 18, byte 2
	ldi		;859e   ; linea 18, byte 3
	ldi		;85a0   ; linea 18, byte 4
	ldi		;85a2   ; linea 18, byte 5
	ex de,hl			;85a4   ; HL, en el destino
	add hl,sp			;85a5   ; una linea mas abajo en la copia
	ld a,(de)			;85a6   ; linea 19: el primer byte ya tiene algo
	or (hl)			;85a7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;85a8   ; lo deja en la copia
	inc e			;85a9   ; el byte siguiente de la pieza
	inc l			;85aa   ; el byte siguiente de la copia
	ex de,hl			;85ab   ; HL, otra vez en la pieza
	ldi		;85ac   ; linea 19, byte 2
	ldi		;85ae   ; linea 19, byte 3
	ldi		;85b0   ; linea 19, byte 4
	ldi		;85b2   ; linea 19, byte 5
	ex de,hl			;85b4   ; HL, en el destino
	add hl,sp			;85b5   ; una linea mas abajo en la copia
	ld a,(de)			;85b6   ; linea 20: el primer byte ya tiene algo
	or (hl)			;85b7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;85b8   ; lo deja en la copia
	inc de			;85b9   ; el byte siguiente de la pieza
	inc l			;85ba   ; el byte siguiente de la copia
	ex de,hl			;85bb   ; HL, otra vez en la pieza
	ldi		;85bc   ; linea 20, byte 2
	ldi		;85be   ; linea 20, byte 3
	ldi		;85c0   ; linea 20, byte 4
	ldi		;85c2   ; linea 20, byte 5
	ex de,hl			;85c4   ; HL, en el destino
	add hl,sp			;85c5   ; una linea mas abajo en la copia
	ld a,(de)			;85c6   ; linea 21: el primer byte ya tiene algo
	or (hl)			;85c7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;85c8   ; lo deja en la copia
	inc e			;85c9   ; el byte siguiente de la pieza
	inc l			;85ca   ; el byte siguiente de la copia
	ex de,hl			;85cb   ; HL, otra vez en la pieza
	ldi		;85cc   ; linea 21, byte 2
	ldi		;85ce   ; linea 21, byte 3
	ldi		;85d0   ; linea 21, byte 4
	ldi		;85d2   ; linea 21, byte 5
	ex de,hl			;85d4   ; HL, en el destino
	add hl,sp			;85d5   ; una linea mas abajo en la copia
	ld a,(de)			;85d6   ; linea 22: el primer byte ya tiene algo
	or (hl)			;85d7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;85d8   ; lo deja en la copia
	inc de			;85d9   ; el byte siguiente de la pieza
	inc l			;85da   ; el byte siguiente de la copia
	ex de,hl			;85db   ; HL, otra vez en la pieza
	ldi		;85dc   ; linea 22, byte 2
	ldi		;85de   ; linea 22, byte 3
	ldi		;85e0   ; linea 22, byte 4
	ldi		;85e2   ; linea 22, byte 5
	ex de,hl			;85e4   ; HL, en el destino
	add hl,sp			;85e5   ; una linea mas abajo en la copia
	ld a,(de)			;85e6   ; linea 23: el primer byte ya tiene algo
	or (hl)			;85e7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;85e8   ; lo deja en la copia
	inc e			;85e9   ; el byte siguiente de la pieza
	inc l			;85ea   ; el byte siguiente de la copia
	ex de,hl			;85eb   ; HL, otra vez en la pieza
	ldi		;85ec   ; linea 23, byte 2
	ldi		;85ee   ; linea 23, byte 3
	ldi		;85f0   ; linea 23, byte 4
	ldi		;85f2   ; linea 23, byte 5
	ex de,hl			;85f4   ; HL, en el destino
	add hl,sp			;85f5   ; una linea mas abajo en la copia
	ld a,(de)			;85f6   ; linea 24: el primer byte ya tiene algo
	or (hl)			;85f7   ; se junta con lo de la pieza de al lado
	ld (hl),a			;85f8   ; lo deja en la copia
	inc de			;85f9   ; el byte siguiente de la pieza
	inc l			;85fa   ; el byte siguiente de la copia
	ex de,hl			;85fb   ; HL, otra vez en la pieza
	ldi		;85fc   ; linea 24, byte 2
	ldi		;85fe   ; linea 24, byte 3
	ldi		;8600   ; linea 24, byte 4
	ldi		;8602   ; linea 24, byte 5
	ex de,hl			;8604   ; HL, en el destino
	add hl,sp			;8605   ; una linea mas abajo en la copia
	ld a,(de)			;8606   ; linea 25: el primer byte ya tiene algo
	or (hl)			;8607   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8608   ; lo deja en la copia
	inc e			;8609   ; el byte siguiente de la pieza
	inc l			;860a   ; el byte siguiente de la copia
	ex de,hl			;860b   ; HL, otra vez en la pieza
	ldi		;860c   ; linea 25, byte 2
	ldi		;860e   ; linea 25, byte 3
	ldi		;8610   ; linea 25, byte 4
	ldi		;8612   ; linea 25, byte 5
	ex de,hl			;8614   ; HL, en el destino
	add hl,sp			;8615   ; una linea mas abajo en la copia
	ld a,(de)			;8616   ; linea 26: el primer byte ya tiene algo
	or (hl)			;8617   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8618   ; lo deja en la copia
	inc de			;8619   ; el byte siguiente de la pieza
	inc l			;861a   ; el byte siguiente de la copia
	ex de,hl			;861b   ; HL, otra vez en la pieza
	ldi		;861c   ; linea 26, byte 2
	ldi		;861e   ; linea 26, byte 3
	ldi		;8620   ; linea 26, byte 4
	ldi		;8622   ; linea 26, byte 5
	ex de,hl			;8624   ; HL, en el destino
	add hl,sp			;8625   ; una linea mas abajo en la copia
	ld a,(de)			;8626   ; linea 27: el primer byte ya tiene algo
	or (hl)			;8627   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8628   ; lo deja en la copia
	inc e			;8629   ; el byte siguiente de la pieza
	inc l			;862a   ; el byte siguiente de la copia
	ex de,hl			;862b   ; HL, otra vez en la pieza
	ldi		;862c   ; linea 27, byte 2
	ldi		;862e   ; linea 27, byte 3
	ldi		;8630   ; linea 27, byte 4
	ldi		;8632   ; linea 27, byte 5
	ex de,hl			;8634   ; HL, en el destino
	add hl,sp			;8635   ; una linea mas abajo en la copia
	ld a,(de)			;8636   ; linea 28: el primer byte ya tiene algo
	or (hl)			;8637   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8638   ; lo deja en la copia
	inc de			;8639   ; el byte siguiente de la pieza
	inc l			;863a   ; el byte siguiente de la copia
	ex de,hl			;863b   ; HL, otra vez en la pieza
	ldi		;863c   ; linea 28, byte 2
	ldi		;863e   ; linea 28, byte 3
	ldi		;8640   ; linea 28, byte 4
	ldi		;8642   ; linea 28, byte 5
	ex de,hl			;8644   ; HL, en el destino
	add hl,sp			;8645   ; una linea mas abajo en la copia
	ld a,(de)			;8646   ; linea 29: el primer byte ya tiene algo
	or (hl)			;8647   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8648   ; lo deja en la copia
	inc e			;8649   ; el byte siguiente de la pieza
	inc l			;864a   ; el byte siguiente de la copia
	ex de,hl			;864b   ; HL, otra vez en la pieza
	ldi		;864c   ; linea 29, byte 2
	ldi		;864e   ; linea 29, byte 3
	ldi		;8650   ; linea 29, byte 4
	ldi		;8652   ; linea 29, byte 5
	ex de,hl			;8654   ; HL, en el destino
	add hl,sp			;8655   ; una linea mas abajo en la copia
	ld a,(de)			;8656   ; linea 30: el primer byte ya tiene algo
	or (hl)			;8657   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8658   ; lo deja en la copia
	inc de			;8659   ; el byte siguiente de la pieza
	inc l			;865a   ; el byte siguiente de la copia
	ex de,hl			;865b   ; HL, otra vez en la pieza
	ldi		;865c   ; linea 30, byte 2
	ldi		;865e   ; linea 30, byte 3
	ldi		;8660   ; linea 30, byte 4
	ldi		;8662   ; linea 30, byte 5
	ex de,hl			;8664   ; HL, en el destino
	add hl,sp			;8665   ; una linea mas abajo en la copia
	ld a,(de)			;8666   ; linea 31: el primer byte ya tiene algo
	or (hl)			;8667   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8668   ; lo deja en la copia
	inc e			;8669   ; el byte siguiente de la pieza
	inc l			;866a   ; el byte siguiente de la copia
	ex de,hl			;866b   ; HL, otra vez en la pieza
	ldi		;866c   ; linea 31, byte 2
	ldi		;866e   ; linea 31, byte 3
	ldi		;8670   ; linea 31, byte 4
	ldi		;8672   ; linea 31, byte 5
	ex de,hl			;8674   ; HL, en el destino
	add hl,sp			;8675   ; una linea mas abajo en la copia
	ld a,(de)			;8676   ; linea 32: el primer byte ya tiene algo
	or (hl)			;8677   ; se junta con lo de la pieza de al lado
	ld (hl),a			;8678   ; lo deja en la copia
	inc de			;8679   ; el byte siguiente de la pieza
	inc l			;867a   ; el byte siguiente de la copia
	ex de,hl			;867b   ; HL, otra vez en la pieza
	ldi		;867c   ; linea 32, byte 2
	ldi		;867e   ; linea 32, byte 3
	ldi		;8680   ; linea 32, byte 4
	ldi		;8682   ; linea 32, byte 5
	ex de,hl			;8684   ; HL, en el destino
	add hl,sp			;8685   ; una linea mas abajo en la copia
	ex de,hl			;8686   ; HL, otra vez en la pieza
	ld sp,(0a439h)		;8687   ; la pila, guardada
	ret			;868b   ; fin de pieza_corrida
mueve_el_suelo:		; El adoquinado, que corre el doble que las casas, y lo llena
	push hl			;868c   ; guarda HL: se saca mas adelante, en otra parte
	ld b,010h		;868d   ; 16 lineas
	ld a,(0a448h)		;868f   ; hacia donde corre el decorado
	and a			;8692   ; es cero? (hacia donde corre el decorado)
	jp z,llena_el_suelo		;8693   ; si: repite el dibujo a lo ancho, con la pila
	cp 002h		;8696   ; 2?
	jp z,suelo_a_la_derecha		;8698   ; si: al andar a la izquierda
	ld de,0003fh		;869b   ; 63 bytes detras: la columna de la derecha
	add hl,de			;869e   ; HL + 63 bytes detras
mueve_el_suelo_1:
	ld d,h			;869f   ; 63 bytes detras, a D
	ld e,l			;86a0   ; 63 bytes detras, a E
	xor a			;86a1   ; A a cero, y sin acarreo
	rld		;86a2   ; cada RLD corre cuatro puntos
	dec hl			;86a4   ; HL, al byte de antes de 63 bytes detras: la columna de la derecha
	rld		;86a5
	dec hl			;86a7   ; HL, al byte de antes de 63 bytes detras: la columna de la derecha
	rld		;86a8
	dec hl			;86aa   ; HL, al byte de antes de 63 bytes detras: la columna de la derecha
	rld		;86ab
	dec hl			;86ad   ; HL, al byte de antes de 63 bytes detras: la columna de la derecha
	and 00fh		;86ae   ; A: solo los bits de 0x0F
	ld c,a			;86b0
	ld a,(de)			;86b1   ; lee el byte que toca
	or c			;86b2
	ld (de),a			;86b3   ; lo guarda donde apunta DE
	djnz mueve_el_suelo_1		;86b4   ; repite desde 0x869F, B vueltas: cada RLD corre cuatro puntos
	jr llena_el_suelo		;86b6   ; repite el dibujo a lo ancho, con la pila
suelo_a_la_derecha:		; Al andar a la izquierda
	ld b,010h		;86b8   ; 16 lineas
suelo_a_la_derecha_1:
	ld d,h			;86ba
	ld e,l			;86bb
	xor a			;86bc   ; A a cero, y sin acarreo
	rrd		;86bd
	inc hl			;86bf   ; HL al byte siguiente, para la proxima
	rrd		;86c0
	inc hl			;86c2   ; HL al byte siguiente, para la proxima
	rrd		;86c3
	inc hl			;86c5   ; HL al byte siguiente, para la proxima
	rrd		;86c6
	inc hl			;86c8   ; HL al byte siguiente, para la proxima
	rla			;86c9   ; A: a la izquierda, con el acarreo
	rla			;86ca   ; A: a la izquierda, con el acarreo
	rla			;86cb   ; A: a la izquierda, con el acarreo
	rla			;86cc   ; A: a la izquierda, con el acarreo
	ld c,a			;86cd   ; lo que sale por un lado entra por el otro
	ld a,(de)			;86ce   ; lee el byte que toca
	or c			;86cf
	ld (de),a			;86d0   ; lo guarda donde apunta DE: lo que sale por un lado entra
	djnz suelo_a_la_derecha_1		;86d1   ; repite desde 0x86BA, 16 vueltas
llena_el_suelo:		; Repite el dibujo a lo ancho, con la pila
	pop hl			;86d3   ; saca HL, que se guardo antes de llegar aqui
	ld de,0003fh		;86d4   ; 63: para sumarlo
	add hl,de			;86d7   ; HL + 63: para sumarlo
	ex de,hl			;86d8   ; HL pasa a DE, y al reves
	ld hl,04c00h		;86d9
	ld (0a439h),sp		;86dc   ; guarda la pila, guardada
	ld sp,hl			;86e0   ; la pila escribe hacia atras: del final al principio
	ex de,hl			;86e1   ; HL pasa a DE: la pila escribe hacia atras
	ld a,010h		;86e2   ; 16 lineas
llena_el_suelo_1:
	ld d,(hl)			;86e4   ; D, de 63: para sumarlo
	dec hl			;86e5   ; HL, al byte de antes de 63: para sumarlo
	ld e,(hl)			;86e6   ; E, de 63: para sumarlo
	dec hl			;86e7   ; HL, al byte de antes de 63: para sumarlo
	ld b,(hl)			;86e8   ; B, de 63: para sumarlo
	dec hl			;86e9   ; HL, al byte de antes de 63: para sumarlo
	ld c,(hl)			;86ea   ; C, de 63: para sumarlo
	dec hl			;86eb   ; HL, al byte de antes de 63: para sumarlo
	push de			;86ec   ; ocho veces cuatro bytes: una linea entera
	push bc			;86ed   ; guarda BC: se saca mas adelante, en otra parte
	push de			;86ee   ; guarda DE: se saca mas adelante, en otra parte
	push bc			;86ef   ; guarda BC: se saca mas adelante, en otra parte
	push de			;86f0   ; guarda DE: se saca mas adelante, en otra parte
	push bc			;86f1   ; guarda BC: se saca mas adelante, en otra parte
	push de			;86f2   ; guarda DE: se saca mas adelante, en otra parte
	push bc			;86f3   ; guarda BC: se saca mas adelante, en otra parte
	push de			;86f4   ; guarda DE: se saca mas adelante, en otra parte
	push bc			;86f5   ; guarda BC: se saca mas adelante, en otra parte
	push de			;86f6   ; guarda DE: se saca mas adelante, en otra parte
	push bc			;86f7   ; guarda BC: se saca mas adelante, en otra parte
	push de			;86f8   ; guarda DE: se saca mas adelante, en otra parte
	push bc			;86f9   ; guarda BC: se saca mas adelante, en otra parte
	push de			;86fa   ; guarda DE: se saca mas adelante, en otra parte
	push bc			;86fb   ; guarda BC: se saca mas adelante, en otra parte
	dec a			;86fc   ; 16 lineas - 1
	jp nz,llena_el_suelo_1		;86fd   ; no: atras, a 0x86E4
	ld sp,(0a439h)		;8700   ; la pila, guardada
	ret			;8704   ; fin de llena_el_suelo
donde_se_pinta:		; HL, en la copia de la pantalla, de la ficha de IX
	ld h,000h		;8705   ; H a cero, para multiplicar solo L
	ld l,(ix+002h)		;8707   ; su altura
	add hl,hl			;870a   ; por 32: una linea son 32 bytes
	add hl,hl			;870b   ; x 32: por 32: una linea son 32 bytes
	add hl,hl			;870c   ; x 32: por 32: una linea son 32 bytes
	add hl,hl			;870d   ; x 32: por 32: una linea son 32 bytes
	add hl,hl			;870e   ; x 32: por 32: una linea son 32 bytes
	ld e,(ix+001h)		;870f   ; su columna
	ld d,000h		;8712   ; D a cero: solo cuenta E
	add hl,de			;8714   ; HL + DE
	ld de,03a00h		;8715   ; 0x3A00: la copia de la pantalla
	add hl,de			;8718   ; HL + la copia de la pantalla, en la RAM
	ret			;8719   ; HL, el sitio en la copia
pinta_una_figura:		; La figura (0xA484) con su mascara, y corrida un punto o no (0xA485)
	call donde_se_pinta		;871a   ; HL, en la copia de la pantalla, de la ficha de IX
	push hl			;871d   ; guarda HL: hace falta para otra cosa (que figura pinta)
	ld a,(0a484h)		;871e   ; que figura pinta
	ld l,a			;8721   ; que figura pinta, a L
	ld h,000h		;8722   ; H a cero, para multiplicar solo L
	add hl,hl			;8724   ; x 4: que figura pinta
	add hl,hl			;8725   ; cuatro bytes por figura
	ld bc,0bb80h		;8726   ; la tabla de figuras
	add hl,bc			;8729   ; HL + la tabla de figuras
	ld e,(hl)			;872a   ; E, byte bajo de la direccion leida
	inc hl			;872b   ; HL al byte siguiente, que es el que toca
	ld d,(hl)			;872c   ; D, byte alto de la direccion leida
	inc hl			;872d   ; HL al byte siguiente, que es el que toca
	ld c,(hl)			;872e   ; C, de la tabla de figuras
	inc hl			;872f   ; HL al byte siguiente, que es el que toca
	ld a,(hl)			;8730   ; lee el byte que toca: sus lineas
	ld (ix+004h),a		;8731   ; guarda sus lineas
	pop hl			;8734   ; HL otra vez: la pila, guardada
	ex de,hl			;8735   ; HL pasa a DE: sus lineas
	ld (0a439h),sp		;8736   ; guarda la pila, guardada
	ld sp,hl			;873a
	ex de,hl			;873b   ; HL pasa a DE: la pila, guardada
	exx			;873c   ; cambia al otro juego de registros: la mascara y el dibujo se leen con POP
	ld b,a			;873d   ; la tabla de figuras, a B
	exx			;873e   ; la mascara y el dibujo se leen con POP, de dos en dos bytes
	ld a,c			;873f   ; la tabla de figuras, a A
	exx			;8740   ; cambia al otro juego de registros
	cp 003h		;8741   ; la tabla de figuras: 3?
	jp z,figura_de_24		;8743   ; si: tres bytes de ancho
	cp 002h		;8746   ; la tabla de figuras: 2?
	jp z,figura_de_16		;8748   ; si: dos bytes de ancho
	jp c,figura_de_8		;874b   ; si: un byte de ancho
	ld a,(0a485h)		;874e   ; si la figura va corrida un punto
	bit 5,a		;8751   ; bit 5 de si la figura va corrida un punto?
	jp nz,figura_de_32		;8753   ; si: cuatro bytes, en su sitio
	bit 4,a		;8756   ; bit 4 de si la figura va corrida un punto?
	jp z,figura_de_32_a_la_izquierda		;8758   ; no: cuatro bytes, un punto a la izquierda
figura_de_32_a_la_derecha:		; Cuatro bytes de ancho, un punto a la derecha
	exx			;875b   ; los otros registros llevan el sitio
	scf			;875c   ; por el lado que se abre entra un 1: ahi se ve el fondo
	pop de			;875d   ; dos bytes de la figura
	pop bc			;875e   ; dos bytes de la figura
	ld a,e			;875f
	rra			;8760   ; un punto a la derecha
	rr d		;8761   ; un punto a la derecha
	rr c		;8763   ; un punto a la derecha
	rr b		;8765   ; un punto a la derecha
	and (hl)			;8767   ; la mascara deja el fondo
	ld (hl),a			;8768   ; a la copia
	inc hl			;8769   ; el byte de la derecha
	ld a,d			;876a
	and (hl)			;876b   ; el fondo, por los huecos de la mascara
	ld (hl),a			;876c   ; a la copia
	inc hl			;876d   ; el byte de la derecha
	ld a,c			;876e
	and (hl)			;876f   ; el fondo, por los huecos de la mascara
	ld (hl),a			;8770   ; a la copia
	inc hl			;8771   ; el byte de la derecha
	ld a,b			;8772
	and (hl)			;8773   ; el fondo, por los huecos de la mascara
	ld (hl),a			;8774   ; a la copia
	xor a			;8775   ; y en el dibujo entra un 0
	pop de			;8776   ; dos bytes de la figura
	pop bc			;8777   ; dos bytes de la figura
	ld a,b			;8778
	rr e		;8779   ; un punto a la derecha
	rr d		;877b   ; un punto a la derecha
	rr c		;877d   ; un punto a la derecha
	rra			;877f   ; un punto a la derecha
	or (hl)			;8780   ; y encima, el dibujo
	ld (hl),a			;8781   ; a la copia
	dec hl			;8782   ; el byte de la izquierda
	ld a,c			;8783   ; el dibujo se pone de derecha a izquierda
	or (hl)			;8784   ; y encima, el dibujo
	ld (hl),a			;8785   ; a la copia
	dec hl			;8786   ; el byte de la izquierda
	ld a,d			;8787
	or (hl)			;8788   ; y encima, el dibujo
	ld (hl),a			;8789   ; a la copia
	dec hl			;878a   ; el byte de la izquierda
	ld a,e			;878b
	or (hl)			;878c   ; y encima, el dibujo
	ld (hl),a			;878d   ; a la copia
	ld bc,00020h		;878e   ; la linea de abajo
	add hl,bc			;8791   ; HL + la linea de abajo
	exx			;8792   ; los otros registros llevan el sitio
	djnz figura_de_32_a_la_derecha		;8793   ; repite desde 0x875B, B vueltas: los otros registros llevan el sitio
	jp figura_pintada		;8795   ; devuelve la pila
figura_de_32_a_la_izquierda:		; Cuatro bytes, un punto a la izquierda
	exx			;8798   ; los otros registros llevan el sitio
	pop de			;8799   ; dos bytes de la figura
	pop bc			;879a   ; dos bytes de la figura
	scf			;879b   ; por el lado que se abre entra un 1: ahi se ve el fondo
	ld a,e			;879c
	rl b		;879d   ; un punto a la izquierda
	rl c		;879f   ; un punto a la izquierda
	rl d		;87a1   ; un punto a la izquierda
	rla			;87a3   ; un punto a la izquierda
	and (hl)			;87a4   ; el fondo, por los huecos de la mascara
	ld (hl),a			;87a5   ; a la copia
	inc hl			;87a6   ; el byte de la derecha
	ld a,d			;87a7
	and (hl)			;87a8   ; el fondo, por los huecos de la mascara
	ld (hl),a			;87a9   ; a la copia
	inc hl			;87aa   ; el byte de la derecha
	ld a,c			;87ab
	and (hl)			;87ac   ; el fondo, por los huecos de la mascara
	ld (hl),a			;87ad   ; a la copia
	inc hl			;87ae   ; el byte de la derecha
	ld a,b			;87af
	and (hl)			;87b0   ; el fondo, por los huecos de la mascara
	ld (hl),a			;87b1   ; a la copia
	xor a			;87b2   ; y en el dibujo entra un 0
	pop de			;87b3   ; dos bytes de la figura
	pop bc			;87b4   ; dos bytes de la figura
	rl b		;87b5   ; un punto a la izquierda
	rl c		;87b7   ; un punto a la izquierda
	rl d		;87b9   ; un punto a la izquierda
	rl e		;87bb   ; un punto a la izquierda
	ld a,b			;87bd
	or (hl)			;87be   ; y encima, el dibujo
	ld (hl),a			;87bf   ; a la copia
	dec hl			;87c0   ; el byte de la izquierda
	ld a,c			;87c1
	or (hl)			;87c2   ; y encima, el dibujo
	ld (hl),a			;87c3   ; a la copia
	dec hl			;87c4   ; el byte de la izquierda
	ld a,d			;87c5
	or (hl)			;87c6   ; y encima, el dibujo
	ld (hl),a			;87c7   ; a la copia
	dec hl			;87c8   ; el byte de la izquierda
	ld a,e			;87c9
	or (hl)			;87ca   ; y encima, el dibujo
	ld (hl),a			;87cb   ; a la copia
	ld bc,00020h		;87cc   ; la linea de abajo
	add hl,bc			;87cf   ; HL + la linea de abajo
	exx			;87d0   ; los otros registros llevan el sitio
	djnz figura_de_32_a_la_izquierda		;87d1   ; repite desde 0x8798, B vueltas: los otros registros llevan el sitio
figura_pintada:		; Devuelve la pila
	ld sp,(0a439h)		;87d3   ; la pila, guardada
	ret			;87d7   ; fin de figura_pintada
figura_de_32:		; Cuatro bytes, en su sitio
	exx			;87d8   ; los otros registros llevan el sitio
	pop de			;87d9   ; dos bytes de la figura
	pop bc			;87da   ; dos bytes de la figura
	ld a,e			;87db
	and (hl)			;87dc   ; el fondo, por los huecos de la mascara
	ld (hl),a			;87dd   ; a la copia
	inc hl			;87de   ; el byte de la derecha
	ld a,d			;87df
	and (hl)			;87e0   ; el fondo, por los huecos de la mascara
	ld (hl),a			;87e1   ; a la copia
	inc hl			;87e2   ; el byte de la derecha
	ld a,c			;87e3
	and (hl)			;87e4   ; el fondo, por los huecos de la mascara
	ld (hl),a			;87e5   ; a la copia
	inc hl			;87e6   ; el byte de la derecha
	ld a,b			;87e7
	and (hl)			;87e8   ; el fondo, por los huecos de la mascara
	ld (hl),a			;87e9   ; a la copia
	pop de			;87ea   ; dos bytes de la figura
	pop bc			;87eb   ; dos bytes de la figura
	ld a,b			;87ec
	or (hl)			;87ed   ; y encima, el dibujo
	ld (hl),a			;87ee   ; a la copia
	dec hl			;87ef   ; el byte de la izquierda
	ld a,c			;87f0
	or (hl)			;87f1   ; y encima, el dibujo
	ld (hl),a			;87f2   ; a la copia
	dec hl			;87f3   ; el byte de la izquierda
	ld a,d			;87f4
	or (hl)			;87f5   ; y encima, el dibujo
	ld (hl),a			;87f6   ; a la copia
	dec hl			;87f7   ; el byte de la izquierda
	ld a,e			;87f8
	or (hl)			;87f9   ; y encima, el dibujo
	ld (hl),a			;87fa   ; a la copia
	ld bc,00020h		;87fb   ; la linea de abajo
	add hl,bc			;87fe   ; HL + la linea de abajo
	exx			;87ff   ; los otros registros llevan el sitio
	djnz figura_de_32		;8800   ; repite desde 0x87D8, B vueltas: los otros registros llevan el sitio
	jp figura_pintada		;8802   ; devuelve la pila
figura_de_24:		; Tres bytes de ancho
	ld a,(0a485h)		;8805   ; si la figura va corrida un punto
	bit 5,a		;8808   ; bit 5 de si la figura va corrida un punto?
	jp nz,figura_de_24_en_su_sitio		;880a   ; si: sin correr
	bit 4,a		;880d   ; bit 4 de si la figura va corrida un punto?
	jp z,figura_de_24_a_la_izquierda		;880f   ; no: un punto a la izquierda
figura_de_24_a_la_derecha:		; Un punto a la derecha
	exx			;8812   ; los otros registros llevan el sitio
	scf			;8813   ; por el lado que se abre entra un 1: ahi se ve el fondo
	pop de			;8814   ; dos bytes de la figura
	pop bc			;8815   ; dos bytes de la figura
	ld a,e			;8816
	rra			;8817   ; un punto a la derecha
	rr d		;8818   ; un punto a la derecha
	rr c		;881a   ; un punto a la derecha
	and (hl)			;881c   ; el fondo, por los huecos de la mascara
	ld (hl),a			;881d   ; a la copia
	inc hl			;881e   ; el byte de la derecha
	ld a,d			;881f
	and (hl)			;8820   ; el fondo, por los huecos de la mascara
	ld (hl),a			;8821   ; a la copia
	inc hl			;8822   ; el byte de la derecha
	ld a,c			;8823
	and (hl)			;8824   ; el fondo, por los huecos de la mascara
	ld (hl),a			;8825   ; a la copia
	pop de			;8826   ; dos bytes de la figura
	xor a			;8827   ; y en el dibujo entra un 0
	ld a,d			;8828
	rr b		;8829   ; un punto a la derecha
	rr e		;882b   ; un punto a la derecha
	rra			;882d   ; un punto a la derecha
	or (hl)			;882e   ; y encima, el dibujo
	ld (hl),a			;882f   ; a la copia
	dec hl			;8830   ; el byte de la izquierda
	ld a,e			;8831
	or (hl)			;8832   ; y encima, el dibujo
	ld (hl),a			;8833   ; a la copia
	dec hl			;8834   ; el byte de la izquierda
	ld a,b			;8835
	or (hl)			;8836   ; y encima, el dibujo
	ld (hl),a			;8837   ; a la copia
	ld bc,00020h		;8838   ; la linea de abajo
	add hl,bc			;883b   ; HL + la linea de abajo
	exx			;883c   ; los otros registros llevan el sitio
	djnz figura_de_24_a_la_derecha		;883d   ; repite desde 0x8812, B vueltas: los otros registros llevan el sitio
	jp figura_pintada		;883f   ; devuelve la pila
figura_de_24_a_la_izquierda:		; Un punto a la izquierda
	exx			;8842   ; los otros registros llevan el sitio
	scf			;8843   ; por el lado que se abre entra un 1: ahi se ve el fondo
	pop de			;8844   ; dos bytes de la figura
	pop bc			;8845   ; dos bytes de la figura
	ld a,e			;8846
	rl c		;8847   ; un punto a la izquierda
	rl d		;8849   ; un punto a la izquierda
	rla			;884b   ; un punto a la izquierda
	and (hl)			;884c   ; el fondo, por los huecos de la mascara
	ld (hl),a			;884d   ; a la copia
	inc hl			;884e   ; el byte de la derecha
	ld a,d			;884f
	and (hl)			;8850   ; el fondo, por los huecos de la mascara
	ld (hl),a			;8851   ; a la copia
	inc hl			;8852   ; el byte de la derecha
	ld a,c			;8853
	and (hl)			;8854   ; el fondo, por los huecos de la mascara
	ld (hl),a			;8855   ; a la copia
	pop de			;8856   ; dos bytes de la figura
	xor a			;8857   ; y en el dibujo entra un 0
	rl d		;8858   ; un punto a la izquierda
	rl e		;885a   ; un punto a la izquierda
	rl b		;885c   ; un punto a la izquierda
	ld a,d			;885e
	or (hl)			;885f   ; y encima, el dibujo
	ld (hl),a			;8860   ; a la copia
	dec hl			;8861   ; el byte de la izquierda
	ld a,e			;8862
	or (hl)			;8863   ; y encima, el dibujo
	ld (hl),a			;8864   ; a la copia
	dec hl			;8865   ; el byte de la izquierda
	ld a,b			;8866
	or (hl)			;8867   ; y encima, el dibujo
	ld (hl),a			;8868   ; a la copia
	ld bc,00020h		;8869   ; la linea de abajo
	add hl,bc			;886c   ; HL + la linea de abajo
	exx			;886d   ; los otros registros llevan el sitio
	djnz figura_de_24_a_la_izquierda		;886e   ; repite desde 0x8842, B vueltas: los otros registros llevan el sitio
	jp figura_pintada		;8870   ; devuelve la pila
figura_de_24_en_su_sitio:		; Sin correr
	exx			;8873   ; los otros registros llevan el sitio
	pop de			;8874   ; dos bytes de la figura
	pop bc			;8875   ; dos bytes de la figura
	ld a,e			;8876
	and (hl)			;8877   ; el fondo, por los huecos de la mascara
	ld (hl),a			;8878   ; a la copia
	inc hl			;8879   ; el byte de la derecha
	ld a,d			;887a
	and (hl)			;887b   ; el fondo, por los huecos de la mascara
	ld (hl),a			;887c   ; a la copia
	inc hl			;887d   ; el byte de la derecha
	ld a,c			;887e
	and (hl)			;887f   ; el fondo, por los huecos de la mascara
	ld (hl),a			;8880   ; a la copia
	pop de			;8881   ; dos bytes de la figura
	ld a,d			;8882
	or (hl)			;8883   ; y encima, el dibujo
	ld (hl),a			;8884   ; a la copia
	dec hl			;8885   ; el byte de la izquierda
	ld a,e			;8886
	or (hl)			;8887   ; y encima, el dibujo
	ld (hl),a			;8888   ; a la copia
	dec hl			;8889   ; el byte de la izquierda
	ld a,b			;888a
	or (hl)			;888b   ; y encima, el dibujo
	ld (hl),a			;888c   ; a la copia
	ld bc,00020h		;888d   ; la linea de abajo
	add hl,bc			;8890   ; HL + la linea de abajo
	exx			;8891   ; los otros registros llevan el sitio
	djnz figura_de_24_en_su_sitio		;8892   ; repite desde 0x8873, B vueltas: los otros registros llevan el sitio
	jp figura_pintada		;8894   ; devuelve la pila
figura_de_16:		; Dos bytes de ancho
	ld a,(0a485h)		;8897   ; si la figura va corrida un punto
	bit 5,a		;889a   ; bit 5 de si la figura va corrida un punto?
	jp nz,figura_de_16_en_su_sitio		;889c   ; si: sin correr
	bit 4,a		;889f   ; bit 4 de si la figura va corrida un punto?
	jr z,figura_de_16_a_la_izquierda		;88a1   ; no: un punto a la izquierda
figura_de_16_a_la_derecha:		; Un punto a la derecha
	exx			;88a3   ; los otros registros llevan el sitio
	scf			;88a4   ; por el lado que se abre entra un 1: ahi se ve el fondo
	pop de			;88a5   ; dos bytes de la figura
	pop bc			;88a6   ; dos bytes de la figura
	ld a,e			;88a7
	rra			;88a8   ; un punto a la derecha
	rr d		;88a9   ; un punto a la derecha
	and (hl)			;88ab   ; el fondo, por los huecos de la mascara
	ld (hl),a			;88ac   ; a la copia
	inc hl			;88ad   ; el byte de la derecha
	ld a,d			;88ae
	and (hl)			;88af   ; el fondo, por los huecos de la mascara
	ld (hl),a			;88b0   ; a la copia
	xor a			;88b1   ; y en el dibujo entra un 0
	ld a,b			;88b2
	rr c		;88b3   ; un punto a la derecha
	rra			;88b5   ; un punto a la derecha
	or (hl)			;88b6   ; y encima, el dibujo
	ld (hl),a			;88b7   ; a la copia
	dec hl			;88b8   ; el byte de la izquierda
	ld a,c			;88b9
	or (hl)			;88ba   ; y encima, el dibujo
	ld (hl),a			;88bb   ; a la copia
	ld bc,00020h		;88bc   ; la linea de abajo
	add hl,bc			;88bf   ; HL + la linea de abajo
	exx			;88c0   ; los otros registros llevan el sitio
	djnz figura_de_16_a_la_derecha		;88c1   ; repite desde 0x88A3, B vueltas: los otros registros llevan el sitio
	jp figura_pintada		;88c3   ; devuelve la pila
figura_de_16_a_la_izquierda:		; Un punto a la izquierda
	exx			;88c6   ; los otros registros llevan el sitio
	scf			;88c7   ; por el lado que se abre entra un 1: ahi se ve el fondo
	pop de			;88c8   ; dos bytes de la figura
	pop bc			;88c9   ; dos bytes de la figura
	ld a,e			;88ca
	rl d		;88cb   ; un punto a la izquierda
	rla			;88cd   ; un punto a la izquierda
	and (hl)			;88ce   ; el fondo, por los huecos de la mascara
	ld (hl),a			;88cf   ; a la copia
	inc hl			;88d0   ; el byte de la derecha
	ld a,d			;88d1
	and (hl)			;88d2   ; el fondo, por los huecos de la mascara
	ld (hl),a			;88d3   ; a la copia
	xor a			;88d4   ; y en el dibujo entra un 0
	rl b		;88d5   ; un punto a la izquierda
	rl c		;88d7   ; un punto a la izquierda
	ld a,b			;88d9
	or (hl)			;88da   ; y encima, el dibujo
	ld (hl),a			;88db   ; a la copia
	dec hl			;88dc   ; el byte de la izquierda
	ld a,c			;88dd
	or (hl)			;88de   ; y encima, el dibujo
	ld (hl),a			;88df   ; a la copia
	ld bc,00020h		;88e0   ; la linea de abajo
	add hl,bc			;88e3   ; HL + la linea de abajo
	exx			;88e4   ; los otros registros llevan el sitio
	djnz figura_de_16_a_la_izquierda		;88e5   ; repite desde 0x88C6, B vueltas: los otros registros llevan el sitio
	jp figura_pintada		;88e7   ; devuelve la pila
figura_de_16_en_su_sitio:		; Sin correr
	ld a,b			;88ea   ; la tabla de figuras, a A
	exx			;88eb   ; los otros registros llevan el sitio
	ld b,a			;88ec   ; la tabla de figuras, a B
figura_de_16_en_su_sitio_1:
	pop de			;88ed   ; dos bytes de la figura
	ld a,e			;88ee
	and (hl)			;88ef   ; el fondo, por los huecos de la mascara
	ld (hl),a			;88f0   ; a la copia
	inc hl			;88f1   ; el byte de la derecha
	ld a,d			;88f2
	and (hl)			;88f3   ; el fondo, por los huecos de la mascara
	ld (hl),a			;88f4   ; a la copia
	pop de			;88f5   ; dos bytes de la figura
	ld a,d			;88f6
	or (hl)			;88f7   ; y encima, el dibujo
	ld (hl),a			;88f8   ; a la copia
	dec hl			;88f9   ; el byte de la izquierda
	ld a,e			;88fa
	or (hl)			;88fb   ; y encima, el dibujo
	ld (hl),a			;88fc   ; a la copia
	ld de,00020h		;88fd   ; la linea de abajo
	add hl,de			;8900   ; HL + la linea de abajo
	djnz figura_de_16_en_su_sitio_1		;8901   ; repite desde 0x88ED, B vueltas: dos bytes de la figura
	jp figura_pintada		;8903   ; devuelve la pila
figura_de_8:		; Un byte de ancho
	ld a,b			;8906   ; la tabla de figuras, a A
	exx			;8907   ; los otros registros llevan el sitio
	ld b,a			;8908   ; la tabla de figuras, a B
figura_de_8_1:
	pop de			;8909   ; dos bytes de la figura
	ld a,e			;890a
	and (hl)			;890b   ; el fondo, por los huecos de la mascara
	ld (hl),a			;890c   ; a la copia
	ld a,d			;890d
	or (hl)			;890e   ; y encima, el dibujo
	ld (hl),a			;890f   ; a la copia
	ld de,00020h		;8910   ; la linea de abajo
	add hl,de			;8913   ; HL + la linea de abajo
	djnz figura_de_8_1		;8914   ; repite desde 0x8909, B vueltas: dos bytes de la figura
	jp figura_pintada		;8916   ; devuelve la pila
mueve_a_los_enemigos:		; Las seis fichas; al acabar, las balas
	ld a,007h		;8919   ; seis fichas
	ld (0a43eh),a		;891b   ; guarda una cuenta de paso
	ld ix,0a516h		;891e   ; la ficha del protagonista
	ld iy,0a516h		;8922   ; la ficha del protagonista
el_enemigo_siguiente:		; La ficha de detras
	ld a,(0a43eh)		;8926   ; una cuenta de paso
	dec a			;8929   ; una cuenta de paso - 1
	ld (0a43eh),a		;892a   ; guarda una cuenta de paso
	jp z,mueve_las_balas		;892d   ; si: las ocho
	ld de,0001eh		;8930   ; 30: para sumarlo
	add ix,de		;8933   ; IX, 30 mas: a lo que sigue
	ld a,(ix+000h)		;8935   ; que clase es
	ld c,a			;8938   ; que clase es, a C
	and a			;8939   ; es cero? (que clase es)
	jr z,el_enemigo_siguiente		;893a   ; si: la ficha de detras
	ld a,(ix+005h)		;893c   ; lo que le queda de caer
	and a			;893f   ; es cero? (lo que le queda de caer)
	jr z,que_enemigo_es		;8940   ; si: segun la clase
	dec a			;8942
	ld (ix+005h),a		;8943   ; guarda lo que le queda de caer
	and a			;8946   ; mira si A es cero
	jr nz,que_enemigo_es		;8947   ; no: segun la clase
	ld a,(ix+000h)		;8949   ; que clase es
	cp 00ah		;894c   ; que clase es: 0x0A?
	jr z,el_coche_ha_muerto		;894e   ; si: si ya no le queda aguante
	cp 00bh		;8950   ; que clase es: 0x0B?
	jr z,que_enemigo_es		;8952   ; si: segun la clase
	jr libera_la_ficha		;8954   ; la llena de ceros
el_coche_ha_muerto:		; Si ya no le queda aguante
	ld a,(0a47fh)		;8956   ; el aguante del coche de los gansteres
	and a			;8959   ; es cero? (el aguante del coche de los gansteres)
	jr z,el_coche_ha_muerto_1		;895a   ; si: adelante, a 0x8960: Y entre 100 y 195 vueltas hasta el siguiente
	cp 080h		;895c   ; por debajo de cero: tres bombas ha recibido
	jr c,que_enemigo_es		;895e   ; si: segun la clase
el_coche_ha_muerto_1:
	call sin_coche_enemigo		;8960   ; Y entre 100 y 195 vueltas hasta el siguiente
libera_la_ficha:		; La llena de ceros
	push ix		;8963   ; IX pasa a HL
	pop hl			;8965   ; y ya esta en HL
	ld (hl),000h		;8966
	ld d,h			;8968
	ld e,l			;8969
	inc de			;896a   ; DE al byte siguiente, para la proxima
	ld bc,0001dh		;896b   ; 29 bytes
	ldir		;896e   ; copia BC bytes de HL a DE
	jr el_enemigo_siguiente		;8970   ; la ficha de detras
que_enemigo_es:		; Segun la clase
	ld a,c			;8972   ; que clase es, a A
	cp 004h		;8973   ; que clase es: 4?
	jp z,el_de_la_ventana		;8975   ; si: asomado a una ventana, una caja o una alcantarilla
	cp 014h		;8978   ; que clase es: 0x14?
	jp z,el_de_la_ventana		;897a   ; si: asomado a una ventana, una caja o una alcantarilla
	cp 005h		;897d   ; que clase es: 5?
	jp z,sigue_al_decorado_en_el_suelo		;897f   ; si: la tapa de la alcantarilla y el agachado, tambien
	cp 00ah		;8982   ; que clase es: 0x0A?
	jp z,el_coche_de_los_gansteres		;8984   ; si: cruza la calle, se para, dispara y vuelve
	cp 00bh		;8987   ; que clase es: 0x0B?
	jp nz,el_que_anda		;8989   ; no: A pie por la acera o por el muro
	ld hl,0a534h		;898c   ; la ficha del primer enemigo
	ld a,(hl)			;898f   ; lee la ficha del primer enemigo
	and a			;8990   ; mira si A es cero
	jr z,libera_la_ficha		;8991   ; si: la llena de ceros
	jp el_enemigo_siguiente		;8993   ; la ficha de detras
el_que_anda:		; A pie por la acera o por el muro
	dec (ix+009h)		;8996   ; la espera para agacharse, uno menos
	ld a,(ix+017h)		;8999   ; que esta haciendo
	and a			;899c   ; es cero? (que esta haciendo)
	jr z,anda_y_apunta		;899d   ; si: la espera del disparo y, si esta a la derecha, agacharse
	jp el_agachado		;899f   ; dispara desde el suelo, siempre hacia la izquierda
anda_y_apunta:		; La espera del disparo y, si esta a la derecha, agacharse
	ld a,(ix+008h)		;89a2   ; la espera para disparar
	cp 00ah		;89a5   ; la espera para disparar: 0x0A?
	jp z,apunta_al_protagonista		;89a7   ; si: dispara si lo tiene delante y a su altura
	dec a			;89aa   ; la espera para disparar - 1
	ld (ix+008h),a		;89ab   ; guarda la espera para disparar
	cp 00ah		;89ae   ; la espera para disparar: 0x0A?
	jp c,cuenta_para_disparar		;89b0   ; si: al llegar a cero, sale la bala reservada
	ld a,(ix+009h)		;89b3   ; la espera para agacharse
	and a			;89b6   ; es cero? (la espera para agacharse)
	jr nz,un_paso_del_enemigo		;89b7   ; no: hacia la izquierda
	call al_azar		;89b9   ; tres lecturas de R y un byte de la memoria
	and 020h		;89bc   ; A: solo los bits de 0x20
	add a,004h		;89be   ; A + 4
	ld (ix+009h),a		;89c0   ; guarda la espera para agacharse
	ld a,(ix+01dh)		;89c3   ; si esta en el muro
	ld hl,0a533h		;89c6   ; si esta en el muro
	cp (hl)			;89c9   ; en el muro los dos, o los dos en la acera
	jr nz,un_paso_del_enemigo		;89ca   ; no: hacia la izquierda
	ld a,(ix+001h)		;89cc   ; su columna
	cp 00fh		;89cf   ; a la izquierda del protagonista no se agacha
	jr c,un_paso_del_enemigo		;89d1   ; si: hacia la izquierda
	ld (ix+017h),002h		;89d3   ; que esta haciendo: 2
	ld a,(ix+00fh)		;89d7   ; que figura es
	ld (ix+00eh),a		;89da   ; guarda el dibujo que tenia de pie
	jp el_agachado		;89dd   ; dispara desde el suelo, siempre hacia la izquierda
un_paso_del_enemigo:		; Hacia la izquierda; con el bit 4, hacia la derecha
	bit 4,(ix+006h)		;89e0   ; mira a la derecha?
	jp nz,anda_a_la_derecha		;89e4   ; si: lo mismo hacia el otro lado
	ld a,(0a448h)		;89e7   ; hacia donde corre el decorado
	cp 001h		;89ea   ; hacia donde corre el decorado: 1?
	jr z,a_la_izquierda_con_el_decorado		;89ec   ; si: el protagonista corre hacia el
	bit 5,(ix+013h)		;89ee   ; va en su sitio?
	jr nz,primer_paso_a_la_izquierda		;89f2   ; si: el primero tras volverse
	bit 4,(ix+006h)		;89f4   ; mira a la derecha?
	jr nz,se_vuelve_a_la_izquierda		;89f8   ; si: empieza la lista de dibujos
	bit 7,(ix+018h)		;89fa   ; acaba de salir a la calle?
	jr nz,se_vuelve_a_la_izquierda		;89fe   ; si: empieza la lista de dibujos
	ld l,(ix+01bh)		;8a00   ; por donde va su animacion
	ld h,(ix+01ch)		;8a03   ; por donde va, byte alto
paso_a_la_izquierda:		; El dibujo siguiente de la lista
	ld a,(hl)			;8a06   ; lee si esta en el muro
	cp 0ffh		;8a07   ; es 0xFF?
	jr z,se_vuelve_a_la_izquierda		;8a09   ; si: empieza la lista de dibujos
	ld (ix+00fh),a		;8a0b   ; guarda que figura es
	inc hl			;8a0e   ; HL al byte siguiente de si esta en el muro
	ld (ix+01bh),l		;8a0f   ; guarda por donde va su animacion
	ld (ix+01ch),h		;8a12   ; guarda por donde va, byte alto
medio_paso_a_la_izquierda:		; Dos dibujos por columna: uno en su sitio y otro corrido
	ld a,(ix+013h)		;8a15   ; si va corrido un punto
	and a			;8a18   ; es cero? (si va corrido un punto)
	jr z,medio_paso_a_la_izquierda_1		;8a19   ; si: adelante, a 0x8A21: si va corrido un punto:
	ld (ix+013h),000h		;8a1b   ; si va corrido un punto, a cero
	jr medio_paso_a_la_izquierda_2		;8a1f   ; adelante, a 0x8A25: que figura es
medio_paso_a_la_izquierda_1:
	ld (ix+013h),010h		;8a21   ; si va corrido un punto: 0x10
medio_paso_a_la_izquierda_2:
	ld a,(ix+00fh)		;8a25   ; que figura es
	cp 010h		;8a28   ; que figura es: 0x10?
	jp nz,el_enemigo_siguiente		;8a2a   ; no: la ficha de detras
	bit 4,(ix+013h)		;8a2d   ; va corrido un punto?
	jp z,el_enemigo_siguiente		;8a31   ; no: la ficha de detras
	dec (ix+001h)		;8a34   ; su columna, uno menos
	jp el_enemigo_siguiente		;8a37   ; la ficha de detras
se_vuelve_a_la_izquierda:		; Empieza la lista de dibujos
	res 4,(ix+006h)		;8a3a   ; quita la marca: mira a la derecha
	set 5,(ix+006h)		;8a3e   ; pone la marca: mira a la izquierda
	res 7,(ix+018h)		;8a42   ; quita la marca: acaba de salir a la calle
	ld (ix+013h),000h		;8a46   ; si va corrido un punto, a cero
	ld hl,0a46fh		;8a4a   ; los dibujos del enemigo a la izquierda
	jr paso_a_la_izquierda		;8a4d   ; el dibujo siguiente de la lista
primer_paso_a_la_izquierda:		; El primero tras volverse
	ld (ix+013h),010h		;8a4f   ; si va corrido un punto: 0x10
	jr medio_paso_a_la_izquierda		;8a53   ; dos dibujos por columna
a_la_izquierda_con_el_decorado:		; El protagonista corre hacia el: anda el doble
	bit 4,(ix+006h)		;8a55   ; mira a la derecha?
	jr nz,se_vuelve_a_la_izquierda_corriendo		;8a59   ; si: lo mismo, con el decorado en marcha
	bit 7,(ix+018h)		;8a5b   ; acaba de salir a la calle?
	jr nz,se_vuelve_a_la_izquierda_corriendo		;8a5f   ; si: lo mismo, con el decorado en marcha
	ld l,(ix+01bh)		;8a61   ; por donde va su animacion
	ld h,(ix+01ch)		;8a64   ; por donde va, byte alto
a_la_izquierda_con_el_decorado_1:
	ld a,(hl)			;8a67   ; lee los dibujos del enemigo a la izquierda
	cp 0ffh		;8a68   ; es 0xFF?
	jr z,se_vuelve_a_la_izquierda_corriendo		;8a6a   ; si: lo mismo, con el decorado en marcha
	ld (ix+00fh),a		;8a6c   ; guarda que figura es
	inc hl			;8a6f   ; de dos en dos dibujos: anda el doble
	inc hl			;8a70   ; HL al byte siguiente de los dibujos del enemigo a la izquierda
	ld (ix+01bh),l		;8a71   ; guarda por donde va su animacion
	ld (ix+01ch),h		;8a74   ; guarda por donde va, byte alto
	cp 010h		;8a77   ; 0x10?
	jr nz,a_la_izquierda_con_el_decorado_2		;8a79   ; no: adelante, a 0x8A7E: la ficha de detras
	dec (ix+001h)		;8a7b   ; su columna, uno menos
a_la_izquierda_con_el_decorado_2:
	jp el_enemigo_siguiente		;8a7e   ; la ficha de detras
se_vuelve_a_la_izquierda_corriendo:		; Lo mismo, con el decorado en marcha
	res 4,(ix+006h)		;8a81   ; quita la marca: mira a la derecha
	set 5,(ix+006h)		;8a85   ; pone la marca: mira a la izquierda
	res 7,(ix+018h)		;8a89   ; quita la marca: acaba de salir a la calle
	ld (ix+013h),020h		;8a8d   ; si va corrido un punto: 0x20
	ld hl,0a46fh		;8a91   ; los dibujos del enemigo a la izquierda
	jr a_la_izquierda_con_el_decorado_1		;8a94   ; atras, a 0x8A67: que figura es
anda_a_la_derecha:		; Lo mismo hacia el otro lado
	ld a,(0a448h)		;8a96   ; hacia donde corre el decorado
	cp 002h		;8a99   ; hacia donde corre el decorado: 2?
	jp z,a_la_derecha_con_el_decorado		;8a9b   ; si: lo mismo hacia el otro lado
	bit 5,(ix+006h)		;8a9e   ; mira a la izquierda?
	jr nz,se_vuelve_a_la_derecha		;8aa2   ; si: empieza la lista de dibujos
	bit 7,(ix+018h)		;8aa4   ; acaba de salir a la calle?
	jr nz,se_vuelve_a_la_derecha		;8aa8   ; si: empieza la lista de dibujos
	ld l,(ix+01bh)		;8aaa   ; por donde va su animacion
	ld h,(ix+01ch)		;8aad   ; por donde va, byte alto
anda_a_la_derecha_1:
	ld a,(hl)			;8ab0   ; lee los dibujos del enemigo a la izquierda
	cp 0ffh		;8ab1   ; es 0xFF?
	jr z,se_vuelve_a_la_derecha		;8ab3   ; si: empieza la lista de dibujos
	ld (ix+00fh),a		;8ab5   ; guarda que figura es
	inc hl			;8ab8   ; HL al byte siguiente de los dibujos del enemigo a la izquierda
	ld (ix+01bh),l		;8ab9   ; guarda por donde va su animacion
	ld (ix+01ch),h		;8abc   ; guarda por donde va, byte alto
	ld a,(ix+013h)		;8abf   ; si va corrido un punto
	and a			;8ac2   ; es cero? (si va corrido un punto)
	jr z,anda_a_la_derecha_2		;8ac3   ; si: adelante, a 0x8ACB: si va corrido un punto:
	ld (ix+013h),000h		;8ac5   ; si va corrido un punto, a cero
	jr anda_a_la_derecha_3		;8ac9   ; adelante, a 0x8ACF: que figura es
anda_a_la_derecha_2:
	ld (ix+013h),010h		;8acb   ; si va corrido un punto: 0x10
anda_a_la_derecha_3:
	ld a,(ix+00fh)		;8acf   ; que figura es
	cp 013h		;8ad2   ; que figura es: 0x13?
	jp z,el_enemigo_siguiente		;8ad4   ; si: la ficha de detras
	bit 4,(ix+013h)		;8ad7   ; va corrido un punto?
	jp nz,el_enemigo_siguiente		;8adb   ; si: la ficha de detras
	inc (ix+001h)		;8ade   ; su columna, uno mas
	jp el_enemigo_siguiente		;8ae1   ; la ficha de detras
se_vuelve_a_la_derecha:		; Empieza la lista de dibujos
	set 4,(ix+006h)		;8ae4   ; pone la marca: mira a la derecha
	res 5,(ix+006h)		;8ae8   ; quita la marca: mira a la izquierda
	res 7,(ix+018h)		;8aec   ; quita la marca: acaba de salir a la calle
	ld (ix+013h),010h		;8af0   ; si va corrido un punto: 0x10
	ld hl,0a465h		;8af4   ; los dibujos del enemigo a la derecha
	jr anda_a_la_derecha_1		;8af7   ; atras, a 0x8AB0: que figura es
a_la_derecha_con_el_decorado:		; Lo mismo hacia el otro lado: anda el doble
	bit 5,(ix+006h)		;8af9   ; mira a la izquierda?
	jr nz,se_vuelve_a_la_derecha_corriendo		;8afd   ; si: empieza la lista de dibujos
	bit 7,(ix+018h)		;8aff   ; acaba de salir a la calle?
	jr nz,se_vuelve_a_la_derecha_corriendo		;8b03   ; si: empieza la lista de dibujos
	ld l,(ix+01bh)		;8b05   ; por donde va su animacion
	ld h,(ix+01ch)		;8b08   ; por donde va, byte alto
a_la_derecha_con_el_decorado_1:
	ld a,(hl)			;8b0b   ; lee los dibujos del enemigo a la derecha
	cp 0ffh		;8b0c   ; es 0xFF?
	jr z,se_vuelve_a_la_derecha_corriendo		;8b0e   ; si: empieza la lista de dibujos
	ld (ix+00fh),a		;8b10   ; guarda que figura es
	inc hl			;8b13   ; de dos en dos dibujos: anda el doble
	inc hl			;8b14   ; HL al byte siguiente de los dibujos del enemigo a la derecha
	ld (ix+01bh),l		;8b15   ; guarda por donde va su animacion
	ld (ix+01ch),h		;8b18   ; guarda por donde va, byte alto
	cp 013h		;8b1b   ; 0x13?
	jr z,a_la_derecha_con_el_decorado_2		;8b1d   ; si: adelante, a 0x8B22: la ficha de detras
	inc (ix+001h)		;8b1f   ; su columna, uno mas
a_la_derecha_con_el_decorado_2:
	jp el_enemigo_siguiente		;8b22   ; la ficha de detras
se_vuelve_a_la_derecha_corriendo:		; Empieza la lista de dibujos
	set 4,(ix+006h)		;8b25   ; pone la marca: mira a la derecha
	res 5,(ix+006h)		;8b29   ; quita la marca: mira a la izquierda
	res 7,(ix+018h)		;8b2d   ; quita la marca: acaba de salir a la calle
	ld (ix+013h),020h		;8b31   ; si va corrido un punto: 0x20
	ld hl,0a465h		;8b35   ; los dibujos del enemigo a la derecha
	jr a_la_derecha_con_el_decorado_1		;8b38   ; atras, a 0x8B0B: que figura es
apunta_al_protagonista:		; Dispara si lo tiene delante y a su altura
	ld a,(iy+001h)		;8b3a   ; su columna
	ld b,(ix+001h)		;8b3d   ; su columna
	cp b			;8b40   ; su columna, contra su columna
	jr c,lo_tiene_a_la_izquierda		;8b41   ; si: tiene que estar mirando para alla
	bit 4,(ix+006h)		;8b43   ; mira a la derecha?
	jr nz,a_su_altura		;8b47   ; si: el muro o la acera, los dos en el mismo sitio
no_dispara:		; Vuelve a esperar 40 vueltas
	ld a,028h		;8b49   ; 40 vueltas
	ld (ix+008h),a		;8b4b   ; guarda la espera para disparar
	jp el_enemigo_siguiente		;8b4e   ; la ficha de detras
lo_tiene_a_la_izquierda:		; Tiene que estar mirando para alla
	bit 5,(ix+006h)		;8b51   ; mira a la izquierda?
	jr nz,a_su_altura		;8b55   ; si: el muro o la acera, los dos en el mismo sitio
	jr no_dispara		;8b57   ; vuelve a esperar 40 vueltas
a_su_altura:		; El muro o la acera, los dos en el mismo sitio
	ld a,(ix+01dh)		;8b59   ; si esta en el muro
	ld b,(iy+01dh)		;8b5c   ; si esta en el muro
	cp b			;8b5f   ; si esta en el muro, contra si esta en el muro
	jr nz,no_dispara		;8b60   ; no: vuelve a esperar 40 vueltas
	ld a,(ix+005h)		;8b62   ; lo que le queda de caer
	and a			;8b65   ; es cero? (lo que le queda de caer)
	jr nz,no_dispara		;8b66   ; no: vuelve a esperar 40 vueltas
levanta_el_arma:		; Reserva la bala; saldra dentro de diez vueltas
	ld c,011h		;8b68   ; reservada: todavia no se ve ni avanza
	call reserva_una_bala		;8b6a   ; para un enemigo
	ld a,(0a489h)		;8b6d   ; si hay una bala reservada
	and a			;8b70   ; es cero? (si hay una bala reservada)
	jr nz,levanta_el_arma_1		;8b71   ; no: adelante, a 0x8B73: la espera para disparar, uno menos
levanta_el_arma_1:
	dec (ix+008h)		;8b73   ; la espera para disparar, uno menos
	xor a			;8b76   ; A a cero, para si hay una bala reservada
	ld (0a489h),a		;8b77   ; guarda si hay una bala reservada
	jp el_enemigo_siguiente		;8b7a   ; la ficha de detras
cuenta_para_disparar:		; Al llegar a cero, sale la bala reservada
	ld a,(ix+008h)		;8b7d   ; la espera para disparar
	and a			;8b80   ; es cero? (la espera para disparar)
	jr nz,cuenta_para_disparar_3		;8b81   ; no: adelante, a 0x8BA2: la ficha de detras
	ld iy,0a62dh		;8b83   ; IY deja de ser el protagonista para los enemigos que quedan en esta vuelta
	ld de,0000dh		;8b87   ; 13: para sumarlo
	ld b,004h		;8b8a   ; 4 vueltas
cuenta_para_disparar_1:
	add iy,de		;8b8c   ; IY, 13 mas: a lo que sigue
	ld a,(iy+000h)		;8b8e   ; la clase de la bala
	cp 011h		;8b91   ; la clase de la bala: 0x11?
	jr z,cuenta_para_disparar_2		;8b93   ; si: adelante, a 0x8B9A: la primera reservada que encuentra
	djnz cuenta_para_disparar_1		;8b95   ; repite desde 0x8B8C, 4 vueltas: la clase de la bala
	jp el_enemigo_siguiente		;8b97   ; la ficha de detras
cuenta_para_disparar_2:
	ld (iy+000h),007h		;8b9a   ; la primera reservada que encuentra, sea de quien sea
	ld (ix+008h),023h		;8b9e   ; la espera para disparar: 0x23
cuenta_para_disparar_3:
	jp el_enemigo_siguiente		;8ba2   ; la ficha de detras
el_de_la_ventana:		; Asomado a una ventana, una caja o una alcantarilla
	cp 014h		;8ba5   ; que clase es: 0x14?
	jr z,abre_la_ventana		;8ba7   ; si: una pieza por vez
	ld a,(ix+017h)		;8ba9   ; que esta haciendo
	cp 003h		;8bac   ; que esta haciendo: 3?
	jr nz,asomado		;8bae   ; no: siempre salta a lo que sigue
abre_la_ventana:		; Una pieza por vez: cerrada, a medias y abierta
	ld l,(ix+019h)		;8bb0   ; su casilla del mapa
	ld h,(ix+01ah)		;8bb3   ; su casilla del mapa, byte alto
	ld a,(hl)			;8bb6   ; lee el byte que toca
	and 03fh		;8bb7   ; A: solo los bits de 0x3F
	cp 016h		;8bb9   ; la ventana abierta del todo
	jr nz,ventana_un_poco_mas		;8bbb   ; no: en vueltas alternas
	ld (ix+000h),004h		;8bbd   ; que clase es: 4
	ld (ix+017h),004h		;8bc1   ; que esta haciendo: 4
	jp el_enemigo_siguiente		;8bc5   ; la ficha de detras
ventana_un_poco_mas:		; En vueltas alternas
	inc a			;8bc8   ; la pieza siguiente es la misma ventana, mas abierta
	ld c,a			;8bc9
	ld a,(ix+015h)		;8bca   ; la vuelta alterna
	and a			;8bcd   ; es cero? (la vuelta alterna)
	jr z,ventana_un_poco_mas_1		;8bce   ; si: adelante, a 0x8BD7: la vuelta alterna: 1
	ld (ix+015h),000h		;8bd0   ; la vuelta alterna, a cero
	jp el_enemigo_siguiente		;8bd4   ; la ficha de detras
ventana_un_poco_mas_1:
	ld (ix+015h),001h		;8bd7   ; la vuelta alterna: 1
	ld a,(hl)			;8bdb   ; lee el byte que toca: sin perder las marcas
	and 0c0h		;8bdc   ; sin perder las marcas
	add a,c			;8bde
	ld (hl),a			;8bdf   ; lo guarda donde apunta HL: sin perder las marcas
	jp el_enemigo_siguiente		;8be0   ; la ficha de detras
asomado:		; Siempre salta a lo que sigue
	cp 004h		;8be3   ; que esta haciendo: 4?
	jr sigue_al_decorado		;8be5   ; el asomado se mueve con la casa
hacia_donde_apunta:		; Elige postura y direccion segun donde este el protagonista
	ld a,(ix+001h)		;8be7   ; su columna
	cp 00eh		;8bea   ; justo encima del protagonista, que siempre esta en la 15
	jr z,apunta_hacia_abajo		;8bec   ; si: lo tiene debajo
	cp 010h		;8bee   ; su columna: 0x10?
	jr z,apunta_hacia_abajo		;8bf0   ; si: lo tiene debajo
	cp 00fh		;8bf2   ; su columna: 0x0F?
	jr z,apunta_hacia_abajo		;8bf4   ; si: lo tiene debajo
	ld e,a			;8bf6   ; su columna, a E
	ld a,(ix+002h)		;8bf7   ; su altura
	add a,00ch		;8bfa   ; tiene que estar mas de doce puntos por debajo para apuntar en diagonal
	ld d,(iy+002h)		;8bfc   ; su altura
	cp d			;8bff   ; su altura, contra su altura
	jr nc,apunta_de_lado		;8c00   ; no: el protagonista esta a su altura
	ld a,e			;8c02   ; su columna, a A
	cp 00fh		;8c03   ; su columna: 0x0F?
	jr c,apunta_abajo_a_la_derecha		;8c05   ; si: en diagonal
	ld (ix+00fh),01bh		;8c07   ; que figura es: 0x1B
	ld (ix+006h),060h		;8c0b   ; hacia donde mira: 0x60
hacia_donde_apunta_1:
	ret			;8c0f   ; fin de hacia_donde_apunta
apunta_abajo_a_la_derecha:		; En diagonal
	ld (ix+00fh),01fh		;8c10   ; que figura es: 0x1F
	ld (ix+006h),050h		;8c14   ; hacia donde mira: 0x50
	jr hacia_donde_apunta_1		;8c18   ; atras, a 0x8C0F: que figura es:
apunta_hacia_abajo:		; Lo tiene debajo
	ld (ix+00fh),01dh		;8c1a   ; que figura es: 0x1D
	ld (ix+006h),040h		;8c1e   ; hacia donde mira: 0x40
	jr hacia_donde_apunta_1		;8c22   ; atras, a 0x8C0F: que figura es:
apunta_de_lado:		; El protagonista esta a su altura
	ld a,e			;8c24   ; su columna, a A
	cp 00fh		;8c25   ; su columna: 0x0F?
	jr c,apunta_a_la_derecha		;8c27   ; si: A su altura
	ld (ix+00fh),019h		;8c29   ; que figura es: 0x19
	ld (ix+006h),020h		;8c2d   ; hacia donde mira: 0x20
	jr hacia_donde_apunta_1		;8c31   ; atras, a 0x8C0F: que figura es:
apunta_a_la_derecha:		; A su altura
	ld (ix+00fh),021h		;8c33   ; que figura es: 0x21
	ld (ix+006h),010h		;8c37   ; hacia donde mira: 0x10
	jr hacia_donde_apunta_1		;8c3b   ; atras, a 0x8C0F: que figura es:
sigue_al_decorado:		; El asomado se mueve con la casa: cuenta de cero a tres
	ld a,(0a448h)		;8c3d   ; hacia donde corre el decorado
	and a			;8c40   ; es cero? (hacia donde corre el decorado)
	jr z,dispara_el_asomado		;8c41   ; si: bala, o bomba si la ventana es alta
	cp 002h		;8c43   ; 2?
	jr z,sigue_al_decorado_2		;8c45   ; si: adelante, a 0x8C55: en que cuarto de casilla esta
	ld a,(ix+014h)		;8c47   ; en que cuarto de casilla esta
	inc a			;8c4a   ; en que cuarto de casilla esta + 1
	cp 004h		;8c4b   ; en que cuarto de casilla esta: 4?
	jr nz,sigue_al_decorado_1		;8c4d   ; no: adelante, a 0x8C50: en que cuarto de casilla esta
	xor a			;8c4f   ; A a cero, para en que cuarto de casilla esta
sigue_al_decorado_1:
	ld (ix+014h),a		;8c50   ; guarda en que cuarto de casilla esta
	jr dispara_el_asomado		;8c53   ; bala, o bomba si la ventana es alta
sigue_al_decorado_2:
	ld a,(ix+014h)		;8c55   ; en que cuarto de casilla esta
	dec a			;8c58   ; en que cuarto de casilla esta - 1
	cp 0ffh		;8c59   ; es 0xFF?
	jr nz,sigue_al_decorado_3		;8c5b   ; no: adelante, a 0x8C5F: en que cuarto de casilla esta
	ld a,003h		;8c5d   ; 3, para en que cuarto de casilla esta
sigue_al_decorado_3:
	ld (ix+014h),a		;8c5f   ; guarda en que cuarto de casilla esta
dispara_el_asomado:		; Bala, o bomba si la ventana es alta
	call pon_la_postura		;8c62   ; el dibujo y si va corrido, segun lo que lleve el decorado
	dec (ix+008h)		;8c65   ; la espera para disparar, uno menos
	jp nz,el_enemigo_siguiente		;8c68   ; no: la ficha de detras
	ld c,011h		;8c6b   ; reservada
	call reserva_una_bala		;8c6d   ; para un enemigo
	ld a,(0a489h)		;8c70   ; si no habia sitio, lo intenta en la vuelta siguiente
	and a			;8c73   ; es cero? (si no habia sitio)
	jr nz,lanza_o_dispara		;8c74   ; no: desde arriba, la mitad de las veces suelta una bomba
	inc (ix+008h)		;8c76   ; la espera para disparar, uno mas
	jp el_enemigo_siguiente		;8c79   ; la ficha de detras
lanza_o_dispara:		; Desde arriba, la mitad de las veces suelta una bomba
	ld a,(ix+002h)		;8c7c   ; su altura
	cp 040h		;8c7f   ; solo desde las ventanas altas
	jr nc,dispara_ya		;8c81   ; no: la bala sale en la misma vuelta
	call al_azar		;8c83   ; tres lecturas de R y un byte de la memoria
	and 007h		;8c86   ; A: solo los bits de 7
	cp 004h		;8c88   ; la mitad de las veces
	jr nc,dispara_ya		;8c8a   ; no: la bala sale en la misma vuelta
	ld (iy+000h),032h		;8c8c   ; la clase de la bala: 0x32
	ld (iy+006h),040h		;8c90   ; hacia donde va la bala: 0x40
	ld (iy+008h),02ah		;8c94   ; la figura de la bala: 0x2A
	inc (iy+001h)		;8c98   ; la columna de la bala, uno mas
	call bala_abajo		;8c9b   ; sale de debajo del arma
	ld (ix+008h),028h		;8c9e   ; la espera para disparar: 0x28
	jr otra_espera_del_asomado		;8ca2   ; 40 vueltas hasta el siguiente
salto_perdido:		; Nadie llega aqui
	jp el_enemigo_siguiente		;8ca4   ; la ficha de detras
dispara_ya:		; La bala sale en la misma vuelta
	ld (iy+000h),007h		;8ca7   ; IY es la bala; o el protagonista, si la reserva no llego a mirar nada
otra_espera_del_asomado:		; 40 vueltas hasta el siguiente
	xor a			;8cab   ; A a cero, para si hay una bala reservada
	ld (0a489h),a		;8cac   ; guarda si hay una bala reservada
	ld (ix+008h),028h		;8caf   ; la espera para disparar: 0x28
	jp el_enemigo_siguiente		;8cb3   ; la ficha de detras
pon_la_postura:		; El dibujo y si va corrido, segun lo que lleve el decorado
	call hacia_donde_apunta		;8cb6   ; elige postura y direccion segun donde este el protagonista
	ld a,(0a448h)		;8cb9   ; hacia donde corre el decorado
	cp 002h		;8cbc   ; hacia donde corre el decorado: 2?
	jr z,pon_la_postura_6		;8cbe   ; si: adelante, a 0x8CF2: en que cuarto de casilla esta
	ld a,(ix+014h)		;8cc0   ; en que cuarto de casilla esta
	and a			;8cc3   ; es cero? (en que cuarto de casilla esta)
	jr z,pon_la_postura_4		;8cc4   ; si: adelante, a 0x8CE1: su columna, uno menos
pon_la_postura_1:
	cp 002h		;8cc6   ; 2?
	jr z,pon_la_postura_2		;8cc8   ; si: adelante, a 0x8CD4: que figura es, uno mas
	jr c,pon_la_postura_3		;8cca   ; si: adelante, a 0x8CDC: si va corrido un punto, a cero
	inc (ix+00fh)		;8ccc   ; que figura es, uno mas
	ld (ix+013h),000h		;8ccf   ; si va corrido un punto, a cero
	ret			;8cd3   ; fin de pon_la_postura
pon_la_postura_2:
	inc (ix+00fh)		;8cd4   ; que figura es, uno mas
	ld (ix+013h),010h		;8cd7   ; si va corrido un punto: 0x10
	ret			;8cdb   ; fin de pon_la_postura
pon_la_postura_3:
	ld (ix+013h),000h		;8cdc   ; si va corrido un punto, a cero
	ret			;8ce0   ; fin de pon_la_postura
pon_la_postura_4:
	dec (ix+001h)		;8ce1   ; su columna, uno menos
	ld a,(0a448h)		;8ce4   ; hacia donde corre el decorado
	and a			;8ce7   ; es cero? (hacia donde corre el decorado)
	jr nz,pon_la_postura_5		;8ce8   ; no: adelante, a 0x8CED: si va corrido un punto:
	inc (ix+001h)		;8cea   ; su columna, uno mas
pon_la_postura_5:
	ld (ix+013h),010h		;8ced   ; si va corrido un punto: 0x10
	ret			;8cf1   ; fin de pon_la_postura
pon_la_postura_6:
	ld a,(ix+014h)		;8cf2   ; en que cuarto de casilla esta
	and a			;8cf5   ; es cero? (en que cuarto de casilla esta)
	jr z,pon_la_postura_5		;8cf6   ; si: atras, a 0x8CED: si va corrido un punto:
	cp 003h		;8cf8   ; 3?
	jr nz,pon_la_postura_1		;8cfa   ; no: atras, a 0x8CC6: que figura es, uno mas
	inc (ix+001h)		;8cfc   ; su columna, uno mas
	inc (ix+00fh)		;8cff   ; que figura es, uno mas
	ld (ix+013h),000h		;8d02   ; si va corrido un punto, a cero
	ret			;8d06   ; fin de pon_la_postura
sigue_al_decorado_en_el_suelo:		; La tapa de la alcantarilla y el agachado, tambien
	ld a,(0a448h)		;8d07   ; hacia donde corre el decorado
	and a			;8d0a   ; es cero? (hacia donde corre el decorado)
	jr z,sigue_al_decorado_en_el_suelo_4		;8d0b   ; si: adelante, a 0x8D2C: hacia donde corre el decorado
	cp 002h		;8d0d   ; 2?
	jr z,sigue_al_decorado_en_el_suelo_2		;8d0f   ; si: adelante, a 0x8D1F: en que cuarto de casilla esta
	ld a,(ix+014h)		;8d11   ; en que cuarto de casilla esta
	inc a			;8d14   ; en que cuarto de casilla esta + 1
	cp 004h		;8d15   ; en que cuarto de casilla esta: 4?
	jr nz,sigue_al_decorado_en_el_suelo_1		;8d17   ; no: adelante, a 0x8D1A: en que cuarto de casilla esta
	xor a			;8d19   ; A a cero, para en que cuarto de casilla esta
sigue_al_decorado_en_el_suelo_1:
	ld (ix+014h),a		;8d1a   ; guarda en que cuarto de casilla esta
	jr sigue_al_decorado_en_el_suelo_4		;8d1d   ; adelante, a 0x8D2C: hacia donde corre el decorado
sigue_al_decorado_en_el_suelo_2:
	ld a,(ix+014h)		;8d1f   ; en que cuarto de casilla esta
	dec a			;8d22   ; en que cuarto de casilla esta - 1
	cp 0ffh		;8d23   ; es 0xFF?
	jr nz,sigue_al_decorado_en_el_suelo_3		;8d25   ; no: adelante, a 0x8D29: en que cuarto de casilla esta
	ld a,003h		;8d27   ; 3, para en que cuarto de casilla esta
sigue_al_decorado_en_el_suelo_3:
	ld (ix+014h),a		;8d29   ; guarda en que cuarto de casilla esta
sigue_al_decorado_en_el_suelo_4:
	ld a,(0a448h)		;8d2c   ; hacia donde corre el decorado
	cp 002h		;8d2f   ; hacia donde corre el decorado: 2?
	jr z,sigue_al_decorado_en_el_suelo_10		;8d31   ; si: adelante, a 0x8D73: en que cuarto de casilla esta
	ld a,(ix+014h)		;8d33   ; en que cuarto de casilla esta
	and a			;8d36   ; es cero? (en que cuarto de casilla esta)
	jr z,sigue_al_decorado_en_el_suelo_8		;8d37   ; si: adelante, a 0x8D5D: su columna, uno menos
sigue_al_decorado_en_el_suelo_5:
	cp 002h		;8d39   ; 2?
	jr z,sigue_al_decorado_en_el_suelo_6		;8d3b   ; si: adelante, a 0x8D49: que figura es:
	jr c,sigue_al_decorado_en_el_suelo_7		;8d3d   ; si: adelante, a 0x8D53: que figura es:
	ld (ix+00fh),024h		;8d3f   ; que figura es: 0x24
	ld (ix+013h),000h		;8d43   ; si va corrido un punto, a cero
	jr la_tapa_de_la_alcantarilla		;8d47   ; se queda quieta, o salta y deja salir a uno
sigue_al_decorado_en_el_suelo_6:
	ld (ix+00fh),024h		;8d49   ; que figura es: 0x24
	ld (ix+013h),010h		;8d4d   ; si va corrido un punto: 0x10
	jr la_tapa_de_la_alcantarilla		;8d51   ; se queda quieta, o salta y deja salir a uno
sigue_al_decorado_en_el_suelo_7:
	ld (ix+00fh),023h		;8d53   ; que figura es: 0x23
	ld (ix+013h),000h		;8d57   ; si va corrido un punto, a cero
	jr la_tapa_de_la_alcantarilla		;8d5b   ; se queda quieta, o salta y deja salir a uno
sigue_al_decorado_en_el_suelo_8:
	dec (ix+001h)		;8d5d   ; su columna, uno menos
	ld a,(0a448h)		;8d60   ; hacia donde corre el decorado
	and a			;8d63   ; es cero? (hacia donde corre el decorado)
	jr nz,sigue_al_decorado_en_el_suelo_9		;8d64   ; no: adelante, a 0x8D69: que figura es:
	inc (ix+001h)		;8d66   ; su columna, uno mas
sigue_al_decorado_en_el_suelo_9:
	ld (ix+00fh),023h		;8d69   ; que figura es: 0x23
	ld (ix+013h),010h		;8d6d   ; si va corrido un punto: 0x10
	jr la_tapa_de_la_alcantarilla		;8d71   ; se queda quieta, o salta y deja salir a uno
sigue_al_decorado_en_el_suelo_10:
	ld a,(ix+014h)		;8d73   ; en que cuarto de casilla esta
	and a			;8d76   ; es cero? (en que cuarto de casilla esta)
	jr z,sigue_al_decorado_en_el_suelo_9		;8d77   ; si: atras, a 0x8D69: que figura es:
	cp 003h		;8d79   ; 3?
	jr nz,sigue_al_decorado_en_el_suelo_5		;8d7b   ; no: atras, a 0x8D39: que figura es:
	inc (ix+001h)		;8d7d   ; su columna, uno mas
	ld (ix+00fh),024h		;8d80   ; que figura es: 0x24
	ld (ix+013h),000h		;8d84   ; si va corrido un punto, a cero
la_tapa_de_la_alcantarilla:		; Se queda quieta, o salta y deja salir a uno
	ld a,(ix+000h)		;8d88   ; que clase es
	cp 002h		;8d8b   ; que clase es: 2?
	ret z			;8d8d   ; sale de la_tapa_de_la_alcantarilla si es igual (que clase es)
	ld a,(ix+017h)		;8d8e   ; que esta haciendo
	cp 008h		;8d91   ; que esta haciendo: 8?
	jp z,el_enemigo_siguiente		;8d93   ; si: la ficha de detras
	ld a,(ix+018h)		;8d96   ; la espera antes de moverse
	and a			;8d99   ; es cero? (la espera antes de moverse)
	jr z,salta_la_tapa		;8d9a   ; si: seis puntos por vuelta hasta salir por arriba
	dec (ix+018h)		;8d9c   ; la espera antes de moverse, uno menos
	jp el_enemigo_siguiente		;8d9f   ; la ficha de detras
salta_la_tapa:		; Seis puntos por vuelta hasta salir por arriba
	ld a,(ix+002h)		;8da2   ; su altura
	sub 006h		;8da5   ; su altura - 6
	ld (ix+002h),a		;8da7   ; guarda su altura
	cp 005h		;8daa   ; su altura: 5?
	jp nc,el_enemigo_siguiente		;8dac   ; no: la ficha de detras
	ld (ix+000h),004h		;8daf   ; que clase es: 4
	ld (ix+017h),004h		;8db3   ; ya es un asomado, en el agujero
	ld a,019h		;8db7   ; 0x19, para la espera para disparar
	ld (ix+008h),a		;8db9   ; guarda la espera para disparar
	ld (ix+002h),068h		;8dbc   ; su altura: 0x68
	jp sigue_al_decorado		;8dc0   ; el asomado se mueve con la casa
el_agachado:		; Dispara desde el suelo, siempre hacia la izquierda
	ld a,(ix+009h)		;8dc3   ; la espera para agacharse
	and a			;8dc6   ; es cero? (la espera para agacharse)
	jr nz,sigue_agachado		;8dc7   ; no: dispara cuando le toca
	call al_azar		;8dc9   ; tres lecturas de R y un byte de la memoria
	and 012h		;8dcc   ; A: solo los bits de 0x12
	add a,005h		;8dce   ; A + 5
	ld (ix+009h),a		;8dd0   ; guarda la espera para agacharse
	ld (ix+017h),000h		;8dd3   ; que esta haciendo, a cero
	ld a,(ix+00eh)		;8dd7   ; el dibujo que tenia de pie
	ld (ix+00fh),a		;8dda   ; guarda que figura es
	ld a,(ix+01dh)		;8ddd   ; si esta en el muro
	and a			;8de0   ; es cero? (si esta en el muro)
	jr nz,el_agachado_1		;8de1   ; no: adelante, a 0x8DEA: su altura:
	ld (ix+002h),05ch		;8de3   ; su altura: 0x5C
	jp anda_y_apunta		;8de7   ; la espera del disparo y, si esta a la derecha, agacharse
el_agachado_1:
	ld (ix+002h),03ch		;8dea   ; su altura: 0x3C
	jp anda_y_apunta		;8dee   ; la espera del disparo y, si esta a la derecha, agacharse
sigue_agachado:		; Dispara cuando le toca
	call sigue_al_decorado_en_el_suelo		;8df1   ; la tapa de la alcantarilla y el agachado, tambien
	ld a,(ix+00fh)		;8df4   ; que figura es
	sub 00eh		;8df7   ; de las figuras 0x23 y 0x24, a las 0x15 y 0x16
	ld (ix+00fh),a		;8df9   ; guarda que figura es
	ld a,(ix+01dh)		;8dfc   ; si esta en el muro
	and a			;8dff   ; es cero? (si esta en el muro)
	jr nz,sigue_agachado_1		;8e00   ; no: adelante, a 0x8E08: su altura:
	ld (ix+002h),063h		;8e02   ; su altura: 0x63
	jr sigue_agachado_2		;8e06   ; adelante, a 0x8E0C: lo que le queda de caer
sigue_agachado_1:
	ld (ix+002h),043h		;8e08   ; su altura: 0x43
sigue_agachado_2:
	ld a,(ix+005h)		;8e0c   ; lo que le queda de caer
	and a			;8e0f   ; es cero? (lo que le queda de caer)
	jp nz,el_enemigo_siguiente		;8e10   ; no: la ficha de detras
	ld a,(ix+008h)		;8e13   ; la espera para disparar
	cp 002h		;8e16   ; la espera para disparar: 2?
	jp z,levanta_el_arma		;8e18   ; si: reserva la bala
	dec (ix+008h)		;8e1b   ; la espera para disparar, uno menos
	jp el_enemigo_siguiente		;8e1e   ; la ficha de detras
el_coche_de_los_gansteres:		; Cruza la calle, se para, dispara y vuelve
	ld a,(ix+017h)		;8e21   ; que esta haciendo
	cp 001h		;8e24   ; que esta haciendo: 1?
	jr nz,el_coche_vuelve		;8e26   ; no: marcha atras hasta el borde izquierdo
	ld a,(ix+001h)		;8e28   ; su columna
	cp 01ah		;8e2b   ; su columna: 0x1A?
	jr z,se_para_a_la_derecha		;8e2d   ; si: A disparar entre 60 y 156 vueltas
	inc (ix+001h)		;8e2f   ; su columna, uno mas
	ld (ix+00fh),02ch		;8e32   ; que figura es: 0x2C
	ld a,(ix+001h)		;8e36   ; su columna
	cp 006h		;8e39   ; cuando ya cabe la mitad de atras
	jr nz,empuja_la_mitad_de_atras		;8e3b   ; no: la otra ficha, a la vez
	ld de,0001eh		;8e3d   ; 30: para sumarlo
	add ix,de		;8e40   ; IX, 30 mas: a lo que sigue
	ld (ix+000h),00bh		;8e42   ; que clase es: 0x0B
	call sale_el_coche		;8e46   ; por la izquierda, con siete de aguante
	inc (ix+001h)		;8e49   ; su columna, uno mas
mitad_de_atras:		; Su dibujo
	ld (ix+00fh),02bh		;8e4c   ; que figura es: 0x2B
	jp el_enemigo_siguiente		;8e50   ; la ficha de detras
empuja_la_mitad_de_atras:		; La otra ficha, a la vez
	jp c,el_enemigo_siguiente		;8e53   ; si: la ficha de detras
	ld ix,0a552h		;8e56   ; la ficha de la mitad de atras del coche
	inc (ix+001h)		;8e5a   ; su columna, uno mas
	jr mitad_de_atras		;8e5d   ; su dibujo
se_para_a_la_derecha:		; A disparar entre 60 y 156 vueltas
	ld (ix+017h),020h		;8e5f   ; que esta haciendo: 0x20
	call al_azar		;8e63   ; tres lecturas de R y un byte de la memoria
	and 060h		;8e66   ; 0, 32, 64 o 96
	ld c,a			;8e68
	add a,03ch		;8e69   ; A + 0x3C
	ld (ix+018h),a		;8e6b   ; guarda lo que le queda de estar parado
	ld (ix+019h),001h		;8e6e   ; si tira bajo, alto o nada: 1
	ld a,c			;8e72
	and 007h		;8e73   ; A: solo los bits de 7
	add a,005h		;8e75   ; A + 5
	ld (ix+01ah),a		;8e77   ; guarda lo que dura la rafaga
	jp el_enemigo_siguiente		;8e7a   ; la ficha de detras
el_coche_vuelve:		; Marcha atras hasta el borde izquierdo
	cp 002h		;8e7d   ; que esta haciendo: 2?
	jr nz,el_coche_dispara		;8e7f   ; no: hacia la derecha desde el borde izquierdo
	ld a,(ix+001h)		;8e81   ; su columna
	cp 006h		;8e84   ; su columna: 6?
	jr z,se_para_a_la_izquierda		;8e86   ; si: A disparar otra vez
	dec (ix+001h)		;8e88   ; su columna, uno menos
	dec (ix+01fh)		;8e8b   ; la columna de la otra mitad, uno menos
	jp el_enemigo_siguiente		;8e8e   ; la ficha de detras
se_para_a_la_izquierda:		; A disparar otra vez
	ld (ix+017h),010h		;8e91   ; que esta haciendo: 0x10
	call al_azar		;8e95   ; tres lecturas de R y un byte de la memoria
	and 060h		;8e98   ; A: solo los bits de 0x60
	ld c,a			;8e9a
	add a,03ch		;8e9b   ; A + 0x3C
	ld (ix+018h),a		;8e9d   ; guarda lo que le queda de estar parado
	ld (ix+019h),001h		;8ea0   ; si tira bajo, alto o nada: 1
	ld a,c			;8ea4
	and 007h		;8ea5   ; A: solo los bits de 7
	add a,005h		;8ea7   ; A + 5
	ld (ix+01ah),a		;8ea9   ; guarda lo que dura la rafaga
	jp el_enemigo_siguiente		;8eac   ; la ficha de detras
el_coche_dispara:		; Hacia la derecha desde el borde izquierdo
	cp 020h		;8eaf   ; que esta haciendo: 0x20?
	jr z,dispara_hacia_la_izquierda		;8eb1   ; si: desde el borde derecho
	dec (ix+018h)		;8eb3   ; lo que le queda de estar parado, uno menos
	jr nz,el_coche_dispara_1		;8eb6   ; no: adelante, a 0x8EBF: lo que dura la rafaga, uno menos
	ld (ix+017h),001h		;8eb8   ; que esta haciendo: 1
	jp el_enemigo_siguiente		;8ebc   ; la ficha de detras
el_coche_dispara_1:
	dec (ix+01ah)		;8ebf   ; lo que dura la rafaga, uno menos
	jr z,cambia_la_rafaga		;8ec2   ; si: cuantas vueltas dura la siguiente
	ld a,(ix+019h)		;8ec4   ; si tira bajo, alto o nada
	and a			;8ec7   ; es cero? (si tira bajo, alto o nada)
	jp z,el_enemigo_siguiente		;8ec8   ; si: la ficha de detras
	cp 001h		;8ecb   ; 1?
	jr nz,rafaga_del_coche_3		;8ecd   ; no: adelante, a 0x8F00: a ras de suelo: le da al tumbado
	ld c,068h		;8ecf   ; bajo: a la altura del cuerpo
el_coche_dispara_2:
	ld h,010h		;8ed1   ; hacia la derecha
	ld l,006h		;8ed3   ; desde detras de su morro
rafaga_del_coche:		; Una bala por vuelta mientras haya sitio
	ld b,004h		;8ed5   ; 4 vueltas
	ld iy,0a62dh		;8ed7   ; las cuatro balas de ellos, menos trece
	ld de,0000dh		;8edb   ; 13: para sumarlo
rafaga_del_coche_1:
	add iy,de		;8ede   ; IY, 13 mas: a lo que sigue
	ld a,(iy+000h)		;8ee0   ; la clase de la bala
	and a			;8ee3   ; es cero? (la clase de la bala)
	jr nz,rafaga_del_coche_2		;8ee4   ; no: adelante, a 0x8EFB
	ld (iy+000h),007h		;8ee6   ; la clase de la bala: 7
	ld (iy+002h),c		;8eea   ; guarda la altura de la bala
	ld (iy+001h),l		;8eed   ; guarda la columna de la bala
	ld (iy+006h),h		;8ef0   ; guarda hacia donde va la bala
	ld (iy+008h),029h		;8ef3   ; la figura de la bala: 0x29
	ld (iy+00ah),020h		;8ef7   ; si la bala va corrida: 0x20
rafaga_del_coche_2:
	djnz rafaga_del_coche_1		;8efb   ; repite desde 0x8EDE, 4 vueltas: la clase de la bala
	jp el_enemigo_siguiente		;8efd   ; la ficha de detras
rafaga_del_coche_3:
	ld c,078h		;8f00   ; a ras de suelo: le da al tumbado
	jr el_coche_dispara_2		;8f02   ; atras, a 0x8ED1: hacia la derecha
dispara_hacia_la_izquierda:		; Desde el borde derecho
	dec (ix+018h)		;8f04   ; lo que le queda de estar parado, uno menos
	jr nz,dispara_hacia_la_izquierda_1		;8f07   ; no: adelante, a 0x8F10: lo que dura la rafaga, uno menos
	ld (ix+017h),002h		;8f09   ; que esta haciendo: 2
	jp el_enemigo_siguiente		;8f0d   ; la ficha de detras
dispara_hacia_la_izquierda_1:
	dec (ix+01ah)		;8f10   ; lo que dura la rafaga, uno menos
	jr z,cambia_la_rafaga		;8f13   ; si: cuantas vueltas dura la siguiente
	ld a,(ix+019h)		;8f15   ; si tira bajo, alto o nada
	and a			;8f18   ; es cero? (si tira bajo, alto o nada)
	jp z,el_enemigo_siguiente		;8f19   ; si: la ficha de detras
	cp 001h		;8f1c   ; 1?
	jr nz,dispara_hacia_la_izquierda_3		;8f1e   ; no: adelante, a 0x8F28: a ras de suelo: le da al tumbado
	ld c,068h		;8f20   ; bajo: a la altura del cuerpo
dispara_hacia_la_izquierda_2:
	ld h,020h		;8f22   ; hacia la izquierda
	ld l,018h		;8f24   ; desde el borde derecho
	jr rafaga_del_coche		;8f26   ; una bala por vuelta mientras haya sitio
dispara_hacia_la_izquierda_3:
	ld c,078h		;8f28   ; a ras de suelo: le da al tumbado
	jr dispara_hacia_la_izquierda_2		;8f2a   ; atras, a 0x8F22: hacia la izquierda
cambia_la_rafaga:		; Cuantas vueltas dura la siguiente: baja, alta o nada
	ld a,(ix+019h)		;8f2c   ; si tira bajo, alto o nada
	and a			;8f2f   ; es cero? (si tira bajo, alto o nada)
	jr z,cambia_la_rafaga_1		;8f30   ; si: adelante, a 0x8F3D: tres lecturas de R y un byte de la memoria
	ld (ix+019h),000h		;8f32   ; si tira bajo, alto o nada, a cero
	ld (ix+01ah),004h		;8f36   ; lo que dura la rafaga: 4
	jp el_enemigo_siguiente		;8f3a   ; la ficha de detras
cambia_la_rafaga_1:
	call al_azar		;8f3d   ; tres lecturas de R y un byte de la memoria
	and 007h		;8f40   ; A: solo los bits de 7
	cp 003h		;8f42   ; 3?
	jr c,cambia_la_rafaga_3		;8f44   ; si: adelante, a 0x8F57: si tira bajo, alto o nada: 1
	ld (ix+019h),002h		;8f46   ; si tira bajo, alto o nada: 2
cambia_la_rafaga_2:
	call al_azar		;8f4a   ; tres lecturas de R y un byte de la memoria
	and 007h		;8f4d   ; A: solo los bits de 7
	add a,002h		;8f4f   ; A + 2
	ld (ix+01ah),a		;8f51   ; guarda lo que dura la rafaga
	jp el_enemigo_siguiente		;8f54   ; la ficha de detras
cambia_la_rafaga_3:
	ld (ix+019h),001h		;8f57   ; si tira bajo, alto o nada: 1
	jr cambia_la_rafaga_2		;8f5b   ; atras, a 0x8F4A: tres lecturas de R y un byte de la memoria
quita_los_que_se_van:		; Enemigos y balas que han salido de la escena
	ld ix,0a516h		;8f5d   ; la ficha del protagonista
	ld de,0001eh		;8f61   ; 30 bytes cada una
	ld b,007h		;8f64   ; 7 vueltas
	call mira_los_bordes		;8f66   ; B fichas de DE bytes
	ld ix,0a5f9h		;8f69   ; las fichas de las balas, menos trece
	ld de,0000dh		;8f6d   ; 13: para sumarlo
	ld b,008h		;8f70   ; 8 vueltas
mira_los_bordes:		; B fichas de DE bytes
	add ix,de		;8f72   ; IX, 13 mas: a lo que sigue
	ld a,(ix+001h)		;8f74   ; su columna
	cp 001h		;8f77   ; su columna: 1?
	jr z,borra_la_ficha		;8f79   ; si: Y deja libre su ventana o su sitio en la cuenta
	cp 01dh		;8f7b   ; su columna: 0x1D?
	jr z,borra_la_ficha		;8f7d   ; si: Y deja libre su ventana o su sitio en la cuenta
	ld a,(ix+000h)		;8f7f   ; que clase es
	cp 032h		;8f82   ; la bomba que cae puede pasarse de abajo
	jr z,mira_los_bordes_1		;8f84   ; si: adelante, a 0x8F8D
	ld a,(ix+002h)		;8f86   ; su altura
	cp 07ch		;8f89   ; su altura: 0x7C?
	jr nc,borra_la_ficha		;8f8b   ; no: Y deja libre su ventana o su sitio en la cuenta
mira_los_bordes_1:
	djnz mira_los_bordes		;8f8d   ; repite desde 0x8F72, 8 vueltas: su columna
	ret			;8f8f   ; fin de mira_los_bordes
resto_8F90:		; La direccion en que miraban: el salto pasa por encima
	bit 5,(ix+006h)		;8f90   ; mira a la izquierda?
	jr z,mira_los_bordes_1		;8f94   ; no: atras, a 0x8F8D
borra_la_ficha:		; Y deja libre su ventana o su sitio en la cuenta
	ld a,(ix+000h)		;8f96   ; que clase es
	cp 004h		;8f99   ; que clase es: 4?
	jr nz,borra_la_ficha_1		;8f9b   ; no: adelante, a 0x8FA5: que clase es
	ld l,(ix+019h)		;8f9d   ; su casilla del mapa
	ld h,(ix+01ah)		;8fa0   ; su casilla del mapa, byte alto
	res 7,(hl)		;8fa3   ; quita el bit 7 de lo que hay en HL
borra_la_ficha_1:
	ld a,(ix+000h)		;8fa5   ; que clase es
	cp 002h		;8fa8   ; que clase es: 2?
	jr nz,borra_la_ficha_2		;8faa   ; no: adelante, a 0x8FB9: cuantos bytes, menos el primero
	ld a,(ix+01dh)		;8fac   ; si esta en el muro
	and a			;8faf   ; es cero? (si esta en el muro)
	jr nz,borra_la_ficha_2		;8fb0   ; no: adelante, a 0x8FB9: cuantos bytes, menos el primero
	ld a,(0a487h)		;8fb2   ; cuantos andan por la acera
	dec a			;8fb5   ; cuantos andan por la acera - 1
	ld (0a487h),a		;8fb6   ; guarda cuantos andan por la acera
borra_la_ficha_2:
	ld a,e			;8fb9
	exx			;8fba   ; cambia al otro juego de registros: cuantos bytes, menos el primero
	ld c,a			;8fbb
	dec c			;8fbc   ; cuantos bytes, menos el primero
	ld b,000h		;8fbd
	push ix		;8fbf   ; IX pasa a HL
	pop hl			;8fc1   ; y ya esta en HL
	ld (hl),000h		;8fc2
	ld d,h			;8fc4
	ld e,l			;8fc5
	inc de			;8fc6   ; DE al byte siguiente, para la proxima
	ldir		;8fc7   ; copia BC bytes de HL a DE
	exx			;8fc9   ; vuelve a los de antes
	jr mira_los_bordes_1		;8fca   ; atras, a 0x8F8D
resto_8FCC:		; Lo mismo para el otro lado
	bit 4,(ix+006h)		;8fcc   ; mira a la derecha?
	jr z,mira_los_bordes_1		;8fd0   ; no: atras, a 0x8F8D
	jr borra_la_ficha		;8fd2   ; Y deja libre su ventana o su sitio en la cuenta
choques:		; Lo que toca al protagonista y lo que tocan sus balas
	ld ix,0a516h		;8fd4   ; la ficha del protagonista
	ld a,(ix+000h)		;8fd8   ; que clase es
	cp 009h		;8fdb   ; que clase es: 9?
	ret z			;8fdd   ; sale de choques si es igual (que clase es)
	ld a,(0a480h)		;8fde   ; si va en su coche
	and a			;8fe1   ; es cero? (si va en su coche)
	jr nz,balas_de_ellos		;8fe2   ; no: las cuatro
	ld iy,0a516h		;8fe4   ; la ficha del protagonista
	ld de,0001eh		;8fe8   ; 30: para sumarlo
	ld b,007h		;8feb   ; 7 vueltas
choques_1:
	add iy,de		;8fed   ; IY, 30 mas: a lo que sigue
	ld a,(iy+000h)		;8fef   ; que clase es
	and a			;8ff2   ; es cero? (que clase es)
	jr z,otro_enemigo		;8ff3   ; si: los siete
	ld a,(iy+005h)		;8ff5   ; lo que le queda de caer
	and a			;8ff8   ; es cero? (lo que le queda de caer)
	jr nz,otro_enemigo		;8ff9   ; no: los siete
	ld a,(ix+001h)		;8ffb   ; su columna
	ld c,(iy+001h)		;8ffe   ; su columna
	cp c			;9001   ; su columna, contra su columna
	jr nz,otro_enemigo		;9002   ; no: los siete
	ld a,(ix+00fh)		;9004   ; que figura es
	cp 00dh		;9007   ; que figura es: 0x0D?
	jr z,choques_2		;9009   ; si: adelante, a 0x9013: tumbado
	cp 00eh		;900b   ; que figura es: 0x0E?
	jr z,choques_2		;900d   ; si: adelante, a 0x9013: tumbado
	ld l,000h		;900f   ; de pie, las dos alturas tal cual
	jr choques_3		;9011   ; adelante, a 0x9015: su altura
choques_2:
	ld l,014h		;9013   ; tumbado: su altura esta veinte puntos mas abajo
choques_3:
	ld a,(ix+002h)		;9015   ; su altura
	sub l			;9018   ; su altura - tumbado
	ld c,(iy+002h)		;9019   ; su altura
	cp c			;901c   ; su altura - tumbado, contra su altura
	jr c,al_reves_y_resta		;901d   ; si: para que la resta salga positiva
choques_4:
	sub c			;901f   ; su altura - tumbado - su altura
	cp 011h		;9020   ; su altura - tumbado - su altura: 0x11?
	jr nc,otro_enemigo		;9022   ; no: los siete
	ld a,009h		;9024   ; 9, para que clase es
	ld (ix+000h),a		;9026   ; guarda que clase es
	ld (0a48dh),a		;9029   ; guarda la cuenta de deshacer la escena
	ld a,(ix+01eh)		;902c   ; la clase del primer enemigo
	cp 00ah		;902f   ; la clase del primer enemigo: 0x0A?
	jr nz,choques_5		;9031   ; no: adelante, a 0x9036: la espera entre sus disparos
	call sin_coche_enemigo		;9033   ; Y entre 100 y 195 vueltas hasta el siguiente
choques_5:
	ld a,002h		;9036   ; 2, para la espera entre sus disparos
	ld (0a48ah),a		;9038   ; guarda la espera entre sus disparos
	jr otro_enemigo		;903b   ; los siete
al_reves_y_resta:		; Para que la resta salga positiva
	ld l,a			;903d   ; su altura - tumbado, a L
	ld a,c			;903e   ; su altura, a A
	ld c,l			;903f   ; su altura - tumbado, a C
	jr choques_4		;9040   ; atras, a 0x901F: que clase es
otro_enemigo:		; Los siete
	djnz choques_1		;9042   ; repite desde 0x8FED, 7 vueltas: que clase es
balas_de_ellos:		; Las cuatro
	ld a,(ix+000h)		;9044   ; que clase es
	cp 009h		;9047   ; que clase es: 9?
	ret z			;9049   ; sale de balas_de_ellos si es igual (que clase es)
	ld iy,0a62dh		;904a   ; las cuatro balas de ellos, menos trece
	ld b,004h		;904e   ; 4 vueltas
balas_de_ellos_1:
	ld de,0000dh		;9050   ; 13: para sumarlo
	add iy,de		;9053   ; IY, 13 mas: a lo que sigue
	ld a,(iy+000h)		;9055   ; la clase de la bala
	and a			;9058   ; es cero? (la clase de la bala)
	jr z,otra_bala_de_ellos		;9059   ; si: la siguiente
	cp 006h		;905b   ; 6?
	jr z,le_toca_el_fuego		;905d   ; si: en su misma columna
	cp 007h		;905f   ; 7?
	jr z,le_toca_una_bala		;9061   ; si: desde el coche, solo si se asoma a disparar
otra_bala_de_ellos:		; La siguiente
	djnz balas_de_ellos_1		;9063   ; repite desde 0x9050, 4 vueltas: la clase de la bala
	jp mis_balas		;9065   ; contra cada enemigo
le_toca_el_fuego:		; En su misma columna
	ld a,(ix+001h)		;9068   ; su columna
	ld c,(iy+001h)		;906b   ; la columna de la bala
	cp c			;906e   ; su columna, contra la columna de la bala
	jr nz,otra_bala_de_ellos		;906f   ; no: la siguiente
	ld a,(ix+002h)		;9071   ; su altura
	ld c,(iy+002h)		;9074   ; la altura de la bala
	cp c			;9077   ; su altura, contra la altura de la bala
	jr c,le_toca_el_fuego_1		;9078   ; si: adelante, a 0x907C
	jr bala_en_el_blanco		;907a   ; en el coche, lo deja a punto de perderlo
le_toca_el_fuego_1:
	ld e,a			;907c   ; su altura, a E
	ld a,c			;907d   ; la altura de la bala, a A
	sub e			;907e   ; la altura de la bala - su altura
	cp 010h		;907f   ; la altura de la bala - su altura: 0x10?
	jr nc,otra_bala_de_ellos		;9081   ; no: la siguiente
	jr bala_en_el_blanco		;9083   ; en el coche, lo deja a punto de perderlo
le_toca_una_bala:		; Desde el coche, solo si se asoma a disparar
	ld a,(0a480h)		;9085   ; si va en su coche
	and a			;9088   ; es cero? (si va en su coche)
	jr z,le_toca_una_bala_1		;9089   ; si: adelante, a 0x9092: su columna
	ld a,(0a450h)		;908b   ; el mando
	bit 4,a		;908e   ; bit 4 del mando?
	jr z,mis_balas		;9090   ; no: contra cada enemigo
le_toca_una_bala_1:
	ld a,(ix+001h)		;9092   ; su columna
	inc a			;9095   ; su columna + 1
	ld c,(iy+001h)		;9096   ; la columna de la bala
	cp c			;9099   ; su columna, contra la columna de la bala
	jr z,le_toca_una_bala_2		;909a   ; si: adelante, a 0x909E: su altura
	jr otra_bala_de_ellos		;909c   ; la siguiente
le_toca_una_bala_2:
	ld a,(ix+002h)		;909e   ; su altura
	ld c,(iy+002h)		;90a1   ; la altura de la bala
	add a,00fh		;90a4   ; su altura + 0x0F
	cp c			;90a6   ; su altura, contra la altura de la bala
	jr z,bala_en_el_blanco		;90a7   ; si: en el coche, lo deja a punto de perderlo
	jr c,muere_de_un_tiro_2		;90a9   ; si: adelante, a 0x90E8
le_toca_una_bala_3:
	sub c			;90ab   ; su altura - la altura de la bala
	cp 011h		;90ac   ; su altura - la altura de la bala: 0x11?
	jr nc,otra_bala_de_ellos		;90ae   ; no: la siguiente
	ld d,a			;90b0   ; su altura - la altura de la bala, a D
	ld a,(0a480h)		;90b1   ; si va en su coche
	and a			;90b4   ; es cero? (si va en su coche)
	jr z,bala_en_el_blanco		;90b5   ; si: en el coche, lo deja a punto de perderlo
	ld a,d			;90b7   ; su altura - la altura de la bala, a A
	cp 004h		;90b8   ; su altura - la altura de la bala: 4?
	jr nc,otra_bala_de_ellos		;90ba   ; no: la siguiente
bala_en_el_blanco:		; En el coche, lo deja a punto de perderlo; a pie, muere
	ld a,(0a480h)		;90bc   ; si va en su coche
	and a			;90bf   ; es cero? (si va en su coche)
	jr z,muere_de_un_tiro		;90c0   ; si: lo marca y para los disparos
	ld hl,00014h		;90c2   ; veinte vueltas y se queda sin el
	ld (0a481h),hl		;90c5   ; guarda lo que le queda al coche
	jr otra_bala_de_ellos		;90c8   ; la siguiente
muere_de_un_tiro:		; Lo marca y para los disparos
	ld a,009h		;90ca   ; 9, para que clase es
	ld (ix+000h),a		;90cc   ; guarda que clase es
	ld (0a48dh),a		;90cf   ; guarda la cuenta de deshacer la escena
	ld (iy+000h),000h		;90d2   ; la clase de la bala, a cero
	ld a,(ix+01eh)		;90d6   ; la clase del primer enemigo
	cp 00ah		;90d9   ; la clase del primer enemigo: 0x0A?
	jr nz,muere_de_un_tiro_1		;90db   ; no: adelante, a 0x90E0: la espera entre sus disparos
	call sin_coche_enemigo		;90dd   ; Y entre 100 y 195 vueltas hasta el siguiente
muere_de_un_tiro_1:
	ld a,002h		;90e0   ; 2, para la espera entre sus disparos
	ld (0a48ah),a		;90e2   ; guarda la espera entre sus disparos
	jp otra_bala_de_ellos		;90e5   ; la siguiente
muere_de_un_tiro_2:
	ld d,a			;90e8   ; su altura, a D
	ld a,c			;90e9   ; la altura de la bala, a A
	ld c,d			;90ea   ; su altura, a C
	jr le_toca_una_bala_3		;90eb   ; atras, a 0x90AB: si va en su coche
mis_balas:		; Contra cada enemigo
	ld ix,0a5f9h		;90ed   ; las fichas de las balas, menos trece
	ld c,004h		;90f1   ; cuatro balas
una_de_mis_balas:		; Con las siete fichas
	ld de,0000dh		;90f3   ; 13: para sumarlo
	add ix,de		;90f6   ; IX, 13 mas: a lo que sigue
	ld a,(ix+000h)		;90f8   ; la clase de la bala
	and a			;90fb   ; es cero? (la clase de la bala)
	jp z,mi_bala_siguiente		;90fc   ; si: la de detras
	ld iy,0a516h		;90ff   ; la ficha del protagonista
	ld b,007h		;9103
una_de_mis_balas_1:
	ld de,0001eh		;9105   ; 30: para sumarlo
	add iy,de		;9108   ; IY, 30 mas: a lo que sigue
	ld a,(iy+000h)		;910a   ; que clase es
	and a			;910d   ; es cero? (que clase es)
	jp z,enemigo_siguiente_de_la_bala		;910e   ; si: la ficha de detras
	cp 00bh		;9111   ; 0x0B?
	jp z,enemigo_siguiente_de_la_bala		;9113   ; si: la ficha de detras
	ld a,(iy+005h)		;9116   ; lo que le queda de caer
	and a			;9119   ; es cero? (lo que le queda de caer)
	jp nz,enemigo_siguiente_de_la_bala		;911a   ; no: la ficha de detras
	ld l,(ix+001h)		;911d   ; la columna de la bala
	ld a,(iy+001h)		;9120   ; su columna
	inc a			;9123   ; su columna + 1
	cp l			;9124   ; su columna, contra la columna de la bala
	jr z,una_de_mis_balas_2		;9125   ; si: adelante, a 0x912C: que clase es
	inc a			;9127   ; su columna + 1
	cp l			;9128   ; su columna, contra la columna de la bala
	jp nz,enemigo_siguiente_de_la_bala		;9129   ; no: la ficha de detras
una_de_mis_balas_2:
	ld a,(iy+000h)		;912c   ; que clase es
	cp 00ah		;912f   ; que clase es: 0x0A?
	jp z,le_da_al_coche		;9131   ; si: solo el fuego y las bombas
	ld l,(ix+002h)		;9134   ; la altura de la bala
	ld a,(iy+002h)		;9137   ; su altura
	add a,00fh		;913a   ; su altura + 0x0F
	cp l			;913c   ; su altura, contra la altura de la bala
	jr z,bala_acertada		;913d   ; si: la bala se gasta
	jr c,al_reves_y_resta_2		;913f   ; si: lo mismo, con los otros registros
distancia_en_altura:		; Menos de seis puntos
	sub l			;9141
	cp 006h		;9142   ; 6?
	jr nc,enemigo_siguiente_de_la_bala		;9144   ; no: la ficha de detras
bala_acertada:		; La bala se gasta; el fuego no
	ld a,(ix+000h)		;9146   ; la clase de la bala
	cp 006h		;9149   ; la clase de la bala: 6?
	jr z,enemigo_alcanzado		;914b   ; si: siete vueltas cayendo, y doce mas de coche
	cp 032h		;914d   ; la clase de la bala: 0x32?
	jr z,enemigo_alcanzado		;914f   ; si: siete vueltas cayendo, y doce mas de coche
	ld (ix+000h),000h		;9151   ; la clase de la bala, a cero
	ld a,(iy+000h)		;9155   ; que clase es
	cp 00ah		;9158   ; que clase es: 0x0A?
	jr z,enemigo_siguiente_de_la_bala		;915a   ; si: la ficha de detras
enemigo_alcanzado:		; Siete vueltas cayendo, y doce mas de coche
	ld a,(iy+000h)		;915c   ; que clase es
	cp 00ah		;915f   ; que clase es: 0x0A?
	jr z,le_da_al_coche		;9161   ; si: solo el fuego y las bombas
	ld a,007h		;9163   ; 7, para lo que le queda de caer
	ld (iy+005h),a		;9165   ; guarda lo que le queda de caer
	ld hl,(0a481h)		;9168   ; lo que le queda al coche
	ld de,0000ch		;916b   ; 12: para sumarlo
	add hl,de			;916e   ; lo que le queda al coche + 12: para sumarlo
	ld (0a481h),hl		;916f   ; guarda lo que le queda al coche
	ld a,(iy+000h)		;9172   ; que clase es
	cp 002h		;9175   ; que clase es: 2?
	jr nz,enemigo_alcanzado_1		;9177   ; no: adelante, a 0x9186: la clase de la bala
	ld a,(iy+01dh)		;9179   ; si esta en el muro
	and a			;917c   ; es cero? (si esta en el muro)
	jr nz,enemigo_alcanzado_1		;917d   ; no: adelante, a 0x9186: la clase de la bala
	ld a,(0a487h)		;917f   ; cuantos andan por la acera
	dec a			;9182   ; cuantos andan por la acera - 1
	ld (0a487h),a		;9183   ; guarda cuantos andan por la acera
enemigo_alcanzado_1:
	ld a,(ix+000h)		;9186   ; la clase de la bala
	cp 032h		;9189   ; la clase de la bala: 0x32?
	jr z,mi_bala_siguiente		;918b   ; si: la de detras
	ld a,(iy+00bh)		;918d   ; la marca de su bala
	ld e,(iy+00ch)		;9190   ; donde esta su bala
	ld d,(iy+00dh)		;9193   ; donde esta su bala, byte alto
	push de			;9196   ; DE pasa a IY
	pop iy		;9197   ; y ya esta en IY
	ld e,(iy+00bh)		;9199   ; la marca de su bala
	cp e			;919c   ; la marca de su bala, contra la marca de su bala
	jr nz,mi_bala_siguiente		;919d   ; no: la de detras
	ld a,(iy+009h)		;919f   ; la espera para agacharse
	cp 00ah		;91a2   ; la espera para agacharse: 0x0A?
	jr nc,mi_bala_siguiente		;91a4   ; no: la de detras
	ld (iy+000h),000h		;91a6   ; que clase es, a cero
	jr mi_bala_siguiente		;91aa   ; la de detras
al_reves_y_resta_2:		; Lo mismo, con los otros registros
	ld h,a			;91ac   ; su altura, a H
	ld a,l			;91ad   ; la altura de la bala, a A
	ld l,h			;91ae   ; su altura, a L
	jr distancia_en_altura		;91af   ; menos de seis puntos
enemigo_siguiente_de_la_bala:		; La ficha de detras
	dec b			;91b1
	jp nz,una_de_mis_balas_1		;91b2   ; no: atras, a 0x9105: que clase es
mi_bala_siguiente:		; La de detras
	dec c			;91b5
	jp nz,una_de_mis_balas		;91b6   ; no: con las siete fichas
	ret			;91b9   ; fin de mi_bala_siguiente
le_da_al_coche:		; Solo el fuego y las bombas; tres le bastan
	ld a,(ix+000h)		;91ba   ; la clase de la bala
	cp 006h		;91bd   ; la clase de la bala: 6?
	jr z,le_da_al_coche_1		;91bf   ; si: adelante, a 0x91C4: el aguante del coche de los gansteres
	cp 032h		;91c1   ; la clase de la bala: 0x32?
	ret nz			;91c3   ; sale de le_da_al_coche si no es igual
le_da_al_coche_1:
	ld a,(0a47fh)		;91c4   ; el aguante del coche de los gansteres
	sub 003h		;91c7   ; siete de aguante: a la tercera se queda en menos dos
	ld (0a47fh),a		;91c9   ; guarda el aguante del coche de los gansteres
	ld a,00fh		;91cc   ; quince vueltas parpadeando, sin que le entre otra
	ld (iy+005h),a		;91ce   ; guarda lo que le queda de caer
	ld iy,0a552h		;91d1   ; la ficha de la mitad de atras del coche
	ld (iy+005h),a		;91d5   ; guarda lo que le queda de caer
	ret			;91d8   ; fin de le_da_al_coche
sin_coche_enemigo:		; Y entre 100 y 195 vueltas hasta el siguiente
	xor a			;91d9   ; A a cero, para si ya hay una bomba suya
	ld (0a483h),a		;91da   ; guarda si ya hay una bomba suya
	ld (0a47fh),a		;91dd   ; guarda el aguante del coche de los gansteres
	call al_azar		;91e0   ; tres lecturas de R y un byte de la memoria
	and 05fh		;91e3   ; A: solo los bits de 0x5F
	add a,064h		;91e5   ; A + 0x64
	ld (0a47eh),a		;91e7   ; guarda lo que falta para el coche de los gansteres
	ret			;91ea   ; fin de sin_coche_enemigo
mueve_las_balas:		; Las ocho; antes, deja sonar el disparo pendiente
	ld a,(0a368h)		;91eb   ; el disparo que suena
	cp 0ffh		;91ee   ; es 0xFF? (el disparo que suena)
	jr nz,mueve_las_balas_1		;91f0   ; no: adelante, a 0x91FE: las fichas de las balas, menos trece
	ld a,(ix+009h)		;91f2   ; IX es la ficha del sexto enemigo: si esta libre, un cero, y suena ya
	cp 005h		;91f5   ; IX es la ficha del sexto enemigo: 5?
	jr nc,mueve_las_balas_1		;91f7   ; no: adelante, a 0x91FE: las fichas de las balas, menos trece
	ld a,001h		;91f9   ; 1, para el disparo que suena
	ld (0a368h),a		;91fb   ; guarda el disparo que suena
mueve_las_balas_1:
	ld ix,0a5f9h		;91fe   ; las fichas de las balas, menos trece
	ld b,008h		;9202   ; 8 vueltas
una_bala:		; Segun su clase
	ld de,0000dh		;9204   ; 13: para sumarlo
	add ix,de		;9207   ; IX, 13 mas: a lo que sigue
	ld a,(ix+000h)		;9209   ; la clase de la bala
	and a			;920c   ; es cero? (la clase de la bala)
	jr z,bala_siguiente		;920d   ; si: la de detras
	cp 006h		;920f   ; 6?
	jp z,el_fuego		;9211   ; si: arde y se corre con el decorado hasta que se apaga
	cp 007h		;9214   ; 7?
	jp z,la_bala_avanza		;9216   ; si: ocho puntos por vuelta
	cp 032h		;9219   ; 0x32?
	jp z,cae_la_bomba		;921b   ; si: hasta el suelo, y ahi arde
bala_siguiente:		; La de detras
	djnz una_bala		;921e   ; repite desde 0x9204, 8 vueltas: la clase de la bala
	ret			;9220   ; fin de bala_siguiente
el_fuego:		; Arde y se corre con el decorado hasta que se apaga
	ld (ix+00ah),020h		;9221   ; si la bala va corrida: 0x20
	ld a,(ix+007h)		;9225   ; lo que le queda al fuego
	and a			;9228   ; es cero? (lo que le queda al fuego)
	jp nz,sigue_el_fuego		;9229   ; no: una vuelta menos
	ld (ix+000h),a		;922c   ; guarda la clase de la bala
	push ix		;922f   ; IX pasa a HL
	pop hl			;9231   ; y ya esta en HL
	ld de,0a606h		;9232   ; sus cuatro balas
	sbc hl,de		;9235   ; HL - sus cuatro balas
	ld a,l			;9237
	cp 034h		;9238   ; los cuatro primeros huecos son los suyos
	jp nc,bala_siguiente		;923a   ; no: la de detras
	xor a			;923d   ; A a cero, para si ya hay una bomba suya
	ld (0a483h),a		;923e   ; guarda si ya hay una bomba suya
	jp bala_siguiente		;9241   ; la de detras
sigue_el_fuego:		; Una vuelta menos
	dec a			;9244
	ld (ix+007h),a		;9245   ; guarda lo que le queda al fuego
	ld a,(0a448h)		;9248   ; hacia donde corre el decorado
	cp 001h		;924b   ; hacia donde corre el decorado: 1?
	jr z,sigue_el_fuego_3		;924d   ; si: adelante, a 0x926C: la cuenta de la bala, a cero
	jr c,fuego_quieto		;924f   ; si: el decorado no anda
	ld (ix+009h),001h		;9251   ; la cuenta de la bala: 1
	ld a,(ix+008h)		;9255   ; la figura de la bala
	dec a			;9258   ; la figura de la bala - 1
	cp 024h		;9259   ; la figura de la bala: 0x24?
	jr nz,sigue_el_fuego_1		;925b   ; no: adelante, a 0x925F: la figura de la bala
	ld a,028h		;925d   ; 0x28, para la figura de la bala
sigue_el_fuego_1:
	ld (ix+008h),a		;925f   ; guarda la figura de la bala
	cp 026h		;9262   ; 0x28, para la figura de la bala: 0x26?
	jr nz,sigue_el_fuego_2		;9264   ; no: adelante, a 0x9269: la de detras
	inc (ix+001h)		;9266   ; la columna de la bala, uno mas
sigue_el_fuego_2:
	jp bala_siguiente		;9269   ; la de detras
sigue_el_fuego_3:
	ld (ix+009h),000h		;926c   ; la cuenta de la bala, a cero
	ld a,(ix+008h)		;9270   ; la figura de la bala
	inc a			;9273   ; la figura de la bala + 1
	cp 029h		;9274   ; la figura de la bala: 0x29?
	jr nz,sigue_el_fuego_4		;9276   ; no: adelante, a 0x927A: la figura de la bala
	ld a,025h		;9278   ; 0x25, para la figura de la bala
sigue_el_fuego_4:
	ld (ix+008h),a		;927a   ; guarda la figura de la bala
	cp 026h		;927d   ; 0x25, para la figura de la bala: 0x26?
	jr nz,sigue_el_fuego_5		;927f   ; no: adelante, a 0x9284: la de detras
	dec (ix+001h)		;9281   ; la columna de la bala, uno menos
sigue_el_fuego_5:
	jp bala_siguiente		;9284   ; la de detras
fuego_quieto:		; El decorado no anda
	ld a,(ix+009h)		;9287   ; la cuenta de la bala
	and a			;928a   ; es cero? (la cuenta de la bala)
	jr z,fuego_quieto_3		;928b   ; si: adelante, a 0x92A7: la figura de la bala
	ld a,(ix+008h)		;928d   ; la figura de la bala
	dec a			;9290   ; la figura de la bala - 1
	cp 024h		;9291   ; la figura de la bala: 0x24?
	jr nz,fuego_quieto_1		;9293   ; no: adelante, a 0x929A: la figura de la bala
	dec (ix+001h)		;9295   ; la columna de la bala, uno menos
	ld a,028h		;9298   ; 0x28, para la figura de la bala
fuego_quieto_1:
	ld (ix+008h),a		;929a   ; guarda la figura de la bala
	cp 026h		;929d   ; 0x28, para la figura de la bala: 0x26?
	jr nz,fuego_quieto_2		;929f   ; no: adelante, a 0x92A4: la de detras
	inc (ix+001h)		;92a1   ; la columna de la bala, uno mas
fuego_quieto_2:
	jp bala_siguiente		;92a4   ; la de detras
fuego_quieto_3:
	ld a,(ix+008h)		;92a7   ; la figura de la bala
	inc a			;92aa   ; la figura de la bala + 1
	cp 029h		;92ab   ; la figura de la bala: 0x29?
	jr nz,fuego_quieto_4		;92ad   ; no: adelante, a 0x92B4: la figura de la bala
	inc (ix+001h)		;92af   ; la columna de la bala, uno mas
	ld a,025h		;92b2   ; 0x25, para la figura de la bala
fuego_quieto_4:
	ld (ix+008h),a		;92b4   ; guarda la figura de la bala
	cp 026h		;92b7   ; 0x25, para la figura de la bala: 0x26?
	jr nz,fuego_quieto_5		;92b9   ; no: adelante, a 0x92BE: la de detras
	dec (ix+001h)		;92bb   ; la columna de la bala, uno menos
fuego_quieto_5:
	jp bala_siguiente		;92be   ; la de detras
la_bala_avanza:		; Ocho puntos por vuelta
	inc (ix+009h)		;92c1   ; la cuenta de la bala, uno mas
	ld a,(ix+006h)		;92c4   ; hacia donde va la bala
	and 0f0h		;92c7   ; las direcciones van en los cuatro bits altos
	bit 4,a		;92c9   ; bit 4 de hacia donde va la bala?
	jr nz,la_bala_avanza_1		;92cb   ; si: adelante, a 0x92E2: la columna de la bala, uno mas
	bit 5,a		;92cd   ; bit 5 de hacia donde va la bala?
	jr nz,bala_a_la_izquierda		;92cf   ; si: una columna menos
	cp 040h		;92d1   ; hacia donde va la bala: 0x40?
	jp z,bala_hacia_abajo		;92d3   ; si: ocho puntos
	cp 080h		;92d6   ; hacia donde va la bala: 0x80?
	jp z,bala_hacia_arriba		;92d8   ; si: ocho puntos
	ld (ix+000h),000h		;92db   ; la clase de la bala, a cero
	jp bala_siguiente		;92df   ; la de detras
la_bala_avanza_1:
	inc (ix+001h)		;92e2   ; la columna de la bala, uno mas
la_bala_avanza_2:
	ld (ix+00ah),020h		;92e5   ; si la bala va corrida: 0x20
	ld (ix+008h),029h		;92e9   ; la figura de la bala: 0x29
	jr bala_en_diagonal		;92ed   ; tambien sube o baja
bala_a_la_izquierda:		; Una columna menos
	dec (ix+001h)		;92ef   ; la columna de la bala, uno menos
	jr la_bala_avanza_2		;92f2   ; atras, a 0x92E5: si la bala va corrida:
bala_en_diagonal:		; Tambien sube o baja
	ld a,(ix+006h)		;92f4   ; hacia donde va la bala
	bit 6,a		;92f7   ; bit 6 de hacia donde va la bala?
	jr nz,bala_en_diagonal_2		;92f9   ; si: adelante, a 0x930B: la altura de la bala
	bit 7,a		;92fb   ; bit 7 de hacia donde va la bala?
	jp z,bala_siguiente		;92fd   ; no: la de detras
	ld a,(ix+002h)		;9300   ; la altura de la bala
	sub 008h		;9303   ; la altura de la bala - 8
bala_en_diagonal_1:
	ld (ix+002h),a		;9305   ; guarda la altura de la bala
	jp bala_siguiente		;9308   ; la de detras
bala_en_diagonal_2:
	ld a,(ix+002h)		;930b   ; la altura de la bala
	add a,008h		;930e   ; la altura de la bala + 8
	jr bala_en_diagonal_1		;9310   ; atras, a 0x9305: la altura de la bala
bala_hacia_abajo:		; Ocho puntos
	ld a,(ix+002h)		;9312   ; la altura de la bala
	add a,008h		;9315   ; la altura de la bala + 8
bala_hacia_abajo_1:
	ld (ix+002h),a		;9317   ; guarda la altura de la bala
	ld (ix+00ah),020h		;931a   ; si la bala va corrida: 0x20
	ld (ix+008h),029h		;931e   ; la figura de la bala: 0x29
	jp bala_siguiente		;9322   ; la de detras
bala_hacia_arriba:		; Ocho puntos
	ld a,(ix+002h)		;9325   ; la altura de la bala
	sub 008h		;9328   ; la altura de la bala - 8
	jr bala_hacia_abajo_1		;932a   ; atras, a 0x9317: la altura de la bala
cae_la_bomba:		; Hasta el suelo, y ahi arde
	ld a,(ix+002h)		;932c   ; la altura de la bala
	cp 080h		;932f   ; abajo del todo
	jr c,cae_la_bomba_1		;9331   ; si: adelante, a 0x9349: la altura de la bala
	ld (ix+000h),006h		;9333   ; la clase de la bala: 6
	dec (ix+001h)		;9337   ; la columna de la bala, uno menos
	ld (ix+002h),068h		;933a   ; la altura de la bala: 0x68
	ld (ix+007h),037h		;933e   ; 55 vueltas de fuego, contando desde la siguiente
	ld (ix+008h),026h		;9342   ; la figura de la bala: 0x26
	jp bala_siguiente		;9346   ; la de detras
cae_la_bomba_1:
	add a,008h		;9349   ; la altura de la bala + 8
	ld (ix+002h),a		;934b   ; guarda la altura de la bala
	ld (ix+00ah),020h		;934e   ; si la bala va corrida: 0x20
	ld (ix+008h),02ah		;9352   ; la figura de la bala: 0x2A
	jp bala_siguiente		;9356   ; la de detras
mueve_al_protagonista:		; Teclas, saltos, disparos y postura
	call vidas_infinitas		;9359   ; H y V a la vez cambian una instruccion de 0x9B2F
	call pausa		;935c   ; la H para el juego hasta otra tecla
	ld ix,0a516h		;935f   ; la ficha del protagonista
	ld a,00fh		;9363   ; siempre en la misma columna: lo que se mueve es la calle
	ld (ix+001h),a		;9365   ; guarda su columna
	ld a,(0a48bh)		;9368   ; si es la demostracion
	and a			;936b   ; es cero? (si es la demostracion)
	jr z,lee_y_actua		;936c   ; si: con la espera del disparo al dia
	ld a,05ch		;936e   ; 0x5C, para su altura
	ld (ix+002h),a		;9370   ; guarda su altura
	jp anda_hacia_la_derecha		;9373   ; el dibujo siguiente de su lista
lee_y_actua:		; Con la espera del disparo al dia
	ld a,(0a48ah)		;9376   ; la espera entre sus disparos
	dec a			;9379   ; la espera entre sus disparos - 1
	cp 0ffh		;937a   ; es 0xFF?
	jr z,lee_y_actua_1		;937c   ; si: adelante, a 0x9381: si va corrido un punto
	ld (0a48ah),a		;937e   ; guarda la espera entre sus disparos
lee_y_actua_1:
	ld a,020h		;9381   ; 0x20, para si va corrido un punto
	ld (ix+013h),a		;9383   ; guarda si va corrido un punto
	call lee_el_mando		;9386   ; teclado o palanca, lo que se haya elegido
	ld a,(0a450h)		;9389   ; el mando
	ld ix,0a516h		;938c   ; la ficha del protagonista
	ld a,(ix+007h)		;9390   ; lo que le queda en el aire
	and a			;9393   ; es cero? (lo que le queda en el aire)
	jp z,en_el_suelo		;9394   ; si: pone la altura de la acera o la del muro
	dec a			;9397
	ld (ix+007h),a		;9398   ; guarda lo que le queda en el aire
	and a			;939b   ; mira si A es cero
	jp z,en_el_suelo		;939c   ; si: pone la altura de la acera o la del muro
	cp 00fh		;939f   ; 0x0F?
	jr nc,sube_un_poco_2		;93a1   ; no: adelante, a 0x93F5
	cp 00dh		;93a3   ; 0x0D?
	jr nc,sube_un_poco_1		;93a5   ; no: adelante, a 0x93F1
	cp 009h		;93a7   ; 9?
	jr nc,baja_un_poco_4		;93a9   ; no: adelante, a 0x93E6: su altura
	cp 005h		;93ab   ; 5?
	jr nc,baja_un_poco_2		;93ad   ; no: adelante, a 0x93C2: por donde va el mapa
	cp 003h		;93af   ; 3?
	jr nc,baja_un_poco_1		;93b1   ; no: adelante, a 0x93BE
	ld b,004h		;93b3
baja_un_poco:		; B puntos
	ld a,(ix+002h)		;93b5   ; su altura
	add a,b			;93b8   ; su altura + B
	ld (ix+002h),a		;93b9   ; guarda su altura
	jr en_el_aire		;93bc   ; dibujo del salto y disparo, o bomba con abajo y disparo
baja_un_poco_1:
	ld b,003h		;93be
	jr baja_un_poco		;93c0   ; B puntos
baja_un_poco_2:
	cp 008h		;93c2   ; 8?
	jr nz,baja_un_poco_3		;93c4   ; no: adelante, a 0x93E2
	ld hl,(0a44ch)		;93c6   ; por donde va el mapa
	ld de,0000fh		;93c9   ; 15: para sumarlo
	add hl,de			;93cc   ; por donde va el mapa + 15: para sumarlo
	ld a,(hl)			;93cd   ; lee por donde va el mapa
	cp 02ah		;93ce   ; la pieza de los escalones
	jr nz,baja_un_poco_3		;93d0   ; no: adelante, a 0x93E2
	ld a,(ix+002h)		;93d2   ; su altura
	cp 040h		;93d5   ; su altura: 0x40?
	jr c,baja_un_poco_3		;93d7   ; si: adelante, a 0x93E2
	ld (ix+007h),000h		;93d9   ; lo que le queda en el aire, a cero
	ld (ix+01dh),001h		;93dd   ; se queda arriba, en el muro
	ret			;93e1   ; fin de baja_un_poco
baja_un_poco_3:
	ld b,002h		;93e2
	jr baja_un_poco		;93e4   ; B puntos
baja_un_poco_4:
	ld b,002h		;93e6
sube_un_poco:		; B puntos
	ld a,(ix+002h)		;93e8   ; su altura
	sub b			;93eb   ; su altura - B
	ld (ix+002h),a		;93ec   ; guarda su altura
	jr en_el_aire		;93ef   ; dibujo del salto y disparo, o bomba con abajo y disparo
sube_un_poco_1:
	ld b,003h		;93f1
	jr sube_un_poco		;93f3   ; B puntos
sube_un_poco_2:
	ld b,004h		;93f5
	jr sube_un_poco		;93f7   ; B puntos
en_el_aire:		; Dibujo del salto y disparo, o bomba con abajo y disparo
	bit 4,(ix+006h)		;93f9   ; mira a la derecha?
	jr nz,dispara_en_el_aire_1		;93fd   ; si: adelante, a 0x943D
	ld a,006h		;93ff   ; 6, para que figura es
en_el_aire_1:
	ld (ix+00fh),a		;9401   ; guarda que figura es
	ld a,(0a450h)		;9404   ; el mando
	bit 5,a		;9407   ; bit 5 del mando?
	jr z,dispara_en_el_aire		;9409   ; no: si esta el boton
	ld a,(0a483h)		;940b   ; si ya hay una bomba suya
	and a			;940e   ; es cero? (si ya hay una bomba suya)
	jr nz,dispara_en_el_aire		;940f   ; no: si esta el boton
	ld iy,0a606h		;9411   ; sus cuatro balas
	ld c,011h		;9415   ; reservada, para que busque hueco
	call busca_sitio_para_la_bala		;9417   ; cuatro huecos
	ld a,(0a489h)		;941a   ; nadie la vuelve a poner a cero aqui: el enemigo que dispare despues lo encuentra puesto
	and a			;941d   ; es cero? (nadie la vuelve a poner a cero aqui)
	ret z			;941e   ; sale de en_el_aire si es cero: nadie la vuelve a poner a cero aqui
	ld (iy+000h),032h		;941f   ; la clase de la bala: 0x32
	ld (iy+006h),040h		;9423   ; hacia donde va la bala: 0x40
	ld (iy+008h),02ah		;9427   ; la figura de la bala: 0x2A
	call bala_abajo		;942b   ; sale de debajo del arma
	ld a,001h		;942e   ; 1, para si ya hay una bomba suya
	ld (0a483h),a		;9430   ; guarda si ya hay una bomba suya
	ret			;9433   ; fin de en_el_aire
dispara_en_el_aire:		; Si esta el boton
	ld a,(0a450h)		;9434   ; el mando
	bit 4,a		;9437   ; bit 4 del mando?
	jp nz,sale_mi_bala		;9439   ; si: una cada dos vueltas
	ret			;943c   ; fin de dispara_en_el_aire
dispara_en_el_aire_1:
	ld a,007h		;943d
	jr en_el_aire_1		;943f   ; atras, a 0x9401: que figura es
en_el_suelo:		; Pone la altura de la acera o la del muro
	ld a,(ix+01dh)		;9441   ; si esta en el muro
	and a			;9444   ; es cero? (si esta en el muro)
	jr z,en_el_suelo_1		;9445   ; si: adelante, a 0x944B: su altura
	ld a,03ch		;9447   ; la altura del muro
	jr en_el_suelo_2		;9449   ; adelante, a 0x944D: su altura
en_el_suelo_1:
	ld a,05ch		;944b   ; 0x5C, para su altura
en_el_suelo_2:
	ld (ix+002h),a		;944d   ; guarda su altura
	ld a,(0a449h)		;9450   ; los puntos que lleva corridos la casilla
	and a			;9453   ; es cero? (los puntos que lleva corridos la casilla)
	jr nz,mira_el_mando		;9454   ; no: con la casilla a medias
	bit 4,(ix+006h)		;9456   ; mira a la derecha?
	jp nz,anda_hacia_la_derecha		;945a   ; si: el dibujo siguiente de su lista
	jp anda_hacia_la_izquierda		;945d   ; el dibujo siguiente de su lista
mira_el_mando:		; Con la casilla a medias
	ld a,(0a367h)		;9460   ; si esta al principio de la calle
	and a			;9463   ; es cero? (si esta al principio de la calle)
	jr z,mira_el_mando_1		;9464   ; si: adelante, a 0x946E: el mando
	ld a,(0a450h)		;9466   ; el mando
	and 0fdh		;9469   ; quita la izquierda
	ld (0a450h),a		;946b   ; guarda el mando
mira_el_mando_1:
	ld a,(0a450h)		;946e   ; el mando
	bit 4,a		;9471   ; bit 4 del mando?
	jp nz,dispara		;9473   ; si: parado, y hacia donde diga el mando
	and 00fh		;9476   ; el mando: solo los bits de 0x0F
	bit 2,a		;9478   ; bit 2 del mando?
	jp nz,baja_del_muro		;947a   ; si: solo donde hay escalones
	bit 3,a		;947d   ; bit 3 del mando?
	call nz,en_el_coche_no_salta		;947f   ; quita el arriba del mando
mira_el_mando_2:
	cp 009h		;9482   ; 9?
	jp z,salta_a_la_derecha		;9484   ; si: Y el decorado sigue corriendo
	cp 00ah		;9487   ; 0x0A?
	jp z,salta_a_la_izquierda		;9489   ; si: lo mismo hacia el otro lado
	cp 001h		;948c   ; 1?
	jp z,anda_hacia_la_derecha		;948e   ; si: el dibujo siguiente de su lista
	cp 002h		;9491   ; 2?
	jp z,anda_hacia_la_izquierda		;9493   ; si: el dibujo siguiente de su lista
	cp 008h		;9496   ; 8?
	jr z,salta		;9498   ; si: hacia arriba
quieto:		; De pie o tumbado, con el decorado parado
	cp 005h		;949a   ; 5?
	jp z,se_tumba_a_la_derecha		;949c   ; si: abajo y derecha
	cp 006h		;949f   ; 6?
	jp z,se_tumba_a_la_izquierda		;94a1   ; si: abajo e izquierda
	cp 004h		;94a4   ; 4?
	jp z,se_tumba		;94a6   ; si: con el dibujo del lado al que mire
	bit 4,(ix+006h)		;94a9   ; mira a la derecha?
	jr z,quieto_1		;94ad   ; no: adelante, a 0x94B6: que figura es
	ld a,004h		;94af   ; 4, para que figura es
	ld (ix+00fh),a		;94b1   ; guarda que figura es
	jr para_el_decorado		;94b4   ; nada que correr
quieto_1:
	ld a,001h		;94b6   ; 1, para que figura es
	ld (ix+00fh),a		;94b8   ; guarda que figura es
para_el_decorado:		; Nada que correr
	xor a			;94bb   ; A a cero, para hacia donde corre el decorado
	ld (0a448h),a		;94bc   ; guarda hacia donde corre el decorado
	ret			;94bf   ; fin de para_el_decorado
salta:		; Hacia arriba
	call para_el_decorado		;94c0   ; nada que correr
empieza_el_salto:		; Dieciseis vueltas
	ld a,010h		;94c3   ; dieciseis vueltas: ocho subiendo y ocho bajando
	ld (ix+007h),a		;94c5   ; guarda lo que le queda en el aire
	ld a,(ix+002h)		;94c8   ; su altura
	sub 008h		;94cb   ; su altura - 8
	ld (ix+002h),a		;94cd   ; guarda su altura
	jp en_el_aire		;94d0   ; dibujo del salto y disparo, o bomba con abajo y disparo
salta_a_la_derecha:		; Y el decorado sigue corriendo
	ld a,010h		;94d3   ; 0x10, para hacia donde mira
	ld (ix+006h),a		;94d5   ; guarda hacia donde mira
	ld a,001h		;94d8   ; 1, para hacia donde corre el decorado
	ld (0a448h),a		;94da   ; guarda hacia donde corre el decorado
	jr empieza_el_salto		;94dd   ; dieciseis vueltas
salta_a_la_izquierda:		; Lo mismo hacia el otro lado
	ld (ix+006h),020h		;94df   ; hacia donde mira: 0x20
	ld a,002h		;94e3   ; 2, para hacia donde corre el decorado
	ld (0a448h),a		;94e5   ; guarda hacia donde corre el decorado
	jp empieza_el_salto		;94e8   ; dieciseis vueltas
en_el_coche_no_salta:		; Quita el arriba del mando
	push af			;94eb   ; guarda A y banderas: hace falta para otra cosa (que figura es)
	ld a,(ix+00fh)		;94ec   ; que figura es
	cp 00ah		;94ef   ; que figura es: 0x0A?
	jr nc,en_el_coche_no_salta_1		;94f1   ; no: adelante, a 0x94F9: si va en su coche
	cp 006h		;94f3   ; que figura es: 6?
	jr c,en_el_coche_no_salta_1		;94f5   ; si: adelante, a 0x94F9: si va en su coche
	jr en_el_coche_no_salta_2		;94f7   ; adelante, a 0x94FF: fuera el bit 3, el de arriba
en_el_coche_no_salta_1:
	ld a,(0a480h)		;94f9   ; si va en su coche
	and a			;94fc   ; es cero? (si va en su coche)
	jr z,en_el_coche_no_salta_3		;94fd   ; si: adelante, a 0x9506
en_el_coche_no_salta_2:
	pop af			;94ff   ; A y banderas otra vez: fuera el bit 3, el de arriba
	and 037h		;9500   ; fuera el bit 3, el de arriba
	ld (0a450h),a		;9502   ; guarda el mando
	ret			;9505   ; fin de en_el_coche_no_salta
en_el_coche_no_salta_3:
	pop af			;9506   ; saca A y banderas, que se guardo antes de llegar aqui
	ret			;9507   ; fin de en_el_coche_no_salta
anda_hacia_la_derecha:		; El dibujo siguiente de su lista
	ld a,001h		;9508   ; 1, para hacia donde corre el decorado
	ld (0a448h),a		;950a   ; guarda hacia donde corre el decorado
	bit 4,(ix+006h)		;950d   ; mira a la derecha?
	jr z,anda_hacia_la_derecha_2		;9511   ; no: adelante, a 0x9528: los dibujos andando a la derecha
anda_hacia_la_derecha_1:
	ld a,010h		;9513   ; 0x10, para hacia donde mira
	ld (ix+006h),a		;9515   ; guarda hacia donde mira
	ld hl,(0a479h)		;9518   ; por donde va la animacion a la derecha
	ld a,(hl)			;951b   ; lee por donde va la animacion a la derecha
	cp 0ffh		;951c   ; es 0xFF?
	jr z,anda_hacia_la_derecha_2		;951e   ; si: adelante, a 0x9528: los dibujos andando a la derecha
	ld (ix+00fh),a		;9520   ; guarda que figura es
	inc hl			;9523   ; HL al byte siguiente de por donde va la animacion a la derecha
	ld (0a479h),hl		;9524   ; guarda por donde va la animacion a la derecha
	ret			;9527   ; fin de anda_hacia_la_derecha
anda_hacia_la_derecha_2:
	ld hl,0a451h		;9528   ; los dibujos andando a la derecha
	ld (0a479h),hl		;952b   ; guarda por donde va la animacion a la derecha
	jr anda_hacia_la_derecha_1		;952e   ; atras, a 0x9513: hacia donde mira
anda_hacia_la_izquierda:		; El dibujo siguiente de su lista
	ld a,002h		;9530   ; 2, para hacia donde corre el decorado
	ld (0a448h),a		;9532   ; guarda hacia donde corre el decorado
	bit 4,(ix+006h)		;9535   ; mira a la derecha?
	jr nz,anda_hacia_la_izquierda_2		;9539   ; si: adelante, a 0x954F: los dibujos andando a la izquierda
anda_hacia_la_izquierda_1:
	ld (ix+006h),020h		;953b   ; hacia donde mira: 0x20
	ld hl,(0a47bh)		;953f   ; por donde va la animacion a la izquierda
	ld a,(hl)			;9542   ; lee por donde va la animacion a la izquierda
	cp 0ffh		;9543   ; es 0xFF?
	jr z,anda_hacia_la_izquierda_2		;9545   ; si: adelante, a 0x954F: los dibujos andando a la izquierda
	ld (ix+00fh),a		;9547   ; guarda que figura es
	inc hl			;954a   ; HL al byte siguiente de por donde va la animacion a la izquierda
	ld (0a47bh),hl		;954b   ; guarda por donde va la animacion a la izquierda
	ret			;954e   ; fin de anda_hacia_la_izquierda
anda_hacia_la_izquierda_2:
	ld hl,0a45bh		;954f   ; los dibujos andando a la izquierda
	ld (0a47bh),hl		;9552   ; guarda por donde va la animacion a la izquierda
	jr anda_hacia_la_izquierda_1		;9555   ; atras, a 0x953B: hacia donde mira:
se_tumba:		; Con el dibujo del lado al que mire
	call para_el_decorado		;9557   ; nada que correr
	ld a,(ix+01dh)		;955a   ; si esta en el muro
	and a			;955d   ; es cero? (si esta en el muro)
	jr z,se_tumba_1		;955e   ; si: adelante, a 0x9564: tumbado en la acera
	ld a,051h		;9560   ; tumbado en el muro
	jr se_tumba_2		;9562   ; adelante, a 0x9566: su altura
se_tumba_1:
	ld a,071h		;9564   ; tumbado en la acera
se_tumba_2:
	ld (ix+002h),a		;9566   ; guarda su altura
	bit 4,(ix+006h)		;9569   ; mira a la derecha?
	jr nz,se_tumba_4		;956d   ; si: adelante, a 0x9575
	ld a,00dh		;956f   ; 0x0D, para que figura es
se_tumba_3:
	ld (ix+00fh),a		;9571   ; guarda que figura es
	ret			;9574   ; fin de se_tumba
se_tumba_4:
	ld a,00eh		;9575
	jr se_tumba_3		;9577   ; atras, a 0x9571: que figura es
se_tumba_a_la_derecha:		; Abajo y derecha
	ld a,010h		;9579   ; 0x10, para hacia donde mira
	ld (ix+006h),a		;957b   ; guarda hacia donde mira
	jr se_tumba		;957e   ; con el dibujo del lado al que mire
se_tumba_a_la_izquierda:		; Abajo e izquierda
	ld (ix+006h),020h		;9580   ; hacia donde mira: 0x20
	ld (ix+006h),020h		;9584   ; hacia donde mira: 0x20
	jr se_tumba		;9588   ; con el dibujo del lado al que mire
baja_del_muro:		; Solo donde hay escalones
	push af			;958a   ; guarda A y banderas: hace falta para otra cosa (su altura)
	ld a,(ix+002h)		;958b   ; su altura
	cp 050h		;958e   ; su altura: 0x50?
	jr nc,baja_del_muro_1		;9590   ; no: adelante, a 0x959E
	ld hl,(0a44ch)		;9592   ; la columna en la que esta
	ld de,0000fh		;9595   ; 15: para sumarlo
	add hl,de			;9598   ; por donde va el mapa + 15: para sumarlo
	ld a,(hl)			;9599   ; lee por donde va el mapa
	cp 02ah		;959a   ; la pieza de los escalones
	jr z,baja_del_muro_2		;959c   ; si: adelante, a 0x95A2: lo que le queda en el aire
baja_del_muro_1:
	pop af			;959e   ; A y banderas otra vez, como en 0x958A
	jp mira_el_mando_2		;959f   ; atras, a 0x9482
baja_del_muro_2:
	ld a,006h		;95a2   ; 6, para lo que le queda en el aire
	ld (ix+007h),a		;95a4   ; guarda lo que le queda en el aire
	xor a			;95a7   ; A a cero, para hacia donde corre el decorado
	ld (0a448h),a		;95a8   ; guarda hacia donde corre el decorado
	ld (ix+01dh),a		;95ab   ; guarda si esta en el muro
	pop af			;95ae   ; saca A y banderas, que se guardo antes de llegar aqui
	ret			;95af   ; fin de baja_del_muro
dispara:		; Parado, y hacia donde diga el mando
	push af			;95b0   ; guarda A y banderas: hace falta para otra cosa (hacia donde corre el decorado)
	xor a			;95b1   ; A a cero, para hacia donde corre el decorado
	ld (0a448h),a		;95b2   ; guarda hacia donde corre el decorado
	pop af			;95b5   ; A y banderas otra vez: mira a la derecha
	cp 011h		;95b6   ; 0x11?
	jr nc,suelto_95C2_1		;95b8   ; no: adelante, a 0x95C3
	bit 4,(ix+006h)		;95ba   ; mira a la derecha?
	jr nz,dispara_a_la_derecha		;95be   ; si: de pie
	jr dispara_a_la_izquierda		;95c0   ; de pie
suelto_95C2:		; Un RET que nadie usa
	ret			;95c2   ; un RET que nadie usa
suelto_95C2_1:
	cp 011h		;95c3   ; 0x11?
	jr z,dispara_a_la_derecha		;95c5   ; si: de pie
	cp 012h		;95c7   ; 0x12?
	jr z,dispara_a_la_izquierda		;95c9   ; si: de pie
	cp 018h		;95cb   ; 0x18?
	jr z,dispara_hacia_arriba		;95cd   ; si: recto
	cp 019h		;95cf   ; 0x19?
	jr z,dispara_arriba_a_la_derecha		;95d1   ; si: en diagonal
	cp 01ah		;95d3   ; 0x1A?
	jr z,dispara_arriba_a_la_izquierda		;95d5   ; si: en diagonal
	and 00fh		;95d7   ; A: solo los bits de 0x0F
	call quieto		;95d9   ; de pie o tumbado, con el decorado parado
	jr sale_mi_bala		;95dc   ; una cada dos vueltas
dispara_a_la_derecha:		; De pie
	ld a,010h		;95de   ; 0x10, para hacia donde mira
	ld (ix+006h),a		;95e0   ; guarda hacia donde mira
	ld a,009h		;95e3   ; 9, para que figura es
dispara_a_la_derecha_1:
	ld (ix+00fh),a		;95e5   ; guarda que figura es
	jr sale_mi_bala		;95e8   ; una cada dos vueltas
dispara_a_la_izquierda:		; De pie
	ld a,020h		;95ea   ; 0x20, para hacia donde mira
	ld (ix+006h),a		;95ec   ; guarda hacia donde mira
	ld a,008h		;95ef
	jr dispara_a_la_derecha_1		;95f1   ; atras, a 0x95E5: que figura es
dispara_hacia_arriba:		; Recto
	ld a,080h		;95f3   ; 0x80, para hacia donde mira
	ld (ix+006h),a		;95f5   ; guarda hacia donde mira
	ld a,(ix+002h)		;95f8   ; su altura
	sub 004h		;95fb   ; cuatro puntos mas alto: el dibujo mide mas
	ld (ix+002h),a		;95fd   ; guarda su altura
	ld a,00bh		;9600
	jr dispara_a_la_derecha_1		;9602   ; atras, a 0x95E5: que figura es
dispara_arriba_a_la_derecha:		; En diagonal
	ld a,090h		;9604   ; 0x90, para hacia donde mira
	ld (ix+006h),a		;9606   ; guarda hacia donde mira
	ld a,00ch		;9609
	jr dispara_a_la_derecha_1		;960b   ; atras, a 0x95E5: que figura es
dispara_arriba_a_la_izquierda:		; En diagonal
	ld a,0a0h		;960d   ; 0xA0, para hacia donde mira
	ld (ix+006h),a		;960f   ; guarda hacia donde mira
	ld a,00ah		;9612
	jr dispara_a_la_derecha_1		;9614   ; atras, a 0x95E5: que figura es
reserva_una_bala:		; Para un enemigo; solo una pendiente a la vez
	ld a,(0a489h)		;9616   ; si hay una bala reservada
	and a			;9619   ; es cero? (si hay una bala reservada)
	ret nz			;961a   ; sale de reserva_una_bala si no es cero: si hay una bala reservada
	ld a,(ix+005h)		;961b   ; lo que le queda de caer
	and a			;961e   ; es cero? (lo que le queda de caer)
	ret nz			;961f   ; sale de reserva_una_bala si no es cero: lo que le queda de caer
	ld a,(ix+001h)		;9620   ; su columna
	cp 01ah		;9623   ; su columna: 0x1A?
	ret nc			;9625   ; sale de reserva_una_bala si es mayor o igual (su columna)
	cp 003h		;9626   ; su columna: 3?
	ret c			;9628   ; sale de reserva_una_bala si es menor
	ld iy,0a63ah		;9629   ; las cuatro balas de ellos
	jr busca_sitio_para_la_bala		;962d   ; cuatro huecos
sale_mi_bala:		; Una cada dos vueltas
	ld a,(0a48ah)		;962f   ; la espera entre sus disparos
	and a			;9632   ; no se dispara en vueltas seguidas
	ret nz			;9633   ; sale de sale_mi_bala si no es cero: no se dispara en vueltas seguidas
	ld a,002h		;9634   ; 2, para la espera entre sus disparos
	ld (0a48ah),a		;9636   ; guarda la espera entre sus disparos
	ld iy,0a606h		;9639   ; sus cuatro balas
	ld c,007h		;963d   ; bala que ya avanza
busca_sitio_para_la_bala:		; Cuatro huecos
	ld de,0000dh		;963f   ; 13: para sumarlo
	ld b,004h		;9642   ; 4 vueltas
busca_sitio_para_la_bala_1:
	ld a,(iy+000h)		;9644   ; la clase de la bala
	and a			;9647   ; es cero? (la clase de la bala)
	jr z,pon_la_bala		;9648   ; si: clase C, sitio y direccion, del que dispara
	add iy,de		;964a   ; IY, 13 mas: a lo que sigue
	djnz busca_sitio_para_la_bala_1		;964c   ; repite desde 0x9644, 4 vueltas: la clase de la bala
	ret			;964e   ; fin de busca_sitio_para_la_bala
pon_la_bala:		; Clase C, sitio y direccion, del que dispara
	ld a,c			;964f
	ld (iy+000h),a		;9650   ; guarda la clase de la bala
	cp 011h		;9653   ; 0x11?
	jr nz,pon_la_bala_1		;9655   ; no: adelante, a 0x965C: donde esta su bala
	ld a,001h		;9657   ; 1, para si hay una bala reservada
	ld (0a489h),a		;9659   ; guarda si hay una bala reservada
pon_la_bala_1:
	push iy		;965c   ; IY pasa a HL
	pop hl			;965e   ; y ya esta en HL
	ld (ix+00ch),l		;965f   ; guarda donde esta su bala
	ld (ix+00dh),h		;9662   ; guarda donde esta su bala, byte alto
	ld a,(una_vuelta)		;9665   ; lee un byte del propio programa, y siempre saca 0xCD
	ld (iy+00bh),a		;9668   ; guarda la marca de su duenio
	ld (ix+00bh),a		;966b   ; guarda la marca de su bala
	ld a,(0a368h)		;966e   ; el disparo que suena
	and a			;9671   ; es cero? (el disparo que suena)
	jr nz,pon_la_bala_2		;9672   ; no: adelante, a 0x9679: hacia donde mira
	ld a,0ffh		;9674   ; 0xFF, para el disparo que suena
	ld (0a368h),a		;9676   ; guarda el disparo que suena
pon_la_bala_2:
	ld a,(ix+006h)		;9679   ; hacia donde mira
	and 0f0h		;967c   ; hacia donde mira: solo los bits de 0xF0
	ld (iy+006h),a		;967e   ; guarda hacia donde va la bala
	ld c,a			;9681   ; hacia donde mira, a C
	cp 080h		;9682   ; hacia donde mira: 0x80?
	jr z,bala_arriba		;9684   ; si: sale de la boca del arma
	cp 040h		;9686   ; hacia donde mira: 0x40?
	jr z,bala_abajo		;9688   ; si: sale de debajo del arma
	bit 4,a		;968a   ; bit 4 de hacia donde mira?
	jr nz,pon_la_bala_3		;968c   ; si: adelante, a 0x9696: su columna
	ld b,(ix+001h)		;968e   ; su columna
	ld (iy+001h),b		;9691   ; guarda la columna de la bala
	jr pon_la_bala_4		;9694   ; adelante, a 0x969E
pon_la_bala_3:
	ld a,(ix+001h)		;9696   ; su columna
	inc a			;9699   ; su columna + 1
	inc a			;969a   ; su columna + 1
	ld (iy+001h),a		;969b   ; guarda la columna de la bala
pon_la_bala_4:
	ld a,c			;969e   ; hacia donde mira, a A
	and 0c0h		;969f   ; hacia donde mira: solo los bits de 0xC0
	and a			;96a1   ; mira si A es cero
	jr z,altura_de_la_bala_de_lado		;96a2   ; si: la de su arma
	bit 7,a		;96a4   ; bit 7 de A?
	jr nz,altura_de_la_bala_recta		;96a6   ; si: la del que dispara
	jr bala_abajo_1		;96a8   ; adelante, a 0x96E6: su altura
altura_de_la_bala_recta:		; La del que dispara
	ld a,(ix+002h)		;96aa   ; su altura
	ld (iy+002h),a		;96ad   ; guarda la altura de la bala
	ret			;96b0   ; fin de altura_de_la_bala_recta
altura_de_la_bala_de_lado:		; La de su arma
	ld a,(ix+004h)		;96b1   ; sus lineas
	cp 011h		;96b4   ; menos de 17 lineas: el tumbado
	jr c,altura_del_tumbado		;96b6   ; si: pegada al suelo
	ld a,(ix+000h)		;96b8   ; que clase es
	cp 001h		;96bb   ; que clase es: 1?
	jr nz,altura_de_la_bala_de_lado_1		;96bd   ; no: adelante, a 0x96C6: su altura
	ld a,(ix+002h)		;96bf   ; su altura
	add a,00dh		;96c2   ; su altura + 0x0D
	jr altura_de_la_bala_de_lado_2		;96c4   ; adelante, a 0x96CB: la altura de la bala
altura_de_la_bala_de_lado_1:
	ld a,(ix+002h)		;96c6   ; su altura
	add a,00fh		;96c9   ; su altura + 0x0F
altura_de_la_bala_de_lado_2:
	ld (iy+002h),a		;96cb   ; guarda la altura de la bala
	ret			;96ce   ; fin de altura_de_la_bala_de_lado
altura_del_tumbado:		; Pegada al suelo
	ld a,(ix+002h)		;96cf   ; su altura
	add a,005h		;96d2   ; su altura + 5
	jr altura_de_la_bala_de_lado_2		;96d4   ; atras, a 0x96CB: la altura de la bala
bala_arriba:		; Sale de la boca del arma
	ld a,(ix+001h)		;96d6   ; su columna
	inc a			;96d9   ; su columna + 1
	ld (iy+001h),a		;96da   ; guarda la columna de la bala
	jr altura_de_la_bala_recta		;96dd   ; la del que dispara
bala_abajo:		; Sale de debajo del arma
	ld a,(ix+001h)		;96df   ; su columna
	inc a			;96e2   ; su columna + 1
	ld (iy+001h),a		;96e3   ; guarda la columna de la bala
bala_abajo_1:
	ld a,(ix+002h)		;96e6   ; su altura
	add a,012h		;96e9   ; su altura + 0x12
	sub 00ch		;96eb   ; su altura - 0x0C
	ld (iy+002h),a		;96ed   ; guarda la altura de la bala
	ld a,(iy+006h)		;96f0   ; hacia donde va la bala
	cp 060h		;96f3   ; hacia donde va la bala: 0x60?
	ret nz			;96f5   ; sale de bala_abajo si no es igual (hacia donde va la bala)
	inc (iy+001h)		;96f6   ; la columna de la bala, uno mas
	ret			;96f9   ; fin de bala_abajo
saca_enemigos:		; Cada cinco vueltas prueba a poner uno
	ld a,(0a47fh)		;96fa   ; el aguante del coche de los gansteres
	and a			;96fd   ; es cero? (el aguante del coche de los gansteres)
	ret nz			;96fe   ; sale de saca_enemigos si no es cero: el aguante del coche de los gansteres
	ld a,(0a488h)		;96ff   ; lo que falta para probar a sacar otro
	dec a			;9702   ; lo que falta para probar a sacar otro - 1
	jr z,hay_que_sacar_otro		;9703   ; si: cuenta los que hay
	ld (0a488h),a		;9705   ; guarda lo que falta para probar a sacar otro
	ret			;9708   ; fin de saca_enemigos
hay_que_sacar_otro:		; Cuenta los que hay
	ld a,005h		;9709   ; 5, para lo que falta para probar a sacar otro
	ld (0a488h),a		;970b   ; guarda lo que falta para probar a sacar otro
	call cuantos_a_la_vez		;970e   ; cuatro en la primera calle y cinco en las demas
	ld b,007h		;9711   ; 7 vueltas
	ld c,000h		;9713
	ld ix,0a516h		;9715   ; la ficha del protagonista
hay_que_sacar_otro_1:
	ld de,0001eh		;9719   ; 30: para sumarlo
	add ix,de		;971c   ; IX, 30 mas: a lo que sigue
	ld a,(ix+000h)		;971e   ; que clase es
	and a			;9721   ; es cero? (que clase es)
	jr z,hay_que_sacar_otro_2		;9722   ; si: adelante, a 0x9725: que calle es
	inc c			;9724
hay_que_sacar_otro_2:
	djnz hay_que_sacar_otro_1		;9725   ; repite desde 0x9719, 7 vueltas: que clase es
	ld a,(0a43bh)		;9727   ; que calle es
	and a			;972a   ; es cero? (que calle es)
	jr z,busca_ficha_libre		;972b   ; si: si no hay ya bastantes
	cp 003h		;972d   ; 3?
	jr z,busca_ficha_libre		;972f   ; si: si no hay ya bastantes
	ld a,(0a480h)		;9731   ; si va en su coche
	and a			;9734   ; es cero? (si va en su coche)
	jr nz,busca_ficha_libre		;9735   ; no: si no hay ya bastantes
	ld a,(0a47eh)		;9737   ; lo que falta para el coche de los gansteres
	and a			;973a   ; es cero? (lo que falta para el coche de los gansteres)
	jr nz,cuenta_para_el_coche		;973b   ; no: una vuelta menos
	ld a,c			;973d
	and a			;973e   ; mira si A es cero
	ret nz			;973f   ; espera a que no quede nadie en la calle
	ld ix,0a534h		;9740   ; la ficha del primer enemigo
	ld (ix+000h),00ah		;9744   ; que clase es: 0x0A
sale_el_coche:		; Por la izquierda, con siete de aguante
	ld (ix+001h),001h		;9748   ; su columna: 1
	ld (ix+002h),067h		;974c   ; su altura: 0x67
	ld (ix+006h),010h		;9750   ; hacia donde mira: 0x10
	ld (ix+013h),020h		;9754   ; si va corrido un punto: 0x20
	ld (ix+017h),001h		;9758   ; que esta haciendo: 1
	ld a,007h		;975c   ; 7, para el aguante del coche de los gansteres
	ld (0a47fh),a		;975e   ; guarda el aguante del coche de los gansteres
	ret			;9761   ; fin de sale_el_coche
cuenta_para_el_coche:		; Una vuelta menos
	dec a			;9762
	ld (0a47eh),a		;9763   ; guarda lo que falta para el coche de los gansteres
busca_ficha_libre:		; Si no hay ya bastantes
	ld a,(0a486h)		;9766   ; cuantos enemigos caben
	cp c			;9769   ; cuantos enemigos caben, contra C
	ret z			;976a   ; sale de busca_ficha_libre si es igual (cuantos enemigos caben)
	ld ix,0a516h		;976b   ; la ficha del protagonista
busca_ficha_libre_1:
	ld de,0001eh		;976f   ; 30: para sumarlo
	add ix,de		;9772   ; IX, 30 mas: a lo que sigue
	ld a,(ix+000h)		;9774   ; que clase es
	and a			;9777   ; es cero? (que clase es)
	jr z,ficha_libre		;9778   ; si: A elegir que clase sale
	djnz busca_ficha_libre_1		;977a   ; repite desde 0x976F, B vueltas: que clase es
	ret			;977c   ; fin de busca_ficha_libre
ficha_libre:		; A elegir que clase sale
	jp prueba_una_alcantarilla		;977d   ; donde haya acera o ladrillo y se este andando
elige_quien_sale:		; A pie o por una ventana
	ld a,(0a43bh)		;9780   ; que calle es
	and a			;9783   ; es cero? (que calle es)
	jr z,elige_quien_sale_1		;9784   ; si: adelante, a 0x9791: en la segunda y la tercera calle
	cp 003h		;9786   ; 3?
	jr z,elige_quien_sale_1		;9788   ; si: adelante, a 0x9791: en la segunda y la tercera calle
	ld a,(0a487h)		;978a   ; cuantos andan por la acera
	cp 003h		;978d   ; cuantos andan por la acera: 3?
	jr z,busca_una_ventana		;978f   ; si: en las tres columnas que entran
elige_quien_sale_1:
	call al_azar		;9791   ; en la segunda y la tercera calle, con tres andando no salen mas
	bit 5,a		;9794   ; bit 5 de A?
	jp nz,sale_uno_andando		;9796   ; si: por la derecha o por la izquierda
busca_una_ventana:		; En las tres columnas que entran
	ld hl,(0a44ch)		;9799   ; por donde va el mapa
	ld a,(0a449h)		;979c   ; los puntos que lleva corridos la casilla
	cp 004h		;979f   ; el decorado, en uno de los tres sitios en que cuadra
	jr z,busca_una_ventana_1		;97a1   ; si: adelante, a 0x97AA: tres columnas mas alla
	cp 00ch		;97a3   ; los puntos que lleva corridos la casilla: 0x0C?
	jr z,busca_una_ventana_1		;97a5   ; si: adelante, a 0x97AA: tres columnas mas alla
	cp 014h		;97a7   ; los puntos que lleva corridos la casilla: 0x14?
	ret nz			;97a9   ; sale de busca_una_ventana si no es igual
busca_una_ventana_1:
	ld de,0000ch		;97aa   ; 12: para sumarlo
	add hl,de			;97ad   ; tres columnas mas alla
	ld c,000h		;97ae   ; la fila, de 0 a 3
	ld e,001h		;97b0   ; la columna, de 1 a 3
mira_una_casilla:		; Cajas, barandillas y ventanas valen
	ld a,(hl)			;97b2   ; lee por donde va el mapa
	and 03fh		;97b3   ; A: solo los bits de 0x3F
	cp 032h		;97b5   ; 0x32?
	jr z,pon_uno_en_la_ventana		;97b7   ; si: la marca en el mapa para no poner dos
	cp 002h		;97b9   ; 2?
	jr z,pon_uno_en_la_ventana		;97bb   ; si: la marca en el mapa para no poner dos
	cp 003h		;97bd   ; 3?
	jr z,pon_uno_en_la_ventana		;97bf   ; si: la marca en el mapa para no poner dos
	cp 030h		;97c1   ; 0x30?
	jr z,pon_uno_en_la_ventana		;97c3   ; si: la marca en el mapa para no poner dos
	cp 031h		;97c5   ; 0x31?
	jr z,pon_uno_en_la_ventana		;97c7   ; si: la marca en el mapa para no poner dos
	cp 014h		;97c9   ; 0x14?
	jr z,pon_uno_en_la_ventana		;97cb   ; si: la marca en el mapa para no poner dos
	cp 015h		;97cd   ; 0x15?
	jr z,pon_uno_en_la_ventana		;97cf   ; si: la marca en el mapa para no poner dos
	cp 016h		;97d1   ; 0x16?
	jr z,pon_uno_en_la_ventana		;97d3   ; si: la marca en el mapa para no poner dos
	cp 004h		;97d5   ; 4?
	jr z,pon_uno_en_la_ventana		;97d7   ; si: la marca en el mapa para no poner dos
mira_una_casilla_1:
	inc c			;97d9
	inc hl			;97da   ; HL al byte siguiente de por donde va el mapa
	ld a,c			;97db
	cp 004h		;97dc   ; 4?
	jr z,mira_una_casilla_2		;97de   ; si: adelante, a 0x97E2
	jr mira_una_casilla		;97e0   ; cajas, barandillas y ventanas valen
mira_una_casilla_2:
	inc e			;97e2
	ld a,e			;97e3
	cp 004h		;97e4   ; 4?
	ret z			;97e6   ; sale de mira_una_casilla si es igual
	ld c,000h		;97e7
	jr mira_una_casilla		;97e9   ; cajas, barandillas y ventanas valen
pon_uno_en_la_ventana:		; La marca en el mapa para no poner dos
	bit 7,(hl)		;97eb   ; bit 7 de lo que hay en HL?
	jr nz,mira_una_casilla_1		;97ed   ; si: atras, a 0x97D9
	set 7,(hl)		;97ef   ; marcada: aqui ya hay uno
	cp 032h		;97f1   ; 0x32?
	jp z,asoma_ya		;97f3   ; si: sin ventana que abrir
	cp 002h		;97f6   ; 2?
	jp z,asoma_ya		;97f8   ; si: sin ventana que abrir
	cp 003h		;97fb   ; 3?
	jp z,asoma_ya		;97fd   ; si: sin ventana que abrir
	cp 030h		;9800   ; 0x30?
	jp z,asoma_ya		;9802   ; si: sin ventana que abrir
	cp 031h		;9805   ; 0x31?
	jp z,asoma_ya		;9807   ; si: sin ventana que abrir
	cp 004h		;980a   ; 4?
	jp z,asoma_ya		;980c   ; si: sin ventana que abrir
	ld (ix+000h),014h		;980f   ; que clase es: 0x14
	ld (ix+017h),003h		;9813   ; que esta haciendo: 3
pon_uno_en_la_ventana_1:
	ld a,c			;9817
	cp 001h		;9818   ; 1?
	jp z,baja_al_asomado_7		;981a   ; si: adelante, a 0x98AB: la altura de la segunda fila
	jp nc,baja_al_asomado_8		;981d   ; no: adelante, a 0x98B0: la altura de la tercera
	ld a,008h		;9820   ; la altura de la fila de arriba
sitio_del_asomado:		; Que altura le toca, y las columnas que lleva corridas el decorado
	ld (ix+002h),a		;9822   ; guarda su altura
	call columna_del_asomado		;9825   ; cuatro por cada columna del mapa
	ld a,(0a449h)		;9828   ; los puntos que lleva corridos la casilla
	cp 009h		;982b   ; los puntos que lleva corridos la casilla: 9?
	jr c,baja_al_asomado_4		;982d   ; si: adelante, a 0x9896: su columna
	cp 011h		;982f   ; los puntos que lleva corridos la casilla: 0x11?
	jr c,baja_al_asomado_5		;9831   ; si: adelante, a 0x989D: su columna
	cp 019h		;9833   ; los puntos que lleva corridos la casilla: 0x19?
	jr c,baja_al_asomado_6		;9835   ; si: adelante, a 0x98A4: su columna
	ld a,(ix+001h)		;9837   ; su columna
	sub 004h		;983a   ; su columna - 4
ficha_del_asomado:		; La acaba de llenar y baja segun la pieza
	ld (ix+001h),a		;983c   ; guarda su columna
	ld a,0ffh		;983f   ; 0xFF, para la espera antes de moverse
	ld (ix+018h),a		;9841   ; guarda la espera antes de moverse
	call espera_al_azar		;9844   ; 20 o 36 vueltas antes de apuntar
	xor a			;9847   ; A a cero, para lo que le queda en el aire
	ld (ix+007h),a		;9848   ; guarda lo que le queda en el aire
	ld (ix+01dh),a		;984b   ; guarda si esta en el muro
	ld (ix+019h),l		;984e   ; guarda su casilla del mapa
	ld (ix+01ah),h		;9851   ; guarda su casilla del mapa, byte alto
	ld a,(hl)			;9854   ; lee el byte que toca
	and 03fh		;9855   ; A: solo los bits de 0x3F
	cp 032h		;9857   ; 0x32?
	jr z,ficha_del_asomado_1		;9859   ; si: adelante, a 0x9878: su altura
	cp 003h		;985b   ; 3?
	jr z,baja_al_asomado_1		;985d   ; si: adelante, a 0x9881: su altura
	cp 031h		;985f   ; 0x31?
	jr z,baja_al_asomado_1		;9861   ; si: adelante, a 0x9881: su altura
	cp 002h		;9863   ; 2?
	jr z,baja_al_asomado_2		;9865   ; si: adelante, a 0x9888: su altura
	cp 030h		;9867   ; 0x30?
	jr z,baja_al_asomado_2		;9869   ; si: adelante, a 0x9888: su altura
	cp 004h		;986b   ; 4?
	jr z,baja_al_asomado_3		;986d   ; si: adelante, a 0x988F: su altura
	ld a,(ix+002h)		;986f   ; su altura
	sub 003h		;9872   ; su altura - 3
	ld (ix+002h),a		;9874   ; guarda su altura
	ret			;9877   ; fin de ficha_del_asomado
ficha_del_asomado_1:
	ld a,(ix+002h)		;9878   ; su altura
	sub 020h		;987b   ; su altura - 0x20
baja_al_asomado:		; A donde le toca segun la pieza
	ld (ix+002h),a		;987d   ; guarda su altura
	ret			;9880   ; fin de baja_al_asomado
baja_al_asomado_1:
	ld a,(ix+002h)		;9881   ; su altura
	sub 019h		;9884   ; su altura - 0x19
	jr baja_al_asomado		;9886   ; A donde le toca segun la pieza
baja_al_asomado_2:
	ld a,(ix+002h)		;9888   ; su altura
	sub 013h		;988b   ; su altura - 0x13
	jr baja_al_asomado		;988d   ; A donde le toca segun la pieza
baja_al_asomado_3:
	ld a,(ix+002h)		;988f   ; su altura
	sub 017h		;9892   ; su altura - 0x17
	jr baja_al_asomado		;9894   ; A donde le toca segun la pieza
baja_al_asomado_4:
	ld a,(ix+001h)		;9896   ; su columna
	sub 001h		;9899   ; su columna - 1
	jr ficha_del_asomado		;989b   ; la acaba de llenar y baja segun la pieza
baja_al_asomado_5:
	ld a,(ix+001h)		;989d   ; su columna
	sub 002h		;98a0   ; su columna - 2
	jr ficha_del_asomado		;98a2   ; la acaba de llenar y baja segun la pieza
baja_al_asomado_6:
	ld a,(ix+001h)		;98a4   ; su columna
	sub 003h		;98a7   ; su columna - 3
	jr ficha_del_asomado		;98a9   ; la acaba de llenar y baja segun la pieza
baja_al_asomado_7:
	ld a,028h		;98ab   ; la altura de la segunda fila
	jp sitio_del_asomado		;98ad   ; que altura le toca, y las columnas que lleva corridas el decorado
baja_al_asomado_8:
	ld a,048h		;98b0   ; la altura de la tercera
	jp sitio_del_asomado		;98b2   ; que altura le toca, y las columnas que lleva corridas el decorado
columna_del_asomado:		; Cuatro por cada columna del mapa
	ld a,00ch		;98b5   ; 0x0C, para su columna
	ld b,e			;98b7
columna_del_asomado_1:
	add a,004h		;98b8   ; 0x0C, para su columna + 4
	djnz columna_del_asomado_1		;98ba   ; repite desde 0x98B8, B vueltas: su columna
	ld (ix+001h),a		;98bc   ; guarda su columna
	ret			;98bf   ; fin de columna_del_asomado
asoma_ya:		; Sin ventana que abrir
	ld (ix+000h),004h		;98c0   ; que clase es: 4
	ld (ix+017h),004h		;98c4   ; que esta haciendo: 4
	jp pon_uno_en_la_ventana_1		;98c8   ; atras, a 0x9817: la altura de la fila de arriba
prueba_una_alcantarilla:		; Donde haya acera o ladrillo y se este andando
	ld a,(0a448h)		;98cb   ; hacia donde corre el decorado
	and a			;98ce   ; es cero? (hacia donde corre el decorado)
	jp z,elige_quien_sale		;98cf   ; si: A pie o por una ventana
	ld hl,(0a44ch)		;98d2   ; por donde va el mapa
	cp 002h		;98d5   ; 2?
	jr z,pon_la_tapa_3		;98d7   ; si: adelante, a 0x9909: la fila de abajo de la columna que entra
	ld de,0001bh		;98d9   ; 27: para sumarlo
	add hl,de			;98dc   ; la fila de abajo de la columna que entra por la derecha
	call mira_si_cabe_la_alcantarilla		;98dd   ; si no, vuelve por otro lado
	ld (ix+001h),01ch		;98e0   ; su columna: 0x1C
	ld (ix+006h),020h		;98e4   ; hacia donde mira: 0x20
pon_la_tapa:		; Al azar: la que salta o la que solo esta
	ld (ix+002h),07ah		;98e8   ; su altura: 0x7A
	call al_azar		;98ec   ; tres lecturas de R y un byte de la memoria
	bit 0,a		;98ef   ; bit 0 de A?
	jr nz,pon_la_tapa_2		;98f1   ; si: adelante, a 0x9903: que esta haciendo: 8
	ld (ix+018h),00fh		;98f3   ; la espera antes de moverse: 0x0F
	ld (ix+017h),007h		;98f7   ; que esta haciendo: 7
pon_la_tapa_1:
	ld (ix+000h),005h		;98fb   ; que clase es: 5
	call espera_al_azar		;98ff   ; 20 o 36 vueltas antes de apuntar
	ret			;9902   ; fin de pon_la_tapa
pon_la_tapa_2:
	ld (ix+017h),008h		;9903   ; que esta haciendo: 8
	jr pon_la_tapa_1		;9907   ; atras, a 0x98FB: que clase es: 5
pon_la_tapa_3:
	ld de,00003h		;9909   ; 3: para sumarlo
	add hl,de			;990c   ; la fila de abajo de la columna que entra por la izquierda
	call mira_si_cabe_la_alcantarilla		;990d   ; si no, vuelve por otro lado
	ld (ix+001h),002h		;9910   ; su columna: 2
	ld (ix+006h),010h		;9914   ; hacia donde mira: 0x10
	jr pon_la_tapa		;9918   ; al azar
mira_si_cabe_la_alcantarilla:		; Si no, vuelve por otro lado
	bit 7,(hl)		;991a   ; bit 7 de lo que hay en HL?
	jr nz,mira_si_cabe_la_alcantarilla_1		;991c   ; si: adelante, a 0x9929: tira la direccion de vuelta
	ld a,(hl)			;991e   ; lee el byte que toca
	and 03fh		;991f   ; A: solo los bits de 0x3F
	cp 028h		;9921   ; el muro
	jr z,mira_si_cabe_la_alcantarilla_2		;9923   ; si: adelante, a 0x992D: su casilla del mapa
	cp 033h		;9925   ; el ladrillo liso
	jr z,mira_si_cabe_la_alcantarilla_2		;9927   ; si: adelante, a 0x992D: su casilla del mapa
mira_si_cabe_la_alcantarilla_1:
	pop af			;9929   ; tira la direccion de vuelta: no vuelve a quien llamo
	jp elige_quien_sale		;992a   ; A pie o por una ventana
mira_si_cabe_la_alcantarilla_2:
	set 7,(hl)		;992d   ; pone el bit 7 de lo que hay en HL
	ld (ix+019h),l		;992f   ; guarda su casilla del mapa
	ld (ix+01ah),h		;9932   ; guarda su casilla del mapa, byte alto
	dec hl			;9935   ; HL, al byte de antes
	ld a,(hl)			;9936   ; lee el byte que toca
	and 004h		;9937   ; A: solo los bits de 4
	cp 004h		;9939   ; 4?
	ret z			;993b   ; sale de mira_si_cabe_la_alcantarilla si es igual
	jr mira_si_cabe_la_alcantarilla_1		;993c   ; atras, a 0x9929: tira la direccion de vuelta
sale_uno_andando:		; Por la derecha o por la izquierda
	call al_azar		;993e   ; tres lecturas de R y un byte de la memoria
	bit 4,a		;9941   ; bit 4 de A?
	jr nz,por_la_derecha		;9943   ; si: el mismo, cambiado de lado
ficha_del_que_anda:		; En la acera, o a veces por el muro
	xor a			;9945   ; A a cero, para lo que le queda de caer
	ld (ix+005h),a		;9946   ; guarda lo que le queda de caer
	ld (ix+007h),a		;9949   ; guarda lo que le queda en el aire
	ld (ix+019h),a		;994c   ; guarda su casilla del mapa
	ld (ix+006h),010h		;994f   ; hacia donde mira: 0x10
	ld (ix+001h),002h		;9953   ; su columna: 2
	call al_azar		;9957   ; tres lecturas de R y un byte de la memoria
	and 010h		;995a   ; A: solo los bits de 0x10
	add a,007h		;995c   ; A + 7
	ld (ix+009h),a		;995e   ; guarda la espera para agacharse
	ld (ix+018h),a		;9961   ; guarda la espera antes de moverse
	set 7,(ix+018h)		;9964   ; la primera vez, que se ponga a andar desde el primer dibujo
	call espera_al_azar		;9968   ; 20 o 36 vueltas antes de apuntar
	ld (ix+017h),000h		;996b   ; que esta haciendo, a cero
	ld (ix+000h),002h		;996f   ; que clase es: 2
	ld a,(0a43bh)		;9973   ; que calle es
	cp 003h		;9976   ; que calle es: 3?
	jr z,ficha_del_que_anda_1		;9978   ; si: adelante, a 0x997D: tres lecturas de R y un byte de la memoria
	and a			;997a   ; es cero? (que calle es)
	jr nz,ficha_del_que_anda_2		;997b   ; no: adelante, a 0x998D: su altura:
ficha_del_que_anda_1:
	call al_azar		;997d   ; tres lecturas de R y un byte de la memoria
	bit 0,a		;9980   ; en la primera y la cuarta calle, la mitad van por el muro
	jr z,ficha_del_que_anda_2		;9982   ; si: adelante, a 0x998D: su altura:
	ld (ix+002h),03ch		;9984   ; su altura: 0x3C
	ld (ix+01dh),001h		;9988   ; si esta en el muro: 1
	ret			;998c   ; fin de ficha_del_que_anda
ficha_del_que_anda_2:
	ld (ix+002h),05ch		;998d   ; su altura: 0x5C
	ld (ix+01dh),000h		;9991   ; si esta en el muro, a cero
	ld a,(0a487h)		;9995   ; cuantos andan por la acera
	inc a			;9998   ; cuantos andan por la acera + 1
	ld (0a487h),a		;9999   ; guarda cuantos andan por la acera
	ret			;999c   ; fin de ficha_del_que_anda
por_la_derecha:		; El mismo, cambiado de lado
	call ficha_del_que_anda		;999d   ; en la acera, o a veces por el muro
	ld (ix+006h),020h		;99a0   ; hacia donde mira: 0x20
	ld (ix+001h),01ch		;99a4   ; su columna: 0x1C
	ret			;99a8   ; fin de por_la_derecha
cuantos_a_la_vez:		; Cuatro en la primera calle y cinco en las demas
	ld a,(0a43bh)		;99a9   ; que calle es
	and a			;99ac   ; es cero? (que calle es)
	jr nz,cuantos_a_la_vez_2		;99ad   ; no: adelante, a 0x99B5
	ld a,004h		;99af   ; 4, para cuantos enemigos caben
cuantos_a_la_vez_1:
	ld (0a486h),a		;99b1   ; guarda cuantos enemigos caben
	ret			;99b4   ; fin de cuantos_a_la_vez
cuantos_a_la_vez_2:
	ld a,005h		;99b5
	jr cuantos_a_la_vez_1		;99b7   ; atras, a 0x99B1: cuantos enemigos caben
espera_al_azar:		; 20 o 36 vueltas antes de apuntar
	call al_azar		;99b9   ; tres lecturas de R y un byte de la memoria
	and 010h		;99bc   ; A: solo los bits de 0x10
	add a,014h		;99be   ; A + 0x14
	ld (ix+008h),a		;99c0   ; guarda la espera para disparar
	ret			;99c3   ; fin de espera_al_azar
al_azar:		; Tres lecturas de R y un byte de la memoria
	push hl			;99c4   ; guarda HL: hace falta para otra cosa
	ld a,r		;99c5   ; un numero al azar: el registro R
	ld h,a			;99c7   ; un numero al azar, a H
	ld a,r		;99c8   ; un numero al azar: el registro R
	xor h			;99ca   ; un numero al azar, comparado, bit a bit, con un numero al azar
	ld l,a			;99cb   ; un numero al azar, a L
	ld a,r		;99cc   ; un numero al azar: el registro R
	xor (hl)			;99ce   ; un byte cualquiera de la memoria
	pop hl			;99cf   ; HL otra vez, como en 0x99C4
	ret			;99d0   ; fin de al_azar
pinta_a_todos:		; Primero los asomados, luego los demas, el protagonista y las balas
	ld ix,0a516h		;99d1   ; la ficha del protagonista
	ld b,007h		;99d5   ; 7 vueltas
pinta_a_todos_1:
	ld de,0001eh		;99d7   ; 30: para sumarlo
	add ix,de		;99da   ; IX, 30 mas: a lo que sigue
	ld a,(ix+000h)		;99dc   ; que clase es
	cp 004h		;99df   ; que clase es: 4?
	jr nz,pinta_a_todos_2		;99e1   ; no: adelante, a 0x9A00: la ficha del protagonista
	bit 0,(ix+005h)		;99e3   ; al caer, parpadea
	jr nz,pinta_a_todos_2		;99e7   ; no: adelante, a 0x9A00: la ficha del protagonista
	ld a,(ix+00fh)		;99e9   ; que figura es
	ld (0a484h),a		;99ec   ; guarda que figura pinta
	ld a,(ix+013h)		;99ef   ; si va corrido un punto
	ld (0a485h),a		;99f2   ; guarda si la figura va corrida un punto
	ld (0a440h),bc		;99f5   ; guarda otra cuenta de paso
	call pinta_una_figura		;99f9   ; la figura
	ld bc,(0a440h)		;99fc   ; otra cuenta de paso
pinta_a_todos_2:
	djnz pinta_a_todos_1		;9a00   ; repite desde 0x99D7, 7 vueltas: que clase es
	ld ix,0a516h		;9a02   ; la ficha del protagonista
	ld b,007h		;9a06   ; 7 vueltas
pinta_a_todos_3:
	ld de,0001eh		;9a08   ; 30: para sumarlo
	add ix,de		;9a0b   ; IX, 30 mas: a lo que sigue
	ld a,(ix+000h)		;9a0d   ; que clase es
	and a			;9a10   ; es cero? (que clase es)
	jr z,pinta_a_todos_4		;9a11   ; si: adelante, a 0x9A38: la ficha del protagonista
	cp 014h		;9a13   ; 0x14?
	jr z,pinta_a_todos_4		;9a15   ; si: adelante, a 0x9A38: la ficha del protagonista
	cp 004h		;9a17   ; 4?
	jr z,pinta_a_todos_4		;9a19   ; si: adelante, a 0x9A38: la ficha del protagonista
	bit 0,(ix+005h)		;9a1b   ; esta en una vuelta impar de la caida?
	jr nz,pinta_a_todos_4		;9a1f   ; si: adelante, a 0x9A38: la ficha del protagonista
	ld a,(ix+00fh)		;9a21   ; que figura es
	ld (0a484h),a		;9a24   ; guarda que figura pinta
	ld a,(ix+013h)		;9a27   ; si va corrido un punto
	ld (0a485h),a		;9a2a   ; guarda si la figura va corrida un punto
	ld (0a440h),bc		;9a2d   ; guarda otra cuenta de paso
	call pinta_una_figura		;9a31   ; la figura
	ld bc,(0a440h)		;9a34   ; otra cuenta de paso
pinta_a_todos_4:
	djnz pinta_a_todos_3		;9a38   ; repite desde 0x9A08, 7 vueltas: que clase es
	ld ix,0a516h		;9a3a   ; la ficha del protagonista
	ld a,(ix+00fh)		;9a3e   ; que figura es
	ld (0a484h),a		;9a41   ; guarda que figura pinta
	ld a,(ix+013h)		;9a44   ; si va corrido un punto
	ld (0a485h),a		;9a47   ; guarda si la figura va corrida un punto
	ld a,(0a48bh)		;9a4a   ; si es la demostracion
	and a			;9a4d   ; es cero? (si es la demostracion)
	jr nz,pinta_a_todos_8		;9a4e   ; no: adelante, a 0x9A7D: lo que le queda al coche
	ld a,(0a480h)		;9a50   ; si va en su coche
	and a			;9a53   ; es cero? (si va en su coche)
	jr nz,pinta_a_todos_5		;9a54   ; no: adelante, a 0x9A5B: lo que le queda al coche
	call pinta_una_figura		;9a56   ; la figura
	jr pinta_las_balas		;9a59   ; las que ya han salido
pinta_a_todos_5:
	ld hl,(0a481h)		;9a5b   ; lo que le queda al coche
	dec hl			;9a5e   ; HL, al byte de antes de lo que le queda al coche
	ld (0a481h),hl		;9a5f   ; guarda lo que le queda al coche
	ld a,h			;9a62   ; lo que le queda al coche, byte alto, a A
	and a			;9a63   ; mira si A es cero
	jr nz,pinta_a_todos_7		;9a64   ; no: adelante, a 0x9A73: el mando
	or l			;9a66   ; A, junto con lo que le queda al coche, byte bajo
	jr z,pinta_a_todos_6		;9a67   ; si: adelante, a 0x9A6B: si va en su coche
	jr pinta_a_todos_7		;9a69   ; adelante, a 0x9A73: el mando
pinta_a_todos_6:
	ld (0a480h),a		;9a6b   ; guarda si va en su coche
	call pinta_una_figura		;9a6e   ; la figura
	jr pinta_las_balas		;9a71   ; las que ya han salido
pinta_a_todos_7:
	ld a,(0a450h)		;9a73   ; el mando
	bit 4,a		;9a76   ; bit 4 del mando?
	jr z,pinta_a_todos_8		;9a78   ; no: adelante, a 0x9A7D: lo que le queda al coche
	call pinta_una_figura		;9a7a   ; la figura
pinta_a_todos_8:
	ld hl,(0a481h)		;9a7d   ; lo que le queda al coche
	ld a,h			;9a80   ; lo que le queda al coche, byte alto, a A
	and a			;9a81   ; mira si A es cero
	jr nz,pinta_su_coche		;9a82   ; no: dos mitades
	ld a,l			;9a84   ; lo que le queda al coche, byte bajo, a A
	cp 015h		;9a85   ; menos de 21 vueltas: parpadea
	jr nc,pinta_su_coche		;9a87   ; no: dos mitades
	bit 0,a		;9a89   ; bit 0 de lo que le queda al coche, byte bajo?
	jr nz,pinta_las_balas		;9a8b   ; si: las que ya han salido
pinta_su_coche:		; Dos mitades; con poco aguante, parpadea
	ld b,(ix+001h)		;9a8d   ; su columna
	ld c,(ix+002h)		;9a90   ; su altura
	ld (0a440h),bc		;9a93   ; guarda otra cuenta de paso
	inc (ix+001h)		;9a97   ; su columna, uno mas
	inc (ix+001h)		;9a9a   ; su columna, uno mas
	ld (ix+002h),067h		;9a9d   ; su altura: 0x67
	ld a,02ch		;9aa1   ; 0x2C, para que figura pinta
	ld (0a484h),a		;9aa3   ; guarda que figura pinta
	ld a,020h		;9aa6   ; 0x20, para si la figura va corrida un punto
	ld (0a485h),a		;9aa8   ; guarda si la figura va corrida un punto
	call pinta_una_figura		;9aab   ; la figura
	ld a,02bh		;9aae   ; 0x2B, para que figura pinta
	ld (0a484h),a		;9ab0   ; guarda que figura pinta
	ld a,020h		;9ab3   ; 0x20, para si la figura va corrida un punto
	ld (0a485h),a		;9ab5   ; guarda si la figura va corrida un punto
	ld (ix+001h),00dh		;9ab8   ; su columna: 0x0D
	call pinta_una_figura		;9abc   ; la figura
	ld bc,(0a440h)		;9abf   ; otra cuenta de paso
	ld (ix+001h),00fh		;9ac3   ; su columna: 0x0F
	ld (ix+002h),c		;9ac7   ; guarda su altura
pinta_las_balas:		; Las que ya han salido
	ld ix,0a5f9h		;9aca   ; las fichas de las balas, menos trece
	ld b,007h		;9ace   ; siete, y las balas son ocho: la cuarta de ellos no se dibuja
pinta_las_balas_1:
	ld de,0000dh		;9ad0   ; 13: para sumarlo
	add ix,de		;9ad3   ; IX, 13 mas: a lo que sigue
	ld a,(ix+000h)		;9ad5   ; la clase de la bala
	and a			;9ad8   ; es cero? (la clase de la bala)
	jr z,pinta_las_balas_2		;9ad9   ; si: adelante, a 0x9AF6
	cp 011h		;9adb   ; 0x11?
	jr z,pinta_las_balas_2		;9add   ; si: adelante, a 0x9AF6
	ld a,(ix+008h)		;9adf   ; la figura de la bala
	ld (0a484h),a		;9ae2   ; guarda que figura pinta
	ld a,(ix+00ah)		;9ae5   ; si la bala va corrida
	ld (0a485h),a		;9ae8   ; guarda si la figura va corrida un punto
	ld (0a440h),bc		;9aeb   ; guarda otra cuenta de paso
	call pinta_una_figura		;9aef   ; la figura
	ld bc,(0a440h)		;9af2   ; otra cuenta de paso
pinta_las_balas_2:
	djnz pinta_las_balas_1		;9af6   ; repite desde 0x9AD0, 7 vueltas: la clase de la bala
	ret			;9af8   ; fin de pinta_las_balas
cierra_la_escena:		; Al morir o acabar: se va deshaciendo y luego se arregla todo
	ld a,(0a48dh)		;9af9   ; la cuenta de deshacer la escena
	and a			;9afc   ; es cero? (la cuenta de deshacer la escena)
	ret z			;9afd   ; sale de cierra_la_escena si es cero: la cuenta de deshacer la escena
	cp 0ffh		;9afe   ; es 0xFF?
	jp nz,deshace_la_escena		;9b00   ; no: cada vuelta, menos puntos
	ld a,00ah		;9b03   ; la escena se queda en azul un quinto de segundo
	call espera		;9b05   ; tantas esperas de 21 milesimas como diga A
	xor a			;9b08   ; A a cero, para la cuenta de deshacer la escena
	ld (0a48dh),a		;9b09   ; guarda la cuenta de deshacer la escena
	call colorea_el_teatro		;9b0c   ; los 768 colores, cada uno a ocho lineas
	ld a,(0a365h)		;9b0f   ; si ha acabado la calle
	and a			;9b12   ; es cero? (si ha acabado la calle)
	jr z,una_vida_menos		;9b13   ; si: aqui cambia una instruccion la combinacion H y V
	xor a			;9b15   ; A a cero, para si ha acabado la calle
	ld (0a365h),a		;9b16   ; guarda si ha acabado la calle
	ld a,(0a366h)		;9b19   ; que calle ha acabado
	cp 004h		;9b1c   ; que calle ha acabado: 4?
	jp z,demostracion		;9b1e   ; y no hay mas: el juego no tiene final
	cp 002h		;9b21   ; que calle ha acabado: 2?
	jp z,calle_tercera		;9b23   ; si: prepara la tercera, con coche
	jp c,calle_segunda		;9b26   ; si: prepara la segunda, con coche
	jp calle_cuarta		;9b29   ; prepara la cuarta, a pie
una_vida_menos:		; Aqui cambia una instruccion la combinacion H y V
	ld a,(0a364h)		;9b2c   ; las vidas
	dec a			;9b2f   ; lo que cambian H y V: con un AND A no se quita
	and a			;9b30   ; es cero? (lo que cambian H y V: con un AND A no se quita)
	jp z,demostracion		;9b31   ; si: una calle al azar que anda sola, con los letreros encima
	ld (0a364h),a		;9b34   ; guarda las vidas
	ld a,00ah		;9b37   ; diez veces
	ld (0a442h),a		;9b39   ; guarda donde va la copia
el_publico_se_agita:		; Diez veces
	ld a,006h		;9b3c   ; un octavo de segundo
	call espera		;9b3e   ; tantas esperas de 21 milesimas como diga A
	call pinta_al_publico		;9b41   ; cada vida es un espectador en su butaca
	ld a,(0a442h)		;9b44   ; la cuenta de veces que faltan
	dec a			;9b47   ; una menos
	ld (0a483h),a		;9b48   ; acaba en cero: vuelve a tener bomba
	jr z,sigue_la_funcion		;9b4b   ; si: con los colores de la calle
	ld (0a442h),a		;9b4d   ; la cuenta de veces que faltan
	jr el_publico_se_agita		;9b50   ; diez veces
sigue_la_funcion:		; Con los colores de la calle
	call colores_de_la_calle		;9b52   ; tres franjas
	ret			;9b55   ; fin de sigue_la_funcion
pinta_al_publico:		; Cada vida es un espectador en su butaca
	ld de,0a66eh		;9b56   ; la butaca vacia del primero
	ld hl,010e8h		;9b59   ; la columna 3 del ultimo tercio, linea 40
	call una_butaca		;9b5c   ; dos columnas de dieciseis lineas
	ld de,0a6aeh		;9b5f   ; la butaca vacia del segundo
	ld hl,015a0h		;9b62
	call una_butaca		;9b65   ; dos columnas de dieciseis lineas
	ld de,0a6eeh		;9b68   ; la butaca vacia del tercero
	ld hl,01260h		;9b6b
	call una_butaca		;9b6e   ; dos columnas de dieciseis lineas
	ld de,0a72eh		;9b71   ; la butaca vacia del cuarto
	ld hl,014a0h		;9b74
	call una_butaca		;9b77   ; dos columnas de dieciseis lineas
	ld a,003h		;9b7a   ; el hueco se ve un momento: por eso parpadean
	call espera		;9b7c   ; tantas esperas de 21 milesimas como diga A
	ld a,(0a364h)		;9b7f   ; las vidas
	ex af,af'			;9b82   ; guarda A en el otro juego: el primer espectador
	ld de,0a68eh		;9b83   ; el primer espectador
	ld hl,010e8h		;9b86
	call una_butaca		;9b89   ; dos columnas de dieciseis lineas
	ex af,af'			;9b8c   ; recupera el A guardado
	dec a			;9b8d   ; las vidas - 1
	ret z			;9b8e   ; sale de pinta_al_publico si es cero
	ex af,af'			;9b8f   ; guarda A en el otro juego: el segundo espectador
	ld de,0a6ceh		;9b90   ; el segundo espectador
	ld hl,015a0h		;9b93
	call una_butaca		;9b96   ; dos columnas de dieciseis lineas
	ex af,af'			;9b99   ; recupera el A guardado
	dec a			;9b9a   ; las vidas - 1
	ret z			;9b9b   ; sale de pinta_al_publico si es cero
	ex af,af'			;9b9c   ; guarda A en el otro juego: el tercer espectador
	ld de,0a70eh		;9b9d   ; el tercer espectador
	ld hl,01260h		;9ba0
	call una_butaca		;9ba3   ; dos columnas de dieciseis lineas
	ex af,af'			;9ba6   ; recupera el A guardado
	dec a			;9ba7   ; las vidas - 1
	ret z			;9ba8   ; sale de pinta_al_publico si es cero
	ex af,af'			;9ba9   ; guarda A en el otro juego: el cuarto espectador
	ld de,0a74eh		;9baa   ; el cuarto espectador
	ld hl,014a0h		;9bad
una_butaca:		; Dos columnas de dieciseis lineas
	ld a,002h		;9bb0   ; los bytes de las dos columnas van alternos
	ld c,a			;9bb2   ; los bytes de las dos columnas van alternos, a C
una_butaca_1:
	push bc			;9bb3   ; guarda BC mientras llama a escribe_en_la_VRAM
	push de			;9bb4   ; guarda DE mientras llama a escribe_en_la_VRAM
	push hl			;9bb5   ; guarda HL mientras llama a escribe_en_la_VRAM
	call escribe_en_la_VRAM		;9bb6   ; la direccion de HL
	ld b,010h		;9bb9   ; 16 vueltas
una_butaca_2:
	push bc			;9bbb   ; guarda BC: hace falta para otra cosa (el puerto de datos del VDP)
	ex de,hl			;9bbc   ; HL pasa a DE, y al reves
	ld b,(hl)			;9bbd
	ld c,098h		;9bbe   ; el puerto de datos del VDP
	out (c),b		;9bc0
	ld e,a			;9bc2
	ld d,000h		;9bc3   ; D a cero: solo cuenta E
	add hl,de			;9bc5   ; HL + DE
	ex de,hl			;9bc6   ; HL pasa a DE, y al reves
	pop bc			;9bc7   ; BC otra vez, como en 0x9BBB
	djnz una_butaca_2		;9bc8   ; repite desde 0x9BBB, 16 vueltas: el puerto de datos del VDP
	pop hl			;9bca   ; HL otra vez, como en 0x9BB5
	ld de,00040h		;9bcb   ; 64: para sumarlo
	add hl,de			;9bce   ; HL + 64: para sumarlo
	pop de			;9bcf   ; DE otra vez, como en 0x9BB4
	inc de			;9bd0   ; DE al byte siguiente, para la proxima
	pop bc			;9bd1   ; BC otra vez, como en 0x9BB3
	dec c			;9bd2
	jr nz,una_butaca_1		;9bd3   ; no: atras, a 0x9BB3: la direccion de HL
	ret			;9bd5   ; fin de una_butaca
deshace_la_escena:		; Cada vuelta, menos puntos
	ld c,a			;9bd6
	ld a,002h		;9bd7   ; cuarenta milesimas en cada paso
	call espera		;9bd9   ; tantas esperas de 21 milesimas como diga A
	ld a,c			;9bdc
	dec a			;9bdd
	ld (0a48dh),a		;9bde   ; guarda la cuenta de deshacer la escena
	cp 007h		;9be1   ; 7?
	jr z,deshace_la_escena_2		;9be3   ; si: adelante, a 0x9C00: dos puntos menos
	jr c,deshace_la_escena_1		;9be5   ; si: adelante, a 0x9BED
	ld d,07fh		;9be7   ; un punto menos por la izquierda de cada byte
	ld e,0feh		;9be9   ; y un punto menos por la derecha en la linea siguiente
	jr borra_en_trama		;9beb   ; D en las lineas pares y E en las impares, y todo en azul
deshace_la_escena_1:
	cp 005h		;9bed   ; 5?
	jr z,deshace_la_escena_4		;9bef   ; si: adelante, a 0x9C0C: cuatro
	jr nc,deshace_la_escena_3		;9bf1   ; no: adelante, a 0x9C06: tres puntos menos
	cp 003h		;9bf3   ; 3?
	jr z,deshace_la_escena_6		;9bf5   ; si: adelante, a 0x9C18: seis
	jr nc,deshace_la_escena_5		;9bf7   ; no: adelante, a 0x9C12: cinco
	cp 001h		;9bf9   ; 1?
	jr z,acaba_de_deshacer		;9bfb   ; si: Y vacia enemigos y balas
	jr nc,deshace_la_escena_7		;9bfd   ; no: adelante, a 0x9C1E: siete
	ret			;9bff   ; fin de deshace_la_escena
deshace_la_escena_2:
	ld d,03fh		;9c00   ; dos puntos menos
	ld e,0fch		;9c02
	jr borra_en_trama		;9c04   ; D en las lineas pares y E en las impares, y todo en azul
deshace_la_escena_3:
	ld d,01fh		;9c06   ; tres puntos menos
	ld e,0f8h		;9c08
	jr borra_en_trama		;9c0a   ; D en las lineas pares y E en las impares, y todo en azul
deshace_la_escena_4:
	ld d,00fh		;9c0c   ; cuatro
	ld e,0f0h		;9c0e
	jr borra_en_trama		;9c10   ; D en las lineas pares y E en las impares, y todo en azul
deshace_la_escena_5:
	ld d,007h		;9c12   ; cinco
	ld e,0e0h		;9c14
	jr borra_en_trama		;9c16   ; D en las lineas pares y E en las impares, y todo en azul
deshace_la_escena_6:
	ld d,003h		;9c18   ; seis
	ld e,0c0h		;9c1a
	jr borra_en_trama		;9c1c   ; D en las lineas pares y E en las impares, y todo en azul
deshace_la_escena_7:
	ld d,001h		;9c1e   ; siete
	ld e,080h		;9c20
	jr borra_en_trama		;9c22   ; D en las lineas pares y E en las impares, y todo en azul
acaba_de_deshacer:		; Y vacia enemigos y balas
	ld d,000h		;9c24   ; nada
	ld e,000h		;9c26
	call borra_en_trama		;9c28   ; D en las lineas pares y E en las impares, y todo en azul
	ld a,0ffh		;9c2b   ; 0xFF, para la cuenta de deshacer la escena
	ld (0a48dh),a		;9c2d   ; guarda la cuenta de deshacer la escena
	ld ix,0a516h		;9c30   ; la ficha del protagonista
	ld (ix+000h),001h		;9c34   ; que clase es: 1
	ld (ix+005h),000h		;9c38   ; lo que le queda de caer, a cero
	ld b,007h		;9c3c   ; 7 vueltas
	ld de,0001eh		;9c3e   ; 30: para sumarlo
acaba_de_deshacer_1:
	add ix,de		;9c41   ; IX, 30 mas: a lo que sigue
	ld (ix+000h),000h		;9c43   ; que clase es, a cero
	djnz acaba_de_deshacer_1		;9c47   ; repite desde 0x9C41, 7 vueltas: que clase es, a cero
	xor a			;9c49   ; A a cero, para cuantos andan por la acera
	ld (0a487h),a		;9c4a   ; guarda cuantos andan por la acera
	ld ix,0a5f9h		;9c4d   ; las fichas de las balas, menos trece
	ld b,008h		;9c51   ; 8 vueltas
	ld de,0000dh		;9c53   ; 13: para sumarlo
acaba_de_deshacer_2:
	add ix,de		;9c56   ; IX, 13 mas: a lo que sigue
	ld (ix+000h),000h		;9c58   ; que clase es, a cero
	djnz acaba_de_deshacer_2		;9c5c   ; repite desde 0x9C56, 8 vueltas: que clase es, a cero
	ret			;9c5e   ; fin de acaba_de_deshacer
borra_en_trama:		; D en las lineas pares y E en las impares, y todo en azul
	ld hl,03a00h		;9c5f   ; la copia de la pantalla, en la RAM
	ld b,048h		;9c62   ; 72 vueltas
borra_en_trama_1:
	ld c,020h		;9c64   ; 32 bytes
borra_en_trama_2:
	ld a,d			;9c66   ; un punto menos por la izquierda de cada byte, a A
	and (hl)			;9c67   ; un punto menos por la izquierda de, solo lo comun con la copia de la pantalla, en la RAM
	ld (hl),a			;9c68   ; lo guarda en la copia de la pantalla, en la RAM
	inc hl			;9c69   ; HL al byte siguiente de la copia de la pantalla, en la RAM
	dec c			;9c6a   ; 32 bytes - 1
	jr nz,borra_en_trama_2		;9c6b   ; no: atras, a 0x9C66
	ld c,020h		;9c6d   ; otros 32
borra_en_trama_3:
	ld a,e			;9c6f   ; y un punto menos por la derecha en la linea, a A
	and (hl)			;9c70   ; y un punto menos por la derecha en, solo lo comun con la copia de la pantalla, en la RAM
	ld (hl),a			;9c71   ; lo guarda en la copia de la pantalla, en la RAM
	inc hl			;9c72   ; HL al byte siguiente de la copia de la pantalla, en la RAM
	dec c			;9c73   ; otros 32 - 1
	jr nz,borra_en_trama_3		;9c74   ; no: atras, a 0x9C6F
	djnz borra_en_trama_1		;9c76   ; repite desde 0x9C64, 72 vueltas: 32 bytes
	ld hl,02000h		;9c78   ; los colores de toda la pantalla
	ld de,01800h		;9c7b
	ld b,004h		;9c7e   ; tinta negra sobre papel azul: todo el teatro se tinie
	call llena_la_VRAM		;9c80   ; DE bytes con el valor B
	ret			;9c83   ; fin de borra_en_trama
color_del_spectrum:		; El color de A, traducido al MSX
	push hl			;9c84   ; guarda HL: hace falta para otra cosa (la tinta)
	push bc			;9c85   ; guarda BC: hace falta para otra cosa (la tinta)
	ld b,a			;9c86
	and 007h		;9c87   ; la tinta
	ld c,a			;9c89
	ld a,b			;9c8a
	and 078h		;9c8b   ; el papel y el brillo
	rrca			;9c8d   ; entre 8: el papel y el brillo
	rrca			;9c8e   ; entre 8: el papel y el brillo
	rrca			;9c8f   ; entre 8: el papel y el brillo
	ld l,a			;9c90
	and 008h		;9c91   ; el brillo, que vale para los dos
	or c			;9c93
	ld c,a			;9c94
	ld a,l			;9c95
	ld hl,09cabh		;9c96   ; los dieciseis del Spectrum, sin brillo y con el
	add a,l			;9c99   ; A + los dieciseis del Spectrum
	ld l,a			;9c9a
	ld b,(hl)			;9c9b
	ld hl,09cabh		;9c9c   ; los dieciseis del Spectrum, sin brillo y con el
	ld a,c			;9c9f
	add a,l			;9ca0   ; A + los dieciseis del Spectrum
	ld l,a			;9ca1
	ld a,(hl)			;9ca2   ; lee el byte que toca: la tinta, a la mitad alta
	rlca			;9ca3   ; la tinta, a la mitad alta
	rlca			;9ca4   ; A: gira a la izquierda
	rlca			;9ca5   ; A: gira a la izquierda
	rlca			;9ca6   ; A: gira a la izquierda
	or b			;9ca7   ; y el papel abajo
	pop bc			;9ca8   ; BC otra vez, como en 0x9C85
	pop hl			;9ca9   ; HL otra vez, como en 0x9C84
	ret			;9caa   ; fin de color_del_spectrum

; ----------------------------------------------------------------------
; DATOS colores_del_msx: Los dieciseis del Spectrum, sin brillo y con el
;   0x9cab..0x9cbb  (16 bytes)
DATA_colores_del_msx:
	defb 001h,004h,006h,00dh,00ch,005h,00ah,00eh,001h,004h,006h,008h,002h,007h,00bh,00fh	; 9cab  ................

; ======================================================================
; CODIGO 0x9cbb..0xa095  (986 bytes)
; ======================================================================


pinta_el_teatro:		; Telon, escenario y butacas
	ld hl,00000h		;9cbb
	call escribe_en_la_VRAM		;9cbe   ; la direccion de HL
	ld hl,05c5fh		;9cc1   ; lineas de 32 bytes, seguidas dentro de cada casilla
	ld c,098h		;9cc4   ; el puerto de datos del VDP
	ld b,003h		;9cc6   ; 3 vueltas
pinta_el_teatro_1:
	push bc			;9cc8   ; guarda BC: el bucle lo gasta
	push hl			;9cc9   ; guarda HL: el bucle lo gasta
	ld b,020h		;9cca   ; 32 vueltas
pinta_el_teatro_2:
	push bc			;9ccc   ; guarda BC: el bucle lo gasta
	push hl			;9ccd   ; guarda HL: el bucle lo gasta
	ld b,008h		;9cce   ; 8 vueltas
pinta_el_teatro_3:
	push bc			;9cd0   ; guarda BC: el bucle lo gasta
	push hl			;9cd1   ; guarda HL: el bucle lo gasta
	ld b,008h		;9cd2   ; 8 vueltas
pinta_el_teatro_4:
	ld a,(hl)			;9cd4   ; lee lineas de 32 bytes, seguidas dentro de cada casilla
	out (c),a		;9cd5
	inc h			;9cd7   ; la linea siguiente de la casilla
	djnz pinta_el_teatro_4		;9cd8   ; repite desde 0x9CD4, 8 vueltas: la linea siguiente de la casilla
	pop hl			;9cda   ; HL otra vez, como en 0x9CD1
	ld de,00020h		;9cdb   ; 32: para sumarlo
	add hl,de			;9cde   ; HL + 32: para sumarlo
	pop bc			;9cdf   ; BC otra vez, como en 0x9CD0
	djnz pinta_el_teatro_3		;9ce0   ; repite desde 0x9CD0, 8 vueltas: 8 vueltas
	pop hl			;9ce2   ; HL otra vez, como en 0x9CCD
	inc hl			;9ce3   ; HL al byte siguiente, para la proxima
	pop bc			;9ce4   ; BC otra vez, como en 0x9CCC
	djnz pinta_el_teatro_2		;9ce5   ; repite desde 0x9CCC, 32 vueltas: 8 vueltas
	pop hl			;9ce7   ; HL otra vez, como en 0x9CC9
	ld de,00800h		;9ce8   ; 2048: para sumarlo
	add hl,de			;9ceb   ; HL + 2048: para sumarlo
	pop bc			;9cec   ; BC otra vez: desde aqui estan los colores
	djnz pinta_el_teatro_1		;9ced   ; repite desde 0x9CC8, 3 vueltas: 32 vueltas
colorea_el_teatro:		; Los 768 colores, cada uno a ocho lineas
	ld hl,02000h		;9cef
	call escribe_en_la_VRAM		;9cf2   ; desde aqui estan los colores
	ld hl,0745fh		;9cf5
	ld c,098h		;9cf8
	ld b,003h		;9cfa   ; 3 vueltas
colorea_el_teatro_1:
	push bc			;9cfc   ; guarda BC mientras llama a color_del_spectrum
	push hl			;9cfd   ; guarda HL mientras llama a color_del_spectrum
	ld b,020h		;9cfe   ; 32 vueltas
colorea_el_teatro_2:
	push bc			;9d00   ; guarda BC mientras llama a color_del_spectrum
	push hl			;9d01   ; guarda HL mientras llama a color_del_spectrum
	ld b,008h		;9d02   ; 8 vueltas
colorea_el_teatro_3:
	push bc			;9d04   ; guarda BC mientras llama a color_del_spectrum
	ld b,008h		;9d05   ; 8 vueltas
	ld a,(hl)			;9d07   ; lee el byte que toca: el color de A, traducido al MSX
	call color_del_spectrum		;9d08   ; el color de A, traducido al MSX
colorea_el_teatro_4:
	out (c),a		;9d0b
	ex (sp),hl			;9d0d   ; tiempo muerto: el VDP no va mas deprisa
	ex (sp),hl			;9d0e   ; tiempo muerto: el VDP no va mas deprisa
	djnz colorea_el_teatro_4		;9d0f   ; repite desde 0x9D0B, 8 vueltas
	ld de,00020h		;9d11   ; 32: para sumarlo
	add hl,de			;9d14   ; HL + 32: para sumarlo
	pop bc			;9d15   ; BC otra vez, como en 0x9D04
	djnz colorea_el_teatro_3		;9d16   ; repite desde 0x9D04, 8 vueltas: 8 vueltas
	pop hl			;9d18   ; HL otra vez, como en 0x9D01
	inc hl			;9d19   ; HL al byte siguiente, para la proxima
	pop bc			;9d1a   ; BC otra vez, como en 0x9D00
	djnz colorea_el_teatro_2		;9d1b   ; repite desde 0x9D00, 32 vueltas: 8 vueltas
	pop hl			;9d1d   ; HL otra vez, como en 0x9CFD
	ld de,00100h		;9d1e   ; 256: para sumarlo
	add hl,de			;9d21   ; HL + 256: para sumarlo
	pop bc			;9d22   ; BC otra vez, como en 0x9CFC
	djnz colorea_el_teatro_1		;9d23   ; repite desde 0x9CFC, 3 vueltas: 32 vueltas
	ret			;9d25   ; fin de colorea_el_teatro
pinta_el_decorado:		; Corre el mapa y elige las piezas en su sitio o corridas
	ld hl,(0a44ch)		;9d26   ; por donde va el mapa
	ld (0a44eh),hl		;9d29   ; guarda la casilla del mapa que toca
	ld a,(0a448h)		;9d2c   ; hacia donde corre el decorado
	cp 002h		;9d2f   ; hacia donde corre el decorado: 2?
	jp z,decorado_hacia_atras		;9d31   ; si: al andar a la izquierda
	cp 001h		;9d34   ; hacia donde corre el decorado: 1?
	jr z,pinta_el_decorado_1		;9d36   ; si: adelante, a 0x9D3D: los puntos que lleva corridos la casilla
	ld a,(0a449h)		;9d38   ; los puntos que lleva corridos la casilla
	jr pinta_el_decorado_2		;9d3b   ; adelante, a 0x9D47: los puntos que lleva corridos la casilla
pinta_el_decorado_1:
	ld a,(0a449h)		;9d3d   ; los puntos que lleva corridos la casilla
	add a,002h		;9d40   ; los puntos que lleva corridos la casilla + 2
	cp 020h		;9d42   ; los puntos que lleva corridos la casilla: 0x20?
	jr nz,pinta_el_decorado_2		;9d44   ; no: adelante, a 0x9D47: los puntos que lleva corridos la casilla
	xor a			;9d46   ; A a cero, para los puntos que lleva corridos la casilla
pinta_el_decorado_2:
	ld (0a449h),a		;9d47   ; guarda los puntos que lleva corridos la casilla
	and a			;9d4a   ; mira si A es cero
	jp z,columna_nueva		;9d4b   ; si: el decorado entra justo en la casilla
pinta_el_decorado_3:
	cp 008h		;9d4e   ; 8?
	jp z,decorado_a_8		;9d50   ; si: las piezas en su sitio, ocho puntos a la izquierda
	jp c,decorado_de_2_a_6		;9d53   ; si: corridas
	cp 010h		;9d56   ; 0x10?
	jp z,decorado_a_16		;9d58   ; si: en su sitio
	jp c,decorado_de_10_a_14		;9d5b   ; si: corridas
	cp 018h		;9d5e   ; 0x18?
	jp z,decorado_a_24		;9d60   ; si: en su sitio
	jp c,decorado_de_18_a_22		;9d63   ; si: corridas
	jp decorado_de_26_a_30		;9d66   ; corridas
siete_columnas:		; Las piezas en su sitio
	ld a,007h		;9d69   ; 7, para las columnas que quedan
	ld (0a43ch),a		;9d6b   ; guarda las columnas que quedan
columna_en_su_sitio:		; Cuatro piezas de arriba abajo
	ld a,(0a43ch)		;9d6e   ; las columnas que quedan
	and a			;9d71   ; es cero? (las columnas que quedan)
	ret z			;9d72   ; sale de columna_en_su_sitio si es cero: las columnas que quedan
	ld hl,03a00h		;9d73   ; la copia de la pantalla, en la RAM
	ld a,(0a43dh)		;9d76   ; la columna en que pinta
	ld d,000h		;9d79   ; D a cero: solo cuenta E
	ld e,a			;9d7b   ; la columna en que pinta, a E
	add hl,de			;9d7c   ; la copia de la pantalla, en la RAM + DE
	ex de,hl			;9d7d   ; HL pasa a DE: la copia de la pantalla, en la RAM
	ld bc,(0a44eh)		;9d7e   ; la casilla del mapa que toca
	ld a,(bc)			;9d82
	and 03fh		;9d83   ; la columna en que pinta: solo los bits de 0x3F
	inc bc			;9d85   ; BC, uno mas de la casilla del mapa que toca
	ld (0a44eh),bc		;9d86   ; guarda la casilla del mapa que toca
	and a			;9d8a   ; mira si A es cero
	jr nz,columna_en_su_sitio_1		;9d8b   ; no: adelante, a 0x9D92: donde esta cada pieza
	call pieza_negra		;9d8d   ; 32 lineas a cero
	jr columna_en_su_sitio_2		;9d90   ; adelante, a 0x9DA3: la casilla del mapa que toca
columna_en_su_sitio_1:
	dec a			;9d92
	ld h,000h		;9d93   ; H a cero, para multiplicar solo L
	ld l,a			;9d95
	add hl,hl			;9d96   ; HL x 2, y ya esta
	ld bc,0a369h		;9d97   ; donde esta cada pieza
	add hl,bc			;9d9a   ; HL + donde esta cada pieza
	ld c,(hl)			;9d9b   ; C, byte bajo de la direccion leida
	inc hl			;9d9c   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;9d9d   ; B, byte alto: 32 lineas de cuatro bytes, sin bucle
	ld l,c			;9d9e   ; donde esta cada pieza, a L
	ld h,b			;9d9f   ; donde esta cada pieza, a H
	call pieza_en_su_sitio		;9da0   ; 32 lineas de cuatro bytes, sin bucle
columna_en_su_sitio_2:
	ld hl,(0a44eh)		;9da3   ; la casilla del mapa que toca
	ld a,(hl)			;9da6   ; lee la casilla del mapa que toca
	and 03fh		;9da7   ; la casilla del mapa que toca: solo los bits de 0x3F
	inc hl			;9da9   ; HL al byte siguiente de la casilla del mapa que toca
	ld (0a44eh),hl		;9daa   ; guarda la casilla del mapa que toca
	and a			;9dad   ; mira si A es cero
	jr nz,columna_en_su_sitio_3		;9dae   ; no: adelante, a 0x9DB5: donde esta cada pieza
	call pieza_negra		;9db0   ; 32 lineas a cero
	jr columna_en_su_sitio_4		;9db3   ; adelante, a 0x9DC6: la casilla del mapa que toca
columna_en_su_sitio_3:
	dec a			;9db5
	ld l,a			;9db6
	ld h,000h		;9db7   ; H a cero, para multiplicar solo L
	add hl,hl			;9db9   ; HL x 2, y ya esta
	ld bc,0a369h		;9dba   ; donde esta cada pieza
	add hl,bc			;9dbd   ; HL + donde esta cada pieza
	ld c,(hl)			;9dbe   ; C, byte bajo de la direccion leida
	inc hl			;9dbf   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;9dc0   ; B, byte alto: 32 lineas de cuatro bytes, sin bucle
	ld l,c			;9dc1   ; donde esta cada pieza, a L
	ld h,b			;9dc2   ; donde esta cada pieza, a H
	call pieza_en_su_sitio		;9dc3   ; 32 lineas de cuatro bytes, sin bucle
columna_en_su_sitio_4:
	ld hl,(0a44eh)		;9dc6   ; la casilla del mapa que toca
	ld a,(hl)			;9dc9   ; lee la casilla del mapa que toca
	and 03fh		;9dca   ; la casilla del mapa que toca: solo los bits de 0x3F
	inc hl			;9dcc   ; HL al byte siguiente de la casilla del mapa que toca
	ld (0a44eh),hl		;9dcd   ; guarda la casilla del mapa que toca
	and a			;9dd0   ; mira si A es cero
	jr nz,columna_en_su_sitio_5		;9dd1   ; no: adelante, a 0x9DD8: donde esta cada pieza
	call pieza_negra		;9dd3   ; 32 lineas a cero
	jr columna_en_su_sitio_6		;9dd6   ; adelante, a 0x9DE9: la casilla del mapa que toca
columna_en_su_sitio_5:
	dec a			;9dd8
	ld l,a			;9dd9
	ld h,000h		;9dda   ; H a cero, para multiplicar solo L
	add hl,hl			;9ddc   ; HL x 2, y ya esta
	ld bc,0a369h		;9ddd   ; donde esta cada pieza
	add hl,bc			;9de0   ; HL + donde esta cada pieza
	ld c,(hl)			;9de1   ; C, byte bajo de la direccion leida
	inc hl			;9de2   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;9de3   ; B, byte alto: 32 lineas de cuatro bytes, sin bucle
	ld l,c			;9de4   ; donde esta cada pieza, a L
	ld h,b			;9de5   ; donde esta cada pieza, a H
	call pieza_en_su_sitio		;9de6   ; 32 lineas de cuatro bytes, sin bucle
columna_en_su_sitio_6:
	ld hl,(0a44eh)		;9de9   ; la casilla del mapa que toca
	ld a,(hl)			;9dec   ; lee la casilla del mapa que toca
	and 03fh		;9ded   ; la casilla del mapa que toca: solo los bits de 0x3F
	inc hl			;9def   ; HL al byte siguiente de la casilla del mapa que toca
	ld (0a44eh),hl		;9df0   ; guarda la casilla del mapa que toca
	and a			;9df3   ; mira si A es cero
	jr nz,columna_en_su_sitio_7		;9df4   ; no: adelante, a 0x9DFC: donde esta cada pieza
	call pieza_negra		;9df6   ; 32 lineas a cero
	jp columna_en_su_sitio_8		;9df9   ; adelante, a 0x9E0D: las columnas que quedan
columna_en_su_sitio_7:
	dec a			;9dfc
	ld l,a			;9dfd
	ld h,000h		;9dfe   ; H a cero, para multiplicar solo L
	add hl,hl			;9e00   ; HL x 2, y ya esta
	ld bc,0a369h		;9e01   ; donde esta cada pieza
	add hl,bc			;9e04   ; HL + donde esta cada pieza
	ld c,(hl)			;9e05   ; C, byte bajo de la direccion leida
	inc hl			;9e06   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;9e07   ; B, byte alto: 32 lineas de cuatro bytes, sin bucle
	ld l,c			;9e08   ; donde esta cada pieza, a L
	ld h,b			;9e09   ; donde esta cada pieza, a H
	call pieza_en_su_sitio		;9e0a   ; 32 lineas de cuatro bytes, sin bucle
columna_en_su_sitio_8:
	ld a,(0a43ch)		;9e0d   ; las columnas que quedan
	dec a			;9e10   ; las columnas que quedan - 1
	ld (0a43ch),a		;9e11   ; guarda las columnas que quedan
	ld a,(0a43dh)		;9e14   ; la columna en que pinta
	add a,004h		;9e17   ; la columna en que pinta + 4
	ld (0a43dh),a		;9e19   ; guarda la columna en que pinta
	jp columna_en_su_sitio		;9e1c   ; cuatro piezas de arriba abajo
pieza_negra:		; 32 lineas a cero
	ex de,hl			;9e1f   ; HL pasa a DE, y al reves
	xor a			;9e20   ; A a cero, y sin acarreo
	ld b,020h		;9e21   ; 32 vueltas
	ld (0a439h),sp		;9e23   ; guarda la pila, guardada
	ld sp,0001dh		;9e27
pieza_negra_1:
	ld (hl),a			;9e2a   ; lo guarda donde apunta HL
	inc hl			;9e2b   ; HL al byte siguiente, que es el que toca
	ld (hl),a			;9e2c   ; lo guarda donde apunta HL
	inc hl			;9e2d   ; HL al byte siguiente, que es el que toca
	ld (hl),a			;9e2e   ; lo guarda donde apunta HL
	inc hl			;9e2f   ; HL al byte siguiente, que es el que toca
	ld (hl),a			;9e30   ; lo guarda donde apunta HL
	add hl,sp			;9e31
	djnz pieza_negra_1		;9e32   ; repite desde 0x9E2A, 32 vueltas
	ex de,hl			;9e34   ; HL pasa a DE, y al reves
	ld sp,(0a439h)		;9e35   ; la pila, guardada
	ret			;9e39   ; fin de pieza_negra
siete_columnas_corridas:		; Las piezas de cinco bytes
	ld a,007h		;9e3a   ; 7, para las columnas que quedan
	ld (0a43ch),a		;9e3c   ; guarda las columnas que quedan
columna_corrida:		; Cuatro piezas de arriba abajo
	ld a,(0a43ch)		;9e3f   ; las columnas que quedan
	and a			;9e42   ; es cero? (las columnas que quedan)
	ret z			;9e43   ; sale de columna_corrida si es cero: las columnas que quedan
	ld hl,03a00h		;9e44   ; la copia de la pantalla, en la RAM
	ld a,(0a43dh)		;9e47   ; la columna en que pinta
	ld d,000h		;9e4a   ; D a cero: solo cuenta E
	ld e,a			;9e4c   ; la columna en que pinta, a E
	add hl,de			;9e4d   ; la copia de la pantalla, en la RAM + DE
	ex de,hl			;9e4e   ; HL pasa a DE: la copia de la pantalla, en la RAM
	ld bc,(0a44eh)		;9e4f   ; la casilla del mapa que toca
	ld a,(bc)			;9e53
	and 03fh		;9e54   ; la columna en que pinta: solo los bits de 0x3F
	inc bc			;9e56   ; BC, uno mas de la casilla del mapa que toca
	ld (0a44eh),bc		;9e57   ; guarda la casilla del mapa que toca
	and a			;9e5b   ; mira si A es cero
	jr nz,columna_corrida_1		;9e5c   ; no: adelante, a 0x9E63: donde esta cada pieza corrida
	call pieza_negra_corrida		;9e5e   ; un byte mas alla
	jr columna_corrida_2		;9e61   ; adelante, a 0x9E7A: la casilla del mapa que toca
columna_corrida_1:
	dec a			;9e63
	ld h,000h		;9e64   ; H a cero, para multiplicar solo L
	ld l,a			;9e66
	add hl,hl			;9e67   ; HL x 2, y ya esta
	ld bc,0a3d1h		;9e68   ; donde esta cada pieza corrida
	add hl,bc			;9e6b   ; HL + donde esta cada pieza corrida
	ld c,(hl)			;9e6c   ; C, byte bajo de la direccion leida
	inc hl			;9e6d   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;9e6e   ; B, byte alto: que copia corrida toca
	ld l,c			;9e6f   ; donde esta cada pieza corrida, a L
	ld h,b			;9e70   ; donde esta cada pieza corrida, a H
	ld bc,(0a44ah)		;9e71   ; que copia corrida toca
	add hl,bc			;9e75   ; HL + que copia corrida toca
	ex de,hl			;9e76   ; HL pasa a DE: que copia corrida toca
	call pieza_corrida		;9e77   ; 32 lineas de cinco bytes
columna_corrida_2:
	ld hl,(0a44eh)		;9e7a   ; la casilla del mapa que toca
	ld a,(hl)			;9e7d   ; lee la casilla del mapa que toca
	and 03fh		;9e7e   ; la casilla del mapa que toca: solo los bits de 0x3F
	inc hl			;9e80   ; HL al byte siguiente de la casilla del mapa que toca
	ld (0a44eh),hl		;9e81   ; guarda la casilla del mapa que toca
	and a			;9e84   ; mira si A es cero
	jr nz,columna_corrida_3		;9e85   ; no: adelante, a 0x9E8C: donde esta cada pieza corrida
	call pieza_negra_corrida		;9e87   ; un byte mas alla
	jr columna_corrida_4		;9e8a   ; adelante, a 0x9EA3: la casilla del mapa que toca
columna_corrida_3:
	dec a			;9e8c
	ld l,a			;9e8d
	ld h,000h		;9e8e   ; H a cero, para multiplicar solo L
	add hl,hl			;9e90   ; HL x 2, y ya esta
	ld bc,0a3d1h		;9e91   ; donde esta cada pieza corrida
	add hl,bc			;9e94   ; HL + donde esta cada pieza corrida
	ld c,(hl)			;9e95   ; C, byte bajo de la direccion leida
	inc hl			;9e96   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;9e97   ; B, byte alto: que copia corrida toca
	ld l,c			;9e98   ; donde esta cada pieza corrida, a L
	ld h,b			;9e99   ; donde esta cada pieza corrida, a H
	ld bc,(0a44ah)		;9e9a   ; que copia corrida toca
	add hl,bc			;9e9e   ; HL + que copia corrida toca
	ex de,hl			;9e9f   ; HL pasa a DE: que copia corrida toca
	call pieza_corrida		;9ea0   ; 32 lineas de cinco bytes
columna_corrida_4:
	ld hl,(0a44eh)		;9ea3   ; la casilla del mapa que toca
	ld a,(hl)			;9ea6   ; lee la casilla del mapa que toca
	and 03fh		;9ea7   ; la casilla del mapa que toca: solo los bits de 0x3F
	inc hl			;9ea9   ; HL al byte siguiente de la casilla del mapa que toca
	ld (0a44eh),hl		;9eaa   ; guarda la casilla del mapa que toca
	and a			;9ead   ; mira si A es cero
	jr nz,columna_corrida_5		;9eae   ; no: adelante, a 0x9EB5: donde esta cada pieza corrida
	call pieza_negra_corrida		;9eb0   ; un byte mas alla
	jr columna_corrida_6		;9eb3   ; adelante, a 0x9ECC: la casilla del mapa que toca
columna_corrida_5:
	dec a			;9eb5
	ld l,a			;9eb6
	ld h,000h		;9eb7   ; H a cero, para multiplicar solo L
	add hl,hl			;9eb9   ; HL x 2, y ya esta
	ld bc,0a3d1h		;9eba   ; donde esta cada pieza corrida
	add hl,bc			;9ebd   ; HL + donde esta cada pieza corrida
	ld c,(hl)			;9ebe   ; C, byte bajo de la direccion leida
	inc hl			;9ebf   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;9ec0   ; B, byte alto: que copia corrida toca
	ld l,c			;9ec1   ; donde esta cada pieza corrida, a L
	ld h,b			;9ec2   ; donde esta cada pieza corrida, a H
	ld bc,(0a44ah)		;9ec3   ; que copia corrida toca
	add hl,bc			;9ec7   ; HL + que copia corrida toca
	ex de,hl			;9ec8   ; HL pasa a DE: que copia corrida toca
	call pieza_corrida		;9ec9   ; 32 lineas de cinco bytes
columna_corrida_6:
	ld hl,(0a44eh)		;9ecc   ; la casilla del mapa que toca
	ld a,(hl)			;9ecf   ; lee la casilla del mapa que toca
	and 03fh		;9ed0   ; la casilla del mapa que toca: solo los bits de 0x3F
	inc hl			;9ed2   ; HL al byte siguiente de la casilla del mapa que toca
	ld (0a44eh),hl		;9ed3   ; guarda la casilla del mapa que toca
	and a			;9ed6   ; mira si A es cero
	jr nz,columna_corrida_7		;9ed7   ; no: adelante, a 0x9EDF: donde esta cada pieza corrida
	call pieza_negra_corrida		;9ed9   ; un byte mas alla
	jp columna_corrida_8		;9edc   ; adelante, a 0x9EF6: las columnas que quedan
columna_corrida_7:
	dec a			;9edf
	ld l,a			;9ee0
	ld h,000h		;9ee1   ; H a cero, para multiplicar solo L
	add hl,hl			;9ee3   ; HL x 2, y ya esta
	ld bc,0a3d1h		;9ee4   ; donde esta cada pieza corrida
	add hl,bc			;9ee7   ; HL + donde esta cada pieza corrida
	ld c,(hl)			;9ee8   ; C, byte bajo de la direccion leida
	inc hl			;9ee9   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;9eea   ; B, byte alto: que copia corrida toca
	ld l,c			;9eeb   ; donde esta cada pieza corrida, a L
	ld h,b			;9eec   ; donde esta cada pieza corrida, a H
	ld bc,(0a44ah)		;9eed   ; que copia corrida toca
	add hl,bc			;9ef1   ; HL + que copia corrida toca
	ex de,hl			;9ef2   ; HL pasa a DE: que copia corrida toca
	call pieza_corrida		;9ef3   ; 32 lineas de cinco bytes
columna_corrida_8:
	ld a,(0a43ch)		;9ef6   ; las columnas que quedan
	dec a			;9ef9   ; las columnas que quedan - 1
	ld (0a43ch),a		;9efa   ; guarda las columnas que quedan
	ld a,(0a43dh)		;9efd   ; la columna en que pinta
	add a,004h		;9f00   ; la columna en que pinta + 4
	ld (0a43dh),a		;9f02   ; guarda la columna en que pinta
	jp columna_corrida		;9f05   ; cuatro piezas de arriba abajo
pieza_negra_corrida:		; Un byte mas alla
	inc de			;9f08   ; DE al byte siguiente, para la proxima
	call pieza_negra		;9f09   ; 32 lineas a cero
	dec de			;9f0c   ; DE, al byte de antes
	ret			;9f0d   ; fin de pieza_negra_corrida
columna_nueva:		; El decorado entra justo en la casilla: seis columnas
	ld a,004h		;9f0e   ; 4, para la columna en que pinta
	ld (0a43dh),a		;9f10   ; guarda la columna en que pinta
	ld hl,(0a44ch)		;9f13   ; por donde va el mapa
	ld a,(0a448h)		;9f16   ; hacia donde corre el decorado
	and a			;9f19   ; es cero? (hacia donde corre el decorado)
	jr z,columna_nueva_1		;9f1a   ; si: adelante, a 0x9F20: por donde va el mapa
	inc hl			;9f1c   ; HL al byte siguiente de por donde va el mapa
	inc hl			;9f1d   ; HL al byte siguiente de por donde va el mapa
	inc hl			;9f1e   ; HL al byte siguiente de por donde va el mapa
	inc hl			;9f1f   ; HL al byte siguiente de por donde va el mapa
columna_nueva_1:
	ld (0a44ch),hl		;9f20   ; guarda por donde va el mapa
	ld (0a44eh),hl		;9f23   ; guarda la casilla del mapa que toca
	ld a,006h		;9f26   ; 6, para las columnas que quedan
	ld (0a43ch),a		;9f28   ; guarda las columnas que quedan
	call columna_en_su_sitio		;9f2b   ; cuatro piezas de arriba abajo
	ret			;9f2e   ; fin de columna_nueva
decorado_a_8:		; Las piezas en su sitio, ocho puntos a la izquierda
	ld a,003h		;9f2f   ; 3, para la columna en que pinta
decorado_a_8_1:
	ld (0a43dh),a		;9f31   ; guarda la columna en que pinta
	call siete_columnas		;9f34   ; las piezas en su sitio
	ret			;9f37   ; fin de decorado_a_8
decorado_de_2_a_6:		; Corridas
	ld a,(0a449h)		;9f38   ; los puntos que lleva corridos la casilla
	sub 002h		;9f3b   ; los puntos que lleva corridos la casilla - 2
	call que_copia_corrida		;9f3d   ; la de 2, la de 4 o la de 6 puntos
	ld a,003h		;9f40   ; 3, para la columna en que pinta
decorado_de_2_a_6_1:
	ld (0a43dh),a		;9f42   ; guarda la columna en que pinta
	call siete_columnas_corridas		;9f45   ; las piezas de cinco bytes
	ret			;9f48   ; fin de decorado_de_2_a_6
decorado_a_16:		; En su sitio
	ld a,002h		;9f49
	jp decorado_a_8_1		;9f4b   ; atras, a 0x9F31: la columna en que pinta
decorado_de_10_a_14:		; Corridas
	ld a,(0a449h)		;9f4e   ; los puntos que lleva corridos la casilla
	sub 00ah		;9f51   ; los puntos que lleva corridos la casilla - 0x0A
	call que_copia_corrida		;9f53   ; la de 2, la de 4 o la de 6 puntos
	ld a,002h		;9f56
	jp decorado_de_2_a_6_1		;9f58   ; atras, a 0x9F42: la columna en que pinta
decorado_a_24:		; En su sitio
	ld a,001h		;9f5b
	jp decorado_a_8_1		;9f5d   ; atras, a 0x9F31: la columna en que pinta
decorado_de_18_a_22:		; Corridas
	ld a,(0a449h)		;9f60   ; los puntos que lleva corridos la casilla
	sub 012h		;9f63   ; los puntos que lleva corridos la casilla - 0x12
	call que_copia_corrida		;9f65   ; la de 2, la de 4 o la de 6 puntos
	ld a,001h		;9f68
	jp decorado_de_2_a_6_1		;9f6a   ; atras, a 0x9F42: la columna en que pinta
decorado_de_26_a_30:		; Corridas
	ld a,(0a449h)		;9f6d   ; los puntos que lleva corridos la casilla
	sub 01ah		;9f70   ; los puntos que lleva corridos la casilla - 0x1A
	call que_copia_corrida		;9f72   ; la de 2, la de 4 o la de 6 puntos
	xor a			;9f75   ; A a cero, y sin acarreo
	jp decorado_de_2_a_6_1		;9f76   ; atras, a 0x9F42: la columna en que pinta
que_copia_corrida:		; La de 2, la de 4 o la de 6 puntos
	cp 002h		;9f79   ; 2?
	jr z,que_copia_corrida_2		;9f7b   ; si: adelante, a 0x9F86
	jr nc,que_copia_corrida_3		;9f7d   ; no: adelante, a 0x9F8B
	ld hl,00000h		;9f7f
que_copia_corrida_1:
	ld (0a44ah),hl		;9f82   ; guarda que copia corrida toca
	ret			;9f85   ; fin de que_copia_corrida
que_copia_corrida_2:
	ld hl,000a0h		;9f86
	jr que_copia_corrida_1		;9f89   ; atras, a 0x9F82: que copia corrida toca
que_copia_corrida_3:
	ld hl,00140h		;9f8b
	jr que_copia_corrida_1		;9f8e   ; atras, a 0x9F82: que copia corrida toca
decorado_hacia_atras:		; Al andar a la izquierda
	ld a,(0a449h)		;9f90   ; los puntos que lleva corridos la casilla
	sub 002h		;9f93   ; los puntos que lleva corridos la casilla - 2
	cp 0feh		;9f95   ; los puntos que lleva corridos la casilla: 0xFE?
	jp nz,decorado_hacia_atras_1		;9f97   ; no: adelante, a 0x9F9C: los puntos que lleva corridos la casilla
	ld a,01eh		;9f9a   ; 0x1E, para los puntos que lleva corridos la casilla
decorado_hacia_atras_1:
	ld (0a449h),a		;9f9c   ; guarda los puntos que lleva corridos la casilla
	and a			;9f9f   ; mira si A es cero
	jr z,columna_anterior		;9fa0   ; si: una columna del mapa menos
	jp pinta_el_decorado_3		;9fa2   ; atras, a 0x9D4E
columna_anterior:		; Una columna del mapa menos
	xor a			;9fa5   ; A a cero, para la columna en que pinta
	ld (0a43dh),a		;9fa6   ; guarda la columna en que pinta
	ld hl,(0a44ch)		;9fa9   ; por donde va el mapa
	dec hl			;9fac   ; HL, al byte de antes de por donde va el mapa
	dec hl			;9fad   ; HL, al byte de antes de por donde va el mapa
	dec hl			;9fae   ; HL, al byte de antes de por donde va el mapa
	dec hl			;9faf   ; HL, al byte de antes de por donde va el mapa
	ld (0a44ch),hl		;9fb0   ; guarda por donde va el mapa
	ld (0a44eh),hl		;9fb3   ; guarda la casilla del mapa que toca
	ld a,007h		;9fb6   ; 7, para las columnas que quedan
	ld (0a43ch),a		;9fb8   ; guarda las columnas que quedan
	call columna_en_su_sitio		;9fbb   ; cuatro piezas de arriba abajo
	ret			;9fbe   ; fin de columna_anterior
suelto_9FBF:		; Un RET que nadie usa
	ret			;9fbf   ; un RET que nadie usa
direcciones_de_las_piezas:		; Las 52, de 128 en 128
	ld a,034h		;9fc0
	ld bc,00080h		;9fc2   ; 128: para sumarlo
	ld hl,0de28h		;9fc5   ; 0xDE28: a lo que se suma
	ld de,0a369h		;9fc8   ; donde esta cada pieza
direcciones_de_las_piezas_1:
	add hl,bc			;9fcb   ; 0xDE28: a lo que se suma + 128: para sumarlo
	ex de,hl			;9fcc   ; HL pasa a DE, y al reves
	ld (hl),e			;9fcd   ; guarda 0xDE28: a lo que se suma, byte bajo en donde esta cada pieza
	inc hl			;9fce   ; HL al byte siguiente, que es el que toca
	ld (hl),d			;9fcf   ; guarda 0xDE28: a lo que se suma, byte alto en donde esta cada pieza
	ex de,hl			;9fd0   ; HL pasa a DE, y al reves
	inc de			;9fd1   ; DE al byte siguiente, para la proxima
	dec a			;9fd2
	ret z			;9fd3   ; sale de direcciones_de_las_piezas si es cero
	jr direcciones_de_las_piezas_1		;9fd4   ; atras, a 0x9FCB
colores_de_la_calle:		; Tres franjas: la casa, lo de abajo y el suelo
	ld a,(0a43bh)		;9fd6   ; que calle es
	and a			;9fd9   ; es cero? (que calle es)
	jr z,colores_de_la_calle_1		;9fda   ; si: adelante, a 0x9FE4: el primer tercio de la pantalla
	cp 002h		;9fdc   ; 2?
	jr z,pinta_la_franja_3		;9fde   ; si: adelante, a 0xA03E: 8 vueltas
	jr c,pinta_la_franja_2		;9fe0   ; si: adelante, a 0xA02E: 8 vueltas
	jr nc,pinta_la_franja_4		;9fe2   ; no: adelante, a 0xA04E: 8 vueltas
colores_de_la_calle_1:
	ld b,008h		;9fe4
	ld a,0a1h		;9fe6
	call franja_de_arriba		;9fe8   ; el primer tercio de la pantalla
	ld b,004h		;9feb
	ld a,0a1h		;9fed
	call franja_de_en_medio		;9fef   ; el segundo tercio
	ld b,004h		;9ff2
	ld a,0e1h		;9ff4
	ld hl,02920h		;9ff6
	call pinta_la_franja		;9ff9   ; 24 columnas de B casillas
color_del_suelo:		; Blanco sobre negro
	ld b,002h		;9ffc
	ld a,0f1h		;9ffe   ; blanco sobre negro
	jr franja_de_en_medio_1		;a000   ; adelante, a 0xA00C
franja_de_arriba:		; El primer tercio de la pantalla
	ld hl,02100h		;a002
	jr pinta_la_franja		;a005   ; 24 columnas de B casillas
franja_de_en_medio:		; El segundo tercio
	ld hl,02900h		;a007
	jr pinta_la_franja		;a00a   ; 24 columnas de B casillas
franja_de_en_medio_1:
	ld b,002h		;a00c
	ld hl,03100h		;a00e
pinta_la_franja:		; 24 columnas de B casillas
	sla b		;a011   ; B: x 2
	sla b		;a013   ; B: x 2
	sla b		;a015   ; B: x 2
	ld c,018h		;a017
pinta_la_franja_1:
	push af			;a019   ; guarda A y banderas mientras llama a llena_la_VRAM
	push bc			;a01a   ; guarda BC mientras llama a llena_la_VRAM
	push hl			;a01b   ; guarda HL mientras llama a llena_la_VRAM
	ld e,b			;a01c
	ld b,a			;a01d
	ld d,000h		;a01e
	call llena_la_VRAM		;a020   ; DE bytes con el valor B
	pop hl			;a023   ; HL otra vez, como en 0xA01B
	ld de,00040h		;a024   ; 64: para sumarlo
	add hl,de			;a027   ; HL + 64: para sumarlo
	pop bc			;a028   ; BC otra vez, como en 0xA01A
	pop af			;a029   ; A y banderas otra vez, como en 0xA019
	dec c			;a02a
	jr nz,pinta_la_franja_1		;a02b   ; no: atras, a 0xA019
	ret			;a02d   ; fin de pinta_la_franja
pinta_la_franja_2:
	ld b,008h		;a02e   ; 8 vueltas
	ld a,0b1h		;a030
	call franja_de_arriba		;a032   ; el primer tercio de la pantalla
	ld b,008h		;a035   ; 8 vueltas
	ld a,0b1h		;a037
	call franja_de_en_medio		;a039   ; el segundo tercio
	jr color_del_suelo		;a03c   ; blanco sobre negro
pinta_la_franja_3:
	ld b,008h		;a03e   ; 8 vueltas
	ld a,0e1h		;a040
	call franja_de_arriba		;a042   ; el primer tercio de la pantalla
	ld b,008h		;a045   ; 8 vueltas
	ld a,0e1h		;a047
	call franja_de_en_medio		;a049   ; el segundo tercio
	jr color_del_suelo		;a04c   ; blanco sobre negro
pinta_la_franja_4:
	ld b,008h		;a04e   ; 8 vueltas
	ld a,0e1h		;a050
	call franja_de_arriba		;a052   ; el primer tercio de la pantalla
	ld b,004h		;a055   ; 4 vueltas
	ld a,0e1h		;a057
	call franja_de_en_medio		;a059   ; el segundo tercio
	ld hl,02920h		;a05c
	ld b,004h		;a05f   ; 4 vueltas
	ld a,0b1h		;a061
	call pinta_la_franja		;a063   ; 24 columnas de B casillas
	jr color_del_suelo		;a066   ; blanco sobre negro
suena_el_disparo:		; Durante siete vueltas repite los mismos registros
	ld a,(0a368h)		;a068   ; el disparo que suena
	and a			;a06b   ; es cero? (el disparo que suena)
	ret z			;a06c   ; sale de suena_el_disparo si es cero: el disparo que suena
	cp 0ffh		;a06d   ; es 0xFF?
	ret z			;a06f   ; sale de suena_el_disparo si es igual
	ld a,(0a368h)		;a070   ; el disparo que suena
	and a			;a073   ; es cero? (el disparo que suena)
	ret z			;a074   ; sale de suena_el_disparo si es cero: el disparo que suena
	inc a			;a075
	cp 008h		;a076   ; 8?
	jr nz,suena_el_disparo_1		;a078   ; no: adelante, a 0xA07F: el disparo que suena
	xor a			;a07a   ; A a cero, para el disparo que suena
	ld (0a368h),a		;a07b   ; guarda el disparo que suena
	ret			;a07e   ; fin de suena_el_disparo
suena_el_disparo_1:
	ld (0a368h),a		;a07f   ; guarda el disparo que suena
	ld hl,0a095h		;a082   ; seis registros del chip y su valor
	ld b,(hl)			;a085   ; B, de seis registros del chip y su valor
	inc hl			;a086   ; HL al byte siguiente de seis registros del chip y su valor
suena_el_disparo_2:
	push bc			;a087   ; guarda BC: hace falta para otra cosa (elige el registro del PSG)
	ld a,(hl)			;a088   ; lee seis registros del chip y su valor
	inc hl			;a089   ; HL al byte siguiente de seis registros del chip y su valor
	ld c,(hl)			;a08a   ; C, de seis registros del chip y su valor
	inc hl			;a08b   ; HL al byte siguiente de seis registros del chip y su valor
	out (0a0h),a		;a08c   ; elige el registro del PSG
	ld a,c			;a08e   ; seis registros del chip y su valor, a A
	out (0a1h),a		;a08f   ; su valor
	pop bc			;a091   ; BC otra vez, como en 0xA087
	djnz suena_el_disparo_2		;a092   ; repite desde 0xA087, B vueltas
	ret			;a094   ; fin de suena_el_disparo

; ----------------------------------------------------------------------
; DATOS sonido_del_disparo: Seis registros del chip y su valor
;   0xa095..0xa0a2  (13 bytes)
DATA_sonido_del_disparo:
	defb 006h,006h,014h,009h,010h,00bh,0ffh,00ch,001h,00dh,001h,007h,02fh	; a095  ............/

; ======================================================================
; CODIGO 0xa0a2..0xa12e  (140 bytes)
; ======================================================================


espera:		; Tantas esperas de 21 milesimas como diga A
	push bc			;a0a2   ; guarda BC: el bucle lo gasta
espera_1:
	ld c,015h		;a0a3   ; 21 veces 256
espera_2:
	ld b,000h		;a0a5   ; 0 vueltas
espera_3:
	djnz espera_3		;a0a7   ; repite desde 0xA0A7, 256 vueltas
	dec c			;a0a9   ; 21 veces 256 - 1
	jr nz,espera_2		;a0aa   ; no: atras, a 0xA0A5: 0 vueltas
	dec a			;a0ac
	jr nz,espera_1		;a0ad   ; no: atras, a 0xA0A3: 21 veces 256
	pop bc			;a0af   ; BC otra vez, como en 0xA0A2
	ret			;a0b0   ; fin de espera
letreros:		; Solo en la demostracion: el menu y quien ha hecho el juego
	ld a,(0a48bh)		;a0b1   ; si es la demostracion
	and a			;a0b4   ; es cero? (si es la demostracion)
	ret z			;a0b5   ; sale de letreros si es cero: si es la demostracion
	ld a,(0a48ch)		;a0b6   ; la cuenta de los letreros
	dec a			;a0b9   ; la cuenta de los letreros - 1
	ld (0a48ch),a		;a0ba   ; hasta 102, los creditos
	cp 066h		;a0bd   ; la cuenta de los letreros: 0x66?
	jp nc,creditos		;a0bf   ; no: los seis letreros
	and a			;a0c2   ; mira si A es cero
	jr nz,letreros_1		;a0c3   ; no: adelante, a 0xA0CD: lo que le queda a la demostracion
	ld a,0c8h		;a0c5   ; 0xC8, para la cuenta de los letreros
	ld (0a48ch),a		;a0c7   ; guarda la cuenta de los letreros
	jp creditos		;a0ca   ; los seis letreros
letreros_1:
	ld a,(0a446h)		;a0cd   ; lo que le queda a la demostracion
	ld b,a			;a0d0   ; lo que le queda a la demostracion, a B
	exx			;a0d1   ; cambia al otro juego de registros: si se juega con palanca
	ld a,(0a47dh)		;a0d2   ; si se juega con palanca
	and a			;a0d5   ; es cero? (si se juega con palanca)
	jr nz,letreros_2		;a0d6   ; no: adelante, a 0xA0DE: el sitio del letrero, en la copia
	exx			;a0d8   ; vuelve a los de antes: el elegido parpadea
	bit 2,b		;a0d9   ; el elegido parpadea
	exx			;a0db   ; cambia al otro juego de registros: el sitio del letrero, en la copia
	jr nz,letreros_3		;a0dc   ; no: adelante, a 0xA0E7: si se juega con palanca
letreros_2:
	ld de,03e0bh		;a0de   ; el sitio del letrero, en la copia
	ld hl,0a4eah		;a0e1   ; TECLADO, JOYSTICK, COMIENZO y PROGRAMADOR
	call escribe_un_texto		;a0e4   ; en la copia de la pantalla, hasta un 255
letreros_3:
	ld a,(0a47dh)		;a0e7   ; si se juega con palanca
	cp 001h		;a0ea   ; si se juega con palanca: 1?
	jr nz,letreros_4		;a0ec   ; no: adelante, a 0xA0F4: en la copia de la pantalla, hasta un 255
	exx			;a0ee   ; vuelve a los de antes
	bit 2,b		;a0ef   ; bit 2 de B?
	exx			;a0f1   ; cambia al otro juego de registros: en la copia de la pantalla, hasta un 255
	jr nz,letreros_5		;a0f2   ; no: adelante, a 0xA0FD: en la copia de la pantalla, hasta un 255
letreros_4:
	ld de,0400bh		;a0f4
	ld hl,0a4f4h		;a0f7
	call escribe_un_texto		;a0fa   ; en la copia de la pantalla, hasta un 255
letreros_5:
	ld de,0420bh		;a0fd
	ld hl,0a4ffh		;a100
	call escribe_un_texto		;a103   ; en la copia de la pantalla, hasta un 255
mira_el_menu:		; C empieza, J palanca y T teclado
	ld ix,0a12eh		;a106   ; fila y bit
	ld e,000h		;a10a
	ld b,003h		;a10c
	call lee_las_teclas		;a10e   ; B teclas de la tabla IX, un bit cada una en E
	ld a,e			;a111
	and 007h		;a112   ; A: solo los bits de 7
	cp 001h		;a114   ; 1?
	jr nz,mira_el_menu_1		;a116   ; no: adelante, a 0xA11C: si se juega con palanca
	pop af			;a118   ; saca A y banderas, que se guardo antes de llegar aqui
	jp partida_nueva		;a119   ; quita la demostracion y empieza en la primera calle
mira_el_menu_1:
	cp 002h		;a11c   ; 2?
	jr nz,mira_el_menu_2		;a11e   ; no: adelante, a 0xA126: si se juega con palanca
	ld a,001h		;a120   ; 1, para si se juega con palanca
	ld (0a47dh),a		;a122   ; guarda si se juega con palanca
	ret			;a125   ; fin de mira_el_menu
mira_el_menu_2:
	cp 004h		;a126   ; 4?
	ret nz			;a128   ; sale de mira_el_menu si no es igual
	xor a			;a129   ; A a cero, para si se juega con palanca
	ld (0a47dh),a		;a12a   ; guarda si se juega con palanca
	ret			;a12d   ; fin de mira_el_menu

; ----------------------------------------------------------------------
; DATOS teclas_del_menu: Fila y bit: T, J y C
;   0xa12e..0xa134  (6 bytes)
DATA_teclas_del_menu:
	defb 0f5h,002h,0f3h,080h,0f3h,001h	; a12e

; ======================================================================
; CODIGO 0xa134..0xa1ce  (154 bytes)
; ======================================================================


creditos:		; Los seis letreros
	ld de,03d06h		;a134
	ld hl,0a50ah		;a137
	call escribe_un_texto		;a13a   ; en la copia de la pantalla, hasta un 255
	ld de,03e0ah		;a13d
	ld hl,0f8a8h		;a140   ; JOSE MANUEL MUÑOZ, GRAFISTA, ROBERTO P ACEBES, MUSICO y GOMINOLAS
	call escribe_un_texto		;a143   ; en la copia de la pantalla, hasta un 255
	ld de,04006h		;a146
	ld hl,0f8bah		;a149
	call escribe_un_texto		;a14c   ; en la copia de la pantalla, hasta un 255
	ld de,0410ah		;a14f
	ld hl,0f8c3h		;a152
	call escribe_un_texto		;a155   ; en la copia de la pantalla, hasta un 255
	ld de,04306h		;a158
	ld hl,0f8d4h		;a15b
	call escribe_un_texto		;a15e   ; en la copia de la pantalla, hasta un 255
	ld de,0440ah		;a161
	ld hl,0f8dbh		;a164
	call escribe_un_texto		;a167   ; en la copia de la pantalla, hasta un 255
	jp mira_el_menu		;a16a   ; C empieza, J palanca y T teclado
escribe_un_texto:		; En la copia de la pantalla, hasta un 255
	ld a,(hl)			;a16d   ; lee el byte que toca
	inc hl			;a16e   ; HL al byte siguiente, para la proxima
	cp 0ffh		;a16f   ; es 0xFF?
	ret z			;a171   ; sale de escribe_un_texto si es igual
	push hl			;a172   ; guarda HL: el bucle lo gasta
	cp 020h		;a173   ; 0x20?
	jr z,escribe_un_texto_3		;a175   ; si: adelante, a 0xA1A1: 9 vueltas
	add a,a			;a177   ; ocho bytes por letra
	add a,a			;a178   ; ocho bytes por letra
	add a,a			;a179   ; ocho bytes por letra
	ld c,a			;a17a
	ld b,000h		;a17b   ; 0 vueltas
	ld hl,0a76eh		;a17d   ; las letras
	add hl,bc			;a180   ; las letras + BC
	xor a			;a181   ; la primera linea de la letra siempre es negra
	ld (de),a			;a182   ; lo guarda donde apunta DE: la primera linea de la letra siempre es
	ld bc,00020h		;a183   ; 32: para sumarlo
	ex de,hl			;a186   ; HL pasa a DE: las letras
	add hl,bc			;a187   ; HL + 32: para sumarlo
	ex de,hl			;a188   ; HL pasa a DE, y al reves
	ld b,008h		;a189   ; 8 vueltas
escribe_un_texto_1:
	ld a,(hl)			;a18b   ; lee el byte que toca
	inc hl			;a18c   ; HL al byte siguiente, para la proxima
	ld (de),a			;a18d   ; lo guarda donde apunta DE
	ld a,b			;a18e   ; 8 vueltas, a A
	ld bc,00020h		;a18f   ; 32: para sumarlo
	ex de,hl			;a192   ; HL pasa a DE, y al reves
	add hl,bc			;a193   ; 32: para sumarlo + 32: para sumarlo
	ex de,hl			;a194   ; HL pasa a DE, y al reves
	ld b,a			;a195   ; 8 vueltas, a B
	djnz escribe_un_texto_1		;a196   ; repite desde 0xA18B, 8 vueltas
escribe_un_texto_2:
	ld hl,0fee1h		;a198   ; 0xFEE1: a lo que se suma
	ex de,hl			;a19b   ; HL pasa a DE, y al reves
	add hl,de			;a19c   ; 32: para sumarlo + 0xFEE1: a lo que se suma
	ex de,hl			;a19d   ; HL pasa a DE, y al reves
	pop hl			;a19e   ; HL otra vez, como en 0xA172
	jr escribe_un_texto		;a19f   ; en la copia de la pantalla, hasta un 255
escribe_un_texto_3:
	xor a			;a1a1   ; A a cero, y sin acarreo
	ld b,009h		;a1a2   ; 9 vueltas
escribe_un_texto_4:
	ld (de),a			;a1a4   ; lo guarda donde apunta DE
	ld hl,00020h		;a1a5   ; 0x0020: a lo que se suma
	ex de,hl			;a1a8   ; HL pasa a DE, y al reves
	add hl,de			;a1a9   ; HL + 0x0020: a lo que se suma
	ex de,hl			;a1aa   ; HL pasa a DE, y al reves
	djnz escribe_un_texto_4		;a1ab   ; repite desde 0xA1A4, 9 vueltas
	jr escribe_un_texto_2		;a1ad   ; atras, a 0xA198
pon_la_pantalla:		; Registros, puntos y colores a cero, nombres, y la enciende
	call registros_del_VDP		;a1af   ; los ocho, apagada
	call borra_los_puntos		;a1b2   ; 6144 ceros
	call nombres_por_columnas		;a1b5   ; asi ocho bytes seguidos bajan una casilla entera
	jp enciende_la_pantalla		;a1b8   ; vuelven las interrupciones, y con ellas la musica
registros_del_VDP:		; Los ocho, apagada
	ld c,099h		;a1bb
	ld hl,0a1ceh		;a1bd   ; del 7 al 0
	ld b,008h		;a1c0
registros_del_VDP_1:
	outi		;a1c2
	ld a,b			;a1c4
	or 080h		;a1c5   ; el numero del registro, detras de su valor
	out (c),a		;a1c7
	and 07fh		;a1c9   ; A: solo los bits de 0x7F
	jr nz,registros_del_VDP_1		;a1cb   ; no: atras, a 0xA1C2: del registro, detras de su valor
	ret			;a1cd   ; fin de registros_del_VDP

; ----------------------------------------------------------------------
; DATOS registros_del_VDP_al_empezar: Del 7 al 0
;   0xa1ce..0xa1d6  (8 bytes)
DATA_registros_del_VDP_al_empezar:
	defb 001h,007h,036h,003h,0ffh,006h,080h,002h	; a1ce  ..6.....

; ======================================================================
; CODIGO 0xa1d6..0xa24f  (121 bytes)
; ======================================================================


borra_los_puntos:		; 6144 ceros
	ld b,000h		;a1d6   ; 0 vueltas
	ld de,01800h		;a1d8
	ld hl,00000h		;a1db
llena_la_VRAM:		; DE bytes con el valor B
	call escribe_en_la_VRAM		;a1de   ; la direccion de HL
	ld c,098h		;a1e1
llena_la_VRAM_1:
	out (c),b		;a1e3
	dec de			;a1e5   ; DE, una vuelta menos
	ld a,d			;a1e6   ; queda algo en DE?
	or e			;a1e7   ; cero si los dos bytes de DE lo son
	jr nz,llena_la_VRAM_1		;a1e8   ; no: atras, a 0xA1E3
	ret			;a1ea   ; fin de llena_la_VRAM
nombres_por_columnas:		; Asi ocho bytes seguidos bajan una casilla entera
	ld hl,01800h		;a1eb
	call escribe_en_la_VRAM		;a1ee   ; la direccion de HL
	ld a,098h		;a1f1
	ld b,003h		;a1f3   ; 3 vueltas
nombres_por_columnas_1:
	xor a			;a1f5   ; A a cero, y sin acarreo
nombres_por_columnas_2:
	out (c),a		;a1f6
	add a,008h		;a1f8   ; de ocho en ocho: el de debajo es el siguiente
	jr nc,nombres_por_columnas_2		;a1fa   ; no: atras, a 0xA1F6: de ocho en ocho
	inc a			;a1fc
	cp 008h		;a1fd   ; 8?
	jr nz,nombres_por_columnas_2		;a1ff   ; no: atras, a 0xA1F6: de ocho en ocho
	djnz nombres_por_columnas_1		;a201   ; repite desde 0xA1F5, 3 vueltas: de ocho en ocho
	ret			;a203   ; fin de nombres_por_columnas
enciende_la_pantalla:		; Con interrupciones
	ld c,099h		;a204
	ld b,0e2h		;a206   ; enciende la pantalla
	out (c),b		;a208
	ld b,081h		;a20a   ; 129 vueltas
	out (c),b		;a20c
	ret			;a20e   ; fin de enciende_la_pantalla
escribe_en_la_VRAM:		; La direccion de HL
	push af			;a20f   ; guarda A y banderas: hace falta para otra cosa (al VDP)
	in a,(099h)		;a210   ; al VDP
	ld a,l			;a212
	out (099h),a		;a213   ; al VDP
	ld a,h			;a215
	and 07fh		;a216   ; A: solo los bits de 0x7F
	or 040h		;a218   ; bit 6: es para escribir
	out (099h),a		;a21a   ; al VDP
	pop af			;a21c   ; A y banderas otra vez, como en 0xA20F
	ret			;a21d   ; fin de escribe_en_la_VRAM
lee_el_mando:		; Teclado o palanca, lo que se haya elegido
	ld a,(0a47dh)		;a21e   ; si se juega con palanca
	cp 001h		;a221   ; si se juega con palanca: 1?
	jp z,lee_la_palanca		;a223   ; si: la del puerto 1, por el chip de sonido
	ld ix,0a24fh		;a226   ; fila y bit
	ld e,000h		;a22a
	ld b,005h		;a22c   ; 5 vueltas
lee_las_teclas:		; B teclas de la tabla IX, un bit cada una en E
	di			;a22e   ; sin interrupciones mientras: Z, si esta pulsada
	call una_tecla		;a22f   ; Z, si esta pulsada
	jr nz,lee_las_teclas_1		;a232   ; no: adelante, a 0xA239
	scf			;a234   ; acarreo: lee_las_teclas dice que no
	rl e		;a235   ; E: a la izquierda, con el acarreo
	jr lee_las_teclas_2		;a237   ; adelante, a 0xA23C
lee_las_teclas_1:
	and a			;a239   ; mira si A es cero
	rl e		;a23a   ; E: a la izquierda, con el acarreo
lee_las_teclas_2:
	inc ix		;a23c   ; IX al byte siguiente
	inc ix		;a23e   ; IX al byte siguiente
	djnz lee_las_teclas		;a240   ; repite desde 0xA22E, 5 vueltas: Z, si esta pulsada
	jr $+76		;a242   ; en el aire, las dos cosas juntas son la bomba
una_tecla:		; Z, si esta pulsada
	ld a,(ix+000h)		;a244   ; la fila de la tecla
	out (0aah),a		;a247   ; la fila del teclado
	in a,(0a9h)		;a249   ; las teclas de la fila
	and (ix+001h)		;a24b   ; el bit de la tecla
	ret			;a24e   ; fin de una_tecla

; ----------------------------------------------------------------------
; DATOS teclas_de_la_partida: Fila y bit: espacio, Q, A, O y P
;   0xa24f..0xa259  (10 bytes)
DATA_teclas_de_la_partida:
	defb 0f8h,001h,0f4h,040h,0f2h,040h,0f4h,010h,0f4h,020h	; a24f  ...@.@... 

; ----------------------------------------------------------------------
; DATOS teclas_de_la_pausa: Fila y bit: H y V
;   0xa259..0xa25d  (4 bytes)
DATA_teclas_de_la_pausa:
	defb 0f3h,020h,0f5h,008h	; a259

; ======================================================================
; CODIGO 0xa25d..0xa364  (263 bytes)
; ======================================================================


lee_la_palanca:		; La del puerto 1, por el chip de sonido
	ld a,007h		;a25d   ; el registro 7: tono y ruido
	out (0a0h),a		;a25f   ; elige el registro del PSG
	in a,(0a2h)		;a261   ; lo que lee el PSG
	or 0c0h		;a263   ; los puertos de la palanca, de entrada
	push af			;a265   ; guarda A y banderas: hace falta para otra cosa (elige el registro del PSG)
	ld a,007h		;a266
	out (0a0h),a		;a268   ; elige el registro del PSG
	pop af			;a26a   ; A y banderas otra vez: su valor
	out (0a1h),a		;a26b   ; su valor
	ld a,00eh		;a26d   ; el registro 14: la palanca
	out (0a0h),a		;a26f   ; elige el registro del PSG
	in a,(0a2h)		;a271   ; lo que lee el PSG
	ld e,000h		;a273
	rra			;a275   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,lee_la_palanca_1		;a276   ; si: adelante, a 0xA27A
	set 3,e		;a278   ; pone el bit 3 de E
lee_la_palanca_1:
	rra			;a27a   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,lee_la_palanca_2		;a27b   ; si: adelante, a 0xA27F
	set 2,e		;a27d   ; pone el bit 2 de E
lee_la_palanca_2:
	rra			;a27f   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,lee_la_palanca_3		;a280   ; si: adelante, a 0xA284
	set 1,e		;a282   ; pone el bit 1 de E
lee_la_palanca_3:
	rra			;a284   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,lee_la_palanca_4		;a285   ; si: adelante, a 0xA289: si esta en el aire
	set 0,e		;a287   ; pone el bit 0 de E
lee_la_palanca_4:
	rra			;a289   ; A: a la derecha: el bit 0 sale al acarreo
	jr c,abajo_y_disparo		;a28a   ; si: en el aire, las dos cosas juntas son la bomba
	set 4,e		;a28c   ; pone el bit 4 de E
abajo_y_disparo:		; En el aire, las dos cosas juntas son la bomba
	ld a,(0a51dh)		;a28e   ; si esta en el aire
	and a			;a291   ; es cero? (si esta en el aire)
	jr z,abajo_y_disparo_1		;a292   ; si: adelante, a 0xA2A3: el mando
	ld a,e			;a294   ; abajo y disparo a la vez
	bit 2,a		;a295   ; bit 2 de A?
	jr z,abajo_y_disparo_2		;a297   ; no: adelante, a 0xA2A6: el mando
	bit 4,a		;a299   ; bit 4 de A?
	jr z,abajo_y_disparo_2		;a29b   ; no: adelante, a 0xA2A6: el mando
	set 5,a		;a29d   ; pasa a ser la bomba
	res 4,a		;a29f   ; quita el bit 4 de A
	jr abajo_y_disparo_2		;a2a1   ; adelante, a 0xA2A6: el mando
abajo_y_disparo_1:
	res 5,e		;a2a3   ; quita el bit 5 de E
	ld a,e			;a2a5
abajo_y_disparo_2:
	ld (0a450h),a		;a2a6   ; guarda el mando
	ret			;a2a9   ; fin de abajo_y_disparo
espera_una_tecla:		; Hasta que se pulse algo
	call hay_alguna_tecla		;a2aa   ; NZ si hay algo pulsado
	jr z,espera_una_tecla		;a2ad   ; si: hasta que se pulse algo
	ret			;a2af   ; fin de espera_una_tecla
espera_que_suelte:		; Hasta que no haya nada pulsado
	call hay_alguna_tecla		;a2b0   ; NZ si hay algo pulsado
	jr nz,espera_que_suelte		;a2b3   ; no: hasta que no haya nada pulsado
	ret			;a2b5   ; fin de espera_que_suelte
hay_alguna_tecla:		; NZ si hay algo pulsado
	di			;a2b6   ; sin interrupciones mientras: las filas de arriba no se tocan
	ld c,000h		;a2b7
hay_alguna_tecla_1:
	in a,(0aah)		;a2b9   ; las filas de arriba no se tocan
	and 0f0h		;a2bb   ; A: solo los bits de 0xF0
	add a,c			;a2bd
	out (0aah),a		;a2be   ; la fila del teclado
	in a,(0a9h)		;a2c0   ; las teclas de la fila
	cp 0ffh		;a2c2   ; es 0xFF? (las teclas de la fila)
	ret nz			;a2c4   ; sale de hay_alguna_tecla si no es igual (las teclas de la fila)
	inc c			;a2c5
	ld a,009h		;a2c6   ; nueve filas
	cp c			;a2c8   ; nueve filas, contra C
	ret z			;a2c9   ; sale de hay_alguna_tecla si es igual (nueve filas)
	jr hay_alguna_tecla_1		;a2ca   ; atras, a 0xA2B9: las filas de arriba no se tocan
pausa:		; La H para el juego hasta otra tecla
	ld ix,0a259h		;a2cc   ; fila y bit
	ld e,000h		;a2d0
	ld b,001h		;a2d2   ; 1 vueltas
	call lee_las_teclas		;a2d4   ; B teclas de la tabla IX, un bit cada una en E
	ld a,e			;a2d7
	and 001h		;a2d8   ; A: solo los bits de 1
	ret z			;a2da   ; sale de pausa si es cero
	call espera_que_suelte		;a2db   ; hasta que no haya nada pulsado
	jr espera_una_tecla		;a2de   ; hasta que se pulse algo
vidas_infinitas:		; H y V a la vez cambian una instruccion de 0x9B2F
	ld ix,0a259h		;a2e0   ; fila y bit
	ld e,000h		;a2e4
	ld b,002h		;a2e6   ; 2 vueltas
	call lee_las_teclas		;a2e8   ; B teclas de la tabla IX, un bit cada una en E
	ld a,e			;a2eb
	and 003h		;a2ec   ; A: solo los bits de 3
	cp 003h		;a2ee   ; 3?
	ret nz			;a2f0   ; sale de vidas_infinitas si no es igual
	ld a,(09b2fh)		;a2f1   ; la instruccion que quita la vida
	cp 0a7h		;a2f4   ; 0xA7 es AND A: las vidas no bajan
	jr z,vidas_infinitas_2		;a2f6   ; si: adelante, a 0xA2FE: DEC A: otra vez con vidas contadas
	ld a,0a7h		;a2f8   ; 0xA7, para lo cambia dentro de la instruccion que quita la
vidas_infinitas_1:
	ld (09b2fh),a		;a2fa   ; lo cambia dentro de la instruccion que quita la vida
	ret			;a2fd   ; fin de vidas_infinitas
vidas_infinitas_2:
	ld a,03dh		;a2fe   ; DEC A: otra vez con vidas contadas
	jr vidas_infinitas_1		;a300   ; atras, a 0xA2FA: lo cambia dentro de la instruccion
a_la_pantalla:		; La copia, a la VRAM: 144 lineas de 24 columnas
	ld hl,03a04h		;a302   ; la cuarta columna: las cuatro primeras no se ven
	ld de,00100h		;a305
	call un_tercio		;a308   ; 64 lineas de 24 columnas
	ld hl,04204h		;a30b
	ld de,00900h		;a30e
	call un_tercio		;a311   ; 64 lineas de 24 columnas
	ld hl,04a04h		;a314
	ld de,01100h		;a317
	jp el_suelo_a_la_pantalla		;a31a   ; 16 lineas
un_tercio:		; 64 lineas de 24 columnas
	ex de,hl			;a31d   ; HL pasa a DE, y al reves
	call escribe_en_la_VRAM		;a31e   ; la direccion de HL
	ex de,hl			;a321   ; HL pasa a DE: la direccion de HL
	ld c,018h		;a322
un_tercio_1:
	ld b,040h		;a324   ; 64 lineas de cada columna
	push bc			;a326   ; guarda BC: el bucle lo gasta
	ld de,00020h		;a327   ; 32: para sumarlo
	ld c,098h		;a32a
un_tercio_2:
	ld a,(hl)			;a32c   ; lee el byte que toca
	out (c),a		;a32d
	add hl,de			;a32f   ; HL + 32: para sumarlo
	djnz un_tercio_2		;a330   ; repite desde 0xA32C, 64 vueltas: otra vez arriba, un byte mas alla
	ld de,0f801h		;a332   ; otra vez arriba, un byte mas alla
	add hl,de			;a335   ; 32: para sumarlo + otra vez arriba, un byte mas alla
	pop bc			;a336   ; BC otra vez, como en 0xA326
	dec c			;a337
	jr nz,un_tercio_1		;a338   ; no: atras, a 0xA324: 64 lineas de cada columna
	ret			;a33a   ; fin de un_tercio
el_suelo_a_la_pantalla:		; 16 lineas
	ex de,hl			;a33b   ; HL pasa a DE, y al reves
	call escribe_en_la_VRAM		;a33c   ; la direccion de HL
	ex de,hl			;a33f   ; HL pasa a DE: la direccion de HL
	ld c,018h		;a340
el_suelo_a_la_pantalla_1:
	ld b,010h		;a342   ; 16 vueltas
	push bc			;a344   ; guarda BC mientras llama a escribe_en_la_VRAM
	push de			;a345   ; guarda DE: el bucle lo gasta
	ld de,00020h		;a346   ; 32: para sumarlo
	ld c,098h		;a349
el_suelo_a_la_pantalla_2:
	ld a,(hl)			;a34b   ; lee el byte que toca
	out (c),a		;a34c
	add hl,de			;a34e   ; HL + 32: para sumarlo
	djnz el_suelo_a_la_pantalla_2		;a34f   ; repite desde 0xA34B, 16 vueltas
	ld de,0fe01h		;a351   ; 511 menos, al sumarlo
	add hl,de			;a354   ; 32: para sumarlo + 511 menos, al sumarlo
	pop de			;a355   ; DE otra vez: la direccion de HL
	ex de,hl			;a356   ; HL pasa a DE, y al reves
	ld bc,00040h		;a357   ; 64: para sumarlo
	add hl,bc			;a35a   ; HL + 64: para sumarlo
	call escribe_en_la_VRAM		;a35b   ; la direccion de HL
	ex de,hl			;a35e   ; HL pasa a DE: la direccion de HL
	pop bc			;a35f   ; BC otra vez, como en 0xA344
	dec c			;a360
	jr nz,el_suelo_a_la_pantalla_1		;a361   ; no: atras, a 0xA342: 16 vueltas
	ret			;a363   ; fin de el_suelo_a_la_pantalla

; ----------------------------------------------------------------------
; DATOS marcas_de_la_partida: Vidas, si ha acabado la calle, cual es, el tope
;   de la izquierda y el disparo que suena
;   0xa364..0xa369  (5 bytes)
DATA_marcas_de_la_partida:
	defb 004h,000h,000h,000h,000h	; a364

; ----------------------------------------------------------------------
; DATOS donde_esta_cada_pieza: 52 direcciones; las llena 0x9FC0
;   0xa369..0xa3d1  (104 bytes)
DATA_donde_esta_cada_pieza:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a369  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a379  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a389  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a399  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3a9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3b9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a3c9  ........

; ----------------------------------------------------------------------
; DATOS donde_esta_cada_pieza_corrida: 52 direcciones; las llena 0x8284
;   0xa3d1..0xa439  (104 bytes)
DATA_donde_esta_cada_pieza_corrida:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a401  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a411  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a421  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a431  ........

; ----------------------------------------------------------------------
; DATOS variables: Pila guardada, calle, posicion, mando
;   0xa439..0xa451  (24 bytes)
DATA_variables:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a439  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; a449  ........

; ----------------------------------------------------------------------
; DATOS dibujos_andando_a_la_derecha: El protagonista, hasta un 255
;   0xa451..0xa45b  (10 bytes)
DATA_dibujos_andando_a_la_derecha:
	defb 003h,003h,004h,004h,005h,005h,004h,004h,0ffh,0ffh	; a451  ..........

; ----------------------------------------------------------------------
; DATOS dibujos_andando_a_la_izquierda: El protagonista, hasta un 255
;   0xa45b..0xa465  (10 bytes)
DATA_dibujos_andando_a_la_izquierda:
	defb 000h,000h,001h,001h,002h,002h,001h,001h,0ffh,0ffh	; a45b  ..........

; ----------------------------------------------------------------------
; DATOS dibujos_del_enemigo_a_la_derecha: Hasta un 255
;   0xa465..0xa46f  (10 bytes)
DATA_dibujos_del_enemigo_a_la_derecha:
	defb 013h,013h,012h,012h,013h,013h,014h,014h,0ffh,0ffh	; a465  ..........

; ----------------------------------------------------------------------
; DATOS dibujos_del_enemigo_a_la_izquierda: Hasta un 255
;   0xa46f..0xa479  (10 bytes)
DATA_dibujos_del_enemigo_a_la_izquierda:
	defb 00fh,00fh,010h,010h,011h,011h,010h,010h,0ffh,0ffh	; a46f  ..........

; ----------------------------------------------------------------------
; DATOS variables_2: Animaciones, coche, figura en curso y esperas
;   0xa479..0xa48e  (21 bytes)
DATA_variables_2:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a479  ................
	defb 000h,000h,000h,000h,000h	; a489

; ----------------------------------------------------------------------
; DATOS piezas_de_la_primera_calle: Las 22 que se corren
;   0xa48e..0xa4a4  (22 bytes)
DATA_piezas_de_la_primera_calle:
	defb 001h,002h,003h,006h,014h,015h,016h,01bh,01fh,021h,022h,027h,028h,02ah,02bh,02ch	; a48e  .........!"'(*+,
	defb 02dh,02eh,02fh,030h,031h,032h	; a49e

; ----------------------------------------------------------------------
; DATOS piezas_de_la_segunda_calle: Las 22 que se corren
;   0xa4a4..0xa4ba  (22 bytes)
DATA_piezas_de_la_segunda_calle:
	defb 004h,005h,006h,00eh,014h,015h,016h,019h,01bh,01ch,01dh,01eh,01fh,020h,021h,022h	; a4a4  ............. !"
	defb 025h,026h,027h,029h,033h,034h	; a4b4

; ----------------------------------------------------------------------
; DATOS piezas_de_la_tercera_calle: Las 22 que se corren
;   0xa4ba..0xa4d0  (22 bytes)
DATA_piezas_de_la_tercera_calle:
	defb 004h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,013h,014h,015h,016h,01dh,020h,021h	; a4ba  .............. !
	defb 022h,023h,024h,026h,033h,034h	; a4ca

; ----------------------------------------------------------------------
; DATOS piezas_de_la_cuarta_calle: Las 22 que se corren
;   0xa4d0..0xa4e6  (22 bytes)
DATA_piezas_de_la_cuarta_calle:
	defb 002h,003h,009h,00ah,00fh,010h,011h,012h,014h,015h,016h,017h,018h,019h,01ah,01ch	; a4d0  ................
	defb 01eh,028h,02ah,032h,033h,034h	; a4e0

; ----------------------------------------------------------------------
; DATOS piezas_de_dos_calles_que_no_estan: Dos listas de dos bytes, para una
;   quinta y una sexta calle
;   0xa4e6..0xa4ea  (4 bytes)
DATA_piezas_de_dos_calles_que_no_estan:
	defb 001h,002h,001h,002h	; a4e6

; ----------------------------------------------------------------------
; DATOS textos_del_menu: TECLADO, JOYSTICK, COMIENZO y PROGRAMADOR; la A es un
;   cero
;   0xa4ea..0xa516  (44 bytes)
DATA_textos_del_menu:
	defb 014h,020h,014h,004h,002h,00bh,000h,003h,00fh,0ffh,009h,020h,009h,00fh,019h,013h	; a4ea  . ......... ....
	defb 014h,008h,002h,00ah,0ffh,002h,020h,002h,00fh,00ch,008h,004h,00dh,01ah,00fh,0ffh	; a4fa  ...... .........
	defb 010h,012h,00fh,006h,012h,000h,00ch,000h,003h,00fh,012h,0ffh	; a50a  ............

; ----------------------------------------------------------------------
; DATOS fichas: La del protagonista y las de los seis enemigos, de 30 bytes
;   0xa516..0xa5f9  (227 bytes)
DATA_fichas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a516  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a526  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a536  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a546  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a556  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a566  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a576  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a586  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a596  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5a6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5b6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5c6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5d6  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5e6  ................
	defb 000h,000h,000h	; a5f6

; ----------------------------------------------------------------------
; DATOS fichas_de_las_balas: Nueve huecos de trece bytes: el primero no se
;   usa, cuatro son suyas y cuatro de ellos
;   0xa5f9..0xa66e  (117 bytes)
DATA_fichas_de_las_balas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5f9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a609  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a619  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a629  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a639  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a649  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a659  ................
	defb 000h,000h,000h,000h,000h	; a669

; ----------------------------------------------------------------------
; DATOS butacas: Cuatro sitios: vacio y con su espectador, 32 bytes cada uno
;   0xa66e..0xa76e  (256 bytes)
DATA_butacas:
	defb 014h,016h,0a9h,049h,0f6h,0ffh,00fh,0c0h,053h,02ah,0ffh,0ffh,080h,01fh,06bh,0a7h	; a66e  ...I....S*....k.
	defb 055h,05bh,0ffh,0eah,0c0h,017h,000h,000h,03ah,088h,0f5h,054h,0aah,0aah,0d5h,054h	; a67e  U[......:..T...T
	defb 037h,0d6h,0ffh,0e9h,0ffh,0ffh,028h,050h,07ch,0dah,0ffh,095h,0e7h,01bh,0f0h,03fh	; a68e  7.....(P|......?
	defb 048h,05bh,0ffh,0eah,0c0h,017h,000h,000h,03ah,088h,0f5h,054h,0aah,0aah,0d5h,054h	; a69e  H[......:..T...T
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0feh	; a6ae  ................
	defb 00fh,083h,0b2h,028h,0ffh,057h,080h,0f8h,055h,065h,0ffh,01fh,00eh,0e0h,023h,085h	; a6be  ...(.W..Ue....#.
	defb 000h,000h,000h,000h,03ch,000h,042h,000h,0c3h,000h,0c3h,000h,0e7h,000h,0ffh,0feh	; a6ce  ....<.B.........
	defb 07eh,003h,0d7h,028h,0ffh,0d7h,080h,0f8h,055h,065h,0ffh,01fh,00eh,0e0h,023h,085h	; a6de  ~..(....Ue....#.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0e3h,0e1h	; a6ee  ................
	defb 014h,016h,0a9h,049h,0f6h,0ffh,00fh,0c0h,053h,02ah,0ffh,0ffh,080h,01fh,06bh,0a7h	; a6fe  ...I....S*....k.
	defb 000h,000h,000h,000h,000h,000h,00fh,000h,01fh,080h,016h,080h,030h,0c0h,0f6h,0e1h	; a70e  ............0...
	defb 03fh,0d6h,0ffh,0c9h,0ffh,0ffh,02fh,0a0h,072h,0feh,0ffh,0ffh,080h,01fh,06bh,0a7h	; a71e  ?...../.r.....k.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,007h	; a72e  ................
	defb 080h,0dah,00ch,021h,057h,0feh,02ch,003h,071h,05dh,022h,0ffh,065h,080h,04ah,015h	; a73e  ...!W.,.q]".e.J.
	defb 000h,000h,000h,000h,001h,0f0h,003h,0f8h,003h,0f8h,003h,0feh,002h,0feh,07eh,0ffh	; a74e  ..............~.
	defb 083h,07ah,007h,019h,05fh,0ffh,02ch,003h,071h,05dh,022h,0ffh,065h,080h,04ah,015h	; a75e  .z.._.,.q]".e.J.

; ----------------------------------------------------------------------
; DATOS letras: Ocho bytes cada una, de la A a la Z con la Ñ
;   0xa76e..0xa846  (216 bytes)
DATA_letras:
	defb 010h,038h,038h,06ch,044h,0d6h,0c6h,000h,03ch,046h,0c2h,0bch,0c2h,0c6h,0bch,000h	; a76e  .88lD...<F......
	defb 05ch,0c6h,0c2h,0c0h,0c2h,0c6h,05ch,000h,05ch,0c4h,0c2h,0c2h,0c2h,0c4h,05ch,000h	; a77e  \.....\.\.....\.
	defb 05eh,0c2h,0c0h,0d8h,0c0h,0c2h,05eh,000h,05ch,0c6h,0c2h,0c0h,0d8h,0c0h,040h,000h	; a78e  ^.....^.\.....@.
	defb 05ch,0c6h,0c2h,0c0h,0ceh,0c6h,05ch,000h,042h,0c2h,0c2h,0dah,0c2h,0c2h,042h,000h	; a79e  \.....\.B.....B.
	defb 05ah,018h,018h,018h,018h,018h,05ah,000h,01ah,002h,002h,002h,0c2h,0c6h,074h,000h	; a7ae  Z.....Z.......t.
	defb 044h,0c4h,0c4h,0d8h,0d8h,0c4h,044h,000h,040h,0c0h,0c0h,0c0h,0c2h,0c6h,05eh,000h	; a7be  D.....D.@.....^.
	defb 082h,082h,0c6h,0d6h,0d6h,0c6h,0c6h,000h,042h,0c6h,0c6h,0d6h,0deh,0ceh,0c6h,000h	; a7ce  ........B.......
	defb 05ah,042h,0c6h,0d6h,0deh,0ceh,0c6h,000h,054h,0c6h,0c6h,0c6h,0c6h,0c6h,054h,000h	; a7de  ZB......T.....T.
	defb 05ch,0c6h,0c2h,0c6h,0dch,0c0h,040h,000h,054h,0c6h,0c6h,0c6h,0d6h,0dah,04ch,000h	; a7ee  \.....@.T.....L.
	defb 05ch,0c2h,0c2h,0deh,0dch,0c4h,046h,000h,05ch,0deh,0c0h,054h,006h,0f6h,074h,000h	; a7fe  \.....F.\..T..t.
	defb 0d6h,0d6h,092h,010h,010h,010h,038h,000h,044h,0c6h,0c6h,0c6h,0c6h,0c6h,054h,000h	; a80e  ......8.D.....T.
	defb 044h,0c6h,0c6h,0c6h,0c6h,06ch,028h,000h,044h,0c6h,0c6h,0d6h,0d6h,0d6h,044h,000h	; a81e  D....l(.D.....D.
	defb 082h,0c6h,044h,010h,010h,044h,0c6h,000h,082h,0c6h,044h,010h,010h,010h,038h,000h	; a82e  ..D..D....D...8.
	defb 07eh,0f6h,00ch,018h,030h,06ch,0ffh,000h	; a83e  ~...0l..

; ======================================================================
; CODIGO 0xa846..0xacc6  (1152 bytes)
; ======================================================================


musica_del_principio:		; La toca hasta que se pulse una tecla
	di			;a846   ; sin interrupciones mientras: la partitura de la primera voz
	xor a			;a847   ; A a cero, para borra la ficha de la voz A y le apunta
	ld de,0b25dh		;a848   ; la partitura de la primera voz
	call prepara_la_voz		;a84b   ; borra la ficha de la voz A y le apunta la partitura DE
	inc a			;a84e
	ld de,0b290h		;a84f   ; la segunda
	call prepara_la_voz		;a852   ; borra la ficha de la voz A y le apunta la partitura DE
	inc a			;a855
	ld de,0b2c5h		;a856   ; la tercera
	call prepara_la_voz		;a859   ; borra la ficha de la voz A y le apunta la partitura DE
	ld a,0c3h		;a85c   ; 0xC3, para el salto de la interrupcion
	ld (00038h),a		;a85e   ; guarda el salto de la interrupcion
	ld hl,interrupcion		;a861   ; la rutina: cincuenta veces por segundo
	ld (00039h),hl		;a864   ; guarda a donde salta la interrupcion
	ei			;a867   ; vuelven las interrupciones, y con ellas la musica
	halt			;a868
musica_del_principio_1:
	call hay_alguna_tecla		;a869   ; NZ si hay algo pulsado
	ei			;a86c   ; vuelven las interrupciones, y con ellas la musica
	jr z,musica_del_principio_1		;a86d   ; si: atras, a 0xA869: NZ si hay algo pulsado
	jp calla_la_musica		;a86f   ; las tres voces a una partitura vacia
interrupcion:		; Cincuenta veces por segundo; solo toca la musica
	di			;a872   ; sin interrupciones mientras: al VDP
	push af			;a873   ; guarda A y banderas mientras llama a toca_la_musica
	in a,(099h)		;a874   ; al VDP
	and a			;a876   ; es cero? (al VDP)
	jp p,interrupcion_1		;a877   ; si no es la del VDP, no hay nada que hacer
	push bc			;a87a   ; guarda BC mientras llama a toca_la_musica
	push de			;a87b   ; guarda DE mientras llama a toca_la_musica
	push hl			;a87c   ; guarda HL mientras llama a toca_la_musica
	exx			;a87d   ; cambia al otro juego de registros
	ex af,af'			;a87e   ; guarda A en el otro juego
	push af			;a87f   ; guarda A y banderas mientras llama a toca_la_musica
	push bc			;a880   ; guarda BC mientras llama a toca_la_musica
	push de			;a881   ; guarda DE mientras llama a toca_la_musica
	push hl			;a882   ; guarda HL mientras llama a toca_la_musica
	push ix		;a883   ; guarda IX mientras llama a toca_la_musica
	push iy		;a885   ; guarda IY mientras llama a toca_la_musica
	call toca_la_musica		;a887   ; las tres voces, la envolvente del ruido y al PSG
	pop iy		;a88a   ; IY otra vez, como en 0xA885
	pop ix		;a88c   ; IX otra vez, como en 0xA883
	pop hl			;a88e   ; HL otra vez, como en 0xA882
	pop de			;a88f   ; DE otra vez, como en 0xA881
	pop bc			;a890   ; BC otra vez, como en 0xA880
	pop af			;a891   ; A y banderas otra vez, como en 0xA87F
	exx			;a892   ; vuelve a los de antes
	ex af,af'			;a893   ; recupera el A guardado
	pop hl			;a894   ; HL otra vez, como en 0xA87C
	pop de			;a895   ; DE otra vez, como en 0xA87B
	pop bc			;a896   ; BC otra vez, como en 0xA87A
interrupcion_1:
	pop af			;a897   ; A y banderas otra vez, como en 0xA873
	ei			;a898   ; vuelven las interrupciones, y con ellas la musica
	ret			;a899   ; fin de interrupcion
prepara_la_voz:		; Borra la ficha de la voz A y le apunta la partitura DE
	push af			;a89a   ; guarda A y banderas mientras llama a multiplica
	push de			;a89b   ; guarda DE mientras llama a multiplica
	ld de,0002eh		;a89c
	call multiplica		;a89f   ; HL = A por DE
	ld de,0adb1h		;a8a2   ; las fichas de las voces
	add hl,de			;a8a5   ; HL + las fichas de las voces
	push hl			;a8a6   ; guarda HL: el bucle lo gasta
	xor a			;a8a7   ; A a cero, y sin acarreo
	ld b,02eh		;a8a8   ; 46 vueltas
prepara_la_voz_1:
	ld (hl),a			;a8aa   ; lo guarda donde apunta HL
	inc hl			;a8ab   ; HL al byte siguiente, para la proxima
	djnz prepara_la_voz_1		;a8ac   ; repite desde 0xA8AA, 46 vueltas
	pop hl			;a8ae   ; HL otra vez, como en 0xA8A6
	pop de			;a8af   ; DE otra vez, como en 0xA89B
	ld (hl),e			;a8b0
	inc hl			;a8b1   ; HL al byte siguiente, que es el que toca
	ld (hl),d			;a8b2
	inc hl			;a8b3   ; HL al byte siguiente, que es el que toca
	ld (hl),e			;a8b4
	inc hl			;a8b5   ; HL al byte siguiente, que es el que toca
	ld (hl),d			;a8b6
	pop af			;a8b7   ; A y banderas otra vez, como en 0xA89A
	ret			;a8b8   ; fin de prepara_la_voz
toca_la_musica:		; Las tres voces, la envolvente del ruido y al PSG
	push af			;a8b9   ; guarda A y banderas mientras llama a mezcla_del_canal y elemento_de_la_tabla
	ld b,003h		;a8ba
	xor a			;a8bc   ; A a cero, y sin acarreo
	ld ix,0adb1h		;a8bd   ; las fichas de las voces
	ld de,0ada6h		;a8c1   ; la copia de los registros del PSG
	ld hl,0adaeh		;a8c4   ; la copia de los volumenes
una_voz:		; Descuenta su nota y, si se acaba, lee la siguiente
	push af			;a8c7   ; guarda A y banderas mientras llama a mezcla_del_canal y elemento_de_la_tabla
	push hl			;a8c8   ; guarda HL mientras llama a mezcla_del_canal y elemento_de_la_tabla
	push de			;a8c9   ; guarda DE mientras llama a mezcla_del_canal y elemento_de_la_tabla
	push bc			;a8ca   ; guarda BC mientras llama a mezcla_del_canal y elemento_de_la_tabla
	ld (0ada4h),a		;a8cb   ; guarda que voz es
	ld a,(ix+004h)		;a8ce   ; lo que queda de la nota
	or (ix+005h)		;a8d1   ; lo que queda, byte alto
	jp nz,sigue_la_nota		;a8d4   ; no: un cuadro menos de esta nota
	xor a			;a8d7   ; A a cero, para pone los bits de esta voz en el registro 7
	call mezcla_del_canal		;a8d8   ; pone los bits de esta voz en el registro 7
	ld c,(ix+002h)		;a8db   ; por donde va la partitura
	ld b,(ix+003h)		;a8de   ; por donde va, byte alto
	ld a,b			;a8e1   ; BC es cero? (por donde va, byte alto)
	or c			;a8e2   ; cero si los dos bytes de BC lo son
	jp z,saca_la_voz		;a8e3   ; si: volumen y periodo de esta voz, a la copia de los registros
lee_la_partitura:		; Una nota, o una orden si el byte pasa de 0x7F
	ld a,(bc)			;a8e6
	cp 080h		;a8e7   ; 0x80?
	jp c,es_una_nota		;a8e9   ; si: saca su periodo de la tabla, con el transporte de la voz
	sub 080h		;a8ec   ; A - 0x80
	ld hl,0ad86h		;a8ee   ; la rutina de cada orden, de 0x80 a 0x8E
	call elemento_de_la_tabla		;a8f1   ; HL, la palabra A de la tabla HL
	jp (hl)			;a8f4   ; salta a donde diga HL
es_una_nota:		; Saca su periodo de la tabla, con el transporte de la voz
	push af			;a8f5   ; guarda A y banderas mientras llama a transporte_de_la_voz
	call transporte_de_la_voz		;a8f6   ; HL, donde se guarda
	pop af			;a8f9   ; A y banderas otra vez: el periodo del chip para cada nota, 96
	add a,(hl)			;a8fa
	ld hl,0acc6h		;a8fb   ; el periodo del chip para cada nota, 96
	call elemento_de_la_tabla		;a8fe   ; HL, la palabra A de la tabla HL
	ld (ix+00ah),l		;a901   ; guarda el periodo
	ld (ix+00bh),h		;a904   ; guarda el periodo, byte alto
	inc bc			;a907   ; BC, uno mas
empieza_la_nota:		; Enciende el canal y arranca las envolventes
	ld a,(ix+008h)		;a908   ; si hay tono o ruido
	call mezcla_del_canal		;a90b   ; pone los bits de esta voz en el registro 7
	call arranca_el_volumen		;a90e   ; carga las dos partes de la envolvente de volumen
	ld (ix+02ah),000h		;a911   ; lo que suma la envolvente al volumen, a cero
	call arranca_el_tono		;a915   ; carga las tres partes de la envolvente de tono
	ld (ix+02bh),000h		;a918   ; lo que suma la envolvente al periodo, a cero
	ld (ix+02ch),000h		;a91c   ; lo que suma al periodo, byte alto, a cero
deja_la_partitura:		; Guarda por donde va y pone la duracion
	ld (ix+002h),c		;a920   ; guarda por donde va la partitura
	ld (ix+003h),b		;a923   ; guarda por donde va, byte alto
	ld l,(ix+006h)		;a926   ; la duracion de las notas
	ld h,(ix+007h)		;a929   ; la duracion, byte alto
	ld (ix+004h),l		;a92c   ; guarda lo que queda de la nota
	ld (ix+005h),h		;a92f   ; guarda lo que queda, byte alto
sigue_la_nota:		; Un cuadro menos de esta nota
	ld l,(ix+004h)		;a932   ; lo que queda de la nota
	ld h,(ix+005h)		;a935   ; lo que queda, byte alto
	dec hl			;a938   ; HL, al byte de antes
	ld (ix+004h),l		;a939   ; guarda lo que queda de la nota
	ld (ix+005h),h		;a93c   ; guarda lo que queda, byte alto
	push ix		;a93f   ; IX pasa a IY
	pop iy		;a941   ; y ya esta en IY
	ld d,002h		;a943
	ld c,000h		;a945
paso_de_volumen:		; Una de las dos partes de la envolvente de volumen
	ld a,(iy+00ch)		;a947   ; espera del volumen
	or a			;a94a   ; espera del volumen: es cero?
	jr z,paso_de_volumen_1		;a94b   ; si: adelante, a 0xA954: escalones de volumen que quedan
	dec a			;a94d   ; espera del volumen - 1
	ld (iy+00ch),a		;a94e   ; guarda espera del volumen
	inc c			;a951
	jr paso_de_volumen_3		;a952   ; adelante, a 0xA975: mira el bit 0: que envolventes dan vueltas
paso_de_volumen_1:
	ld a,(iy+00eh)		;a954   ; escalones de volumen que quedan
	or a			;a957   ; escalones de volumen que quedan: es cero?
	jr z,paso_de_volumen_2		;a958   ; si: adelante, a 0xA970
	dec a			;a95a   ; escalones de volumen que quedan - 1
	ld (iy+00eh),a		;a95b   ; guarda escalones de volumen que quedan
	ld a,(ix+02ah)		;a95e   ; lo que suma la envolvente al volumen
	add a,(iy+01bh)		;a961   ; lo que suma cada escalon de volumen
	ld (ix+02ah),a		;a964   ; guarda lo que suma la envolvente al volumen
	ld a,(iy+020h)		;a967   ; cuadros por escalon de volumen
	ld (iy+00ch),a		;a96a   ; guarda espera del volumen
	inc c			;a96d
	jr paso_de_volumen_3		;a96e   ; adelante, a 0xA975: mira el bit 0: que envolventes dan vueltas
paso_de_volumen_2:
	inc iy		;a970   ; IY al byte siguiente
	dec d			;a972
	jr nz,paso_de_volumen		;a973   ; no: una de las dos partes de la envolvente de volumen
paso_de_volumen_3:
	ld a,c			;a975
	or a			;a976   ; A es cero?
	jr nz,paso_de_volumen_4		;a977   ; no: adelante, a 0xA980: espera del tono
	bit 0,(ix+02dh)		;a979   ; mira el bit 0: que envolventes dan vueltas
	call nz,arranca_el_volumen		;a97d   ; carga las dos partes de la envolvente de volumen
paso_de_volumen_4:
	push ix		;a980   ; IX pasa a IY
	pop iy		;a982   ; y ya esta en IY
	ld d,003h		;a984
	ld c,000h		;a986
paso_de_tono:		; Una de las tres partes de la envolvente de tono
	ld a,(iy+010h)		;a988   ; espera del tono
	or a			;a98b   ; espera del tono: es cero?
	jr z,paso_de_tono_1		;a98c   ; si: adelante, a 0xA995: escalones de tono que quedan
	dec a			;a98e   ; espera del tono - 1
	ld (iy+010h),a		;a98f   ; guarda espera del tono
	inc c			;a992
	jr paso_de_tono_5		;a993   ; adelante, a 0xA9E0: mira el bit 1: que envolventes dan vueltas
paso_de_tono_1:
	ld a,(iy+013h)		;a995   ; escalones de tono que quedan
	or a			;a998   ; escalones de tono que quedan: es cero?
	jr z,paso_de_tono_4		;a999   ; si: adelante, a 0xA9DB
	dec a			;a99b   ; escalones de tono que quedan - 1
	ld (iy+013h),a		;a99c   ; guarda escalones de tono que quedan
	ld a,(iy+01dh)		;a99f   ; lo que suma cada escalon de tono
	or a			;a9a2   ; lo que suma cada escalon de tono: es cero?
	jp p,paso_de_tono_2		;a9a3   ; si el escalon es positivo, lo suma tal cual
	ld a,(iy+01dh)		;a9a6   ; lo que suma cada escalon de tono
	cpl			;a9a9
	inc a			;a9aa   ; lo que suma cada escalon de tono + 1
	ld e,a			;a9ab   ; lo que suma cada escalon de tono, a E
	ld a,(ix+02bh)		;a9ac   ; lo que suma la envolvente al periodo
	sub e			;a9af   ; lo que suma la envolvente al periodo - lo que suma cada escalon de tono
	ld (ix+02bh),a		;a9b0   ; guarda lo que suma la envolvente al periodo
	ld a,(ix+02ch)		;a9b3   ; lo que suma al periodo, byte alto
	sbc a,000h		;a9b6   ; lo que suma al periodo, byte alto - 0, con el acarreo
	and 00fh		;a9b8   ; lo que suma al periodo, byte alto: solo los bits de 0x0F
	ld (ix+02ch),a		;a9ba   ; guarda lo que suma al periodo, byte alto
	jr paso_de_tono_3		;a9bd   ; adelante, a 0xA9D2: cuadros por escalon de tono
paso_de_tono_2:
	ld a,(ix+02bh)		;a9bf   ; lo que suma la envolvente al periodo
	add a,(iy+01dh)		;a9c2   ; lo que suma cada escalon de tono
	ld (ix+02bh),a		;a9c5   ; guarda lo que suma la envolvente al periodo
	ld a,(ix+02ch)		;a9c8   ; lo que suma al periodo, byte alto
	adc a,000h		;a9cb   ; lo que suma al periodo, byte alto + 0, con el acarreo
	and 00fh		;a9cd   ; lo que suma al periodo, byte alto: solo los bits de 0x0F
	ld (ix+02ch),a		;a9cf   ; guarda lo que suma al periodo, byte alto
paso_de_tono_3:
	ld a,(iy+022h)		;a9d2   ; cuadros por escalon de tono
	ld (iy+010h),a		;a9d5   ; guarda espera del tono
	inc c			;a9d8
	jr paso_de_tono_5		;a9d9   ; adelante, a 0xA9E0: mira el bit 1: que envolventes dan vueltas
paso_de_tono_4:
	inc iy		;a9db   ; IY al byte siguiente
	dec d			;a9dd
	jr nz,paso_de_tono		;a9de   ; no: una de las tres partes de la envolvente de tono
paso_de_tono_5:
	ld a,c			;a9e0
	or a			;a9e1   ; A es cero?
	jr nz,saca_la_voz		;a9e2   ; no: volumen y periodo de esta voz, a la copia de los registros
	bit 1,(ix+02dh)		;a9e4   ; mira el bit 1: que envolventes dan vueltas
	call nz,arranca_el_tono		;a9e8   ; carga las tres partes de la envolvente de tono
saca_la_voz:		; Volumen y periodo de esta voz, a la copia de los registros
	pop bc			;a9eb   ; BC otra vez: el volumen
	pop de			;a9ec   ; DE otra vez: el volumen
	pop hl			;a9ed   ; HL otra vez: el volumen
	ld a,(ix+009h)		;a9ee   ; el volumen
	add a,(ix+02ah)		;a9f1   ; lo que suma la envolvente al volumen
	and 00fh		;a9f4   ; el volumen: solo los bits de 0x0F
	ld (hl),a			;a9f6   ; lo guarda donde apunta HL: lo que suma la envolvente al volumen
	ld a,(ix+00ah)		;a9f7   ; el periodo
	add a,(ix+02bh)		;a9fa   ; lo que suma la envolvente al periodo
	ld (de),a			;a9fd   ; lo guarda donde apunta DE: lo que suma la envolvente al periodo
	inc de			;a9fe   ; DE al byte siguiente, que es el que toca
	ld a,(ix+00bh)		;a9ff   ; el periodo, byte alto
	adc a,(ix+02ch)		;aa02   ; lo que suma al periodo, byte alto
	ld (de),a			;aa05   ; lo guarda donde apunta DE: lo que suma al periodo, byte alto
	inc de			;aa06   ; DE al byte siguiente, para la proxima
	push de			;aa07   ; guarda DE: hace falta para otra cosa
	ld de,0002eh		;aa08   ; 46: para sumarlo
	add ix,de		;aa0b   ; IX, 46 mas: a lo que sigue
	pop de			;aa0d   ; DE otra vez, como en 0xAA07
	pop af			;aa0e   ; A y banderas otra vez, como en 0xA8C7
	inc a			;aa0f
	inc hl			;aa10   ; HL al byte siguiente, para la proxima
	dec b			;aa11
	jp nz,una_voz		;aa12   ; no: descuenta su nota y, si se acaba, lee la siguiente
	ld iy,0ae3bh		;aa15   ; las cuentas del ruido
	ld d,002h		;aa19
	ld c,000h		;aa1b
envolvente_del_ruido:		; Mueve el periodo del ruido
	ld a,(iy+000h)		;aa1d   ; espera del ruido
	or a			;aa20   ; espera del ruido: es cero?
	jr z,envolvente_del_ruido_1		;aa21   ; si: adelante, a 0xAA2A: escalones del ruido que quedan
	dec a			;aa23   ; espera del ruido - 1
	ld (iy+000h),a		;aa24   ; guarda espera del ruido
	inc c			;aa27
	jr envolvente_del_ruido_3		;aa28   ; adelante, a 0xAA4B: que envolventes se repiten
envolvente_del_ruido_1:
	ld a,(iy+002h)		;aa2a   ; escalones del ruido que quedan
	or a			;aa2d   ; escalones del ruido que quedan: es cero?
	jr z,envolvente_del_ruido_2		;aa2e   ; si: adelante, a 0xAA46
	dec a			;aa30   ; escalones del ruido que quedan - 1
	ld (iy+002h),a		;aa31   ; guarda escalones del ruido que quedan
	ld a,(0ae47h)		;aa34   ; lo que suma su envolvente
	add a,(iy+006h)		;aa37   ; lo que suma cada escalon de ruido
	ld (0ae47h),a		;aa3a   ; guarda lo que suma su envolvente
	ld a,(iy+008h)		;aa3d   ; cuadros por escalon de ruido
	ld (iy+000h),a		;aa40   ; guarda espera del ruido
	inc c			;aa43
	jr envolvente_del_ruido_3		;aa44   ; adelante, a 0xAA4B: que envolventes se repiten
envolvente_del_ruido_2:
	inc iy		;aa46   ; IY al byte siguiente
	dec d			;aa48
	jr nz,envolvente_del_ruido		;aa49   ; no: mueve el periodo del ruido
envolvente_del_ruido_3:
	ld a,c			;aa4b
	or a			;aa4c   ; A es cero?
	jr nz,envolvente_del_ruido_4		;aa4d   ; no: adelante, a 0xAA57: el ruido de base
	ld a,(0ae45h)		;aa4f   ; que envolventes se repiten
	bit 2,a		;aa52   ; bit 2 de que envolventes se repiten?
	call nz,arranca_el_ruido		;aa54   ; carga las dos partes de la envolvente del ruido
envolvente_del_ruido_4:
	ld a,(0ae46h)		;aa57   ; el ruido de base
	ld e,a			;aa5a   ; el ruido de base, a E
	ld a,(0ae47h)		;aa5b   ; lo que suma su envolvente
	add a,e			;aa5e   ; lo que suma su envolvente + el ruido de base
	ld (0adach),a		;aa5f   ; guarda el periodo del ruido
	call manda_al_psg		;aa62   ; los once primeros registros, de la copia al PSG
	pop af			;aa65   ; A y banderas otra vez, como en 0xA8B9
	ret			;aa66   ; fin de envolvente_del_ruido
arranca_el_volumen:		; Carga las dos partes de la envolvente de volumen
	push ix		;aa67   ; guarda IX: hace falta para otra cosa (cuadros por escalon de volumen)
	ld d,002h		;aa69
arranca_el_volumen_1:
	ld a,(ix+020h)		;aa6b   ; cuadros por escalon de volumen
	ld (ix+00ch),a		;aa6e   ; guarda espera del volumen
	ld a,(ix+016h)		;aa71   ; cuantos escalones de volumen
	ld (ix+00eh),a		;aa74   ; guarda escalones de volumen que quedan
	inc ix		;aa77   ; IX al byte siguiente
	dec d			;aa79
	jr nz,arranca_el_volumen_1		;aa7a   ; no: atras, a 0xAA6B: cuadros por escalon de volumen
	pop ix		;aa7c   ; IX otra vez, como en 0xAA67
	ret			;aa7e   ; fin de arranca_el_volumen
arranca_el_tono:		; Carga las tres partes de la envolvente de tono
	ld d,003h		;aa7f
	push ix		;aa81   ; guarda IX: hace falta para otra cosa (cuadros por escalon de tono)
arranca_el_tono_1:
	ld a,(ix+022h)		;aa83   ; cuadros por escalon de tono
	ld (ix+010h),a		;aa86   ; guarda espera del tono
	ld a,(ix+018h)		;aa89   ; cuantos escalones de tono
	ld (ix+013h),a		;aa8c   ; guarda escalones de tono que quedan
	inc ix		;aa8f   ; IX al byte siguiente
	dec d			;aa91
	jr nz,arranca_el_tono_1		;aa92   ; no: atras, a 0xAA83: cuadros por escalon de tono
	pop ix		;aa94   ; IX otra vez, como en 0xAA81
	ret			;aa96   ; fin de arranca_el_tono
arranca_el_ruido:		; Carga las dos partes de la envolvente del ruido
	ld d,002h		;aa97
	push iy		;aa99   ; guarda IY: hace falta para otra cosa (las cuentas del ruido)
	ld iy,0ae3bh		;aa9b   ; las cuentas del ruido
arranca_el_ruido_1:
	ld a,(iy+008h)		;aa9f   ; cuadros por escalon de ruido
	ld (iy+000h),a		;aaa2   ; guarda espera del ruido
	ld a,(iy+004h)		;aaa5   ; cuantos escalones de ruido
	ld (iy+002h),a		;aaa8   ; guarda escalones del ruido que quedan
	inc iy		;aaab   ; IY al byte siguiente
	dec d			;aaad
	jr nz,arranca_el_ruido_1		;aaae   ; no: atras, a 0xAA9F: cuadros por escalon de ruido
	pop iy		;aab0   ; IY otra vez, como en 0xAA99
	ret			;aab2   ; fin de arranca_el_ruido
orden_volumen:		; El byte que sigue es el volumen
	inc bc			;aab3   ; BC, uno mas
	ld a,(bc)			;aab4
	ld (ix+009h),a		;aab5   ; guarda el volumen
	inc bc			;aab8   ; BC, uno mas
	jp lee_la_partitura		;aab9   ; una nota, o una orden si el byte pasa de 0x7F
orden_duracion:		; El byte que sigue es la duracion, por el tempo
	inc bc			;aabc   ; BC, uno mas
	ld a,(bc)			;aabd
	ld de,(0ada5h)		;aabe   ; el tempo
	ld d,000h		;aac2
	call multiplica		;aac4   ; HL = A por DE
	ld (ix+006h),l		;aac7   ; guarda la duracion de las notas
	ld (ix+007h),h		;aaca   ; guarda la duracion, byte alto
	inc bc			;aacd   ; BC, uno mas
	jp lee_la_partitura		;aace   ; una nota, o una orden si el byte pasa de 0x7F
orden_mezcla:		; Tono, ruido o los dos
	inc bc			;aad1   ; BC, uno mas
	ld a,(bc)			;aad2
	and 009h		;aad3   ; A: solo los bits de 9
	ld (ix+008h),a		;aad5   ; guarda si hay tono o ruido
	inc bc			;aad8   ; BC, uno mas
	jp lee_la_partitura		;aad9   ; una nota, o una orden si el byte pasa de 0x7F
orden_fin:		; Calla la voz
	push ix		;aadc   ; IX pasa a HL
	pop hl			;aade   ; y ya esta en HL
	xor a			;aadf   ; A a cero, y sin acarreo
	ld b,02eh		;aae0   ; 46 vueltas
orden_fin_1:
	ld (hl),a			;aae2   ; lo guarda donde apunta HL
	inc hl			;aae3   ; HL al byte siguiente, para la proxima
	djnz orden_fin_1		;aae4   ; repite desde 0xAAE2, 46 vueltas: que voz es
	ld a,(0ada4h)		;aae6   ; que voz es
	ld hl,0ae48h		;aae9   ; que voz lleva el ruido
	xor (hl)			;aaec   ; que voz es, comparado, bit a bit, con que voz lleva el ruido
	jp nz,saca_la_voz		;aaed   ; no: volumen y periodo de esta voz, a la copia de los registros
	ld hl,0ae3bh		;aaf0   ; las cuentas del ruido
	ld de,0ae3ch		;aaf3
	ld bc,0000ah		;aaf6   ; 10 bytes
	ld (hl),a			;aaf9   ; lo guarda en las cuentas del ruido
	ldir		;aafa   ; copia las cuentas del ruido
	inc de			;aafc   ; DE al byte siguiente, que es el que toca
	ld (de),a			;aafd   ; lo guarda donde apunta DE
	jp saca_la_voz		;aafe   ; volumen y periodo de esta voz, a la copia de los registros
orden_tempo:		; Saca el tempo de una division
	inc bc			;ab01   ; BC, uno mas
	ld a,(bc)			;ab02
	push bc			;ab03   ; guarda BC mientras llama a multiplica y divide
	ld de,00010h		;ab04
	call multiplica		;ab07   ; HL = A por DE
	ld bc,00bb8h		;ab0a
	push hl			;ab0d   ; HL pasa a DE
	pop de			;ab0e   ; y ya esta en DE
	call divide		;ab0f   ; BC entre DE
	ld a,c			;ab12
	ld (0ada5h),a		;ab13   ; guarda el tempo
	pop bc			;ab16   ; BC otra vez, como en 0xAB03
	inc bc			;ab17   ; BC, uno mas
	jp lee_la_partitura		;ab18   ; una nota, o una orden si el byte pasa de 0x7F
orden_ruido:		; Fija el periodo del ruido
	inc bc			;ab1b   ; BC, uno mas
	ld a,(bc)			;ab1c
	push af			;ab1d   ; guarda A y banderas mientras llama a arranca_el_ruido
	and 01fh		;ab1e   ; A: solo los bits de 0x1F
	ld (0ae46h),a		;ab20   ; guarda el ruido de base
	call arranca_el_ruido		;ab23   ; carga las dos partes de la envolvente del ruido
	pop af			;ab26   ; A y banderas otra vez: salta
	inc bc			;ab27   ; BC, uno mas
	or a			;ab28   ; sin acarreo
	jp m,lee_la_partitura		;ab29   ; salta: una nota, o una orden si el byte pasa de 0x7F
	jp empieza_la_nota		;ab2c   ; enciende el canal y arranca las envolventes
orden_silencio:		; Espera sin tocar
	inc bc			;ab2f   ; BC, uno mas
	jp deja_la_partitura		;ab30   ; guarda por donde va y pone la duracion
orden_desde_el_principio:		; Vuelve al comienzo de la partitura
	ld c,(ix+000h)		;ab33   ; el principio de la partitura
	ld b,(ix+001h)		;ab36   ; el principio, byte alto
	ld (ix+002h),c		;ab39   ; guarda por donde va la partitura
	ld (ix+003h),b		;ab3c   ; guarda por donde va, byte alto
	jp lee_la_partitura		;ab3f   ; una nota, o una orden si el byte pasa de 0x7F
orden_ligadura:		; Suma varias duraciones
	inc bc			;ab42   ; BC, uno mas
	ld a,(bc)			;ab43
	inc bc			;ab44   ; BC, uno mas
	ld de,00000h		;ab45
orden_ligadura_1:
	push af			;ab48   ; guarda A y banderas mientras llama a multiplica
	ld a,(bc)			;ab49
	push de			;ab4a   ; guarda DE mientras llama a multiplica
	ld de,(0ada5h)		;ab4b   ; el tempo
	ld d,000h		;ab4f
	call multiplica		;ab51   ; HL = A por DE
	pop de			;ab54   ; DE otra vez, como en 0xAB4A
	add hl,de			;ab55   ; HL + DE
	ex de,hl			;ab56   ; HL pasa a DE, y al reves
	inc bc			;ab57   ; BC, uno mas
	pop af			;ab58   ; A y banderas otra vez: la duracion de las notas
	dec a			;ab59
	jr nz,orden_ligadura_1		;ab5a   ; no: atras, a 0xAB48: el tempo
	ld (ix+006h),l		;ab5c   ; guarda la duracion de las notas
	ld (ix+007h),h		;ab5f   ; guarda la duracion, byte alto
	jp lee_la_partitura		;ab62   ; una nota, o una orden si el byte pasa de 0x7F
orden_dan_vueltas:		; Marca que envolventes se repiten
	inc bc			;ab65   ; BC, uno mas
	ld a,(bc)			;ab66
	ld e,a			;ab67
	or (ix+02dh)		;ab68   ; que envolventes dan vueltas
	ld (ix+02dh),a		;ab6b   ; guarda que envolventes dan vueltas
	ld a,(0ae45h)		;ab6e   ; que envolventes se repiten
	or e			;ab71   ; que envolventes se repiten, junto con E
	ld (0ae45h),a		;ab72   ; guarda que envolventes se repiten
	inc bc			;ab75   ; BC, uno mas
	jp lee_la_partitura		;ab76   ; una nota, o una orden si el byte pasa de 0x7F
orden_instrumento:		; Copia 15 bytes de la tabla de instrumentos
	inc bc			;ab79   ; BC, uno mas
	res 0,(ix+02dh)		;ab7a   ; quita el bit 0: que envolventes dan vueltas
	res 1,(ix+02dh)		;ab7e   ; quita el bit 1: que envolventes dan vueltas
	ld a,(bc)			;ab82
	ld de,0000fh		;ab83
	call multiplica		;ab86   ; HL = A por DE
	ld de,0ae52h		;ab89   ; diez, de quince bytes
	add hl,de			;ab8c   ; HL + diez, de quince bytes
	push ix		;ab8d   ; guarda IX: hace falta para otra cosa (cuantos escalones de volumen)
	ld d,00fh		;ab8f
orden_instrumento_1:
	ld a,(hl)			;ab91   ; lee el byte que toca: cuantos escalones de volumen
	ld (ix+016h),a		;ab92   ; guarda cuantos escalones de volumen
	inc hl			;ab95   ; HL al byte siguiente, para la proxima
	inc ix		;ab96   ; IX al byte siguiente: espera del volumen, a cero
	dec d			;ab98
	jp nz,orden_instrumento_1		;ab99   ; no: atras, a 0xAB91: cuantos escalones de volumen
	pop ix		;ab9c   ; IX otra vez: espera del volumen, a cero
	inc bc			;ab9e   ; BC, uno mas
	ld (ix+00ch),000h		;ab9f   ; espera del volumen, a cero
	ld (ix+00dh),000h		;aba3   ; espera del volumen, parte 2, a cero
	ld (ix+010h),000h		;aba7   ; espera del tono, a cero
	ld (ix+011h),000h		;abab   ; espera del tono, parte 2, a cero
	ld (ix+012h),000h		;abaf   ; espera del tono, parte 3, a cero
	ld (ix+02ah),000h		;abb3   ; lo que suma la envolvente al volumen, a cero
	ld (ix+02bh),000h		;abb7   ; lo que suma la envolvente al periodo, a cero
	ld (ix+02ch),000h		;abbb   ; lo que suma al periodo, byte alto, a cero
	jp lee_la_partitura		;abbf   ; una nota, o una orden si el byte pasa de 0x7F
orden_instrumento_de_ruido:		; Copia 6 bytes de la tabla del ruido
	inc bc			;abc2   ; BC, uno mas
	ld a,(0ae45h)		;abc3   ; que envolventes se repiten
	res 2,a		;abc6   ; quita el bit 2 de que envolventes se repiten
	ld (0ae45h),a		;abc8   ; guarda que envolventes se repiten
	ld a,(bc)			;abcb
	ld de,00006h		;abcc
	call multiplica		;abcf   ; HL = A por DE
	ld de,0aee8h		;abd2   ; dos, de seis bytes
	add hl,de			;abd5   ; HL + dos, de seis bytes
	ld iy,0ae3bh		;abd6   ; las cuentas del ruido
	ld (iy+000h),000h		;abda   ; espera del ruido, a cero
	ld (iy+001h),000h		;abde   ; espera del ruido, parte 2, a cero
	ld d,006h		;abe2
orden_instrumento_de_ruido_1:
	ld a,(hl)			;abe4   ; lee el byte que toca: cuantos escalones de ruido
	ld (iy+004h),a		;abe5   ; guarda cuantos escalones de ruido
	inc hl			;abe8   ; HL al byte siguiente, para la proxima
	inc iy		;abe9   ; IY al byte siguiente
	dec d			;abeb
	jr nz,orden_instrumento_de_ruido_1		;abec   ; no: atras, a 0xABE4: cuantos escalones de ruido
	xor a			;abee   ; A a cero, para lo que suma su envolvente
	ld (0ae47h),a		;abef   ; guarda lo que suma su envolvente
	inc bc			;abf2   ; BC, uno mas
	ld a,(0ada4h)		;abf3   ; que voz es
	ld (0ae48h),a		;abf6   ; guarda que voz lleva el ruido
	jp lee_la_partitura		;abf9   ; una nota, o una orden si el byte pasa de 0x7F
mezcla_del_canal:		; Pone los bits de esta voz en el registro 7
	push de			;abfc   ; guarda DE: hace falta para otra cosa (que voz es)
	cpl			;abfd
	ld e,a			;abfe
	ld d,009h		;abff
	ld a,(0ada4h)		;ac01   ; que voz es
mezcla_del_canal_1:
	dec a			;ac04   ; que voz es - 1
	jp m,mezcla_del_canal_2		;ac05   ; ya esta en el bit de esta voz
	scf			;ac08   ; acarreo: mezcla_del_canal dice que no
	rl e		;ac09   ; E: a la izquierda, con el acarreo
	sla d		;ac0b   ; el bit de tono y el de ruido van juntos, un canal mas alla
	jr mezcla_del_canal_1		;ac0d   ; atras, a 0xAC04: ya esta en el bit de esta voz
mezcla_del_canal_2:
	ld a,(0adadh)		;ac0f   ; la mezcla de los canales
	or d			;ac12   ; la mezcla de los canales, junto con D
	and e			;ac13   ; la mezcla de los canales, solo lo comun con E
	ld (0adadh),a		;ac14   ; guarda la mezcla de los canales
	pop de			;ac17   ; DE otra vez, como en 0xABFC
	ret			;ac18   ; fin de mezcla_del_canal
orden_frase:		; Salta a una frase y guarda por donde iba
	ld a,(0ada4h)		;ac19   ; que voz es
	inc bc			;ac1c   ; BC, uno mas
	add a,a			;ac1d   ; x 2: que voz es
	ld l,a			;ac1e   ; que voz es + que voz es, a L
	ld h,000h		;ac1f
	ld a,(bc)			;ac21
	inc bc			;ac22   ; BC, uno mas
	ld de,0ae49h		;ac23   ; por donde seguir tras cada frase, y el transporte de cada voz
	add hl,de			;ac26   ; HL + por donde seguir tras cada frase
	ld (hl),c			;ac27   ; guarda C en por donde seguir tras cada frase
	inc hl			;ac28   ; HL al byte siguiente, que es el que toca
	ld (hl),b			;ac29   ; guarda B en por donde seguir tras cada frase
	ld hl,0aef4h		;ac2a   ; veintiuna direcciones
	call elemento_de_la_tabla		;ac2d   ; HL, la palabra A de la tabla HL
	ld b,h			;ac30
	ld c,l			;ac31
	jp lee_la_partitura		;ac32   ; una nota, o una orden si el byte pasa de 0x7F
orden_fin_de_frase:		; Vuelve a donde estaba
	ld a,(0ada4h)		;ac35   ; que voz es
	add a,a			;ac38   ; x 2: que voz es
	ld l,a			;ac39   ; que voz es + que voz es, a L
	ld h,000h		;ac3a
	ld de,0ae49h		;ac3c   ; por donde seguir tras cada frase, y el transporte de cada voz
	add hl,de			;ac3f   ; HL + por donde seguir tras cada frase
	ld c,(hl)			;ac40   ; C, byte bajo de la direccion leida
	inc hl			;ac41   ; HL al byte siguiente, que es el que toca
	ld b,(hl)			;ac42   ; B, byte alto de la direccion leida
	jp lee_la_partitura		;ac43   ; una nota, o una orden si el byte pasa de 0x7F
orden_transporte:		; Sube o baja las notas de esta voz
	inc bc			;ac46   ; BC, uno mas
	call transporte_de_la_voz		;ac47   ; HL, donde se guarda
	ld a,(bc)			;ac4a
	inc bc			;ac4b   ; BC, uno mas
	ld (hl),a			;ac4c   ; lo guarda donde apunta HL: HL, donde se guarda
	jp lee_la_partitura		;ac4d   ; una nota, o una orden si el byte pasa de 0x7F
transporte_de_la_voz:		; HL, donde se guarda
	ld a,(0ada4h)		;ac50   ; que voz es
	ld l,a			;ac53   ; que voz es, a L
	ld h,000h		;ac54
	ld de,0ae4fh		;ac56   ; 20913 menos, al sumarlo
	add hl,de			;ac59   ; HL + 20913 menos, al sumarlo
	ret			;ac5a   ; fin de transporte_de_la_voz
multiplica:		; HL = A por DE
	ld hl,00000h		;ac5b
	and a			;ac5e   ; mira si A es cero
	ret z			;ac5f   ; sale de multiplica si es cero
	push bc			;ac60   ; guarda BC: el bucle lo gasta
	ld b,008h		;ac61   ; 8 vueltas
multiplica_1:
	srl a		;ac63   ; A: entre 2
	jr nc,multiplica_2		;ac65   ; no: adelante, a 0xAC68: el sumando, el doble para el bit siguiente
	add hl,de			;ac67   ; HL + DE
multiplica_2:
	sla e		;ac68   ; el sumando, el doble para el bit siguiente
	rl d		;ac6a   ; D: a la izquierda, con el acarreo
	djnz multiplica_1		;ac6c   ; repite desde 0xAC63, 8 vueltas: el sumando
	pop bc			;ac6e   ; BC otra vez, como en 0xAC60
	ret			;ac6f   ; fin de multiplica
divide:		; BC entre DE
	push af			;ac70   ; guarda A y banderas: el bucle lo gasta
	ld hl,00000h		;ac71
	ld a,b			;ac74
	ld b,010h		;ac75   ; 16 vueltas
divide_1:
	rl c		;ac77   ; C: a la izquierda, con el acarreo
	rla			;ac79   ; A: a la izquierda, con el acarreo
	adc hl,hl		;ac7a   ; HL + HL
	sbc hl,de		;ac7c   ; HL - DE
	jr nc,divide_2		;ac7e   ; no: adelante, a 0xAC81
	add hl,de			;ac80   ; HL + DE
divide_2:
	ccf			;ac81   ; el acarreo, del reves: ahora avisa de lo contrario
	djnz divide_1		;ac82   ; repite desde 0xAC77, 16 vueltas
	rl c		;ac84   ; C: a la izquierda, con el acarreo
	rla			;ac86   ; A: a la izquierda, con el acarreo
	ld b,a			;ac87
	pop af			;ac88   ; A y banderas otra vez, como en 0xAC70
	ret			;ac89   ; fin de divide
elemento_de_la_tabla:		; HL, la palabra A de la tabla HL
	push af			;ac8a   ; guarda A y banderas: hace falta para otra cosa (dos bytes por elemento)
	add a,a			;ac8b   ; dos bytes por elemento
	add a,l			;ac8c
	ld l,a			;ac8d
	jr nc,elemento_de_la_tabla_1		;ac8e   ; no: adelante, a 0xAC91
	inc h			;ac90
elemento_de_la_tabla_1:
	ld a,(hl)			;ac91   ; lee el byte que toca
	inc hl			;ac92   ; HL al byte siguiente, que es el que toca
	ld h,(hl)			;ac93
	ld l,a			;ac94
	pop af			;ac95   ; A y banderas otra vez, como en 0xAC8A
	ret			;ac96   ; fin de elemento_de_la_tabla
manda_al_psg:		; Los once primeros registros, de la copia al PSG
	ld hl,0ada6h		;ac97   ; la copia de los registros del PSG
	ld a,000h		;ac9a
	ld d,00bh		;ac9c
manda_al_psg_1:
	push af			;ac9e   ; guarda A y banderas: hace falta para otra cosa (elige el registro del PSG)
	ld c,(hl)			;ac9f   ; C, de la copia de los registros del PSG
	out (0a0h),a		;aca0   ; elige el registro del PSG
	ld a,c			;aca2   ; la copia de los registros del PSG, a A
	out (0a1h),a		;aca3   ; su valor
	pop af			;aca5   ; A y banderas otra vez, como en 0xAC9E
	inc a			;aca6
	inc hl			;aca7   ; HL al byte siguiente de la copia de los registros del PSG
	dec d			;aca8
	jr nz,manda_al_psg_1		;aca9   ; no: atras, a 0xAC9E: elige el registro del PSG
	ret			;acab   ; fin de manda_al_psg
calla_la_musica:		; Las tres voces a una partitura vacia
	ld de,00000h		;acac
	xor a			;acaf   ; A a cero, para borra la ficha de la voz A y le apunta
	call prepara_la_voz		;acb0   ; borra la ficha de la voz A y le apunta la partitura DE
	ld de,00000h		;acb3
	ld a,001h		;acb6
	call prepara_la_voz		;acb8   ; borra la ficha de la voz A y le apunta la partitura DE
	ld de,00000h		;acbb
	ld a,002h		;acbe
	call prepara_la_voz		;acc0   ; borra la ficha de la voz A y le apunta la partitura DE
	halt			;acc3
	ei			;acc4   ; vuelven las interrupciones, y con ellas la musica
	ret			;acc5   ; fin de calla_la_musica

; ----------------------------------------------------------------------
; DATOS periodos: El periodo del chip para cada nota, 96
;   0xacc6..0xad86  (192 bytes)
DATA_periodos:
	defb 0eeh,00eh,018h,00eh,04dh,00dh,08eh,00ch,0dah,00bh,02fh,00bh,08fh,00ah,0f7h,009h	; acc6  ....M...../.....
	defb 068h,009h,0e1h,008h,061h,008h,0e9h,007h,077h,007h,00ch,007h,0a7h,006h,047h,006h	; acd6  h...a...w.....G.
	defb 0edh,005h,098h,005h,047h,005h,0fch,004h,0b4h,004h,070h,004h,031h,004h,0f4h,003h	; ace6  ....G.....p.1...
	defb 0bch,003h,086h,003h,053h,003h,024h,003h,0f6h,002h,0cch,002h,0a4h,002h,07eh,002h	; acf6  ....S.$.......~.
	defb 05ah,002h,038h,002h,018h,002h,0fah,001h,0deh,001h,0c3h,001h,0aah,001h,092h,001h	; ad06  Z.8.............
	defb 07bh,001h,066h,001h,052h,001h,03fh,001h,02dh,001h,01ch,001h,00ch,001h,0fdh,000h	; ad16  {.f.R.?.-.......
	defb 0efh,000h,0e1h,000h,0d5h,000h,0c9h,000h,0beh,000h,0b3h,000h,0a9h,000h,09fh,000h	; ad26  ................
	defb 096h,000h,08eh,000h,086h,000h,07fh,000h,077h,000h,071h,000h,06ah,000h,064h,000h	; ad36  ........w.q.j.d.
	defb 05fh,000h,059h,000h,054h,000h,050h,000h,04bh,000h,047h,000h,043h,000h,03fh,000h	; ad46  _.Y.T.P.K.G.C.?.
	defb 03ch,000h,038h,000h,035h,000h,032h,000h,02fh,000h,02dh,000h,02ah,000h,028h,000h	; ad56  <.8.5.2./.-.*.(.
	defb 026h,000h,024h,000h,022h,000h,020h,000h,01eh,000h,01ch,000h,01bh,000h,019h,000h	; ad66  &.$.". .........
	defb 018h,000h,016h,000h,015h,000h,014h,000h,013h,000h,012h,000h,011h,000h,010h,000h	; ad76  ................

; ----------------------------------------------------------------------
; DATOS ordenes_de_la_musica: La rutina de cada orden, de 0x80 a 0x8E
;   0xad86..0xada4  (30 bytes)
DATA_ordenes_de_la_musica:
	defb 0b3h,0aah,0d1h,0aah,033h,0abh,0bch,0aah,02fh,0abh,001h,0abh,042h,0abh,079h,0abh	; ad86  ....3.../...B.y.
	defb 01bh,0abh,0c2h,0abh,065h,0abh,0dch,0aah,019h,0ach,035h,0ach,046h,0ach	; ad96  ....e.....5.F.

; ----------------------------------------------------------------------
; DATOS estado_de_la_musica: La voz en curso, el tempo, la copia de los
;   registros del chip y las tres fichas de 46 bytes
;   0xada4..0xae49  (165 bytes)
DATA_estado_de_la_musica:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ada4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adb4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adc4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; add4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ade4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adf4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae04  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae14  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae24  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae34  ................
	defb 000h,000h,000h,000h,000h	; ae44

; ----------------------------------------------------------------------
; DATOS vueltas_de_la_musica: Por donde seguir tras cada frase, y el
;   transporte de cada voz
;   0xae49..0xae52  (9 bytes)
DATA_vueltas_de_la_musica:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae49  .........

; ----------------------------------------------------------------------
; DATOS instrumentos: Diez, de quince bytes: envolventes de volumen y de tono
;   0xae52..0xaee8  (150 bytes)
DATA_instrumentos:
	defb 007h,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,006h,000h,000h,000h,000h,00ah	; ae52  ................
	defb 000h,000h,000h,000h,0ffh,000h,000h,000h,000h,002h,000h,000h,000h,000h,006h,000h	; ae62  ................
	defb 01eh,000h,000h,0feh,000h,0e2h,000h,000h,001h,000h,001h,000h,000h,001h,001h,000h	; ae72  ................
	defb 000h,000h,004h,0fch,000h,000h,000h,000h,001h,000h,000h,000h,001h,001h,001h,001h	; ae82  ................
	defb 000h,004h,0fch,002h,0feh,000h,001h,001h,001h,001h,000h,001h,001h,014h,001h,000h	; ae92  ................
	defb 000h,0f1h,000h,000h,000h,003h,001h,000h,000h,000h,007h,000h,001h,001h,000h,0ffh	; aea2  ................
	defb 000h,001h,0ffh,000h,002h,000h,001h,001h,000h,001h,001h,001h,001h,000h,002h,0fch	; aeb2  ................
	defb 002h,0feh,000h,001h,001h,001h,001h,000h,008h,008h,001h,001h,000h,001h,0ffh,0fch	; aec2  ................
	defb 004h,000h,002h,002h,001h,001h,000h,001h,001h,000h,000h,000h,0feh,002h,000h,000h	; aed2  ................
	defb 000h,001h,001h,000h,000h,000h	; aee2

; ----------------------------------------------------------------------
; DATOS instrumentos_de_ruido: Dos, de seis bytes
;   0xaee8..0xaef4  (12 bytes)
DATA_instrumentos_de_ruido:
	defb 00ah,000h,003h,000h,001h,000h,01eh,000h,0f7h,000h,001h,000h	; aee8  ............

; ----------------------------------------------------------------------
; DATOS donde_esta_cada_frase: Veintiuna direcciones; de la 13 en adelante,
;   todas la primera
;   0xaef4..0xaf1e  (42 bytes)
DATA_donde_esta_cada_frase:
	defb 01eh,0afh,07dh,0afh,0dch,0afh,086h,0b0h,076h,0afh,0d5h,0afh,084h,0b1h,08bh,0b1h	; aef4  ..}.....v.......
	defb 053h,0b1h,092h,0b1h,0b3h,0b1h,0e4h,0b1h,015h,0b2h,01eh,0afh,01eh,0afh,01eh,0afh	; af04  S...............
	defb 01eh,0afh,01eh,0afh,01eh,0afh,01eh,0afh,01eh,0afh	; af14  ..........

; ----------------------------------------------------------------------
; DATOS frases: Las trece frases de la cancion
;   0xaf1e..0xb25d  (831 bytes)
DATA_frases:
	defb 087h,001h,080h,00ch,08ah,000h,081h,001h,08eh,007h,083h,012h,018h,083h,00ch,024h	; af1e  ...............$
	defb 013h,083h,006h,084h,01ch,083h,00ch,024h,083h,006h,024h,083h,012h,01ch,083h,00ch	; af2e  .......$..$.....
	defb 028h,083h,006h,01fh,083h,012h,020h,026h,015h,021h,010h,083h,00ch,01fh,083h,012h	; af3e  (..... &.!......
	defb 015h,083h,006h,015h,083h,012h,013h,011h,010h,01ah,083h,00ch,026h,083h,006h,01dh	; af4e  ............&...
	defb 083h,012h,01eh,024h,01fh,021h,023h,026h,018h,083h,00ch,023h,013h,083h,006h,084h	; af5e  ...$.!#&...#....
	defb 01ch,083h,00ch,023h,083h,006h,023h,08dh,083h,012h,01fh,01dh,01ch,01ah,08dh,087h	; af6e  ...#..#.........
	defb 001h,080h,00ch,08ah,000h,081h,001h,08eh,007h,083h,012h,024h,083h,00ch,028h,01fh	; af7e  ...........$..(.
	defb 083h,006h,084h,024h,083h,00ch,027h,083h,006h,028h,083h,012h,028h,083h,00ch,02ch	; af8e  ...$..'..(..(..,
	defb 083h,006h,02bh,083h,012h,02ch,02ch,021h,025h,01ch,083h,00ch,025h,083h,012h,021h	; af9e  ..+..,,!%...%..!
	defb 083h,006h,021h,083h,012h,01fh,01dh,01ch,026h,083h,00ch,02ah,083h,006h,029h,083h	; afae  ..!.....&..*..).
	defb 012h,02dh,02ah,023h,026h,01fh,029h,024h,083h,00ch,028h,01fh,083h,006h,084h,01fh	; afbe  .-*#&.)$..(.....
	defb 083h,00ch,027h,083h,006h,028h,08dh,083h,012h,02bh,021h,023h,01fh,08dh,087h,000h	; afce  ..'..(...+!#....
	defb 08ah,000h,080h,00dh,081h,001h,08eh,013h,083h,01eh,01fh,083h,02ah,024h,083h,01eh	; afde  ............*$..
	defb 020h,083h,02ah,023h,083h,012h,021h,023h,025h,01ch,083h,01eh,021h,083h,02ah,01fh	; afee   .*#..!#%...!.*.
	defb 083h,00ch,01eh,083h,006h,01fh,083h,00ch,020h,083h,02ah,021h,083h,00ch,023h,083h	; affe  ........ .*!..#.
	defb 006h,024h,083h,00ch,025h,083h,024h,026h,083h,006h,01fh,024h,083h,00ch,084h,026h	; b00e  .$..%.$&...$...&
	defb 083h,006h,027h,083h,00ch,028h,083h,006h,02bh,083h,00ch,02dh,083h,006h,030h,02fh	; b01e  ..'..(..+..-..0/
	defb 084h,084h,02eh,084h,084h,02dh,084h,084h,02ch,084h,084h,08eh,01fh,080h,00ch,083h	; b02e  .....-..,.......
	defb 01eh,01fh,083h,02ah,024h,083h,01eh,020h,083h,02ah,023h,083h,012h,021h,023h,025h	; b03e  ...*$.. .*#..!#%
	defb 01ch,021h,01fh,01dh,01ch,083h,00ch,01eh,083h,006h,01fh,083h,00ch,020h,083h,02ah	; b04e  .!........... .*
	defb 021h,083h,00ch,023h,083h,006h,024h,083h,00ch,025h,083h,024h,026h,083h,006h,01fh	; b05e  !..#..$..%.$&...
	defb 024h,083h,00ch,084h,026h,083h,006h,027h,083h,00ch,028h,083h,006h,02bh,083h,00ch	; b06e  $...&..'..(..+..
	defb 02dh,083h,006h,030h,083h,048h,032h,08dh,087h,004h,08ah,002h,081h,001h,083h,00ch	; b07e  -..0.H2.........
	defb 01fh,087h,003h,08ah,000h,081h,001h,083h,006h,01ch,083h,00ch,01dh,083h,006h,01fh	; b08e  ................
	defb 084h,084h,024h,084h,084h,024h,087h,004h,08ah,002h,081h,001h,083h,00ch,023h,087h	; b09e  ..$..$........#.
	defb 003h,08ah,000h,081h,001h,083h,006h,020h,083h,00ch,021h,083h,006h,023h,084h,084h	; b0ae  ....... ..!..#..
	defb 023h,024h,023h,020h,087h,004h,08ah,002h,081h,001h,083h,012h,021h,087h,003h,08ah	; b0be  #$# ........!...
	defb 000h,081h,001h,083h,006h,01ch,084h,084h,01bh,083h,00ch,084h,087h,004h,08ah,002h	; b0ce  ................
	defb 081h,001h,01ch,087h,003h,08ah,000h,081h,001h,019h,083h,006h,084h,019h,015h,084h	; b0de  ................
	defb 084h,017h,084h,084h,019h,084h,084h,087h,004h,08ah,002h,081h,001h,083h,00ch,01ah	; b0ee  ................
	defb 087h,003h,08ah,000h,081h,001h,083h,006h,01bh,083h,00ch,01ch,087h,004h,08ah,002h	; b0fe  ................
	defb 081h,001h,083h,012h,01ah,087h,003h,08ah,000h,081h,001h,083h,006h,01bh,083h,00ch	; b10e  ................
	defb 01ch,083h,006h,01ah,087h,004h,08ah,002h,081h,001h,083h,00ch,01fh,087h,003h,08ah	; b11e  ................
	defb 000h,081h,001h,083h,006h,020h,083h,00ch,021h,083h,006h,01ch,087h,004h,08ah,002h	; b12e  ..... ..!.......
	defb 081h,001h,083h,00ch,01fh,087h,003h,08ah,000h,081h,001h,083h,006h,020h,083h,00ch	; b13e  ............. ..
	defb 021h,083h,006h,01fh,08dh,018h,084h,084h,024h,026h,027h,087h,004h,08ah,002h,081h	; b14e  !.......$&'.....
	defb 001h,083h,00ch,028h,087h,003h,08ah,000h,081h,001h,083h,006h,024h,083h,00ch,026h	; b15e  ...(........$..&
	defb 083h,006h,024h,083h,00ch,02bh,083h,006h,02dh,083h,00ch,028h,087h,004h,08ah,002h	; b16e  ..$..+..-..(....
	defb 081h,001h,083h,02ah,02bh,08dh,083h,012h,018h,018h,017h,016h,08dh,083h,012h,024h	; b17e  ...*+..........$
	defb 024h,023h,022h,08dh,083h,006h,018h,084h,084h,018h,084h,084h,083h,00ch,015h,083h	; b18e  $#".............
	defb 006h,013h,083h,00ch,015h,083h,006h,013h,018h,084h,084h,018h,084h,084h,01ah,084h	; b19e  ................
	defb 084h,01bh,084h,084h,08dh,083h,00ch,015h,083h,006h,021h,083h,00ch,019h,083h,006h	; b1ae  ..........!.....
	defb 021h,083h,00ch,01ch,083h,006h,021h,083h,00ch,01eh,083h,006h,021h,083h,00ch,021h	; b1be  !.....!.....!..!
	defb 083h,006h,01fh,083h,00ch,01eh,083h,006h,01fh,083h,00ch,01ch,083h,006h,01fh,083h	; b1ce  ................
	defb 00ch,019h,083h,006h,01fh,08dh,083h,00ch,021h,083h,006h,025h,083h,00ch,025h,083h	; b1de  ........!..%..%.
	defb 006h,025h,083h,00ch,028h,083h,006h,025h,083h,00ch,02ah,083h,006h,025h,083h,00ch	; b1ee  .%..(..%..*..%..
	defb 02dh,083h,006h,025h,083h,00ch,02ah,083h,006h,025h,083h,00ch,028h,083h,006h,025h	; b1fe  -..%..*..%..(..%
	defb 083h,00ch,025h,083h,006h,025h,08dh,087h,003h,08ah,000h,081h,001h,083h,006h,01ah	; b20e  ..%..%..........
	defb 084h,084h,087h,004h,08ah,002h,081h,001h,083h,00ch,01ah,087h,003h,08ah,000h,081h	; b21e  ................
	defb 001h,083h,006h,019h,083h,00ch,01ah,083h,012h,01eh,083h,006h,01dh,087h,004h,08ah	; b22e  ................
	defb 002h,081h,001h,083h,00ch,01eh,087h,003h,08ah,000h,081h,001h,083h,006h,01dh,083h	; b23e  ................
	defb 00ch,01eh,087h,004h,08ah,002h,081h,001h,083h,024h,021h,083h,006h,01ah,08dh	; b24e  .........$!....

; ----------------------------------------------------------------------
; DATOS voz_A: La partitura de la primera voz: el tempo y que frases toca
;   0xb25d..0xb290  (51 bytes)
DATA_voz_A:
	defb 085h,063h,08ch,000h,08ch,004h,08ch,000h,08ch,004h,08ch,000h,08ch,004h,08ch,000h	; b25d  .c..............
	defb 08ch,006h,08eh,007h,08ch,00ah,08eh,00ch,08ch,00ah,08eh,005h,08ch,00ah,08eh,00ah	; b26d  ................
	defb 08ch,00ah,08eh,007h,08ch,00ah,08eh,00ch,08ch,00ah,08eh,005h,08ch,00ah,08eh,00ah	; b27d  ................
	defb 08ch,00ah,082h	; b28d

; ----------------------------------------------------------------------
; DATOS voz_B: La segunda
;   0xb290..0xb2c5  (53 bytes)
DATA_voz_B:
	defb 085h,063h,08ch,002h,080h,00bh,08eh,013h,08ch,003h,08ch,008h,080h,00ah,08eh,01fh	; b290  .c..............
	defb 08ch,003h,08ch,009h,08eh,01ah,08ch,00ch,08eh,01fh,08ch,00ch,08eh,018h,08ch,00ch	; b2a0  ................
	defb 08eh,01fh,08ch,009h,08eh,026h,08ch,00ch,08eh,02bh,08ch,00ch,08eh,024h,08ch,00ch	; b2b0  .....&...+...$..
	defb 08eh,01fh,08ch,009h,082h	; b2c0

; ----------------------------------------------------------------------
; DATOS voz_C: La tercera
;   0xb2c5..0xb2f8  (51 bytes)
DATA_voz_C:
	defb 085h,063h,08ch,001h,08ch,005h,08ch,001h,08ch,005h,08ch,001h,08ch,005h,08ch,001h	; b2c5  .c..............
	defb 08ch,007h,08eh,007h,08ch,00bh,08eh,00ch,08ch,00bh,08eh,005h,08ch,00bh,08eh,00ah	; b2d5  ................
	defb 08ch,00bh,08eh,007h,08ch,00bh,08eh,00ch,08ch,00bh,08eh,005h,08ch,00bh,08eh,00ah	; b2e5  ................
	defb 08ch,00bh,082h	; b2f5

; ----------------------------------------------------------------------
; DATOS relleno_B2F8: Restos de la memoria al grabar la cinta
;   0xb2f8..0xbb80  (2184 bytes)
DATA_relleno_B2F8:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b2f8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b308  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b318  ................
	defb 0ffh,0ffh,0ffh,0efh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b328  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,005h,005h,004h,004h,004h,005h,004h,004h	; b338  ................
	defb 004h,004h,004h,004h,005h,004h,004h,004h,004h,004h,004h,004h,005h,005h,004h,004h	; b348  ................
	defb 005h,005h,004h,004h,004h,004h,004h,004h,005h,004h,004h,004h,005h,005h,004h,004h	; b358  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,005h,005h,004h,004h	; b368  ................
	defb 004h,004h,004h,004h,004h,004h,000h,000h,000h,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; b378  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; b388  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; b398  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; b3a8  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,000h,000h,000h,000h,000h,000h,000h,000h	; b3b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h	; b3f8  ................
	defb 0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h	; b408  ................
	defb 0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0ffh,0f7h,0f7h,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh	; b418  ................
	defb 0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0f7h,0f7h,0ffh,0f7h,0ffh	; b428  ................
	defb 0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,001h,001h,000h,000h,001h,000h,000h,000h	; b438  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,000h,001h,001h,000h,000h	; b448  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h,001h,000h,000h,000h	; b458  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h	; b468  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b478  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b488  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b498  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b4a8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,000h,000h,000h,000h,000h,000h	; b4b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,001h,000h,000h	; b4c8  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b4d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b4e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b4f8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b508  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b518  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b528  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,000h,000h,001h,000h,000h,000h	; b538  ................
	defb 000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b548  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,001h,000h,000h	; b558  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h	; b568  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0feh,0ffh,0feh,0ffh,0ffh,0ffh,0ffh	; b578  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0feh	; b588  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b598  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b5a8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; b5b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5c8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b5f8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b608  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b618  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b628  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,000h,000h,000h,000h,000h,000h	; b638  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b648  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h	; b658  ................
	defb 000h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,001h,001h,000h,000h	; b668  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b678  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b688  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b698  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b6a8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,000h,000h,001h,000h,000h,000h	; b6b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,001h,000h,000h	; b6c8  ................
	defb 001h,001h,000h,000h,001h,000h,000h,000h,001h,001h,000h,000h,001h,001h,000h,000h	; b6d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b6e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b6f8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b708  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b718  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b728  ................
	defb 0ffh,0efh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,000h,000h,000h,000h,000h,000h	; b738  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b748  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h,001h,001h,000h,000h	; b758  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b768  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh	; b778  ................
	defb 0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh	; b788  ................
	defb 0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh	; b798  ................
	defb 0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh	; b7a8  ................
	defb 0f7h,0ffh,0f7h,0ffh,0ffh,0ffh,0f7h,0ffh,001h,001h,000h,000h,000h,000h,000h,000h	; b7b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h	; b7c8  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h	; b7d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b7e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0b7h,0b7h,0f7h,0b7h,0ffh,0b7h,0ffh	; b7f8  ................
	defb 0f7h,0ffh,0f7h,0ffh,0b7h,0ffh,0b7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh	; b808  ................
	defb 0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh	; b818  ................
	defb 0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh	; b828  ................
	defb 0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,001h,001h,000h,000h,000h,000h,000h,000h	; b838  ................
	defb 000h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,001h,000h,000h	; b848  ................
	defb 001h,001h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,001h,001h,000h,000h	; b858  ................
	defb 000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b868  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b878  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b888  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b898  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b8a8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,005h,005h,004h,004h,005h,004h,004h,004h	; b8b8  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,005h,005h,004h,004h	; b8c8  ................
	defb 005h,005h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,005h,005h,004h,004h	; b8d8  ................
	defb 004h,004h,004h,014h,004h,004h,004h,004h,004h,004h,004h,004h,005h,005h,004h,004h	; b8e8  ................
	defb 004h,004h,004h,004h,004h,004h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b8f8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b908  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b918  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b928  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,000h,000h,000h,000h,000h,000h	; b938  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b948  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,001h,000h,010h,001h,001h,000h,000h	; b958  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b968  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,0b7h,0b7h,0b7h,0b7h,0bfh,0b7h,0bfh	; b978  ................
	defb 0b7h,0bfh,0b7h,0bfh,0b7h,0bfh,0b7h,0ffh,0b7h,0bfh,0b7h,0ffh,0b7h,0ffh,0f7h,0ffh	; b988  ................
	defb 0b7h,0ffh,0b7h,0ffh,0b7h,0bfh,0f7h,0ffh,0b7h,0ffh,0b7h,0ffh,0f7h,0ffh,0f7h,0ffh	; b998  ................
	defb 0b7h,0ffh,0b7h,0ffh,0b7h,0ffh,0f7h,0ffh,0b7h,0ffh,0b7h,0ffh,0b7h,0ffh,0f7h,0ffh	; b9a8  ................
	defb 0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,0f7h,0ffh,001h,001h,000h,000h,001h,000h,000h,000h	; b9b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b9c8  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b9d8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; b9e8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0f6h,0f6h,0feh,0f6h,0feh,0f6h,0feh	; b9f8  ................
	defb 0f6h,0feh,0e6h,0feh,0f6h,0feh,0f6h,0feh,0f6h,0feh,0f6h,0feh,0f6h,0feh,0f6h,0feh	; ba08  ................
	defb 0f6h,0feh,0f6h,0feh,0f7h,0feh,0f6h,0feh,0f6h,0feh,0f6h,0feh,0f6h,0feh,0f6h,0feh	; ba18  ................
	defb 0f6h,0feh,0f6h,0feh,0f7h,0feh,0f7h,0feh,0f7h,0feh,0f7h,0feh,0f7h,0feh,0f7h,0feh	; ba28  ................
	defb 0f7h,0feh,0f7h,0ffh,0f7h,0ffh,0f7h,0feh,000h,000h,000h,000h,000h,000h,000h,000h	; ba38  ................
	defb 000h,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba68  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba78  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba88  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ba98  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; baa8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,005h,005h,004h,004h,005h,004h,004h,004h	; bab8  ................
	defb 004h,014h,000h,000h,004h,004h,004h,004h,004h,004h,004h,004h,005h,005h,004h,004h	; bac8  ................
	defb 005h,005h,004h,004h,004h,004h,004h,004h,004h,005h,004h,004h,005h,004h,004h,004h	; bad8  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,005h,005h,004h,004h	; bae8  ................
	defb 004h,004h,004h,004h,004h,004h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; baf8  ................
	defb 0ffh,0ffh,0efh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb08  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb18  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bb28  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,000h,000h,000h,000h,000h,000h	; bb38  ................
	defb 000h,000h,000h,000h,000h,001h,000h,000h,001h,000h,000h,000h,001h,001h,000h,000h	; bb48  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,001h,001h,000h,000h	; bb58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; bb68  ................
	defb 000h,000h,000h,000h,010h,000h,000h,000h	; bb78  ........

; ----------------------------------------------------------------------
; DATOS figuras: 45: donde esta, bytes de ancho y lineas
;   0xbb80..0xbc34  (180 bytes)
DATA_figuras:
	defb 020h,0bdh,003h,024h,0f8h,0bdh,003h,024h,0d0h,0beh,003h,024h,0a8h,0bfh,003h,024h	; bb80   ..$...$...$...$
	defb 080h,0c0h,003h,024h,058h,0c1h,003h,024h,030h,0c2h,003h,020h,0f0h,0c2h,003h,020h	; bb90  ...$X..$0.. ... 
	defb 0b0h,0c3h,003h,024h,088h,0c4h,003h,024h,060h,0c5h,003h,024h,038h,0c6h,003h,028h	; bba0  ...$...$`..$8..(
	defb 028h,0c7h,003h,024h,000h,0c8h,004h,010h,080h,0c8h,004h,010h,000h,0c9h,003h,024h	; bbb0  (..$...........$
	defb 0d8h,0c9h,004h,024h,0f8h,0cah,003h,024h,0d0h,0cbh,003h,024h,0a8h,0cch,004h,024h	; bbc0  ...$...$...$...$
	defb 0c8h,0cdh,003h,024h,0a0h,0ceh,004h,01dh,088h,0cfh,004h,01dh,070h,0d0h,000h,001h	; bbd0  ...$........p...
	defb 071h,0d0h,000h,001h,072h,0d0h,004h,018h,032h,0d1h,004h,018h,0f2h,0d1h,004h,018h	; bbe0  q...r...2.......
	defb 0b2h,0d2h,004h,018h,072h,0d3h,003h,020h,032h,0d4h,003h,020h,0f2h,0d4h,004h,018h	; bbf0  ....r.. 2.. ....
	defb 0b2h,0d5h,004h,018h,072h,0d6h,004h,018h,032h,0d7h,004h,018h,0f2h,0d7h,003h,008h	; bc00  ....r...2.......
	defb 022h,0d8h,003h,008h,052h,0d8h,003h,018h,0e2h,0d8h,003h,018h,072h,0d9h,004h,018h	; bc10  "...R.......r...
	defb 032h,0dah,004h,018h,0f2h,0dah,001h,008h,002h,0dbh,002h,008h,022h,0dbh,004h,01ch	; bc20  2..........."...
	defb 002h,0dch,004h,01ch	; bc30

; ----------------------------------------------------------------------
; DATOS adoquinado: Dieciseis lineas de 32 puntos
;   0xbc34..0xbc74  (64 bytes)
DATA_adoquinado:
	defb 000h,000h,000h,000h,07fh,076h,0bfh,05fh,06fh,05eh,0ffh,03fh,000h,000h,000h,000h	; bc34  .....v._o^.?....
	defb 0f5h,045h,0d2h,0b5h,0a2h,0e2h,0a5h,062h,000h,000h,000h,000h,0deh,03eh,0c7h,071h	; bc44  .E.....b.....>.q
	defb 0abh,057h,0eah,0aah,054h,02ah,0c5h,051h,000h,000h,000h,000h,01fh,07ch,007h,03ch	; bc54  .W..T*.Q.....|.<
	defb 02ch,0ffh,00ah,0bfh,057h,0dfh,095h,0fbh,02ah,0aah,00ah,0a2h,000h,000h,000h,000h	; bc64  ,...W...*.......

; ----------------------------------------------------------------------
; DATOS relleno_BC74: Sin uso visto
;   0xbc74..0xbd20  (172 bytes)
DATA_relleno_BC74:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; bc74  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc84  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc94  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bca4  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h,000h,000h	; bcb4  ................
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,001h	; bcc4  ................
	defb 001h,001h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h	; bcd4  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bce4  ................
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; bcf4  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd04  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bd14  ............

; ----------------------------------------------------------------------
; DATOS dibujos_de_las_figuras: En cada linea, la mascara y luego el dibujo
;   0xbd20..0xdce2  (8130 bytes)
DATA_dibujos_de_las_figuras:
	defb 0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0f1h,0ffh,000h,00eh,000h,0ffh,0e0h,0ffh,000h	; bd20  ................
	defb 011h,000h,0ffh,0c0h,07fh,000h,026h,080h,0ffh,080h,03fh,000h,043h,040h,0ffh,000h	; bd30  ......&...?.C@..
	defb 03fh,000h,0b0h,040h,0ffh,080h,03fh,000h,04ch,040h,0ffh,080h,01fh,000h,042h,020h	; bd40  ?..@..?.L@....B 
	defb 0ffh,080h,03fh,000h,05ch,040h,0ffh,080h,07fh,000h,058h,080h,0ffh,080h,03fh,000h	; bd50  ..?.\@....X...?.
	defb 043h,040h,0ffh,0c0h,03fh,000h,02ch,040h,0ffh,0c0h,03fh,000h,02bh,040h,0ffh,080h	; bd60  C@..?.,@..?.+@..
	defb 01fh,000h,057h,0a0h,0ffh,080h,01fh,000h,055h,0a0h,0ffh,0c0h,01fh,000h,063h,0a0h	; bd70  ..W.....U.....c.
	defb 0ffh,080h,01fh,000h,04bh,0a0h,0ffh,080h,01fh,000h,059h,0a0h,0ffh,080h,01fh,000h	; bd80  ....K.....Y.....
	defb 053h,0a0h,0ffh,000h,01fh,000h,0a7h,020h,0feh,000h,01fh,001h,04fh,020h,0fch,000h	; bd90  S...... ....O ..
	defb 03fh,002h,0b4h,040h,0e8h,000h,03fh,014h,010h,040h,0d0h,000h,03fh,029h,047h,040h	; bda0  ?..@..?..@..?)G@
	defb 0e0h,000h,03fh,012h,0aeh,040h,0e2h,000h,07fh,015h,04eh,080h,0f6h,000h,07fh,009h	; bdb0  ..?..@....N.....
	defb 07ch,080h,0ffh,000h,03fh,000h,09ch,040h,0ffh,000h,03fh,000h,0a8h,040h,0ffh,000h	; bdc0  |...?..@..?..@..
	defb 01fh,000h,0b0h,020h,0feh,000h,00fh,001h,064h,010h,0fch,000h,00fh,003h,076h,010h	; bdd0  ... ....d.....v.
	defb 0f8h,006h,007h,004h,069h,068h,0f8h,006h,007h,004h,029h,088h,0fch,004h,00fh,002h	; bde0  ....ih....).....
	defb 00ah,010h,0feh,004h,01fh,001h,0cah,020h,0ffh,0f1h,0ffh,000h,00eh,000h,0ffh,0e0h	; bdf0  ....... ........
	defb 0ffh,000h,011h,000h,0ffh,0c0h,07fh,000h,026h,080h,0ffh,080h,03fh,000h,043h,040h	; be00  ........&...?.C@
	defb 0ffh,000h,03fh,000h,0b0h,040h,0ffh,080h,03fh,000h,04ch,040h,0ffh,080h,01fh,000h	; be10  ..?..@..?.L@....
	defb 042h,020h,0ffh,080h,03fh,000h,05ch,040h,0ffh,080h,07fh,000h,058h,080h,0ffh,080h	; be20  B ..?.\@....X...
	defb 03fh,000h,043h,040h,0ffh,0c0h,03fh,000h,02ch,040h,0ffh,0c0h,03fh,000h,028h,040h	; be30  ?.C@..?.,@..?.(@
	defb 0ffh,080h,01fh,000h,053h,020h,0ffh,080h,01fh,000h,057h,0a0h,0ffh,080h,01fh,000h	; be40  ....S ....W.....
	defb 047h,0a0h,0ffh,080h,01fh,000h,067h,0a0h,0ffh,000h,01fh,000h,09bh,0a0h,0ech,000h	; be50  G.....g.........
	defb 01fh,013h,071h,0a0h,0c0h,000h,01fh,02ch,00fh,020h,0c0h,000h,01fh,020h,06fh,020h	; be60  ..q....,. ... o 
	defb 080h,000h,01fh,046h,02ah,020h,0c4h,000h,01fh,07ah,091h,0a0h,0feh,000h,01fh,001h	; be70  ...F* ...z......
	defb 01fh,0a0h,0ffh,000h,01fh,000h,0dfh,0a0h,0ffh,080h,03fh,000h,05fh,040h,0ffh,080h	; be80  ..........?._@..
	defb 03fh,000h,05fh,040h,0ffh,080h,03fh,000h,05fh,040h,0ffh,080h,03fh,000h,05fh,040h	; be90  ?._@..?._@..?._@
	defb 0ffh,0c0h,03fh,000h,02fh,040h,0ffh,0c0h,03fh,000h,020h,040h,0ffh,0c0h,07fh,000h	; bea0  ..?./@..?. @....
	defb 02dh,080h,0ffh,0c0h,0ffh,000h,029h,000h,0ffh,0c0h,0ffh,000h,02dh,000h,0ffh,080h	; beb0  -.....).....-...
	defb 0ffh,000h,05dh,000h,0ffh,000h,0ffh,000h,081h,000h,0ffh,000h,0ffh,000h,089h,000h	; bec0  ..].............
	defb 0ffh,0f1h,0ffh,000h,00eh,000h,0ffh,0e0h,0ffh,000h,011h,000h,0ffh,0c0h,07fh,000h	; bed0  ................
	defb 026h,080h,0ffh,080h,03fh,000h,043h,040h,0ffh,000h,03fh,000h,0b0h,040h,0ffh,080h	; bee0  &...?.C@..?..@..
	defb 03fh,000h,04ch,040h,0ffh,080h,01fh,000h,042h,020h,0ffh,080h,03fh,000h,05ch,040h	; bef0  ?.L@....B ..?.\@
	defb 0ffh,080h,07fh,000h,058h,080h,0ffh,080h,03fh,000h,043h,040h,0ffh,0c0h,07fh,000h	; bf00  ....X...?.C@....
	defb 02ch,0c0h,0ffh,0c0h,03fh,000h,02ah,040h,0ffh,080h,01fh,000h,055h,0a0h,0ffh,080h	; bf10  ,...?.*@....U...
	defb 00fh,000h,053h,0d0h,0ffh,000h,00fh,000h,0c3h,0d0h,0dch,000h,00fh,023h,01dh,0d0h	; bf20  ..S..........#..
	defb 000h,000h,00fh,0dch,0f9h,0d0h,000h,000h,00fh,080h,000h,0d0h,000h,000h,00fh,0f9h	; bf30  ................
	defb 0adh,0d0h,0f8h,000h,01fh,006h,0bfh,0a0h,0fch,000h,01fh,002h,03fh,020h,0fch,000h	; bf40  ............? ..
	defb 01fh,002h,080h,020h,0feh,000h,01fh,001h,05fh,020h,0ffh,040h,01fh,000h,0afh,020h	; bf50  ... ...._ .@... 
	defb 0ffh,0c0h,01fh,000h,02fh,020h,0ffh,080h,01fh,000h,047h,020h,0ffh,080h,01fh,000h	; bf60  ..../ ....G ....
	defb 043h,0a0h,0ffh,080h,00fh,000h,04ch,090h,0ffh,000h,00fh,000h,087h,010h,0ffh,000h	; bf70  C.....L.........
	defb 01fh,000h,087h,020h,0fch,000h,03fh,003h,087h,040h,0f8h,000h,03fh,004h,0cbh,040h	; bf80  ... ..?..@..?..@
	defb 0f8h,000h,01fh,004h,02bh,020h,0fch,000h,01fh,002h,01ch,020h,0feh,000h,03fh,001h	; bf90  ....+ ..... ..?.
	defb 090h,040h,0ffh,080h,07fh,000h,070h,080h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,08fh	; bfa0  .@....p.........
	defb 0ffh,000h,070h,000h,0ffh,007h,0ffh,000h,088h,000h,0feh,003h,0ffh,001h,064h,000h	; bfb0  ..p...........d.
	defb 0fch,001h,0ffh,002h,0c2h,000h,0fch,000h,0ffh,002h,00dh,000h,0fch,001h,0ffh,002h	; bfc0  ................
	defb 032h,000h,0f8h,001h,0ffh,004h,042h,000h,0fch,001h,0ffh,002h,03ah,000h,0feh,001h	; bfd0  2.....B.....:...
	defb 0ffh,001h,01ah,000h,0fch,001h,0ffh,002h,0c2h,000h,0fch,003h,0ffh,002h,034h,000h	; bfe0  ..............4.
	defb 0fch,003h,0ffh,002h,0d4h,000h,0f8h,001h,0ffh,005h,0eah,000h,0f8h,001h,0ffh,005h	; bff0  ................
	defb 0aah,000h,0f8h,003h,0ffh,005h,0c6h,000h,0f8h,001h,0ffh,005h,0d2h,000h,0f8h,001h	; c000  ................
	defb 0ffh,005h,09ah,000h,0f8h,001h,0ffh,005h,0cah,000h,0f8h,000h,0ffh,004h,0e5h,000h	; c010  ................
	defb 0f8h,000h,07fh,004h,0f2h,080h,0fch,000h,03fh,002h,02dh,040h,0fch,000h,017h,002h	; c020  ........?.-@....
	defb 008h,028h,0fch,000h,00bh,002h,0e2h,094h,0fch,000h,007h,002h,075h,048h,0feh,000h	; c030  .(..........uH..
	defb 047h,001h,072h,0a8h,0feh,000h,06fh,001h,03eh,090h,0fch,000h,0ffh,002h,039h,000h	; c040  G.r...o.>.....9.
	defb 0fch,000h,0ffh,002h,015h,000h,0f8h,000h,0ffh,004h,00dh,000h,0f0h,000h,07fh,008h	; c050  ................
	defb 026h,080h,0f0h,000h,03fh,008h,06eh,0c0h,0e0h,060h,01fh,016h,096h,020h,0e0h,060h	; c060  &...?.n..`... .`
	defb 01fh,011h,094h,020h,0f0h,020h,03fh,008h,050h,040h,0f8h,020h,07fh,004h,053h,080h	; c070  ... . ?.P@. ..S.
	defb 0ffh,08fh,0ffh,000h,070h,000h,0ffh,007h,0ffh,000h,088h,000h,0feh,003h,0ffh,001h	; c080  ....p...........
	defb 064h,000h,0fch,001h,0ffh,002h,0c2h,000h,0fch,000h,0ffh,002h,00dh,000h,0fch,001h	; c090  d...............
	defb 0ffh,002h,032h,000h,0f8h,001h,0ffh,004h,042h,000h,0fch,001h,0ffh,002h,03ah,000h	; c0a0  ..2.....B.....:.
	defb 0feh,001h,0ffh,001h,01ah,000h,0fch,001h,0ffh,002h,0c2h,000h,0fch,003h,0ffh,002h	; c0b0  ................
	defb 034h,000h,0fch,003h,0ffh,002h,014h,000h,0f8h,001h,0ffh,004h,0cah,000h,0f8h,001h	; c0c0  4...............
	defb 0ffh,005h,0eah,000h,0f8h,001h,0ffh,005h,0e2h,000h,0f8h,001h,0ffh,005h,0e6h,000h	; c0d0  ................
	defb 0f8h,000h,0ffh,005h,0d9h,000h,0f8h,000h,037h,005h,08eh,0c8h,0f8h,000h,003h,004h	; c0e0  ........7.......
	defb 0f0h,034h,0f8h,000h,003h,004h,0f6h,004h,0f8h,000h,001h,004h,054h,062h,0f8h,000h	; c0f0  .4..........Tb..
	defb 023h,005h,089h,05eh,0f8h,000h,07fh,005h,0f8h,080h,0f8h,000h,0ffh,005h,0fbh,000h	; c100  #..^............
	defb 0fch,001h,0ffh,002h,0fah,000h,0fch,001h,0ffh,002h,0fah,000h,0fch,001h,0ffh,002h	; c110  ................
	defb 0fah,000h,0fch,001h,0ffh,002h,0fah,000h,0fch,003h,0ffh,002h,0f4h,000h,0fch,003h	; c120  ................
	defb 0ffh,002h,004h,000h,0feh,003h,0ffh,001h,0b4h,000h,0ffh,003h,0ffh,000h,094h,000h	; c130  ................
	defb 0ffh,003h,0ffh,000h,0b4h,000h,0ffh,001h,0ffh,000h,0bah,000h,0ffh,000h,0ffh,000h	; c140  ................
	defb 081h,000h,0ffh,000h,0ffh,000h,091h,000h,0ffh,08fh,0ffh,000h,070h,000h,0ffh,007h	; c150  ............p...
	defb 0ffh,000h,088h,000h,0feh,003h,0ffh,001h,064h,000h,0fch,001h,0ffh,002h,0c2h,000h	; c160  ........d.......
	defb 0fch,000h,0ffh,002h,00dh,000h,0fch,001h,0ffh,002h,032h,000h,0f8h,001h,0ffh,004h	; c170  ..........2.....
	defb 042h,000h,0fch,001h,0ffh,002h,03ah,000h,0feh,001h,0ffh,001h,01ah,000h,0fch,001h	; c180  B.....:.........
	defb 0ffh,002h,0c2h,000h,0feh,003h,0ffh,003h,034h,000h,0fch,003h,0ffh,002h,054h,000h	; c190  ........4.....T.
	defb 0f8h,001h,0ffh,005h,0aah,000h,0f0h,001h,0ffh,00bh,0cah,000h,0f0h,000h,0ffh,00bh	; c1a0  ................
	defb 0c3h,000h,0f0h,000h,03bh,00bh,0b8h,0c4h,0f0h,000h,000h,00bh,09fh,03bh,0f0h,000h	; c1b0  ....;........;..
	defb 000h,00bh,000h,001h,0f0h,000h,000h,00bh,0b5h,09fh,0f8h,000h,01fh,005h,0fdh,060h	; c1c0  ...............`
	defb 0f8h,000h,03fh,004h,0fch,040h,0f8h,000h,03fh,004h,001h,040h,0f8h,000h,07fh,004h	; c1d0  ..?..@..?..@....
	defb 0fah,080h,0f8h,002h,0ffh,004h,0f5h,000h,0f8h,003h,0ffh,004h,0f4h,000h,0f8h,001h	; c1e0  ................
	defb 0ffh,004h,0e2h,000h,0f8h,001h,0ffh,005h,0c2h,000h,0f0h,001h,0ffh,009h,032h,000h	; c1f0  ..............2.
	defb 0f0h,000h,0ffh,008h,0e1h,000h,0f8h,000h,0ffh,004h,0e1h,000h,0fch,000h,03fh,002h	; c200  ..............?.
	defb 0e1h,0c0h,0fch,000h,01fh,002h,0d3h,020h,0f8h,000h,01fh,004h,0d4h,020h,0f8h,000h	; c210  ....... ..... ..
	defb 03fh,004h,038h,040h,0fch,000h,07fh,002h,009h,080h,0feh,001h,0ffh,001h,00eh,000h	; c220  ?.8@............
	defb 0ffh,0feh,03fh,000h,001h,0c0h,0ffh,0fch,01fh,000h,002h,020h,0ffh,0f8h,00fh,000h	; c230  ..?........ ....
	defb 004h,0d0h,0ffh,0f0h,007h,000h,008h,068h,0ffh,0e0h,007h,000h,013h,008h,0ffh,0f0h	; c240  .......h........
	defb 007h,000h,008h,0c8h,0ffh,0f0h,003h,000h,009h,024h,0ffh,0f0h,007h,000h,00bh,088h	; c250  .........$......
	defb 0ffh,0f8h,007h,000h,005h,088h,0ffh,0f8h,007h,000h,005h,068h,0ffh,0f0h,007h,000h	; c260  ...........h....
	defb 00ah,088h,0ffh,0e0h,003h,000h,011h,034h,0ffh,0c0h,001h,000h,032h,07ah,0feh,080h	; c270  .......4....2z..
	defb 001h,001h,040h,05ah,0ech,000h,001h,012h,08fh,03ah,080h,000h,001h,06dh,07fh,0bah	; c280  ..@Z.....:...m..
	defb 080h,000h,001h,041h,080h,01ah,080h,000h,001h,07ch,01bh,0bah,0f0h,000h,003h,00bh	; c290  ...A.....|......
	defb 0cdh,0f4h,0e0h,000h,007h,017h,0f1h,0e8h,0e0h,000h,007h,015h,0fah,008h,0e0h,000h	; c2a0  ................
	defb 007h,016h,07bh,0e8h,0c0h,000h,007h,02eh,00dh,0e8h,0c0h,000h,003h,02eh,001h,0b4h	; c2b0  ..{.............
	defb 080h,000h,003h,06dh,086h,074h,000h,000h,003h,0adh,083h,094h,001h,081h,081h,092h	; c2c0  ...m.t..........
	defb 042h,05ah,001h,080h,081h,08ah,04dh,05ah,083h,080h,0c3h,044h,071h,024h,0c3h,000h	; c2d0  BZ....MZ...Dq$..
	defb 0e7h,024h,089h,018h,0e7h,001h,0ffh,018h,08eh,000h,0ffh,08fh,0ffh,000h,070h,000h	; c2e0  .$............p.
	defb 0fch,07fh,0ffh,003h,080h,000h,0f8h,03fh,0ffh,004h,040h,000h,0f0h,01fh,0ffh,00bh	; c2f0  .......?..@.....
	defb 020h,000h,0e0h,00fh,0ffh,016h,010h,000h,0e0h,007h,0ffh,010h,0c8h,000h,0e0h,00fh	; c300   ...............
	defb 0ffh,013h,010h,000h,0c0h,00fh,0ffh,024h,090h,000h,0e0h,00fh,0ffh,011h,0d0h,000h	; c310  .......$........
	defb 0e0h,01fh,0ffh,011h,0a0h,000h,0e0h,01fh,0ffh,016h,0a0h,000h,0e0h,00fh,0ffh,011h	; c320  ................
	defb 050h,000h,0c0h,007h,0ffh,02ch,088h,000h,080h,003h,0ffh,05eh,04ch,000h,080h,001h	; c330  P....,.....^L...
	defb 07fh,05ah,002h,080h,080h,000h,037h,05ch,0f1h,048h,080h,000h,001h,05dh,0feh,0b6h	; c340  .Z....7\.H...]..
	defb 080h,000h,001h,058h,001h,082h,080h,000h,001h,05dh,0d8h,03eh,0c0h,000h,00fh,02fh	; c350  ...X.....].>.../
	defb 0b3h,0d0h,0e0h,000h,007h,017h,08fh,0e8h,0e0h,000h,007h,010h,05fh,0a8h,0e0h,000h	; c360  ............_...
	defb 007h,017h,0deh,068h,0e0h,000h,003h,017h,0b0h,074h,0c0h,000h,003h,02dh,080h,074h	; c370  ...h.....t...-.t
	defb 0c0h,000h,001h,02eh,061h,0b6h,0c0h,000h,000h,029h,0c1h,0b5h,081h,081h,080h,05ah	; c380  ....a....).....Z
	defb 042h,049h,081h,001h,080h,05ah,0b2h,051h,0c3h,001h,0c1h,024h,08eh,022h,0e7h,000h	; c390  BI...Z.Q...$."..
	defb 0c3h,018h,091h,024h,0ffh,080h,0e7h,000h,071h,018h,0ffh,0f1h,0ffh,000h,00eh,000h	; c3a0  ...$....q.......
	defb 0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0f1h,0ffh,000h,00eh,000h,0ffh,0e0h,0ffh,000h	; c3b0  ................
	defb 011h,000h,0ffh,0c0h,07fh,000h,026h,080h,0ffh,080h,03fh,000h,043h,040h,0ffh,000h	; c3c0  ......&...?.C@..
	defb 03fh,000h,0b0h,040h,0ffh,080h,03fh,000h,04ch,040h,0ffh,080h,01fh,000h,042h,020h	; c3d0  ?..@..?.L@....B 
	defb 0ffh,080h,03fh,000h,05ch,040h,0ffh,0c0h,07fh,000h,028h,080h,0ffh,0c0h,03fh,000h	; c3e0  ..?.\@....(...?.
	defb 02bh,040h,0ffh,080h,03fh,000h,054h,040h,0ffh,000h,01fh,000h,089h,0a0h,0feh,000h	; c3f0  +@..?.T@........
	defb 00fh,001h,093h,0d0h,0f8h,000h,00fh,006h,003h,0d0h,0c0h,000h,00fh,038h,03ch,0d0h	; c400  .............8<.
	defb 000h,000h,00fh,0d4h,0f9h,0d0h,000h,000h,00fh,086h,000h,0d0h,080h,000h,00fh,078h	; c410  ...............x
	defb 0ddh,0d0h,0f8h,000h,01fh,006h,05fh,0a0h,0fch,000h,01fh,002h,080h,020h,0feh,000h	; c420  ......_...... ..
	defb 01fh,001h,05fh,0a0h,0ffh,000h,01fh,000h,0beh,020h,0ffh,000h,01fh,000h,0bfh,020h	; c430  .._...... ..... 
	defb 0feh,000h,03fh,001h,01fh,040h,0feh,000h,03fh,001h,07eh,040h,0feh,000h,07fh,001h	; c440  ..?..@..?.~@....
	defb 03ch,080h,0feh,000h,03fh,001h,01ch,040h,0feh,000h,01fh,001h,04ah,020h,0feh,000h	; c450  <...?..@....J ..
	defb 00fh,001h,054h,010h,0feh,000h,00fh,001h,066h,010h,0fch,006h,007h,002h,0e9h,028h	; c460  ..T.....f......(
	defb 0fch,006h,007h,002h,0c9h,0c8h,0fch,004h,007h,002h,0eah,008h,0f8h,004h,00fh,004h	; c470  ................
	defb 00ah,010h,0f8h,006h,01fh,004h,049h,0e0h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,08fh	; c480  ......I.........
	defb 0ffh,000h,070h,000h,0ffh,007h,0ffh,000h,088h,000h,0feh,003h,0ffh,001h,064h,000h	; c490  ..p...........d.
	defb 0fch,001h,0ffh,002h,0c2h,000h,0fch,000h,0ffh,002h,00dh,000h,0fch,001h,0ffh,002h	; c4a0  ................
	defb 032h,000h,0f8h,001h,0ffh,004h,042h,000h,0fch,001h,0ffh,002h,03ah,000h,0feh,003h	; c4b0  2.....B.....:...
	defb 0ffh,001h,014h,000h,0fch,003h,0ffh,002h,0d4h,000h,0fch,001h,0ffh,002h,02ah,000h	; c4c0  ..............*.
	defb 0f8h,000h,0ffh,005h,091h,000h,0f0h,000h,07fh,00bh,0c9h,080h,0f0h,000h,01fh,00bh	; c4d0  ................
	defb 0c0h,060h,0f0h,000h,003h,00bh,03ch,01ch,0f0h,000h,000h,00bh,09fh,02bh,0f0h,000h	; c4e0  .`....<......+..
	defb 000h,00bh,000h,061h,0f0h,000h,001h,00bh,0bbh,01eh,0f8h,000h,01fh,005h,0fah,060h	; c4f0  ...a...........`
	defb 0f8h,000h,03fh,004h,001h,040h,0f8h,000h,07fh,005h,0fah,080h,0f8h,000h,0ffh,004h	; c500  ..?..@..........
	defb 07dh,000h,0f8h,000h,0ffh,004h,0fdh,000h,0fch,000h,07fh,002h,0f8h,080h,0fch,000h	; c510  }...............
	defb 07fh,002h,07eh,080h,0feh,000h,07fh,001h,03ch,080h,0fch,000h,07fh,002h,038h,080h	; c520  ..~.....<.....8.
	defb 0f8h,000h,07fh,004h,052h,080h,0f0h,000h,07fh,008h,02ah,080h,0f0h,000h,07fh,008h	; c530  ....R.....*.....
	defb 066h,080h,0e0h,060h,03fh,014h,097h,040h,0e0h,060h,03fh,013h,093h,040h,0e0h,020h	; c540  f..`?..@.`?..@. 
	defb 03fh,010h,057h,040h,0f0h,020h,01fh,008h,050h,020h,0f8h,060h,01fh,007h,092h,020h	; c550  ?.W@. ..P .`... 
	defb 0efh,0f1h,0ffh,010h,00eh,000h,087h,0e0h,0ffh,068h,011h,000h,00fh,0c0h,07fh,090h	; c560  .........h......
	defb 026h,080h,087h,080h,03fh,048h,043h,040h,0c3h,000h,03fh,024h,0b0h,040h,0e0h,080h	; c570  &...?HC@..?$.@..
	defb 03fh,013h,04ch,040h,0f0h,000h,03fh,008h,0c3h,040h,0f0h,000h,01fh,00ah,030h,020h	; c580  ?.L@..?..@....0 
	defb 0e0h,000h,03fh,011h,038h,040h,0c0h,000h,07fh,026h,0c8h,080h,0e0h,000h,03fh,016h	; c590  ..?.8@...&....?.
	defb 073h,040h,0f0h,000h,03fh,009h,038h,040h,0f0h,000h,03fh,00bh,08dh,040h,0f8h,000h	; c5a0  s@..?.8@..?..@..
	defb 01fh,005h,0c0h,0a0h,0fch,000h,01fh,002h,0dfh,020h,0feh,000h,01fh,001h,07fh,020h	; c5b0  ......... ..... 
	defb 0feh,000h,01fh,001h,03eh,020h,0feh,000h,01fh,001h,041h,0a0h,0ffh,000h,01fh,000h	; c5c0  ....> ....A.....
	defb 0bfh,0a0h,0ffh,000h,03fh,000h,0bfh,040h,0ffh,000h,03fh,000h,09fh,040h,0ffh,000h	; c5d0  ....?..@..?..@..
	defb 03fh,000h,0bfh,040h,0ffh,000h,03fh,000h,0bfh,040h,0ffh,000h,03fh,000h,0bfh,040h	; c5e0  ?..@..?..@..?..@
	defb 0feh,000h,03fh,001h,05fh,040h,0feh,000h,07fh,001h,07eh,080h,0feh,000h,07fh,001h	; c5f0  ..?._@....~.....
	defb 0beh,080h,0feh,000h,07fh,001h,05ch,080h,0feh,000h,03fh,001h,060h,040h,0feh,000h	; c600  ......\...?.`@..
	defb 01fh,001h,070h,020h,0feh,000h,01fh,001h,074h,020h,0fch,000h,00fh,002h,0e6h,050h	; c610  ..p ....t .....P
	defb 0fch,004h,00fh,002h,0cbh,090h,0fch,000h,00fh,002h,06ch,010h,0f8h,000h,01fh,004h	; c620  ..........l.....
	defb 00ch,020h,0f8h,004h,03fh,004h,04bh,0c0h,0ffh,00fh,0ffh,000h,090h,000h,0ffh,00fh	; c630  . ..?.K.........
	defb 0ffh,000h,090h,000h,0ffh,00fh,0ffh,000h,090h,000h,0ffh,00fh,0ffh,000h,090h,000h	; c640  ................
	defb 0ffh,00fh,0ffh,000h,090h,000h,0ffh,007h,0ffh,000h,088h,000h,0ffh,003h,0ffh,000h	; c650  ................
	defb 094h,000h,0feh,001h,0ffh,001h,042h,000h,0feh,000h,0ffh,001h,039h,000h,0fch,000h	; c660  ......B.....9...
	defb 07fh,002h,044h,080h,0fch,000h,07fh,002h,038h,080h,0fch,000h,03fh,002h,081h,040h	; c670  ..D.....8...?..@
	defb 0fch,000h,03fh,002h,0c2h,040h,0fch,000h,03fh,002h,07ch,040h,0f8h,000h,03fh,004h	; c680  ..?..@..?.|@..?.
	defb 039h,040h,0f0h,000h,01fh,00bh,045h,0a0h,0e0h,000h,01fh,016h,03bh,0a0h,0e0h,000h	; c690  9@....E.....;...
	defb 01fh,017h,0c5h,0a0h,0e0h,000h,01fh,017h,0ffh,0a0h,0f0h,000h,03fh,00bh,0ffh,040h	; c6a0  ............?..@
	defb 0f0h,000h,03fh,00bh,0feh,040h,0f8h,000h,03fh,004h,0fch,040h,0f8h,000h,03fh,005h	; c6b0  ..?..@..?..@..?.
	defb 0deh,040h,0f8h,000h,07fh,005h,0deh,080h,0f8h,000h,07fh,005h,0dch,080h,0f8h,000h	; c6c0  .@..............
	defb 07fh,005h,0fch,080h,0f8h,000h,07fh,005h,0fch,080h,0f8h,000h,07fh,005h,0dch,080h	; c6d0  ................
	defb 0f0h,000h,07fh,00bh,0dch,080h,0f0h,000h,07fh,00bh,0dch,080h,0f0h,000h,07fh,00bh	; c6e0  ................
	defb 088h,080h,0f0h,000h,07fh,00bh,080h,080h,0f0h,000h,07fh,00bh,02ch,080h,0f8h,000h	; c6f0  ............,...
	defb 07fh,004h,0eeh,080h,0fch,000h,07fh,002h,0e6h,080h,0fch,000h,07fh,002h,0d2h,080h	; c700  ................
	defb 0fch,000h,07fh,002h,050h,080h,0fch,000h,03fh,002h,010h,040h,0fch,000h,03fh,002h	; c710  ....P...?..@..?.
	defb 018h,040h,0feh,000h,07fh,001h,01fh,080h,0ffh,08fh,0f7h,000h,070h,008h,0ffh,007h	; c720  .@..........p...
	defb 0e1h,000h,088h,016h,0feh,003h,0f0h,001h,064h,009h,0fch,001h,0e1h,002h,0c2h,012h	; c730  ........d.......
	defb 0fch,000h,0c3h,002h,00dh,024h,0fch,001h,007h,002h,032h,0c8h,0fch,000h,00fh,002h	; c740  .....$....2.....
	defb 0c3h,010h,0f8h,000h,00fh,004h,00ch,050h,0fch,000h,007h,002h,01ch,088h,0feh,000h	; c750  .......P........
	defb 003h,001h,013h,064h,0fch,000h,007h,002h,0ceh,068h,0fch,000h,00fh,002h,01ch,090h	; c760  ...d.....h......
	defb 0fch,000h,00fh,002h,0b1h,0d0h,0f8h,000h,01fh,005h,003h,0a0h,0f8h,000h,03fh,004h	; c770  ..............?.
	defb 0fbh,040h,0f8h,000h,07fh,004h,0feh,080h,0f8h,000h,07fh,004h,07ch,080h,0f8h,000h	; c780  .@..........|...
	defb 07fh,005h,082h,080h,0f8h,000h,0ffh,005h,0fdh,000h,0fch,000h,0ffh,002h,0fdh,000h	; c790  ................
	defb 0fch,000h,0ffh,002h,0f9h,000h,0fch,000h,0ffh,002h,0fdh,000h,0fch,000h,0ffh,002h	; c7a0  ................
	defb 0fdh,000h,0fch,000h,0ffh,002h,0fdh,000h,0fch,000h,07fh,002h,0fah,080h,0feh,000h	; c7b0  ................
	defb 07fh,001h,07eh,080h,0feh,000h,07fh,001h,07dh,080h,0feh,000h,07fh,001h,03ah,080h	; c7c0  ..~.....}.....:.
	defb 0fch,000h,07fh,002h,006h,080h,0f8h,000h,07fh,004h,00eh,080h,0f8h,000h,07fh,004h	; c7d0  ................
	defb 02eh,080h,0f0h,000h,03fh,00ah,067h,040h,0f0h,020h,03fh,009h,0d3h,040h,0f0h,000h	; c7e0  ....?.g@. ?..@..
	defb 03fh,008h,036h,040h,0f8h,000h,01fh,004h,030h,020h,0fch,020h,01fh,003h,0d2h,020h	; c7f0  ?.6@....0 . ... 
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,01fh,0ffh,0ffh,000h,0e0h,000h,000h	; c800  ................
	defb 0feh,00fh,0feh,027h,001h,010h,001h,0f8h,0fch,007h,0f8h,003h,002h,068h,006h,024h	; c810  ...'.........h.$
	defb 0f8h,003h,0f0h,001h,004h,034h,008h,026h,0f0h,003h,0f0h,000h,008h,004h,008h,0f1h	; c820  .....4.&........
	defb 0f8h,003h,0f8h,000h,005h,084h,007h,048h,0f8h,000h,078h,000h,004h,053h,084h,034h	; c830  .......H..x..S.4
	defb 0f8h,000h,000h,000h,005h,0e0h,07ch,03bh,0fch,000h,000h,003h,002h,083h,082h,074h	; c840  ......|;.......t
	defb 078h,000h,000h,003h,086h,078h,04ch,034h,000h,000h,000h,007h,079h,0e3h,0bah,0e8h	; c850  x....xL4....y...
	defb 000h,000h,000h,007h,000h,00fh,0dfh,068h,000h,000h,000h,007h,0f6h,0f7h,0bfh,008h	; c860  .......h........
	defb 0f0h,000h,000h,00fh,00ah,0feh,07dh,0d0h,0f8h,000h,000h,007h,005h,000h,000h,008h	; c870  ......}.........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,0ffh,0f8h,0ffh,000h,000h,007h,000h	; c880  ................
	defb 0e4h,07fh,0f0h,07fh,01fh,080h,008h,080h,0c0h,01fh,0e0h,03fh,024h,060h,016h,040h	; c890  ...........?$`.@
	defb 080h,00fh,0c0h,01fh,064h,010h,02ch,020h,000h,00fh,0c0h,00fh,08fh,010h,020h,010h	; c8a0  ....d., ...... .
	defb 000h,01fh,0c0h,01fh,012h,0e0h,021h,0a0h,000h,01eh,000h,01fh,02ch,021h,0cah,020h	; c8b0  ......!.....,!. 
	defb 000h,000h,000h,01fh,0dch,03eh,007h,0a0h,0c0h,000h,000h,03fh,02eh,041h,0c1h,040h	; c8c0  .....>.....?.A.@
	defb 0c0h,000h,000h,01eh,02ch,032h,01eh,061h,0e0h,000h,000h,000h,017h,05dh,0c7h,09eh	; c8d0  ....,2.a.....]..
	defb 0e0h,000h,000h,000h,016h,0fbh,0f0h,000h,0e0h,000h,000h,000h,010h,0fdh,0efh,06fh	; c8e0  ...............o
	defb 0f0h,000h,000h,00fh,00bh,0beh,07fh,050h,0e0h,000h,000h,01fh,010h,000h,000h,0a0h	; c8f0  .......P........
	defb 0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0f9h,03fh,000h,006h,0c0h,0ffh,0f0h,01fh,000h	; c900  ........?.......
	defb 009h,020h,0ffh,0e0h,00fh,000h,012h,0d0h,0ffh,0c0h,00fh,000h,020h,0d0h,0ffh,080h	; c910  . .......... ...
	defb 00fh,000h,058h,010h,0ffh,0c0h,00fh,000h,023h,010h,0ffh,0c0h,007h,000h,02ch,0c8h	; c920  ..X.....#.....,.
	defb 0ffh,0c0h,00fh,000h,023h,010h,0ffh,0c0h,00fh,000h,02eh,010h,0ffh,0e0h,007h,000h	; c930  ....#...........
	defb 013h,008h,0ffh,0e0h,007h,000h,014h,068h,0ffh,0c0h,00fh,000h,029h,090h,0ffh,0c0h	; c940  .......h....)...
	defb 007h,000h,02bh,068h,0ffh,0c0h,007h,000h,022h,0e8h,0ffh,080h,003h,000h,044h,0f4h	; c950  ..+h....".....D.
	defb 0eeh,000h,003h,011h,080h,034h,0c0h,000h,003h,03eh,007h,074h,080h,000h,003h,040h	; c960  .....4...>.t...@
	defb 030h,074h,080h,000h,003h,06ah,000h,0f4h,0c0h,000h,007h,03bh,06fh,068h,0f8h,000h	; c970  0t...j.....;oh..
	defb 007h,004h,06fh,0e8h,0fch,000h,007h,003h,08bh,088h,0ffh,000h,007h,000h,080h,028h	; c980  ..o............(
	defb 0ffh,080h,00fh,000h,067h,0d0h,0ffh,0e0h,00fh,000h,018h,0d0h,0ffh,0f0h,00fh,000h	; c990  ....g...........
	defb 008h,030h,0ffh,0f0h,007h,000h,008h,028h,0ffh,0e0h,007h,000h,010h,048h,0ffh,0e0h	; c9a0  .0.....(.....H..
	defb 007h,000h,010h,048h,0ffh,0e0h,003h,000h,010h,084h,0ffh,080h,003h,000h,071h,084h	; c9b0  ...H..........q.
	defb 0ffh,000h,081h,000h,099h,05ah,0ffh,001h,081h,000h,086h,062h,0ffh,080h,003h,000h	; c9c0  .....Z.....b....
	defb 041h,084h,0ffh,0c0h,007h,000h,031h,088h,0ffh,0ffh,0c9h,0ffh,000h,000h,036h,000h	; c9d0  A.....1.......6.
	defb 0ffh,0ffh,080h,0ffh,000h,000h,049h,000h,0ffh,0ffh,000h,07fh,000h,000h,096h,080h	; c9e0  ......I.........
	defb 0ffh,0feh,000h,07fh,000h,001h,006h,080h,0ffh,0fch,000h,07fh,000h,002h,0c0h,080h	; c9f0  ................
	defb 0ffh,0feh,000h,07fh,000h,001h,018h,080h,0ffh,0feh,000h,03fh,000h,001h,066h,040h	; ca00  ...........?..f@
	defb 0ffh,0feh,000h,07fh,000h,001h,018h,080h,0ffh,0feh,000h,07fh,000h,001h,070h,080h	; ca10  ..............p.
	defb 0ffh,0ffh,000h,03fh,000h,000h,093h,040h,0ffh,0ffh,000h,07fh,000h,000h,0ach,080h	; ca20  ...?...@........
	defb 0ffh,0feh,000h,03fh,000h,001h,05bh,040h,0ffh,0feh,000h,03fh,000h,001h,057h,040h	; ca30  ...?..[@...?..W@
	defb 0ffh,0feh,000h,01fh,000h,001h,027h,0a0h,0ffh,0fch,000h,01fh,000h,002h,043h,0a0h	; ca40  ......'.......C.
	defb 0ffh,070h,000h,01fh,000h,08ch,001h,0a0h,0feh,000h,000h,01fh,001h,0f0h,03bh,0a0h	; ca50  .p............;.
	defb 0fch,000h,000h,01fh,002h,001h,083h,0a0h,0fch,000h,000h,01fh,003h,050h,005h,0a0h	; ca60  .............P..
	defb 0feh,000h,000h,03fh,001h,0dbh,07fh,040h,0ffh,0c0h,000h,03fh,000h,023h,07fh,040h	; ca70  ...?...@...?.#.@
	defb 0ffh,0e0h,000h,03fh,000h,01ch,05eh,040h,0ffh,0f8h,000h,03fh,000h,005h,000h,040h	; ca80  ...?..^@...?...@
	defb 0ffh,0f8h,000h,03fh,000h,004h,03fh,040h,0ffh,0fch,000h,03fh,000h,003h,047h,040h	; ca90  ...?..?@...?..G@
	defb 0ffh,0feh,000h,03fh,000h,003h,000h,040h,0ffh,0ffh,000h,07fh,000h,000h,080h,080h	; caa0  ...?...@........
	defb 0ffh,0ffh,000h,07fh,000h,000h,080h,080h,0ffh,0ffh,000h,0ffh,000h,000h,081h,000h	; cab0  ................
	defb 0ffh,0ffh,080h,0ffh,000h,000h,041h,000h,0ffh,0ffh,080h,0ffh,000h,000h,041h,000h	; cac0  ......A.......A.
	defb 0ffh,0ffh,080h,0ffh,000h,000h,041h,000h,0ffh,0ffh,080h,0ffh,000h,000h,04dh,000h	; cad0  ......A.......M.
	defb 0ffh,0ffh,000h,0ffh,000h,000h,0f1h,000h,0ffh,0feh,000h,0ffh,000h,001h,001h,000h	; cae0  ................
	defb 0ffh,0feh,000h,0ffh,000h,001h,009h,000h,0ffh,0fch,09fh,000h,003h,060h,0ffh,0f8h	; caf0  .............`..
	defb 00fh,000h,004h,090h,0ffh,0f0h,007h,000h,009h,068h,0ffh,0e0h,007h,000h,010h,068h	; cb00  .........h.....h
	defb 0ffh,0c0h,007h,000h,02ch,008h,0ffh,0e0h,007h,000h,011h,088h,0ffh,0e0h,003h,000h	; cb10  ....,...........
	defb 016h,064h,0ffh,0e0h,007h,000h,011h,088h,0ffh,0e0h,007h,000h,017h,008h,0ffh,0f0h	; cb20  .d..............
	defb 003h,000h,009h,034h,0ffh,0f0h,007h,000h,00ah,0c8h,0ffh,0e0h,003h,000h,015h,0b4h	; cb30  ...4............
	defb 0ffh,0e0h,003h,000h,015h,074h,0ffh,0c0h,001h,000h,022h,07ah,0f7h,000h,001h,008h	; cb40  .....t...."z....
	defb 0c0h,03ah,0e0h,000h,001h,01fh,003h,09ah,0c0h,000h,001h,020h,018h,03ah,0c0h,000h	; cb50  .:......... .:..
	defb 001h,035h,000h,03ah,0e0h,000h,001h,01dh,0b7h,0dah,0fch,000h,003h,002h,037h,0f4h	; cb60  .5.:..........7.
	defb 0feh,000h,003h,001h,0c5h,0e4h,0ffh,080h,003h,000h,050h,014h,0ffh,0c0h,003h,000h	; cb70  ..........P.....
	defb 027h,0f4h,0ffh,0e0h,003h,000h,01bh,0f4h,0ffh,0f0h,003h,000h,008h,064h,0ffh,0f8h	; cb80  '............d..
	defb 007h,000h,004h,008h,0ffh,0f8h,007h,000h,004h,008h,0ffh,0f0h,007h,000h,008h,008h	; cb90  ................
	defb 0ffh,0f0h,007h,000h,00ah,008h,0ffh,0e0h,003h,000h,012h,004h,0ffh,080h,003h,000h	; cba0  ................
	defb 071h,004h,0ffh,000h,007h,000h,099h,008h,0ffh,000h,003h,000h,085h,074h,0ffh,080h	; cbb0  q............t..
	defb 003h,000h,043h,084h,0ffh,0c0h,003h,000h,032h,004h,0ffh,0f0h,007h,000h,00eh,018h	; cbc0  ..C.....2.......
	defb 0ffh,0ffh,0ffh,000h,000h,000h,0fch,09fh,0ffh,003h,060h,000h,0f8h,00fh,0ffh,004h	; cbd0  ..........`.....
	defb 090h,000h,0f0h,007h,0ffh,00bh,048h,000h,0f0h,003h,0ffh,00bh,004h,000h,0f0h,001h	; cbe0  ......H.........
	defb 0ffh,008h,01ah,000h,0f0h,003h,0ffh,008h,0c4h,000h,0e0h,003h,0ffh,013h,034h,000h	; cbf0  ..............4.
	defb 0f0h,003h,0ffh,008h,0c4h,000h,0f0h,003h,0ffh,008h,074h,000h,0e0h,007h,0ffh,010h	; cc00  ..........t.....
	defb 0c8h,000h,0e0h,007h,0ffh,016h,028h,000h,0f0h,003h,0ffh,009h,094h,000h,0e0h,003h	; cc10  ......(.........
	defb 0ffh,016h,0d4h,000h,0e0h,003h,0ffh,017h,044h,000h,0c0h,001h,0ffh,02fh,022h,000h	; cc20  ........D..../".
	defb 0c0h,000h,077h,02ch,001h,088h,0c0h,000h,003h,02eh,0e0h,07ch,0c0h,000h,001h,02eh	; cc30  ..w,.......|....
	defb 00ch,002h,0c0h,000h,001h,02fh,000h,056h,0e0h,000h,003h,016h,0f6h,0dch,0e0h,000h	; cc40  ...../.V........
	defb 01fh,017h,0f6h,020h,0e0h,000h,03fh,011h,0d1h,0c0h,0e0h,000h,0ffh,014h,001h,000h	; cc50  ... ..?.........
	defb 0f0h,001h,0ffh,00bh,0e6h,000h,0f0h,007h,0ffh,00bh,018h,000h,0f0h,00fh,0ffh,00ch	; cc60  ................
	defb 010h,000h,0e0h,00fh,0ffh,014h,010h,000h,0e0h,007h,0ffh,012h,008h,000h,0e0h,007h	; cc70  ................
	defb 0ffh,012h,008h,000h,0c0h,007h,0ffh,021h,008h,000h,0c0h,001h,0ffh,021h,08eh,000h	; cc80  .......!.....!..
	defb 081h,000h,0ffh,05ah,099h,000h,081h,080h,0ffh,046h,061h,000h,0c0h,001h,0ffh,021h	; cc90  ...Z.....Fa....!
	defb 082h,000h,0e0h,003h,0ffh,011h,08ch,000h,0ffh,0c9h,0ffh,0ffh,000h,036h,000h,000h	; cca0  .............6..
	defb 0ffh,080h,0ffh,0ffh,000h,049h,000h,000h,0ffh,000h,07fh,0ffh,000h,0b4h,080h,000h	; ccb0  .....I..........
	defb 0ffh,000h,03fh,0ffh,000h,0b0h,040h,000h,0ffh,000h,01fh,0ffh,000h,081h,0a0h,000h	; ccc0  ..?...@.........
	defb 0ffh,000h,03fh,0ffh,000h,08ch,040h,000h,0feh,000h,03fh,0ffh,001h,033h,040h,000h	; ccd0  ..?...@...?..3@.
	defb 0ffh,000h,03fh,0ffh,000h,08ch,040h,000h,0ffh,000h,03fh,0ffh,000h,087h,040h,000h	; cce0  ..?...@...?...@.
	defb 0feh,000h,07fh,0ffh,001h,064h,080h,000h,0ffh,000h,07fh,0ffh,000h,09ah,080h,000h	; ccf0  .....d..........
	defb 0feh,000h,03fh,0ffh,001h,06dh,040h,000h,0feh,000h,03fh,0ffh,001h,075h,040h,000h	; cd00  ..?..m@...?..u@.
	defb 0fch,000h,03fh,0ffh,002h,0f2h,040h,000h,0fch,000h,01fh,0ffh,002h,0e1h,020h,000h	; cd10  ..?...@....... .
	defb 0fch,000h,007h,07fh,002h,0c0h,018h,080h,0fch,000h,000h,03fh,002h,0eeh,007h,0c0h	; cd20  ...........?....
	defb 0fch,000h,000h,01fh,002h,0e0h,0c0h,020h,0fch,000h,000h,01fh,002h,0d0h,005h,060h	; cd30  ....... .......`
	defb 0feh,000h,000h,03fh,001h,07fh,06dh,0c0h,0feh,000h,001h,0ffh,001h,07fh,062h,000h	; cd40  ...?..m.......b.
	defb 0feh,000h,003h,0ffh,001h,03dh,01ch,000h,0feh,000h,00fh,0ffh,001h,000h,050h,000h	; cd50  .....=........P.
	defb 0feh,000h,00fh,0ffh,001h,07eh,010h,000h,0feh,000h,01fh,0ffh,001h,071h,060h,000h	; cd60  .....~.......q`.
	defb 0feh,000h,03fh,0ffh,001h,000h,060h,000h,0ffh,000h,07fh,0ffh,000h,080h,080h,000h	; cd70  ..?...`.........
	defb 0ffh,000h,07fh,0ffh,000h,080h,080h,000h,0ffh,080h,07fh,0ffh,000h,040h,080h,000h	; cd80  .............@..
	defb 0ffh,080h,0ffh,0ffh,000h,041h,000h,000h,0ffh,080h,0ffh,0ffh,000h,041h,000h,000h	; cd90  .....A.......A..
	defb 0ffh,080h,0ffh,0ffh,000h,041h,000h,000h,0ffh,080h,0ffh,0ffh,000h,059h,000h,000h	; cda0  .....A.......Y..
	defb 0ffh,080h,07fh,0ffh,000h,047h,080h,000h,0ffh,080h,03fh,0ffh,000h,040h,040h,000h	; cdb0  .....G....?..@@.
	defb 0ffh,080h,03fh,0ffh,000h,048h,040h,000h,0fch,09fh,0ffh,003h,060h,000h,0f8h,00fh	; cdc0  ..?..H@.....`...
	defb 0ffh,004h,090h,000h,0f0h,007h,0ffh,00bh,048h,000h,0f0h,003h,0ffh,00bh,004h,000h	; cdd0  ........H.......
	defb 0f0h,001h,0ffh,008h,01ah,000h,0f0h,003h,0ffh,008h,0c4h,000h,0e0h,003h,0ffh,013h	; cde0  ................
	defb 034h,000h,0f0h,003h,0ffh,008h,0c4h,000h,0f0h,003h,0ffh,008h,074h,000h,0e0h,007h	; cdf0  4...........t...
	defb 0ffh,016h,048h,000h,0f0h,007h,0ffh,009h,0a8h,000h,0e0h,003h,0ffh,016h,0d4h,000h	; ce00  ..H.............
	defb 0e0h,003h,0ffh,017h,054h,000h,0c0h,001h,0ffh,02fh,022h,000h,0c0h,000h,077h,02eh	; ce10  ....T..../"...w.
	defb 001h,088h,0c0h,000h,003h,02ch,0e0h,07ch,0c0h,000h,001h,02eh,00ch,002h,0c0h,000h	; ce20  .....,.|........
	defb 001h,02eh,000h,056h,0c0h,000h,003h,02dh,0f6h,0dch,0e0h,000h,01fh,017h,0f6h,020h	; ce30  ...V...-....... 
	defb 0e0h,000h,03fh,013h,0d1h,0c0h,0e0h,000h,0ffh,014h,005h,000h,0e0h,001h,0ffh,017h	; ce40  ..?.............
	defb 0f2h,000h,0e0h,003h,0ffh,017h,0ech,000h,0e0h,007h,0ffh,013h,008h,000h,0f0h,00fh	; ce50  ................
	defb 0ffh,008h,010h,000h,0f0h,00fh,0ffh,008h,010h,000h,0f0h,007h,0ffh,008h,008h,000h	; ce60  ................
	defb 0f0h,007h,0ffh,008h,028h,000h,0e0h,003h,0ffh,010h,024h,000h,0e0h,000h,0ffh,010h	; ce70  ....(.....$.....
	defb 047h,000h,0f0h,000h,07fh,008h,04ch,080h,0e0h,000h,07fh,017h,050h,080h,0e0h,000h	; ce80  G.....L.....P...
	defb 0ffh,010h,0e1h,000h,0e0h,001h,0ffh,010h,026h,000h,0f0h,007h,0ffh,00ch,038h,000h	; ce90  ........&.....8.
	defb 0ffh,0ffh,0f2h,07fh,000h,000h,00dh,080h,0ffh,0ffh,0e0h,03fh,000h,000h,012h,040h	; cea0  ...........?...@
	defb 0ffh,0ffh,0c0h,01fh,000h,000h,02dh,0a0h,0ffh,0ffh,080h,01fh,000h,000h,043h,0a0h	; ceb0  ......-.......C.
	defb 0ffh,0ffh,000h,01fh,000h,000h,0b0h,020h,0ffh,0ffh,080h,01fh,000h,000h,046h,020h	; cec0  ....... ......F 
	defb 0ffh,0ffh,080h,00fh,000h,000h,059h,090h,0ffh,0ffh,080h,01fh,000h,000h,046h,020h	; ced0  ......Y.......F 
	defb 0ffh,0ffh,080h,01fh,000h,000h,05ch,020h,0ffh,0ffh,0c0h,00fh,000h,000h,024h,0d0h	; cee0  ......\ ......$.
	defb 0ffh,0ffh,0c0h,01fh,000h,000h,02bh,020h,0ffh,0ffh,080h,00fh,000h,000h,056h,0d0h	; cef0  ......+ ......V.
	defb 0ffh,0ffh,080h,00fh,000h,000h,055h,0d0h,0ffh,0bfh,000h,007h,000h,040h,090h,0e8h	; cf00  ......U......@..
	defb 0ffh,000h,000h,007h,001h,0bfh,00eh,068h,0feh,000h,000h,007h,001h,000h,060h,0e8h	; cf10  .......h......`.
	defb 0feh,000h,000h,007h,001h,054h,01fh,068h,0feh,000h,000h,007h,001h,0f6h,0dfh,0e8h	; cf20  .....T.h........
	defb 0ffh,0f0h,000h,00fh,000h,008h,0d7h,0d0h,0ffh,0f8h,000h,01fh,000h,007h,000h,020h	; cf30  ............... 
	defb 0ffh,0feh,000h,03fh,000h,001h,01fh,040h,0ffh,0fch,000h,03fh,000h,002h,02fh,040h	; cf40  ...?...@...?../@
	defb 0ffh,0fch,000h,00fh,000h,002h,023h,0b0h,0ffh,0fch,000h,007h,000h,002h,020h,048h	; cf50  ......#....... H
	defb 0ffh,0f8h,000h,007h,000h,004h,020h,008h,0ffh,0f8h,000h,003h,000h,007h,010h,044h	; cf60  ...... ........D
	defb 0ffh,0f0h,000h,003h,000h,00ch,0d0h,044h,0ffh,0e0h,000h,001h,000h,010h,030h,022h	; cf70  .......D......0"
	defb 0ffh,0e0h,010h,021h,000h,011h,028h,052h,0ffh,0ffh,027h,0ffh,000h,000h,0d8h,000h	; cf80  ...!..(R..'.....
	defb 0ffh,0feh,003h,0ffh,000h,001h,024h,000h,0ffh,0fch,001h,0ffh,000h,002h,0dah,000h	; cf90  ......$.........
	defb 0ffh,0f8h,001h,0ffh,000h,004h,03ah,000h,0ffh,0f0h,001h,0ffh,000h,00bh,002h,000h	; cfa0  ......:.........
	defb 0ffh,0f8h,001h,0ffh,000h,004h,062h,000h,0ffh,0f8h,000h,0ffh,000h,005h,099h,000h	; cfb0  ......b.........
	defb 0ffh,0f8h,001h,0ffh,000h,004h,062h,000h,0ffh,0f8h,001h,0ffh,000h,005h,0c2h,000h	; cfc0  ......b.........
	defb 0ffh,0fch,000h,0ffh,000h,002h,04dh,000h,0ffh,0fch,001h,0ffh,000h,002h,0b2h,000h	; cfd0  ......M.........
	defb 0ffh,0f8h,000h,0ffh,000h,005h,06dh,000h,0ffh,0f8h,000h,0ffh,000h,005h,05dh,000h	; cfe0  ......m.......].
	defb 0fbh,0f0h,000h,07fh,004h,009h,00eh,080h,0f0h,000h,000h,07fh,01bh,0f0h,0e6h,080h	; cff0  ................
	defb 0e0h,000h,000h,07fh,010h,006h,00eh,080h,0e0h,000h,000h,07fh,015h,041h,0f6h,080h	; d000  .............A..
	defb 0e0h,000h,000h,07fh,01fh,06dh,0feh,080h,0ffh,000h,000h,0ffh,000h,08dh,07dh,000h	; d010  .....m........}.
	defb 0ffh,080h,001h,0ffh,000h,070h,002h,000h,0ffh,0e0h,003h,0ffh,000h,011h,0f4h,000h	; d020  .....p..........
	defb 0ffh,0c0h,003h,0ffh,000h,022h,0f4h,000h,0ffh,0c0h,000h,0ffh,000h,022h,03bh,000h	; d030  .....".......";.
	defb 0ffh,0c0h,000h,07fh,000h,022h,004h,080h,0ffh,080h,000h,07fh,000h,042h,000h,080h	; d040  .....".......B..
	defb 0ffh,080h,000h,03fh,000h,071h,004h,040h,0ffh,000h,000h,03fh,000h,0cdh,004h,040h	; d050  ...?.q.@...?...@
	defb 0feh,000h,000h,01fh,001h,003h,002h,020h,0feh,001h,002h,01fh,001h,012h,085h,020h	; d060  ....... ....... 
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,0ffh,0ffh,0a7h,000h,000h	; d070  ................
	defb 000h,058h,0ffh,0ffh,0ffh,003h,000h,000h,000h,0a4h,0ffh,0ffh,0feh,003h,000h,000h	; d080  .X..............
	defb 001h,054h,0ffh,0ffh,0f8h,001h,000h,000h,006h,03ah,0ffh,0ffh,0f0h,001h,000h,000h	; d090  .T.......:......
	defb 008h,00ah,0ffh,0ffh,0f8h,001h,000h,000h,004h,000h,0ffh,0ffh,0f8h,001h,000h,000h	; d0a0  ................
	defb 005h,0c2h,0ffh,0ffh,0f8h,001h,000h,000h,004h,072h,0ffh,07fh,080h,001h,000h,080h	; d0b0  .........r......
	defb 07bh,0e2h,0feh,000h,000h,001h,001h,07fh,080h,006h,0feh,000h,000h,001h,000h,000h	; d0c0  {...............
	defb 00dh,082h,0feh,000h,000h,001h,000h,0a0h,0a0h,03ah,0feh,000h,000h,001h,001h,0eeh	; d0d0  .........:......
	defb 0beh,0dch,0ffh,0e0h,000h,001h,000h,016h,0ffh,0fch,0ffh,0e0h,000h,001h,000h,010h	; d0e0  ................
	defb 03fh,0fch,0ffh,0f0h,000h,001h,000h,009h,083h,0e8h,0ffh,0f9h,080h,001h,000h,006h	; d0f0  ?...............
	defb 040h,002h,0ffh,0ffh,0c0h,001h,000h,000h,033h,0f2h,0ffh,0ffh,0e0h,001h,000h,000h	; d100  @.......3.......
	defb 013h,0fah,0ffh,0ffh,0e0h,001h,000h,000h,015h,0f2h,0ffh,0ffh,0f0h,001h,000h,000h	; d110  ................
	defb 009h,0e2h,0ffh,0ffh,0f0h,001h,000h,000h,008h,03ah,0ffh,0ffh,0e0h,001h,000h,000h	; d120  .........:......
	defb 015h,0c2h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,0ffh,0fah,07fh,000h,000h	; d130  ................
	defb 005h,080h,0ffh,0ffh,0f0h,03fh,000h,000h,00ah,040h,0ffh,0ffh,0e0h,03fh,000h,000h	; d140  .....?...@...?..
	defb 015h,040h,0ffh,0ffh,080h,01fh,000h,000h,063h,0a0h,0ffh,0ffh,000h,01fh,000h,000h	; d150  .@......c.......
	defb 080h,0a0h,0ffh,0ffh,080h,01fh,000h,000h,040h,000h,0ffh,0ffh,080h,01fh,000h,000h	; d160  ........@.......
	defb 05ch,020h,0ffh,0ffh,080h,01fh,000h,000h,047h,020h,0f7h,0f8h,000h,01fh,008h,007h	; d170  \ ......G ......
	defb 0beh,020h,0e0h,000h,000h,01fh,017h,0f8h,000h,060h,0e0h,000h,000h,01fh,000h,000h	; d180  . .......`......
	defb 0d8h,020h,0e0h,000h,000h,01fh,00ah,00ah,003h,0a0h,0e0h,000h,000h,01fh,01eh,0ebh	; d190  . ..............
	defb 0edh,0c0h,0feh,000h,000h,01fh,001h,06fh,0ffh,0c0h,0feh,000h,000h,01fh,001h,003h	; d1a0  .......o........
	defb 0ffh,0c0h,0ffh,000h,000h,01fh,000h,098h,03eh,080h,0ffh,098h,000h,01fh,000h,064h	; d1b0  ........>......d
	defb 000h,020h,0ffh,0fch,000h,01fh,000h,003h,03fh,020h,0ffh,0feh,000h,01fh,000h,001h	; d1c0  . ......? ......
	defb 03fh,0a0h,0ffh,0feh,000h,01fh,000h,001h,05fh,020h,0ffh,0ffh,000h,01fh,000h,000h	; d1d0  ?......._ ......
	defb 09eh,020h,0ffh,0ffh,000h,01fh,000h,000h,083h,0a0h,0ffh,0feh,000h,01fh,000h,001h	; d1e0  . ..............
	defb 05ch,020h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,0ffh,0feh,09fh,000h,000h	; d1f0  \ ..............
	defb 001h,060h,0ffh,0ffh,0fch,00fh,000h,000h,002h,090h,0ffh,0ffh,0f8h,007h,000h,000h	; d200  .`..............
	defb 005h,068h,0ffh,0ffh,0f8h,003h,000h,000h,005h,084h,0ffh,0ffh,0f0h,001h,000h,000h	; d210  .h..............
	defb 008h,002h,0ffh,0ffh,0e0h,003h,000h,000h,010h,004h,0ffh,0ffh,0f0h,003h,000h,000h	; d220  ................
	defb 00bh,084h,0ffh,0ffh,0f0h,003h,000h,000h,009h,024h,0ffh,0ffh,0f0h,003h,000h,000h	; d230  .........$......
	defb 00bh,0c4h,0ffh,0ffh,0f8h,003h,000h,000h,005h,004h,0ffh,0ffh,0f0h,003h,000h,000h	; d240  ................
	defb 00ch,00ch,0ffh,0ffh,0e0h,003h,000h,000h,011h,094h,0ffh,0ffh,0c0h,001h,000h,000h	; d250  ................
	defb 02ch,07ah,0ffh,0ffh,080h,001h,000h,000h,041h,0fah,0ffh,0feh,000h,001h,000h,001h	; d260  ,z......A.......
	defb 087h,0eah,0ffh,0f8h,000h,003h,000h,006h,01bh,0f4h,0ffh,0b0h,000h,003h,000h,048h	; d270  ...............H
	defb 07fh,084h,0ffh,000h,000h,003h,000h,0b0h,0bch,064h,0ffh,000h,000h,003h,000h,089h	; d280  .........d......
	defb 0d0h,0d4h,0ffh,000h,000h,003h,000h,02eh,041h,0f4h,0ffh,00eh,000h,003h,000h,031h	; d290  ........A......1
	defb 017h,0f4h,0ffh,03fh,000h,003h,000h,0c0h,0b0h,064h,0ffh,0ffh,080h,003h,000h,000h	; d2a0  ...?.....d......
	defb 06bh,084h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,0ffh,0e9h,0ffh,000h,000h	; d2b0  k...............
	defb 016h,000h,0ffh,0ffh,0c0h,0ffh,000h,000h,029h,000h,0ffh,0ffh,080h,07fh,000h,000h	; d2c0  ........).......
	defb 056h,080h,0ffh,0ffh,080h,03fh,000h,000h,058h,040h,0ffh,0ffh,000h,01fh,000h,000h	; d2d0  V....?..X@......
	defb 080h,020h,0ffh,0feh,000h,03fh,000h,001h,000h,040h,0ffh,0ffh,000h,03fh,000h,000h	; d2e0  . ...?...@...?..
	defb 0b8h,040h,0ffh,0ffh,000h,03fh,000h,000h,092h,040h,0ffh,0ffh,000h,03fh,000h,000h	; d2f0  .@...?...@...?..
	defb 0bch,040h,0ffh,0ffh,080h,03fh,000h,000h,050h,040h,0ffh,0ffh,000h,03fh,000h,000h	; d300  .@...?..P@...?..
	defb 0c0h,0c0h,0ffh,0feh,000h,03fh,000h,001h,019h,040h,0ffh,0fch,000h,01fh,000h,002h	; d310  .....?...@......
	defb 0c7h,0a0h,0ffh,0f8h,000h,01fh,000h,004h,01fh,0a0h,0ffh,0e0h,000h,01fh,000h,018h	; d320  ................
	defb 07eh,0a0h,0ffh,080h,000h,03fh,000h,061h,0bfh,040h,0fbh,000h,000h,03fh,004h,087h	; d330  ~....?.a.@...?..
	defb 0f8h,040h,0f0h,000h,000h,03fh,00bh,00bh,0c6h,040h,0f0h,000h,000h,03fh,008h,09dh	; d340  .@...?...@...?..
	defb 00dh,040h,0f0h,000h,000h,03fh,002h,0e4h,01fh,040h,0f0h,0e0h,000h,03fh,003h,011h	; d350  .@...?...@...?..
	defb 07fh,040h,0f3h,0f0h,000h,03fh,00ch,00bh,006h,040h,0ffh,0f8h,000h,03fh,000h,006h	; d360  .@...?...@...?..
	defb 0b8h,040h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0f8h,07fh,000h,007h,080h,0ffh,0f0h	; d370  .@..............
	defb 03fh,000h,008h,040h,0ffh,0e0h,01fh,000h,015h,0a0h,0ffh,0c0h,00fh,000h,027h,090h	; d380  ?..@..........'.
	defb 0ffh,080h,007h,000h,053h,028h,0ffh,080h,007h,000h,050h,028h,0ffh,080h,00fh,000h	; d390  ....S(....P(....
	defb 058h,050h,0ffh,000h,007h,000h,08fh,0c8h,0ffh,000h,003h,000h,0b7h,0a4h,0feh,000h	; d3a0  XP..............
	defb 001h,001h,011h,05ah,0feh,000h,001h,001h,069h,03ch,0feh,000h,001h,000h,0f1h,03ch	; d3b0  ...Z....i<.....<
	defb 0feh,000h,001h,000h,0f0h,03ch,0feh,000h,001h,001h,031h,012h,0feh,000h,001h,001h	; d3c0  .....<....1.....
	defb 078h,03ah,0feh,000h,001h,001h,070h,0fah,0feh,000h,001h,001h,0b8h,06ah,0feh,000h	; d3d0  x:....p......j..
	defb 003h,001h,0bch,0b4h,0feh,000h,003h,001h,09ch,004h,0feh,000h,003h,001h,05ch,0e4h	; d3e0  ..............\.
	defb 0feh,000h,003h,001h,048h,034h,0feh,000h,003h,001h,044h,034h,0feh,000h,003h,001h	; d3f0  ....H4....D4....
	defb 044h,0d4h,0ffh,0f8h,07fh,000h,005h,088h,0ffh,0f8h,07fh,000h,006h,080h,0ffh,0f8h	; d400  D...............
	defb 07fh,000h,005h,080h,0ffh,0f8h,07fh,000h,006h,080h,0ffh,0f8h,07fh,000h,004h,080h	; d410  ................
	defb 0ffh,0fch,0ffh,000h,003h,000h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh,000h	; d420  ................
	defb 000h,000h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,087h,0ffh,000h,078h,000h,0ffh,003h	; d430  ............x...
	defb 0ffh,000h,084h,000h,0feh,001h,0ffh,001h,05ah,000h,0fch,000h,0ffh,002h,079h,000h	; d440  ........Z.....y.
	defb 0f8h,000h,07fh,005h,032h,080h,0f8h,000h,07fh,005h,002h,080h,0f8h,000h,0ffh,005h	; d450  ....2...........
	defb 085h,000h,0f0h,000h,07fh,008h,0fch,080h,0f0h,000h,03fh,00bh,07ah,040h,0e0h,000h	; d460  ..........?.z@..
	defb 01fh,011h,015h,0a0h,0e0h,000h,01fh,016h,093h,0c0h,0e0h,000h,01fh,00fh,013h,0c0h	; d470  ................
	defb 0e0h,000h,01fh,00fh,003h,0c0h,0e0h,000h,01fh,013h,011h,020h,0e0h,000h,01fh,017h	; d480  ........... ....
	defb 083h,0a0h,0e0h,000h,01fh,017h,00fh,0a0h,0e0h,000h,01fh,01bh,086h,0a0h,0e0h,000h	; d490  ................
	defb 03fh,01bh,0cbh,040h,0e0h,000h,03fh,019h,0c0h,040h,0e0h,000h,03fh,015h,0ceh,040h	; d4a0  ?..@..?..@..?..@
	defb 0e0h,000h,03fh,014h,083h,040h,0e0h,000h,03fh,014h,043h,040h,0e0h,000h,03fh,014h	; d4b0  ..?..@..?.C@..?.
	defb 04dh,040h,0ffh,087h,0ffh,000h,058h,080h,0ffh,087h,0ffh,000h,068h,000h,0ffh,087h	; d4c0  M@....X.....h...
	defb 0ffh,000h,058h,000h,0ffh,087h,0ffh,000h,068h,000h,0ffh,087h,0ffh,000h,048h,000h	; d4d0  ..X.....h.....H.
	defb 0ffh,0cfh,0ffh,000h,030h,000h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh,000h	; d4e0  ....0...........
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,0f2h,0ffh,0ffh,000h,00dh	; d4f0  ................
	defb 000h,000h,0ffh,0e0h,07fh,0ffh,000h,012h,080h,000h,0ffh,0c0h,03fh,0ffh,000h,02dh	; d500  ............?..-
	defb 040h,000h,0ffh,080h,03fh,0ffh,000h,043h,040h,000h,0ffh,000h,01fh,0ffh,000h,080h	; d510  @...?..C@.......
	defb 020h,000h,0ffh,080h,00fh,0ffh,000h,040h,010h,000h,0ffh,080h,01fh,0ffh,000h,043h	; d520   ......@.......C
	defb 0a0h,000h,0ffh,080h,01fh,0ffh,000h,049h,020h,000h,0ffh,080h,01fh,0ffh,000h,047h	; d530  .......I ......G
	defb 0a0h,000h,0ffh,080h,03fh,0ffh,000h,041h,040h,000h,0ffh,080h,01fh,0ffh,000h,060h	; d540  ....?..A@......`
	defb 060h,000h,0ffh,080h,00fh,0ffh,000h,053h,010h,000h,0ffh,000h,007h,0ffh,000h,0bch	; d550  `......S........
	defb 068h,000h,0ffh,000h,003h,0ffh,000h,0bfh,004h,000h,0ffh,000h,000h,0ffh,000h,0afh	; d560  h...............
	defb 0c3h,000h,0ffh,080h,000h,03fh,000h,05fh,0b0h,0c0h,0ffh,080h,000h,01bh,000h,043h	; d570  .....?._.......C
	defb 0fch,024h,0ffh,080h,000h,001h,000h,04ch,07ah,01ah,0ffh,080h,000h,001h,000h,056h	; d580  .$.....Lz......V
	defb 017h,022h,0ffh,080h,000h,001h,000h,05fh,004h,0e8h,0ffh,080h,000h,0e1h,000h,05fh	; d590  ."....._......._
	defb 0d1h,018h,0ffh,080h,001h,0f9h,000h,04ch,01ah,006h,0ffh,080h,003h,0ffh,000h,043h	; d5a0  .......L.......C
	defb 0ach,000h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,02fh,0ffh,0ffh,000h,0d0h	; d5b0  .........../....
	defb 000h,000h,0feh,007h,0ffh,0ffh,001h,028h,000h,000h,0fch,003h,0ffh,0ffh,002h,0d4h	; d5c0  .......(........
	defb 000h,000h,0f8h,003h,0ffh,0ffh,004h,034h,000h,000h,0f0h,001h,0ffh,0ffh,008h,002h	; d5d0  .......4........
	defb 000h,000h,0f8h,000h,0ffh,0ffh,004h,001h,000h,000h,0f8h,001h,0ffh,0ffh,004h,03ah	; d5e0  ...............:
	defb 000h,000h,0f8h,001h,0ffh,0ffh,004h,092h,000h,000h,0f8h,001h,0ffh,0ffh,004h,07ah	; d5f0  ...............z
	defb 000h,000h,0f8h,003h,0ffh,0ffh,004h,014h,000h,000h,0f8h,001h,0ffh,0ffh,006h,006h	; d600  ................
	defb 000h,000h,0f8h,000h,0ffh,0ffh,005h,031h,000h,000h,0f0h,000h,07fh,0ffh,00bh,0c6h	; d610  .......1........
	defb 080h,000h,0f0h,000h,03fh,0ffh,00bh,0f0h,040h,000h,0f0h,000h,00fh,0ffh,00ah,0fch	; d620  ....?...@.......
	defb 030h,000h,0f8h,000h,003h,0ffh,005h,0fbh,00ch,000h,0f8h,000h,001h,0bfh,004h,03fh	; d630  0..............?
	defb 0c2h,040h,0f8h,000h,000h,01fh,004h,0c7h,0a1h,0a0h,0f8h,000h,000h,01fh,005h,061h	; d640  .@.............a
	defb 072h,020h,0f8h,000h,000h,01fh,005h,0f0h,04eh,080h,0f8h,000h,00eh,01fh,005h,0fdh	; d650  r ......N.......
	defb 011h,080h,0f8h,000h,01fh,09fh,004h,0c1h,0a0h,060h,0f8h,000h,03fh,0ffh,004h,03ah	; d660  .........`..?..:
	defb 0c0h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0ffh,097h,0ffh,0ffh,000h,068h	; d670  ...............h
	defb 000h,000h,0ffh,003h,0ffh,0ffh,000h,094h,000h,000h,0ffh,001h,0ffh,0ffh,000h,0aah	; d680  ................
	defb 000h,000h,0feh,000h,07fh,0ffh,001h,071h,080h,000h,0feh,000h,03fh,0ffh,001h,040h	; d690  .......q....?..@
	defb 040h,000h,0feh,000h,07fh,0ffh,000h,000h,080h,000h,0feh,000h,07fh,0ffh,001h,00eh	; d6a0  @...............
	defb 080h,000h,0feh,000h,07fh,0ffh,001h,038h,080h,000h,0feh,000h,007h,0fbh,001h,01fh	; d6b0  .......8........
	defb 078h,004h,0feh,000h,000h,001h,001h,080h,007h,0fah,0feh,000h,000h,001h,001h,006h	; d6c0  x...............
	defb 0c0h,000h,0feh,000h,000h,001h,001h,070h,014h,014h,0feh,000h,000h,001h,000h,0edh	; d6d0  .......p........
	defb 0f5h,0deh,0feh,000h,000h,01fh,000h,0ffh,0fdh,0a0h,0feh,000h,000h,01fh,000h,0ffh	; d6e0  ................
	defb 0f0h,020h,0feh,000h,000h,03fh,000h,05fh,006h,040h,0feh,000h,006h,07fh,001h,000h	; d6f0  . ...?._.@......
	defb 009h,080h,0feh,000h,00fh,0ffh,001h,03fh,030h,000h,0feh,000h,01fh,0ffh,001h,07fh	; d700  .......?0.......
	defb 020h,000h,0feh,000h,01fh,0ffh,001h,03eh,0a0h,000h,0feh,000h,03fh,0ffh,001h,01eh	; d710   ......>....?...
	defb 040h,000h,0feh,000h,03fh,0ffh,001h,070h,040h,000h,0feh,000h,01fh,0ffh,001h,00eh	; d720  @...?..p@.......
	defb 0a0h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0f9h,07fh,0ffh,0ffh,006h,080h	; d730  ................
	defb 000h,000h,0f0h,03fh,0ffh,0ffh,009h,040h,000h,000h,0f0h,01fh,0ffh,0ffh,00ah,0a0h	; d740  ...?...@........
	defb 000h,000h,0e0h,007h,0ffh,0ffh,017h,018h,000h,000h,0e0h,003h,0ffh,0ffh,014h,004h	; d750  ................
	defb 000h,000h,0e0h,007h,0ffh,0ffh,000h,008h,000h,000h,0e0h,007h,0ffh,0ffh,010h,0e8h	; d760  ................
	defb 000h,000h,0e0h,007h,0ffh,0ffh,013h,088h,000h,000h,0e0h,000h,07fh,0bfh,011h,0f7h	; d770  ................
	defb 080h,040h,0e0h,000h,000h,01fh,018h,000h,07fh,0a0h,0e0h,000h,000h,01fh,010h,06ch	; d780  .@.............l
	defb 000h,000h,0e0h,000h,000h,01fh,017h,001h,041h,040h,0e0h,000h,000h,01fh,00eh,0dfh	; d790  ........A@......
	defb 05dh,0e0h,0e0h,000h,001h,0ffh,00fh,0ffh,0dah,000h,0e0h,000h,001h,0ffh,00fh,0ffh	; d7a0  ]...............
	defb 002h,000h,0e0h,000h,003h,0ffh,005h,0f0h,064h,000h,0e0h,000h,067h,0ffh,010h,000h	; d7b0  ........d...g...
	defb 098h,000h,0e0h,000h,0ffh,0ffh,013h,0f3h,000h,000h,0e0h,001h,0ffh,0ffh,017h,0f2h	; d7c0  ................
	defb 000h,000h,0e0h,001h,0ffh,0ffh,013h,0eah,000h,000h,0e0h,003h,0ffh,0ffh,011h,0e4h	; d7d0  ................
	defb 000h,000h,0e0h,003h,0ffh,0ffh,017h,004h,000h,000h,0e0h,001h,0ffh,0ffh,010h,0eah	; d7e0  ................
	defb 000h,000h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0f1h,0ffh,000h,00eh,000h,0ffh,0e0h	; d7f0  ................
	defb 0ffh,000h,011h,000h,0fch,000h,003h,003h,0eeh,0fch,0f8h,000h,001h,004h,000h,002h	; d800  ................
	defb 0f8h,000h,001h,006h,0b7h,0d2h,0f8h,000h,001h,004h,000h,002h,0f8h,000h,001h,007h	; d810  ................
	defb 0ffh,0feh,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,01fh,0ffh,000h,0e0h,000h,0feh,00fh	; d820  ................
	defb 0ffh,001h,010h,000h,0c0h,000h,03fh,03eh,0efh,0c0h,080h,000h,01fh,040h,000h,020h	; d830  ......?>.....@. 
	defb 080h,000h,01fh,06bh,07dh,020h,080h,000h,01fh,040h,000h,020h,080h,000h,01fh,07fh	; d840  ...k} ...@. ....
	defb 0ffh,0e0h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0ffh	; d850  ................
	defb 0ffh,000h,000h,000h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0fbh,0bfh,000h,044h,060h	; d860  ..............D`
	defb 0ffh,0d1h,01fh,000h,0aah,0a0h,0ebh,0d0h,0bbh,015h,02bh,044h,0e1h,080h,015h,02bh	; d870  ..........+D...+
	defb 074h,0aah,0e0h,000h,02bh,02bh,0c4h,0b4h,0e0h,000h,01bh,059h,04bh,034h,0e0h,000h	; d880  t...++.....YK4..
	defb 00fh,048h,0b3h,018h,0e0h,000h,007h,028h,0b2h,01ch,0e0h,000h,003h,03dh,01ch,014h	; d890  .H.....(.....=..
	defb 0e0h,000h,003h,02dh,049h,024h,0e0h,000h,001h,01eh,06bh,062h,0e0h,000h,001h,013h	; d8a0  ...-I$....kb....
	defb 06bh,096h,0e0h,000h,000h,011h,075h,0b5h,0e0h,000h,000h,010h,0bbh,0e1h,0f0h,000h	; d8b0  k.....u.........
	defb 000h,00ah,02eh,0cdh,0f0h,000h,001h,00bh,055h,04ah,0f0h,000h,001h,009h,0dbh,05ah	; d8c0  ........UJ.....Z
	defb 0f8h,000h,001h,005h,0beh,0cah,0f8h,000h,003h,004h,0beh,084h,0fch,000h,007h,002h	; d8d0  ................
	defb 01eh,0b8h,0ffh,0ffh,0ffh,000h,000h,000h,0ffh,0ffh,07fh,000h,000h,080h,0fbh,0ffh	; d8e0  ................
	defb 0ffh,004h,001h,040h,0f1h,0dfh,0ffh,00ah,020h,080h,031h,08fh,0ffh,04ah,050h,000h	; d8f0  ...@.... .1..JP.
	defb 000h,08bh,0bfh,0b5h,054h,040h,000h,001h,05fh,0b5h,0aah,0a0h,000h,000h,0bfh,09bh	; d900  ....T@.._.......
	defb 025h,040h,000h,000h,0efh,08eh,025h,010h,000h,000h,0b7h,092h,059h,0e8h,080h,000h	; d910  %@....%.....Y...
	defb 017h,05dh,098h,0a8h,080h,000h,00fh,04dh,090h,0b0h,080h,000h,01fh,049h,0f0h,020h	; d920  .].....M.....I. 
	defb 000h,000h,007h,0a3h,03ah,0d8h,000h,000h,003h,0b3h,05bh,054h,000h,000h,003h,09ah	; d930  ....:.....[T....
	defb 0ebh,0b4h,000h,000h,003h,0b9h,0f7h,084h,000h,000h,003h,091h,0ffh,094h,080h,000h	; d940  ................
	defb 007h,048h,077h,068h,080h,000h,007h,04ch,0abh,048h,0c0h,000h,00fh,026h,0dbh,050h	; d950  .Hwh...L.H...&.P
	defb 0c0h,000h,00fh,016h,0f6h,050h,0e0h,000h,01fh,015h,0f7h,020h,0f0h,000h,03fh,010h	; d960  .....P..... ..?.
	defb 0eeh,0c0h,0ffh,0dfh,0ffh,0ffh,000h,020h,000h,000h,0ffh,08fh,0ffh,0ffh,000h,050h	; d970  ....... .......P
	defb 000h,000h,0ffh,08fh,0fbh,0ffh,000h,050h,004h,000h,0ffh,007h,0f1h,0ffh,000h,088h	; d980  .......P........
	defb 00ah,000h,0ffh,006h,0d1h,0ffh,000h,089h,02ah,000h,0fdh,000h,00bh,0bfh,002h,0a6h	; d990  ........*.......
	defb 0d4h,040h,0f8h,000h,001h,01fh,005h,062h,0aah,0a0h,0f8h,000h,001h,01fh,005h,069h	; d9a0  .@.....b.......i
	defb 02ah,0a0h,0f8h,000h,000h,01fh,005h,02dh,009h,020h,0f0h,000h,000h,01fh,00ah,0f8h	; d9b0  *......-. ......
	defb 0edh,020h,0f0h,000h,000h,01fh,00bh,034h,0edh,020h,0f0h,000h,000h,00fh,008h,035h	; d9c0  . .....4. .....5
	defb 0dch,090h,0f0h,000h,000h,00fh,00ah,023h,049h,0d0h,0f0h,000h,000h,00fh,00ah,08ah	; d9d0  .......#I.......
	defb 055h,0d0h,0f8h,000h,000h,00fh,004h,0cch,0b6h,0d0h,0f8h,000h,000h,01fh,004h,02eh	; d9e0  U...............
	defb 0b2h,020h,0fch,000h,000h,01fh,002h,02fh,07bh,020h,0fch,000h,000h,01fh,002h,05fh	; d9f0  . ...../{ ....._
	defb 0f7h,020h,0feh,000h,000h,03fh,001h,07dh,0f7h,040h,0feh,000h,000h,07fh,001h,07ch	; da00  . ...?.}.@.....|
	defb 0fah,080h,0fch,000h,000h,07fh,002h,0bdh,03ah,080h,0fch,000h,000h,07fh,002h,0b9h	; da10  ........:.......
	defb 0d8h,080h,0fch,000h,000h,07fh,002h,053h,0d0h,080h,0feh,000h,000h,03fh,001h,003h	; da20  .......S.....?..
	defb 0b7h,040h,0f7h,0ffh,0efh,0ffh,008h,000h,010h,000h,0e3h,06fh,0c7h,0ffh,014h,092h	; da30  .@.........o....
	defb 028h,000h,0f6h,03fh,0c7h,0ffh,009h,06dh,028h,000h,0fah,03bh,0abh,0ffh,001h,055h	; da40  (..?...m(..;...U
	defb 054h,000h,0f9h,07ah,02bh,0ffh,002h,0d5h,0d4h,000h,0f0h,080h,017h,0ffh,002h,069h	; da50  T..z+..........i
	defb 068h,000h,0e0h,000h,00bh,0ffh,00ch,09ah,0b4h,000h,0e0h,000h,005h,0ffh,01ch,086h	; da60  h...............
	defb 09ah,000h,0e0h,000h,007h,0ffh,015h,0b6h,02bh,000h,0e0h,000h,003h,07fh,011h,0e3h	; da70  ........+.......
	defb 066h,080h,0c0h,000h,003h,07fh,02bh,0d3h,066h,080h,0c0h,000h,003h,07fh,027h,0b7h	; da80  f.....+.f.....'.
	defb 034h,080h,0c0h,000h,001h,07fh,023h,08fh,052h,080h,0e0h,000h,001h,07fh,012h,02eh	; da90  4.....#.R.......
	defb 0d2h,080h,0e0h,000h,000h,0bfh,011h,056h,0e3h,040h,0e0h,000h,000h,07fh,010h,055h	; daa0  .......V.@.....U
	defb 0e8h,080h,0f0h,000h,000h,07fh,00ah,0a9h,0d8h,080h,0f0h,000h,000h,07fh,00ah,03fh	; dab0  ...............?
	defb 0d0h,080h,0e0h,000h,000h,0ffh,017h,03fh,065h,000h,0e0h,000h,000h,0ffh,017h,0bah	; dac0  .......?e.......
	defb 065h,000h,0f0h,000h,001h,0ffh,00bh,075h,06ah,000h,0f0h,000h,001h,0ffh,00ah,0e7h	; dad0  e......uj.......
	defb 062h,000h,0f0h,000h,003h,0ffh,009h,04fh,044h,000h,0f8h,000h,001h,0ffh,004h,00eh	; dae0  b......OD.......
	defb 0dah,000h,0ffh,000h,0ffh,000h,0ffh,000h,0c3h,000h,0c3h,018h,0c3h,018h,0c3h,000h	; daf0  ................
	defb 0ffh,000h,000h,043h,0ffh,0bch,000h,001h,080h,0e6h,000h,000h,0afh,033h,000h,000h	; db00  ...C.........3..
	defb 080h,0c5h,000h,000h,080h,003h,000h,000h,0bch,029h,000h,001h,0a4h,0f6h,000h,063h	; db10  .........).....c
	defb 0ffh,09ch,0ffh,0ffh,0fch,000h,000h,000h,003h,0ffh,0ffh,0ffh,0f0h,000h,000h,000h	; db20  ................
	defb 00ch,000h,0ffh,0ffh,0e0h,000h,000h,000h,010h,000h,0ffh,0ffh,0c0h,000h,000h,000h	; db30  ................
	defb 028h,03fh,0ffh,0dfh,080h,000h,000h,020h,050h,07bh,0ffh,08fh,080h,000h,000h,050h	; db40  (?..... P{.....P
	defb 050h,05dh,0fdh,006h,000h,000h,002h,089h,080h,0cfh,0f8h,000h,000h,000h,005h,00eh	; db50  P]..............
	defb 040h,0e6h,0f0h,000h,000h,000h,00ah,018h,030h,0f3h,0e0h,000h,000h,000h,014h,020h	; db60  @.......0...... 
	defb 000h,0f9h,0f0h,000h,000h,000h,008h,040h,000h,07fh,0e0h,000h,000h,000h,010h,080h	; db70  .......@........
	defb 002h,000h,0c0h,000h,000h,000h,021h,03ch,002h,000h,080h,000h,000h,000h,042h,0c3h	; db80  ......!<......B.
	defb 000h,000h,080h,000h,000h,000h,045h,000h,080h,000h,0c0h,000h,000h,000h,02ah,000h	; db90  ......E.......*.
	defb 042h,000h,0e0h,000h,000h,000h,014h,038h,042h,000h,0e0h,000h,000h,000h,014h,0c6h	; dba0  B......8B.......
	defb 020h,000h,0c0h,000h,000h,000h,029h,001h,022h,000h,0c0h,000h,000h,000h,029h,039h	; dbb0   .....).".....)9
	defb 022h,000h,0c0h,000h,000h,000h,02ah,044h,091h,000h,080h,000h,000h,000h,052h,0bah	; dbc0  ".....*D......R.
	defb 091h,000h,080h,000h,000h,000h,054h,0bah,048h,080h,0c0h,000h,000h,000h,028h,0bah	; dbd0  ......T.H.....(.
	defb 044h,060h,0e8h,000h,000h,000h,016h,044h,060h,01fh,0fch,000h,060h,000h,002h,038h	; dbe0  D`.....D`...`..8
	defb 09ch,000h,0feh,000h,0fch,000h,001h,001h,003h,0ffh,0ffh,001h,0ffh,0ffh,000h,082h	; dbf0  ................
	defb 000h,000h,03fh,0ffh,0ffh,0ffh,0c0h,000h,000h,000h,00fh,0ffh,0ffh,0ffh,030h,000h	; dc00  ..?...........0.
	defb 000h,000h,007h,0ffh,0ffh,0ffh,008h,000h,000h,000h,003h,0ffh,0ffh,0ffh,0c4h,000h	; dc10  ................
	defb 000h,000h,003h,0ffh,0ffh,0ffh,0e4h,000h,000h,000h,001h,0ffh,0ffh,0ffh,062h,000h	; dc20  ..............b.
	defb 000h,000h,001h,0ffh,0fbh,0ffh,0b2h,000h,004h,000h,000h,000h,001h,0ffh,0f1h,0ffh	; dc30  ................
	defb 0fah,000h,000h,000h,000h,0ffh,0f0h,000h,001h,000h,000h,000h,000h,07fh,0e4h,0feh	; dc40  ................
	defb 032h,080h,000h,000h,000h,03fh,002h,000h,001h,040h,000h,000h,000h,03fh,002h,000h	; dc50  2....?...@...?..
	defb 039h,040h,000h,000h,000h,03fh,05ah,000h,04dh,040h,000h,000h,000h,01fh,002h,002h	; dc60  9@...?Z.M@......
	defb 08ch,0a0h,000h,000h,000h,01fh,002h,00ch,04ch,0a0h,000h,000h,000h,01fh,002h,010h	; dc70  ........L.......
	defb 038h,0a0h,000h,000h,000h,00fh,004h,021h,0c1h,050h,000h,000h,000h,00fh,004h,046h	; dc80  8......!.P.....F
	defb 033h,050h,000h,000h,000h,00fh,004h,048h,009h,050h,000h,000h,000h,007h,008h,091h	; dc90  3P.....H.P......
	defb 0c4h,048h,000h,000h,000h,003h,009h,002h,023h,014h,000h,000h,000h,001h,016h,025h	; dca0  .H......#......%
	defb 0d0h,01ah,000h,000h,000h,001h,02ch,065h,0d2h,03ah,000h,000h,000h,001h,0c7h,085h	; dcb0  ......,e.:......
	defb 0d2h,0fah,000h,000h,000h,003h,000h,002h,022h,0f4h,000h,000h,002h,007h,000h,011h	; dcc0  ........".......
	defb 0c5h,008h,000h,010h,007h,00fh,0ffh,0e8h,008h,0f0h,0ffh,0f8h,00fh,0ffh,000h,004h	; dcd0  ................
	defb 010h,000h	; dce0

; ----------------------------------------------------------------------
; DATOS relleno_DCE2: Restos de la memoria al grabar la cinta
;   0xdce2..0xdea8  (454 bytes)
DATA_relleno_DCE2:
	defb 000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,010h,000h,000h,000h,000h,000h	; dce2  ................
	defb 000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh	; dcf2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dd02  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dd12  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dd22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,005h,005h	; dd32  ................
	defb 004h,004h,005h,004h,004h,004h,004h,004h,004h,004h,005h,005h,004h,004h,005h,004h	; dd42  ................
	defb 004h,004h,015h,005h,004h,004h,005h,005h,004h,004h,004h,014h,004h,004h,005h,005h	; dd52  ................
	defb 004h,004h,005h,005h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; dd62  ................
	defb 004h,004h,005h,005h,004h,004h,004h,004h,004h,004h,004h,004h,000h,000h,001h,0ffh	; dd72  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dd82  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dd92  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0efh,0ffh	; dda2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h	; ddb2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h	; ddc2  ................
	defb 000h,000h,001h,001h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,001h,000h	; ddd2  ................
	defb 000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dde2  ................
	defb 000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,0ffh	; ddf2  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; de02  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; de12  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; de22  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h	; de32  ................
	defb 000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; de42  ................
	defb 000h,000h,001h,001h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,001h,000h	; de52  ................
	defb 000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; de62  ................
	defb 000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh	; de72  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; de82  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; de92  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dea2

; ----------------------------------------------------------------------
; DATOS piezas_del_decorado: 52, de 32 por 32 puntos
;   0xdea8..0xf8a8  (6656 bytes)
DATA_piezas_del_decorado:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dea8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; deb8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dec8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ded8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; dee8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; def8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; df08  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; df18  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; df28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; df38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; df48  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,03eh,0cfh,0e6h,0f6h,040h,0c0h,004h,002h	; df58  ........>...@...
	defb 054h,0dbh,066h,092h,054h,0dah,046h,022h,054h,09ah,066h,092h,056h,099h,062h,0b2h	; df68  T.f.T.F"T.f.V.b.
	defb 046h,0dbh,022h,000h,054h,0dbh,046h,022h,054h,0dbh,046h,032h,052h,0c9h,026h,090h	; df78  F.".T.F"T.F2R.&.
	defb 056h,0dbh,046h,0a2h,054h,043h,046h,032h,054h,09ah,046h,082h,044h,0dbh,022h,092h	; df88  V.F.TCF2T.F.D.".
	defb 054h,0d3h,066h,022h,040h,0c0h,006h,002h,07ah,0dfh,056h,0ceh,000h,000h,000h,000h	; df98  T.f"@...z.V.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dfa8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; dfb8  ................
	defb 07dh,0ffh,0ffh,0fch,040h,000h,000h,002h,04bh,0b6h,0d3h,03ah,053h,094h,05ah,072h	; dfc8  }...@...K..:S.Zr
	defb 05dh,0b6h,099h,0eah,04eh,017h,053h,08ah,043h,066h,0ceh,062h,051h,078h,09ch,06ah	; dfd8  ]...N.S.Cf.bQx.j
	defb 018h,0deh,079h,048h,05ah,0d7h,082h,06ah,059h,0b5h,0e3h,06ah,049h,0efh,06bh,048h	; dfe8  ..yHZ..jY..jI.kH
	defb 042h,075h,0d9h,06ah,05bh,01eh,0c3h,02ah,05ah,067h,0bbh,062h,048h,0e1h,09ch,06ah	; dff8  Bu.j[..*Zg.bH..j
	defb 053h,0d6h,047h,06ah,045h,032h,0d3h,08ah,05eh,0b2h,0c8h,0eah,059h,0a6h,052h,072h	; e008  S.GjE2..^...Y.Rr
	defb 043h,0b6h,0dbh,01ah,040h,000h,000h,002h,03ch,0e3h,0ffh,0feh,003h,000h,000h,000h	; e018  C...@...<.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; e028  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; e038  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; e048  ................
	defb 000h,000h,000h,000h,04ch,0cch,0cch,04ch,0c4h,04ch,044h,0c4h,04ch,0c4h,0cch,04ch	; e058  ....L..L.LD.L..L
	defb 0c4h,0cch,04ch,0c4h,04ch,04ch,0c4h,04ch,0c4h,0c4h,044h,0c4h,0c4h,04ch,0cch,04ch	; e068  ..L.LL.L..D..L.L
	defb 04ch,0c4h,044h,0cch,0cch,04ch,0cch,04ch,0c4h,0c4h,0c4h,0c4h,000h,000h,000h,000h	; e078  L.D..L.L........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,0bah,0aah,0bah,08ah,0fdh,0d7h,075h,0f5h	; e088  ..............u.
	defb 0dfh,0ffh,0ffh,0ffh,0adh,0d7h,0f5h,07bh,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; e098  .......{........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,078h,000h,000h,000h,07ch,000h,000h	; e0a8  .........x...|..
	defb 000h,07ch,000h,03ch,000h,0feh,000h,03eh,0f0h,0feh,0f0h,03eh,0f8h,07eh,0e4h,07eh	; e0b8  .|.<...>...>.~.~
	defb 0fch,0feh,0eeh,07eh,0fch,0feh,0feh,07ch,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; e0c8  ...~...|........
	defb 0fch,0feh,0feh,0feh,0fch,0feh,0fch,0feh,0f8h,0feh,0fch,07eh,0fch,0feh,0feh,07eh	; e0d8  ...........~...~
	defb 0feh,0feh,0fch,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,07eh,0feh,0feh	; e0e8  .............~..
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0fch,0feh,0fch,0feh,0fch,0feh,0fch,0feh,0fch	; e0f8  ................
	defb 0feh,0fch,0feh,0feh,0feh,0feh,0feh,0feh,07eh,0feh,0feh,0feh,07eh,0feh,07eh,0feh	; e108  ........~...~.~.
	defb 0feh,0feh,07eh,0feh,0fch,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0fch,0feh,0feh	; e118  ..~.............
	defb 0feh,07eh,07ch,0fch,0feh,07eh,0feh,07eh,0feh,07eh,0feh,0beh,0feh,0feh,07eh,0feh	; e128  .~|..~.~.~....~.
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0f8h,0feh,0feh,0feh,0f8h,0feh,0feh	; e138  ................
	defb 0fch,0fch,0feh,0feh,0fch,0feh,0feh,0fch,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; e148  ................
	defb 07eh,0feh,0feh,0feh,07eh,0feh,0fch,0feh,0feh,0feh,0feh,0feh,0feh,0fch,0feh,07eh	; e158  ~...~..........~
	defb 0feh,0fch,0feh,07eh,0feh,0feh,0feh,0feh,0ffh,0feh,0feh,0feh,0feh,0feh,0feh,07eh	; e168  ...~...........~
	defb 0feh,0feh,0feh,07eh,0ffh,0feh,07eh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0ffh,0fch	; e178  ...~..~.........
	defb 0feh,0feh,0fch,0fch,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,07eh,0feh,0feh	; e188  .............~..
	defb 0feh,0feh,0feh,0feh,0fch,0feh,0feh,07eh,0fah,0fch,0feh,0feh,0feh,0fch,07eh,0feh	; e198  .......~......~.
	defb 000h,000h,000h,000h,0f5h,01bh,0d8h,05eh,0f8h,074h,08eh,00fh,042h,0a9h,016h,0c5h	; e1a8  .......^.t..B...
	defb 00ah,050h,009h,0f0h,0dch,004h,0b1h,0d9h,098h,0a0h,002h,029h,004h,007h,0f0h,092h	; e1b8  .P.........)....
	defb 052h,07fh,0feh,002h,0e1h,0e7h,0ffh,0a5h,0cbh,0cfh,0b9h,082h,017h,09fh,073h,0c8h	; e1c8  R.............s.
	defb 097h,03eh,0e7h,0c1h,056h,07dh,0cfh,0c8h,097h,0fbh,09fh,0c1h,0afh,0f7h,03fh,021h	; e1d8  .>..V}........?!
	defb 02eh,0feh,07eh,064h,0adh,0fch,0fch,0e1h,0afh,0ffh,0ffh,0e5h,0a0h,000h,000h,005h	; e1e8  ..~d............
	defb 05fh,0ffh,0ffh,0f8h,040h,001h,080h,002h,05fh,0fdh,0bfh,0f2h,05fh,0f9h,0bfh,0f8h	; e1f8  _...@..._..._...
	defb 05fh,0f5h,0bfh,0f2h,05fh,0f9h,0bfh,0e8h,05fh,0f5h,0bfh,0f2h,05fh,0f9h,0bfh,0e8h	; e208  _..._..._..._...
	defb 05fh,0fdh,0bfh,0f2h,05fh,0f9h,0bfh,0fah,05fh,0fdh,0bfh,0f0h,05fh,0f9h,0bfh,0f2h	; e218  _..._..._..._...
	defb 05fh,0fch,0bfh,0f8h,05fh,0f9h,0bfh,0f2h,05fh,0f5h,0bfh,0e8h,05fh,0f9h,0bfh,0f2h	; e228  _..._..._..._...
	defb 05fh,0fdh,0bfh,0e8h,05fh,0fdh,0bfh,0f2h,05fh,0f9h,0bfh,0f8h,05fh,0f5h,0bfh,0f2h	; e238  _..._..._..._...
	defb 05fh,0f9h,0bfh,0e8h,05fh,0f5h,0bfh,0f2h,05fh,0f9h,0bfh,0f8h,05fh,0f5h,0bfh,0f0h	; e248  _..._..._..._...
	defb 05fh,0f9h,0bfh,0f8h,05fh,0fdh,0bfh,0eah,05fh,0f9h,03fh,0f0h,05fh,0f5h,0bfh,0eah	; e258  _..._..._.?._...
	defb 05fh,0f9h,0bfh,0f0h,05fh,0fdh,0bfh,0eah,05fh,0fdh,0bfh,0f0h,05fh,0f9h,0bfh,0fah	; e268  _..._..._..._...
	defb 05fh,0f5h,0bfh,0f8h,05fh,0f9h,0bfh,0f2h,05fh,0f5h,0bfh,0e8h,05fh,0f8h,0bfh,0f2h	; e278  _..._..._..._...
	defb 05fh,0d5h,0abh,0d8h,04ah,0a9h,095h,0aah,040h,001h,080h,000h,07fh,0f7h,0ffh,0fah	; e288  _...J...@.......
	defb 000h,000h,000h,000h,07fh,0ffh,0ffh,0feh,02ah,0aah,0aah,0aah,000h,000h,000h,000h	; e298  ........*.......
	defb 000h,000h,000h,000h,0fbh,0dbh,0ebh,0fbh,07bh,0fbh,0fbh,0fdh,0aah,0fbh,07bh,07ah	; e2a8  ........{.....{z
	defb 000h,096h,034h,080h,07fh,088h,00ah,0ffh,05fh,082h,036h,0efh,02bh,0c5h,061h,0d5h	; e2b8  ..4....._.6.+.a.
	defb 000h,058h,01dh,000h,0f3h,0dfh,07dh,0f5h,0f7h,0deh,03dh,0f3h,0a3h,0edh,05bh,0b2h	; e2c8  .X....}...=...[.
	defb 000h,00fh,05ah,000h,07fh,0cdh,07bh,07fh,03fh,0cfh,03bh,07fh,045h,0d7h,077h,06dh	; e2d8  ..Z...{.?.;.E.wm
	defb 000h,016h,074h,000h,0f7h,0f7h,037h,0ebh,0f5h,0f7h,077h,0f5h,0a2h,0d0h,006h,0f2h	; e2e8  ..t...7...w.....
	defb 000h,01bh,068h,000h,07fh,0b9h,04fh,07fh,05fh,0bch,01fh,03fh,02bh,0ach,05fh,055h	; e2f8  ..h...O._..?+._U
	defb 000h,004h,010h,000h,073h,0f8h,0ebh,0f5h,0f7h,0e8h,06bh,0f3h,0a3h,0dch,01bh,072h	; e308  ....s.....k....r
	defb 000h,004h,0c0h,020h,07fh,0bch,0dfh,0ffh,03fh,0bch,0dfh,05fh,055h,0b8h,0dfh,025h	; e318  ... ....?.._U..%
	defb 000h,000h,0c0h,000h,0fbh,0dch,0dbh,0b9h,0fah,0fch,0dah,0fah,051h,06ch,0c1h,079h	; e328  ............Ql.y
	defb 000h,000h,0c0h,000h,0bfh,0bch,0d9h,0bfh,0afh,09ch,0cfh,09fh,095h,028h,0d5h,02ah	; e338  .............(.*
	defb 000h,000h,0c0h,000h,0f9h,07ch,0d9h,0fah,0fah,0f8h,0dah,0f9h,0d1h,078h,0d1h,079h	; e348  .....|.......x.y
	defb 000h,000h,0c0h,000h,0bfh,0bch,0deh,03fh,09fh,0ach,0dfh,02fh,0a2h,090h,0cah,092h	; e358  .......?.../....
	defb 000h,000h,0c0h,000h,0fbh,0f8h,0dbh,0d1h,0fah,0f4h,0dah,0e2h,051h,078h,0d1h,079h	; e368  ............Qx.y
	defb 000h,000h,0c0h,000h,0beh,03ch,0dfh,0bfh,0afh,09dh,06fh,09fh,095h,028h,0e4h,02ah	; e378  .....<....o..(.*
	defb 000h,001h,060h,000h,0b9h,0f8h,0e9h,0fah,0fah,0f1h,0e2h,0f9h,0d1h,07ah,0f1h,079h	; e388  ..`..........z.y
	defb 000h,001h,0f0h,000h,0bdh,0bah,0f3h,0bfh,01eh,020h,003h,02fh,02ah,080h,07ch,092h	; e398  ......... ./*.|.
	defb 000h,000h,000h,000h,0efh,0ffh,07fh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h	; e3a8  ................
	defb 004h,000h,0b7h,059h,022h,0b7h,0ffh,0ffh,000h,000h,000h,000h,0ffh,0dfh,0ffh,0cfh	; e3b8  ...Y"...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,024h,00eh,075h,004h,059h,0dfh,0ffh	; e3c8  .........$.u.Y..
	defb 000h,000h,000h,000h,07fh,0ffh,0fbh,0feh,000h,000h,000h,000h,000h,000h,000h,000h	; e3d8  ................
	defb 000h,080h,0b2h,0dbh,008h,05bh,07fh,0ffh,000h,000h,000h,000h,0f3h,0ffh,0ffh,0ffh	; e3e8  .....[..........
	defb 000h,000h,000h,000h,000h,000h,065h,06bh,042h,037h,0ffh,0ffh,008h,04fh,0ffh,0ffh	; e3f8  ......ekB7...O..
	defb 000h,000h,000h,000h,0ffh,0ffh,06fh,0ffh,000h,000h,000h,000h,000h,060h,020h,076h	; e408  ......o......` v
	defb 008h,004h,03fh,0ffh,003h,010h,0ffh,0ffh,000h,000h,000h,000h,0ffh,0efh,0feh,0ffh	; e418  ..?.............
	defb 000h,000h,000h,000h,0f7h,0f3h,0f0h,03eh,0f5h,0f5h,0f0h,07eh,0a2h,0f2h,0a0h,03eh	; e428  .......>...~...>
	defb 000h,000h,000h,050h,07fh,07fh,070h,03eh,05dh,027h,058h,07eh,02ah,045h,028h,07eh	; e438  ...P..p>]'X~*E(~
	defb 000h,000h,000h,01eh,0f2h,0f5h,0f0h,04ah,0f5h,0f3h,0f8h,07eh,0a2h,0f2h,0a0h,07eh	; e448  .......J...~...~
	defb 000h,000h,000h,000h,07fh,07fh,078h,02eh,03fh,05fh,030h,05fh,045h,025h,050h,02ah	; e458  ......x.?_0_E%P*
	defb 000h,000h,000h,000h,0f7h,0d3h,078h,07eh,0f5h,0f5h,0f0h,014h,0a2h,0f2h,0a0h,07eh	; e468  ......x~.......~
	defb 000h,000h,000h,07ch,07ch,07ch,078h,07eh,05fh,03fh,050h,07eh,02ah,055h,020h,01ah	; e478  ...|||x~_?P~*U .
	defb 000h,000h,000h,07eh,073h,0f5h,0f0h,07eh,0f5h,0f3h,0f4h,05fh,0a2h,0f2h,0a0h,07eh	; e488  ...~s..~..._...~
	defb 000h,000h,000h,07eh,07bh,067h,070h,054h,03ch,04fh,038h,07eh,055h,025h,050h,07eh	; e498  ...~{gpT<O8~U%P~
	defb 07eh,000h,000h,000h,07ch,0f3h,0f7h,0f3h,07eh,0f5h,0f5h,0f5h,052h,072h,0a2h,0f2h	; e4a8  ~...|...~...Rr..
	defb 07eh,000h,000h,000h,07eh,0ffh,073h,07fh,07eh,07fh,05fh,03fh,07eh,095h,02ah,055h	; e4b8  ~...~.s.~._?~.*U
	defb 024h,000h,000h,000h,07eh,065h,0f3h,0f5h,07eh,0f2h,0f5h,0f3h,04eh,0e5h,022h,0f2h	; e4c8  $...~e..~...N.".
	defb 000h,000h,000h,000h,056h,0f5h,06dh,07fh,0bfh,03ch,0beh,05fh,054h,0e5h,055h,025h	; e4d8  ....V.m..<._T.U%
	defb 000h,000h,000h,000h,04ah,0f3h,0f7h,0a3h,0f6h,055h,0f5h,0c5h,06eh,0b2h,0a2h,0f2h	; e4e8  ....J....U..n...
	defb 07eh,000h,000h,000h,07eh,07ch,07fh,07fh,07ch,0ffh,05fh,03fh,028h,0d5h,028h,055h	; e4f8  ~...~|..|._?(.(U
	defb 07eh,000h,000h,000h,03eh,0f5h,0f3h,095h,01eh,073h,0f5h,013h,07eh,0d2h,0a2h,0f2h	; e508  ~...>....s..~...
	defb 07eh,000h,000h,000h,06ah,067h,047h,07fh,03eh,0afh,02eh,05fh,076h,055h,055h,025h	; e518  ~...jgG.>.._vUU%
	defb 000h,000h,000h,000h,0a2h,0f3h,0f7h,0c5h,04dh,0f6h,0b5h,0d1h,09ch,070h,002h,05ch	; e528  ........M....p.\
	defb 016h,082h,028h,096h,02eh,050h,085h,02eh,055h,08eh,0b8h,097h,009h,07eh,0bfh,048h	; e538  ..(..P..U....~.H
	defb 072h,0feh,0b7h,0a5h,0bah,0feh,0afh,08bh,07ah,0eeh,0beh,0a4h,0f5h,0deh,0bch,0c2h	; e548  r.......z.......
	defb 055h,0b6h,0b9h,0d7h,025h,066h,0b3h,0c0h,0f5h,0ceh,0a7h,0d2h,075h,0feh,0bfh,0c7h	; e558  U...%f......u...
	defb 0b4h,000h,080h,013h,051h,0ffh,0ffh,0c5h,024h,000h,080h,012h,0b5h,0feh,0bfh,0c1h	; e568  ....Q...$.......
	defb 075h,0feh,0bfh,0d3h,095h,07eh,0bbh,0c7h,014h,0feh,0b7h,055h,075h,0deh,0beh,042h	; e578  u....~.....Uu..B
	defb 0a5h,0bah,0bch,0d7h,065h,0feh,0b9h,0c3h,0b4h,000h,080h,017h,053h,0ffh,07fh,0e2h	; e588  ....e.......S...
	defb 000h,000h,000h,000h,02bh,0ffh,0ffh,0feh,01dh,0bbh,09dh,076h,000h,000h,000h,000h	; e598  ....+......v....
	defb 000h,000h,000h,000h,0b6h,0b4h,0dah,0e5h,05eh,07dh,079h,0d7h,03ch,000h,000h,071h	; e5a8  ........^}y.<..q
	defb 003h,089h,0dfh,080h,02ch,000h,000h,07eh,05ch,002h,0bfh,057h,02ch,015h,05fh,06bh	; e5b8  ....,..~\..W,._k
	defb 004h,02ah,0fbh,040h,0d4h,015h,05fh,073h,0a4h,02ah,0feh,075h,0f4h,055h,057h,073h	; e5c8  .*.@.._s.*.u.UWs
	defb 004h,000h,000h,000h,02ah,055h,0dfh,0afh,05ch,000h,000h,047h,03ch,000h,000h,06bh	; e5d8  ....*U..\..G<..k
	defb 004h,00ah,0fbh,040h,0ach,015h,06fh,071h,0dch,02ah,0b6h,073h,0fch,055h,06fh,075h	; e5e8  ...@..oq.*.s.Uou
	defb 004h,000h,000h,040h,01ah,055h,0dfh,0bdh,05ch,000h,000h,06fh,03ch,000h,000h,057h	; e5f8  ...@.U..\..o<..W
	defb 004h,002h,0bfh,040h,0d4h,015h,06fh,053h,064h,02ah,0bbh,072h,0f4h,015h,05fh,071h	; e608  ...@..oSd*.r.._q
	defb 004h,02ah,0ffh,040h,03ch,000h,000h,06bh,05ah,05ah,0ffh,0a7h,02ch,000h,000h,05bh	; e618  .*.@<..kZZ..,..[
	defb 027h,0feh,07bh,0e6h,033h,0ffh,03fh,0f2h,039h,0f7h,09fh,0f8h,03ch,0ffh,0cfh,0f4h	; e628  '.{.3.?.9...<...
	defb 03eh,07fh,0e7h,07eh,03fh,03fh,0d2h,07eh,03fh,09fh,0f9h,0feh,03fh,0cfh,0fch,0feh	; e638  >..~??.~?...?...
	defb 03fh,0a7h,0feh,07eh,03fh,0d3h,0ffh,03ah,01fh,0f1h,07fh,09eh,00bh,0f4h,0ffh,00eh	; e648  ?..~?..:........
	defb 007h,0feh,07fh,0e6h,033h,0ffh,03fh,0f2h,039h,0ffh,09fh,0f8h,03ch,0ffh,0cfh,0fch	; e658  ....3.?.9...<...
	defb 03eh,07fh,0e7h,0feh,03fh,03fh,0f2h,0feh,03eh,09fh,0f9h,0feh,03fh,0cdh,0f4h,0fah	; e668  >...??..>...?...
	defb 03fh,0e3h,0feh,07eh,01fh,0f3h,0ffh,03eh,01fh,0f9h,0ffh,09eh,00fh,0bch,0ffh,0ceh	; e678  ?..~...>........
	defb 027h,05eh,07fh,0e6h,033h,0ffh,03fh,0f2h,039h,0ffh,09eh,0b8h,03ch,0ffh,0cfh,07ch	; e688  '^..3.?.9...<..|
	defb 01eh,07fh,0e7h,0feh,03eh,03fh,0f3h,0feh,03fh,00fh,0f0h,0eeh,000h,040h,000h,000h	; e698  ....>?..?....@..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; e6a8  ................
	defb 000h,000h,000h,000h,000h,002h,000h,000h,000h,005h,000h,000h,000h,009h,080h,000h	; e6b8  ................
	defb 000h,012h,0c0h,000h,000h,021h,060h,000h,000h,042h,0f0h,000h,000h,085h,078h,000h	; e6c8  .....!`..B....x.
	defb 000h,000h,000h,000h,000h,015h,0c0h,000h,000h,013h,0c0h,000h,000h,015h,0c0h,000h	; e6d8  ................
	defb 000h,012h,0c0h,000h,000h,011h,0c0h,000h,000h,00ah,080h,000h,000h,009h,080h,000h	; e6e8  ................
	defb 000h,00ah,080h,000h,000h,009h,080h,000h,000h,00ah,080h,000h,000h,009h,080h,000h	; e6f8  ................
	defb 000h,00ah,080h,000h,000h,009h,080h,000h,000h,00ah,080h,000h,000h,009h,080h,000h	; e708  ................
	defb 000h,008h,080h,000h,000h,009h,080h,000h,000h,00ah,080h,000h,000h,009h,080h,000h	; e718  ................
	defb 000h,000h,000h,000h,000h,000h,0c0h,006h,000h,054h,0cbh,072h,000h,02ah,055h,0a2h	; e728  .........T.r.*U.
	defb 000h,054h,0cbh,076h,000h,000h,0c0h,006h,000h,022h,04ah,0b6h,000h,054h,0d5h,0f2h	; e738  .T.v....."J..T..
	defb 000h,02ah,0cbh,062h,000h,000h,0c0h,006h,000h,054h,057h,076h,000h,02ah,0cbh,0d2h	; e748  .*.b.....TWv.*..
	defb 000h,054h,080h,000h,000h,000h,001h,06fh,000h,02ah,02ah,0ffh,000h,054h,055h,0afh	; e758  .T.....o.**..TU.
	defb 000h,028h,02ah,000h,000h,000h,041h,0abh,000h,028h,097h,07fh,000h,041h,028h,000h	; e768  .(*...A..(...A(.
	defb 000h,029h,050h,000h,000h,000h,030h,000h,000h,029h,060h,040h,000h,050h,020h,081h	; e778  .)P...0..)`@.P .
	defb 000h,029h,061h,003h,000h,000h,022h,000h,000h,021h,060h,000h,000h,050h,020h,02fh	; e788  .)a..."..!`..P /
	defb 000h,022h,085h,070h,000h,000h,02ah,08bh,000h,052h,055h,021h,000h,020h,021h,046h	; e798  .".p..*..RU!. !F
	defb 000h,000h,000h,000h,0f7h,0f3h,0f7h,0f3h,0f5h,0f5h,0f5h,0f5h,0a2h,0f2h,0a2h,0f2h	; e7a8  ................
	defb 000h,000h,000h,000h,07fh,06fh,073h,07fh,05fh,03bh,05fh,03fh,02dh,035h,07fh,07fh	; e7b8  .....os._;_?-5..
	defb 000h,000h,000h,084h,0f2h,07bh,0fbh,072h,045h,0f9h,079h,0f5h,097h,0b2h,0bah,0d7h	; e7c8  .....{.rE.y.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,067h,039h,0ceh,072h,067h,039h,0ceh,072h	; e7d8  ........g9.rg9.r
	defb 07fh,0ffh,0ffh,0feh,066h,006h,030h,0c2h,042h,004h,092h,042h,04ah,094h,092h,04ah	; e7e8  ....f.0.B..BJ..J
	defb 04fh,09ch,092h,04eh,047h,09ch,090h,04eh,067h,09ch,090h,0c2h,063h,09ch,091h,0ceh	; e7f8  O..NG..Ng...c...
	defb 073h,09ch,090h,0ceh,053h,09ch,090h,04ah,043h,09ch,092h,042h,067h,09eh,032h,042h	; e808  s...S..JC..Bg.2B
	defb 07fh,0ffh,0ffh,0feh,067h,039h,0ceh,072h,067h,039h,0ceh,072h,000h,000h,000h,000h	; e818  ....g9.rg9.r....
	defb 000h,000h,000h,000h,02ah,0aah,0aah,0aah,040h,000h,000h,000h,05fh,0d7h,0ebh,0eah	; e828  ....*...@..._...
	defb 05eh,0d7h,06bh,0c8h,05ch,0d6h,0ebh,09ah,059h,0d5h,0abh,038h,053h,057h,02ah,072h	; e838  ^.k.\...Y..8SW*r
	defb 056h,0d6h,068h,0e8h,05fh,0d7h,0ebh,0fah,040h,010h,008h,000h,05fh,0ffh,0ffh,0fah	; e848  V.h._...@..._...
	defb 040h,010h,008h,000h,05fh,0d7h,0ebh,0fah,05eh,0d6h,0ebh,0b8h,05dh,0d5h,0abh,07ah	; e858  @..._...^...]..z
	defb 05bh,0d7h,02ah,0e8h,057h,056h,06bh,0cah,05eh,0d4h,0ebh,098h,05fh,0d7h,0ebh,0fah	; e868  [.*.WVk.^..._...
	defb 040h,010h,008h,000h,05fh,0ffh,0ffh,0fah,040h,010h,008h,000h,05fh,0d3h,0ebh,0fah	; e878  @..._...@..._...
	defb 05dh,0d7h,06bh,0d8h,05bh,056h,0ebh,0bah,056h,055h,0ebh,068h,05ch,0d7h,0cah,0dah	; e888  ].k.[V..VU.h\...
	defb 05fh,0d7h,0abh,0f8h,040h,010h,008h,002h,03fh,0ffh,0ffh,0fch,000h,000h,000h,000h	; e898  _...@...?.......
	defb 000h,000h,000h,000h,02ah,0aah,0aah,0aah,05fh,0ffh,0ffh,0f8h,040h,010h,008h,002h	; e8a8  ....*..._...@...
	defb 05fh,0d7h,0ebh,0f8h,05eh,0d6h,0ebh,0bah,05dh,0d5h,0abh,078h,05bh,0d7h,02ah,0eah	; e8b8  _...^...]..x[.*.
	defb 057h,056h,06bh,0c8h,05eh,0d4h,0ebh,09ah,05fh,0d7h,0ebh,0f8h,040h,010h,008h,002h	; e8c8  WVk.^..._...@...
	defb 05fh,0ffh,0ffh,0f8h,040h,010h,008h,002h,05fh,0d3h,0ebh,0f8h,05dh,0d7h,06bh,0dah	; e8d8  _...@..._...].k.
	defb 05bh,056h,0ebh,0b8h,056h,055h,0ebh,06ah,05ch,0d7h,0cah,0d8h,05fh,0d7h,0abh,0fah	; e8e8  [V..VU.j\..._...
	defb 040h,010h,008h,000h,05fh,0ffh,0ffh,0fah,040h,000h,000h,000h,040h,000h,000h,002h	; e8f8  @..._...@...@...
	defb 040h,000h,000h,000h,040h,000h,000h,002h,040h,000h,000h,000h,040h,000h,000h,002h	; e908  @...@...@...@...
	defb 040h,000h,000h,000h,040h,000h,000h,002h,03fh,0ffh,0ffh,0fch,000h,000h,000h,000h	; e918  @...@...?.......
	defb 000h,000h,000h,000h,02ah,0aah,0aah,0aah,040h,000h,000h,000h,040h,010h,008h,002h	; e928  ....*...@...@...
	defb 05fh,0d3h,0ebh,0f8h,05dh,0d7h,06bh,0dah,05bh,056h,0ebh,0b8h,056h,055h,0ebh,06ah	; e938  _...].k.[V..VU.j
	defb 05ch,0d7h,0cah,0d8h,05fh,0d7h,0abh,0fah,040h,010h,008h,000h,05fh,0ffh,0ffh,0fah	; e948  \..._...@..._...
	defb 040h,000h,000h,000h,040h,000h,000h,002h,040h,000h,000h,000h,040h,000h,000h,002h	; e958  @...@...@...@...
	defb 040h,000h,000h,000h,040h,000h,000h,002h,040h,000h,000h,000h,040h,000h,000h,002h	; e968  @...@...@...@...
	defb 040h,000h,000h,000h,040h,000h,000h,002h,040h,000h,000h,000h,040h,000h,000h,002h	; e978  @...@...@...@...
	defb 040h,000h,000h,000h,040h,000h,000h,002h,040h,000h,000h,000h,040h,000h,000h,002h	; e988  @...@...@...@...
	defb 040h,000h,000h,000h,040h,000h,000h,002h,03fh,0ffh,0ffh,0fch,000h,000h,000h,000h	; e998  @...@...?.......
	defb 000h,000h,000h,000h,000h,010h,000h,000h,0fbh,0b5h,0e0h,000h,0ffh,0b7h,0e0h,000h	; e9a8  ................
	defb 0dfh,097h,0e0h,000h,000h,010h,000h,000h,0ffh,0b5h,060h,000h,0ffh,0b7h,0e0h,000h	; e9b8  ..........`.....
	defb 0fdh,097h,0e0h,000h,000h,030h,000h,000h,0ebh,0b7h,0e0h,000h,0f7h,097h,060h,000h	; e9c8  .....0........`.
	defb 001h,0b7h,0e0h,000h,07eh,030h,000h,000h,0ffh,0d5h,0e0h,000h,0ffh,0e7h,0e0h,000h	; e9d8  ....~0..........
	defb 00fh,0e7h,0c0h,000h,0b0h,070h,000h,000h,0ffh,096h,0e0h,000h,001h,0cbh,0e0h,000h	; e9e8  .....p..........
	defb 000h,0ebh,0a0h,000h,060h,0e8h,000h,000h,0c0h,06bh,0e0h,000h,080h,06bh,0e0h,000h	; e9f8  ....`....k...k..
	defb 004h,06ah,0e0h,000h,008h,068h,000h,000h,000h,06bh,0e0h,000h,0c0h,055h,0e0h,000h	; ea08  .j...h...k...U..
	defb 0feh,035h,0c0h,000h,03fh,0f4h,000h,000h,0dfh,0e5h,0e0h,000h,060h,045h,0a0h,000h	; ea18  .5..?.......`E..
	defb 000h,052h,09eh,09fh,000h,000h,021h,000h,000h,022h,04ch,0bfh,000h,045h,05eh,095h	; ea28  .R....!.."L..E^.
	defb 000h,020h,05eh,095h,000h,005h,04ch,095h,000h,040h,021h,055h,000h,024h,09eh,000h	; ea38  . ^...L..@!U.$..
	defb 000h,001h,041h,05fh,000h,0fch,08bh,0ffh,001h,002h,03eh,000h,001h,0fdh,060h,015h	; ea48  ..A_......>...`.
	defb 001h,08dh,041h,055h,001h,006h,088h,0afh,000h,083h,060h,000h,000h,0b9h,0ffh,0ffh	; ea58  ..AU......`.....
	defb 000h,044h,000h,000h,001h,0ffh,0feh,0ffh,000h,000h,000h,0beh,000h,055h,014h,08eh	; ea68  .D...........U..
	defb 000h,0aah,0cah,09eh,001h,0feh,05eh,0aah,000h,000h,000h,0ffh,000h,04dh,080h,000h	; ea78  ......^......M..
	defb 000h,055h,080h,027h,000h,04dh,0bfh,087h,000h,045h,080h,023h,000h,04ch,000h,00dh	; ea88  .U.'.M...E.#.L..
	defb 000h,054h,000h,000h,000h,04ch,000h,000h,000h,044h,000h,000h,000h,038h,000h,000h	; ea98  .T...L...D...8..
	defb 000h,01fh,000h,000h,0f7h,02fh,077h,0f3h,0f5h,015h,075h,0f5h,0a2h,02fh,022h,0f2h	; eaa8  ...../w...u../".
	defb 000h,01fh,000h,000h,07fh,02fh,073h,07fh,05fh,01fh,05fh,03fh,02ah,000h,02ah,055h	; eab8  ...../s._._?*.*U
	defb 000h,02bh,000h,000h,0f1h,080h,0bbh,0f5h,0f4h,000h,001h,0f3h,0a0h,02fh,022h,0f2h	; eac8  .+.........../".
	defb 000h,01fh,000h,000h,07fh,03fh,07ch,07fh,03fh,017h,03eh,05fh,045h,02bh,055h,025h	; ead8  .....?|.?.>_E+U%
	defb 000h,019h,000h,000h,0f7h,02bh,077h,0a3h,0f5h,017h,075h,0c5h,0a2h,001h,022h,0f2h	; eae8  .....+w...u...".
	defb 000h,01eh,000h,000h,07ch,021h,07fh,07fh,05eh,040h,09fh,03fh,028h,040h,0a8h,055h	; eaf8  ....|!..^@.?(@.U
	defb 000h,060h,080h,000h,072h,054h,0b3h,0f5h,0f4h,029h,075h,0f3h,0a2h,01eh,0e2h,0f2h	; eb08  .`..rT...)u.....
	defb 000h,000h,000h,000h,07bh,082h,0f3h,07fh,03ch,0ech,0beh,05fh,055h,056h,055h,025h	; eb18  ....{...<.._UVU%
	defb 0b7h,095h,020h,000h,008h,054h,000h,000h,0d3h,025h,0e0h,000h,057h,0aah,0e0h,000h	; eb28  .. ..T...%..W...
	defb 057h,0aah,0c0h,000h,053h,02ah,000h,000h,048h,05ah,0e0h,000h,007h,0bah,0e0h,000h	; eb38  W...S*..HZ......
	defb 0f0h,078h,000h,000h,0ffh,03bh,0f0h,000h,007h,0d4h,008h,000h,040h,06bh,0f8h,000h	; eb48  .x...;......@k..
	defb 05ah,0abh,018h,000h,0f9h,016h,008h,000h,000h,06ch,010h,000h,0ffh,0f9h,0d0h,000h	; eb58  Z........l......
	defb 000h,002h,020h,000h,0fbh,0ffh,0f8h,000h,0f8h,000h,000h,000h,0dah,085h,050h,000h	; eb68  .. ...........P.
	defb 0e9h,032h,0a8h,000h,05bh,097h,0f8h,000h,0f8h,000h,000h,000h,000h,01bh,060h,000h	; eb78  .2..[.........`.
	defb 0c0h,01ah,0a0h,000h,0dfh,0dah,060h,000h,0c0h,01ah,0a0h,000h,000h,003h,060h,000h	; eb88  ......`.......`.
	defb 000h,002h,0a0h,000h,000h,002h,060h,000h,000h,002h,0a0h,000h,000h,001h,0c0h,000h	; eb98  ......`.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,000h,000h,000h,020h,000h,000h,000h	; eba8  ........@... ...
	defb 000h,000h,000h,000h,048h,000h,000h,000h,064h,000h,000h,000h,068h,000h,000h,000h	; ebb8  ....H...d...h...
	defb 090h,000h,000h,000h,0e1h,080h,000h,000h,056h,0c0h,000h,000h,07bh,0e0h,000h,000h	; ebc8  ........V...{...
	defb 000h,000h,000h,000h,0deh,0c0h,000h,000h,07bh,038h,000h,000h,063h,052h,000h,000h	; ebd8  ........{8..cR..
	defb 000h,000h,000h,000h,07bh,0cch,080h,000h,0ebh,07fh,040h,000h,03dh,096h,0e0h,000h	; ebe8  ....{.....@.=...
	defb 000h,000h,000h,000h,07fh,0dfh,028h,000h,0ffh,05bh,0f4h,000h,063h,02fh,079h,000h	; ebf8  ......(..[..c/y.
	defb 018h,000h,000h,000h,07fh,0ffh,0bfh,080h,07fh,0feh,0afh,0a0h,0bch,0f3h,0dfh,0c0h	; ec08  ................
	defb 042h,000h,000h,000h,079h,0efh,09fh,0e4h,07fh,0b5h,0ffh,03ah,018h,013h,003h,086h	; ec18  B...y......:....
	defb 000h,01fh,000h,000h,0f7h,02fh,077h,0f3h,0f5h,015h,075h,0f5h,0a2h,02fh,022h,0f2h	; ec28  ...../w...u../".
	defb 000h,01fh,000h,000h,07fh,02fh,073h,07fh,05fh,01fh,05fh,03fh,02ah,000h,02ah,055h	; ec38  ...../s._._?*.*U
	defb 000h,02bh,000h,000h,0f1h,080h,0bbh,0f5h,0f4h,000h,001h,0f3h,0a2h,0afh,022h,0f2h	; ec48  .+............".
	defb 000h,01fh,000h,000h,07fh,02ch,07ch,07fh,03fh,01dh,03eh,05fh,045h,02fh,055h,025h	; ec58  .....,|.?.>_E/U%
	defb 000h,017h,000h,000h,0f7h,02fh,077h,0a3h,0f5h,007h,075h,0c5h,0a2h,02eh,0a2h,0f2h	; ec68  ...../w...u.....
	defb 000h,01eh,000h,000h,07ch,02eh,07fh,07fh,05fh,017h,05fh,03fh,02ah,02fh,028h,055h	; ec78  ....|..._._?*/(U
	defb 000h,01bh,000h,000h,073h,02fh,073h,0f5h,0f5h,01fh,075h,0f3h,0a2h,02fh,022h,0f2h	; ec88  ....s/s...u../".
	defb 000h,017h,000h,000h,07bh,02fh,07fh,07fh,03ch,017h,03eh,05fh,052h,02dh,055h,025h	; ec98  ....{/..<.>_R-U%
	defb 05fh,0ffh,0ffh,0f8h,050h,000h,000h,00ah,053h,0ffh,0ffh,0c8h,054h,00ch,000h,02ah	; eca8  _...P...S...T..*
	defb 051h,0f1h,0ffh,0a8h,055h,0f9h,0ffh,0aah,051h,0ffh,0ffh,098h,055h,0ffh,0ffh,0aah	; ecb8  Q...U...Q...U...
	defb 051h,0ffh,0ffh,0a8h,054h,000h,000h,02ah,052h,0aah,0aah,0a8h,050h,000h,000h,00ah	; ecc8  Q...T..*R...P...
	defb 05fh,0ffh,0ffh,0f8h,050h,000h,000h,00ah,053h,0ffh,0ffh,0c8h,054h,000h,000h,02ah	; ecd8  _...P...S...T..*
	defb 051h,0ffh,0ffh,0a8h,051h,0ffh,0ffh,0aah,051h,0ffh,0ffh,0a8h,055h,0f1h,0ffh,0aah	; ece8  Q...Q...Q...U...
	defb 051h,0e4h,0ffh,0a8h,054h,000h,000h,02ah,052h,0aah,0aah,0a8h,050h,000h,000h,00ah	; ecf8  Q...T..*R...P...
	defb 05fh,0dfh,0ebh,0d8h,04ah,0a9h,095h,0aah,040h,000h,000h,000h,07fh,0f7h,0ffh,0fch	; ed08  _...J...@.......
	defb 000h,000h,000h,000h,07fh,0ffh,0ffh,0feh,02ah,0aah,0aah,0aah,000h,000h,000h,000h	; ed18  ........*.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ed28  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ed38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ed48  ................
	defb 000h,000h,000h,000h,003h,000h,000h,000h,00ch,080h,000h,0c0h,07fh,0feh,001h,080h	; ed58  ................
	defb 000h,000h,087h,000h,014h,056h,08ah,0f8h,002h,076h,094h,05eh,016h,0b6h,09ah,001h	; ed68  .....V...v.^....
	defb 004h,0f6h,0b0h,06dh,012h,034h,08fh,02dh,004h,0b6h,0b0h,0ddh,016h,0d6h,08eh,02dh	; ed78  ...m.4.-.......-
	defb 000h,076h,0bch,015h,014h,0edh,078h,015h,002h,06dh,078h,00ah,009h,02dh,070h,00ah	; ed88  .v....x..mx..-p.
	defb 002h,06dh,070h,00ah,009h,069h,060h,012h,002h,02dh,060h,012h,005h,02ah,0a0h,02ah	; ed98  .mp..i`..-`..*.*
	defb 0feh,07eh,07ch,0fch,0feh,07eh,0feh,07eh,0feh,07ch,0feh,0beh,0feh,0fch,07eh,0feh	; eda8  .~|..~.~.|....~.
	defb 0feh,0f8h,0feh,0feh,0feh,0feh,0feh,0feh,0f0h,000h,000h,07eh,0f0h,000h,000h,07eh	; edb8  ...........~...~
	defb 0f4h,000h,000h,07eh,0f5h,0cah,080h,07ch,0f5h,09ah,080h,07eh,0f5h,032h,004h,03eh	; edc8  ...~...|...~.2.>
	defb 075h,0fah,04ch,01eh,075h,0cah,0ech,05eh,0f4h,002h,000h,03eh,0f5h,0ffh,0fch,07eh	; edd8  u.L.u..^...>...~
	defb 0f4h,002h,000h,07eh,075h,0f2h,018h,07eh,035h,09ah,00ch,07eh,0b5h,032h,02ch,07eh	; ede8  ...~u..~5..~.2,~
	defb 0f5h,0eah,03ch,03eh,0f4h,03ah,0fch,07eh,0f4h,000h,000h,07eh,0f3h,0ffh,0feh,07ch	; edf8  ..<>.:.~...~...|
	defb 0f0h,000h,000h,078h,0feh,0feh,0feh,0fah,0feh,0feh,07eh,0feh,0feh,07fh,07eh,0feh	; ee08  ...x......~...~.
	defb 0feh,0ffh,03eh,0feh,0fch,0feh,0feh,07eh,0fah,0feh,0feh,0feh,0feh,0feh,07eh,0feh	; ee18  ..>....~......~.
	defb 000h,000h,000h,000h,0f7h,0f3h,0f7h,0f3h,0f5h,0f5h,0f5h,0f5h,0a2h,0f2h,0a2h,0f2h	; ee28  ................
	defb 000h,000h,000h,000h,07fh,07fh,073h,07fh,050h,000h,000h,005h,00fh,0ffh,0ffh,0f9h	; ee38  ......s.P.......
	defb 011h,055h,015h,044h,095h,011h,051h,055h,091h,055h,051h,045h,095h,055h,015h,054h	; ee48  .U.D..QU.UQE.U.T
	defb 01fh,0ffh,0ffh,0fch,018h,0a8h,0aah,09dh,01ah,0abh,08ah,0bdh,018h,0a9h,08ah,09dh	; ee58  ................
	defb 01ah,0d8h,0a8h,08ch,09fh,0ffh,0ffh,0fdh,08fh,0ffh,0ffh,0f9h,090h,000h,000h,004h	; ee68  ................
	defb 000h,000h,000h,000h,07ch,07ch,07fh,07fh,05fh,03fh,05fh,03fh,02ah,055h,028h,055h	; ee78  ....||.._?_?*U(U
	defb 000h,000h,000h,000h,073h,0f5h,0f3h,0f5h,0f5h,0f3h,0f5h,0f3h,0a2h,0f2h,0a2h,0f2h	; ee88  ....s...........
	defb 000h,000h,000h,000h,07bh,067h,07fh,07fh,03ch,04fh,03eh,05fh,055h,025h,055h,025h	; ee98  ....{g..<O>_U%U%
	defb 000h,000h,000h,000h,000h,000h,000h,055h,000h,000h,005h,0ffh,000h,000h,028h,000h	; eea8  .......U......(.
	defb 000h,000h,047h,0dfh,000h,000h,01fh,0d7h,000h,000h,05fh,0ceh,000h,000h,01dh,098h	; eeb8  ..G......._.....
	defb 000h,000h,053h,03fh,000h,000h,09fh,0ffh,000h,000h,04fh,0c0h,000h,000h,0a0h,02ah	; eec8  ..S?......O....*
	defb 000h,001h,051h,054h,000h,000h,084h,0aah,000h,002h,012h,054h,000h,005h,028h,02ah	; eed8  ..QT.......T..(*
	defb 000h,00ah,075h,010h,000h,015h,038h,005h,000h,014h,092h,055h,000h,00ah,044h,055h	; eee8  ..u...8....U..DU
	defb 000h,011h,02ah,055h,000h,011h,011h,029h,000h,010h,080h,029h,000h,010h,084h,029h	; eef8  ..*U...)...)...)
	defb 000h,010h,040h,014h,000h,010h,002h,014h,000h,010h,028h,015h,000h,010h,056h,0c0h	; ef08  ..@.......(...V.
	defb 000h,010h,003h,077h,000h,010h,000h,017h,000h,008h,040h,000h,000h,007h,080h,000h	; ef18  ...w......@.....
	defb 000h,000h,000h,000h,05eh,000h,000h,000h,0ffh,0e0h,000h,000h,000h,038h,000h,000h	; ef28  ....^........8..
	defb 0f7h,0cch,000h,000h,0f5h,0f4h,000h,000h,033h,0f4h,000h,000h,0e7h,094h,000h,000h	; ef38  ........3.......
	defb 0ceh,074h,000h,000h,0f9h,0f6h,000h,000h,00fh,0eeh,000h,000h,050h,01eh,000h,000h	; ef48  .t..........P...
	defb 0abh,0beh,000h,000h,057h,046h,080h,000h,0aah,090h,040h,000h,076h,028h,0a0h,000h	; ef58  ....WF....@.v(..
	defb 01ch,075h,050h,000h,041h,038h,0d0h,000h,055h,011h,0d0h,000h,055h,083h,0a0h,000h	; ef68  .uP.A8..U...U...
	defb 055h,055h,010h,000h,02bh,0abh,010h,000h,02bh,016h,010h,000h,02ah,04eh,010h,000h	; ef78  UU..+...+...*N..
	defb 057h,01ch,010h,000h,056h,083h,010h,000h,050h,07fh,010h,000h,00fh,0fch,010h,000h	; ef88  W...V...P.......
	defb 0dfh,0c0h,010h,000h,0d0h,004h,010h,000h,000h,004h,020h,000h,000h,003h,0c0h,000h	; ef98  .......... .....
	defb 000h,05fh,0ffh,0c8h,000h,05fh,087h,0e8h,000h,05fh,0cfh,0e8h,000h,057h,0cfh,0e8h	; efa8  ._..._..._...W..
	defb 000h,05fh,0cfh,0e8h,000h,05fh,087h,0e8h,000h,05fh,0ffh,0e8h,000h,05fh,0ffh,0e8h	; efb8  ._..._..._..._..
	defb 055h,05fh,033h,0e8h,07fh,05fh,013h,0e8h,000h,05fh,003h,0e8h,000h,05fh,023h,0c8h	; efc8  U_3.._..._..._#.
	defb 000h,05fh,033h,0e8h,000h,05fh,0ffh,0e8h,000h,05fh,0ffh,0e8h,000h,05fh,083h,0e8h	; efd8  ._3.._..._..._..
	defb 000h,05fh,01fh,0e8h,000h,04fh,031h,0c8h,000h,057h,019h,0e8h,000h,047h,083h,0e8h	; efe8  ._...O1..W...G..
	defb 000h,043h,0fdh,0e8h,000h,040h,000h,008h,000h,03fh,0ffh,0f0h,000h,000h,000h,000h	; eff8  .C...@...?......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f008  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f018  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03fh,0ffh,0f0h	; f028  .............?..
	defb 000h,040h,000h,008h,000h,053h,0feh,008h,000h,05fh,006h,088h,000h,04fh,032h,0c8h	; f038  .@...S..._...O2.
	defb 000h,05fh,007h,008h,000h,05fh,03fh,0e8h,000h,05fh,03fh,0e8h,000h,05fh,0ffh,0e8h	; f048  ._..._?.._?.._..
	defb 000h,05fh,087h,0e8h,000h,05fh,033h,0e8h,000h,05fh,003h,0e8h,000h,05fh,033h,0e8h	; f058  ._..._3.._..._3.
	defb 055h,05fh,033h,0e8h,0ffh,05fh,0ffh,0c8h,000h,05fh,0ffh,0e8h,000h,05fh,007h,0e8h	; f068  U_3.._..._..._..
	defb 000h,04fh,033h,0e8h,000h,04fh,003h,0e8h,000h,05fh,027h,0e8h,000h,05fh,033h,0e8h	; f078  .O3..O..._'.._3.
	defb 000h,05fh,0ffh,0e8h,000h,05fh,0ffh,0e8h,000h,05fh,033h,0e8h,000h,05fh,027h,0e8h	; f088  ._..._..._3.._'.
	defb 000h,05fh,00fh,0e8h,000h,05fh,027h,0e8h,000h,05fh,033h,0e8h,000h,05fh,0ffh,0e8h	; f098  ._..._'.._3.._..
	defb 000h,000h,000h,000h,0f7h,0f3h,0f7h,0e3h,0f5h,0f5h,0f5h,0d5h,0a2h,0f2h,0a2h,0dah	; f0a8  ................
	defb 000h,000h,000h,000h,07fh,071h,03eh,07fh,05fh,03fh,05fh,02fh,02bh,057h,02ah,055h	; f0b8  .....q>._?_/+W*U
	defb 000h,006h,000h,000h,0f3h,0b9h,0d7h,0d5h,0f5h,0f2h,0f3h,0f3h,0a2h,0b0h,055h,052h	; f0c8  ..............UR
	defb 000h,04bh,000h,000h,07ah,095h,05eh,07bh,03fh,085h,057h,03fh,055h,091h,05bh,055h	; f0d8  .K..z.^{?.W?U.[U
	defb 000h,080h,000h,000h,0f6h,04bh,0a7h,09bh,0f3h,0c0h,033h,0f5h,0a5h,005h,0d5h,052h	; f0e8  .....K....3....R
	defb 000h,000h,020h,000h,07bh,042h,0b3h,079h,05fh,088h,09fh,03fh,02bh,006h,0abh,055h	; f0f8  .. .{B.y_..?+..U
	defb 001h,006h,0a0h,000h,076h,080h,097h,0f5h,073h,0c2h,0b5h,0f3h,0b4h,0cah,0a2h,0a2h	; f108  ....v...s.......
	defb 000h,002h,080h,000h,07bh,04ah,0b3h,075h,037h,040h,03bh,03fh,05bh,002h,055h,055h	; f118  ....{J.u7@;?[.UU
	defb 000h,000h,000h,000h,0f7h,0f3h,0f7h,0f3h,0f5h,0f5h,0f5h,0f5h,0a2h,0f2h,0a2h,0f2h	; f128  ................
	defb 000h,000h,000h,000h,05dh,03bh,073h,05bh,02fh,05fh,03dh,02dh,055h,02ah,055h,055h	; f138  ....];s[/_=-U*UU
	defb 000h,000h,000h,000h,0f7h,0f3h,0f7h,0f3h,0f6h,0f7h,0f3h,0e6h,0a5h,0a2h,0d7h,073h	; f148  ...............s
	defb 000h,000h,000h,000h,07fh,03eh,07eh,07fh,06fh,07dh,055h,077h,055h,037h,06fh,02dh	; f158  .....>~.o}UwU7o-
	defb 000h,000h,000h,000h,000h,000h,000h,000h,02ah,0aah,0aah,0a8h,040h,000h,000h,002h	; f168  ........*...@...
	defb 05fh,0ffh,0ffh,0f8h,050h,000h,000h,00ah,053h,0ffh,0ffh,0c8h,054h,000h,000h,02ah	; f178  _...P...S...T..*
	defb 051h,0ffh,0f7h,0a8h,055h,0ffh,0ffh,0aah,051h,0ffh,0ffh,0a8h,055h,0ffh,0ffh,0aah	; f188  Q...U...Q...U...
	defb 051h,0ffh,0ffh,0a8h,054h,000h,000h,02ah,052h,0aah,0aah,0a8h,050h,000h,000h,00ah	; f198  Q...T..*R...P...
	defb 0feh,07eh,07ch,0fch,0feh,07eh,0feh,07eh,0feh,07eh,0feh,0beh,0feh,0feh,07eh,0feh	; f1a8  .~|..~.~.~....~.
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0f8h,0feh,0feh,0feh,0fch,0ffh,07eh	; f1b8  ...............~
	defb 0fch,0feh,0feh,07eh,0fch,0feh,07eh,0fch,0feh,0fch,0beh,0feh,0feh,0fch,03eh,0feh	; f1c8  ...~..~.......>.
	defb 07eh,0f2h,0ceh,0feh,07eh,0e5h,056h,0feh,0feh,0e1h,054h,0feh,0fch,0e4h,056h,07eh	; f1d8  ~...~.V...T...V~
	defb 0fch,0e0h,006h,07eh,0f8h,0f2h,0eeh,0feh,0f6h,0f0h,00eh,0feh,0feh,0e1h,076h,0feh	; f1e8  ...~..........v.
	defb 0feh,0f0h,00ch,07eh,0feh,0f0h,0aeh,07eh,0feh,0e2h,026h,0feh,0feh,0c1h,0aah,0fch	; f1f8  ...~...~..&.....
	defb 0feh,0c1h,0aah,0fch,0feh,0e0h,026h,0feh,0feh,0f0h,0aeh,0feh,0feh,0f2h,0ach,0feh	; f208  ......&.........
	defb 0feh,0f0h,0aeh,0feh,0fch,0b2h,0aeh,07eh,0fah,0f0h,00eh,0feh,0fch,0e0h,096h,0feh	; f218  .......~........
	defb 000h,000h,000h,000h,0ffh,0ffh,0bfh,0efh,077h,0d7h,09fh,045h,0abh,02eh,0abh,08fh	; f228  ........w..E....
	defb 055h,055h,095h,055h,0aah,0abh,08ah,0aah,055h,055h,085h,055h,0a2h,0aah,0aah,0a2h	; f238  UU.U....UU.U....
	defb 055h,053h,095h,055h,0aah,0a2h,0aah,0aah,000h,000h,000h,000h,0fdh,0fch,0feh,0d3h	; f248  US.U............
	defb 07dh,0f3h,0feh,05fh,0bch,0bah,0eeh,0b3h,059h,055h,056h,05dh,0b0h,0aah,0aah,0cah	; f258  }.._....YUV]....
	defb 059h,055h,05eh,015h,0bch,0aah,0aeh,0aah,05dh,055h,05eh,055h,0ach,08ah,0aah,0aah	; f268  YU^.....]U^U....
	defb 05dh,065h,056h,059h,000h,000h,000h,000h,0ffh,0fch,0ffh,0ffh,0bbh,0fdh,0bfh,0efh	; f278  ]eVY............
	defb 077h,0d5h,055h,077h,0aah,0ach,0eah,0eeh,055h,05dh,0d5h,055h,0b0h,0ach,02ah,0aah	; f288  w.Uw....U].U..*.
	defb 055h,055h,055h,015h,08ah,0ach,0aah,08ah,055h,055h,045h,055h,0a2h,0cch,092h,08ah	; f298  UUU.....UUEU....
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,07eh,0feh,0fch,0feh	; f2a8  ............~...
	defb 0beh,0feh,0feh,0feh,0feh,0fah,0feh,0feh,0feh,0fch,0feh,0feh,0feh,0fch,0feh,0feh	; f2b8  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0fch,0feh,0feh,07eh,0fch	; f2c8  ..............~.
	defb 0feh,0feh,0beh,0feh,0feh,0feh,07eh,07eh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; f2d8  ......~~........
	defb 0fch,0feh,0feh,0feh,000h,000h,000h,000h,02ah,0aah,0aah,0a8h,040h,000h,000h,002h	; f2e8  ........*...@...
	defb 05fh,0ffh,0ffh,0f8h,050h,000h,000h,00ah,053h,0ffh,0ffh,0c8h,054h,000h,000h,02ah	; f2f8  _...P...S...T..*
	defb 051h,0ffh,0f7h,0a8h,055h,0ffh,0ffh,0aah,051h,0ffh,0ffh,0a8h,055h,0ffh,0ffh,0aah	; f308  Q...U...Q...U...
	defb 051h,0ffh,0ffh,0a8h,054h,000h,000h,02ah,052h,0aah,0aah,0a8h,050h,000h,000h,00ah	; f318  Q...T..*R...P...
	defb 001h,047h,088h,000h,0f7h,0ffh,0ffh,043h,06ch,000h,002h,001h,0b5h,05ah,0b5h,003h	; f328  .G.....Cl....Z..
	defb 06eh,0a9h,052h,001h,0b5h,05ah,0b5h,002h,06eh,0c7h,09eh,001h,0bfh,0ffh,0ffh,0c2h	; f338  n.R..Z..n.......
	defb 068h,000h,000h,001h,08ah,0aah,0aah,082h,03dh,096h,059h,040h,0fah,0aah,0aah,083h	; f348  h.......=.Y@....
	defb 07ch,018h,087h,003h,0bfh,0ffh,0ffh,0c3h,078h,000h,000h,001h,0bdh,052h,0cah,082h	; f358  |.......x....R..
	defb 07ah,0b5h,055h,041h,0bdh,056h,0cah,0c2h,070h,008h,00dh,081h,09fh,0ffh,0ffh,0e2h	; f368  z.UA.V..p.......
	defb 050h,000h,000h,001h,038h,0aah,0aah,0a0h,0f5h,096h,059h,043h,0bah,0aah,0aah,0a3h	; f378  P...8.....YC....
	defb 075h,09ch,018h,003h,0bfh,0ffh,0ffh,072h,070h,001h,000h,001h,0aah,0a2h,0cah,0aah	; f388  u......rp.......
	defb 075h,065h,055h,051h,0a8h,0aah,0cah,0b2h,077h,065h,055h,051h,000h,000h,000h,000h	; f398  ueUQ....weUQ....
	defb 000h,000h,000h,002h,000h,000h,000h,001h,000h,000h,000h,00bh,000h,000h,000h,005h	; f3a8  ................
	defb 000h,000h,000h,00bh,000h,000h,000h,007h,000h,000h,000h,02eh,000h,000h,000h,056h	; f3b8  ...............V
	defb 000h,000h,000h,0bdh,000h,000h,000h,05bh,000h,000h,000h,0bbh,000h,000h,001h,077h	; f3c8  .......[.......w
	defb 000h,000h,002h,0efh,000h,000h,001h,0efh,000h,000h,002h,0dfh,000h,000h,005h,0bfh	; f3d8  ................
	defb 000h,000h,00bh,0bfh,000h,000h,007h,07fh,000h,000h,00ah,0ffh,000h,000h,056h,0ffh	; f3e8  ..............V.
	defb 000h,000h,02dh,0ffh,000h,000h,05bh,0ffh,000h,002h,0b7h,0ffh,000h,015h,06fh,0ffh	; f3f8  ..-...[.......o.
	defb 000h,02ah,0efh,0ffh,000h,017h,02fh,0ffh,000h,02bh,037h,0ffh,001h,056h,017h,0ffh	; f408  .*..../..+7..V..
	defb 000h,0bch,017h,0ffh,005h,058h,03bh,0ffh,00ah,0f0h,01bh,0ffh,015h,062h,02bh,0ffh	; f418  .....X;......b+.
	defb 000h,0bbh,0ffh,0ffh,001h,07bh,0ffh,0ffh,000h,0bbh,0ffh,0ffh,000h,07bh,0ffh,0ffh	; f428  .....{.......{..
	defb 000h,0bbh,0ffh,0ffh,001h,07bh,0ffh,0ffh,002h,0f7h,0ffh,0ffh,001h,077h,0ffh,0ffh	; f438  .....{.......w..
	defb 000h,0f7h,0ffh,0ffh,001h,077h,0ffh,0ffh,000h,0f7h,0ffh,0ffh,001h,0efh,0ffh,0ffh	; f448  .....w..........
	defb 002h,0efh,0ffh,0ffh,001h,0efh,0ffh,0ffh,002h,0efh,0ffh,0ffh,005h,0dfh,0ffh,0ffh	; f458  ................
	defb 00bh,0dfh,0ffh,0ffh,015h,0dfh,0ffh,0ffh,00bh,0bfh,0ffh,0ffh,017h,0bfh,0ffh,0ffh	; f468  ................
	defb 00bh,0bfh,0ffh,0ffh,017h,07fh,0ffh,0ffh,02fh,07fh,0ffh,0ffh,017h,07fh,0ffh,0ffh	; f478  ......../.......
	defb 02eh,0ffh,0ffh,0ffh,05eh,0ffh,0ffh,0ffh,03dh,0ffh,0ffh,0ffh,05dh,0ffh,0ffh,0ffh	; f488  ....^...=...]...
	defb 0bbh,0ffh,0ffh,0ffh,07bh,0ffh,0ffh,0ffh,0f7h,0ffh,0ffh,0ffh,077h,0ffh,0ffh,0ffh	; f498  ....{.......w...
	defb 0efh,0ffh,0ffh,0ffh,0efh,0ffh,0ffh,0ffh,0dfh,0ffh,0ffh,0ffh,0bfh,0ffh,0ffh,0ffh	; f4a8  ................
	defb 0bfh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f4b8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f4c8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f4d8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f4e8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f4f8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f508  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f518  ................
	defb 000h,02eh,0ffh,0ffh,000h,01eh,0ffh,0ffh,000h,0aeh,0ffh,0ffh,000h,056h,0ffh,0ffh	; f528  .............V..
	defb 000h,02eh,0ffh,0ffh,000h,016h,0ffh,0ffh,000h,02eh,0ffh,0ffh,000h,056h,0ffh,0ffh	; f538  .............V..
	defb 000h,02eh,0ffh,0ffh,000h,05eh,0ffh,0ffh,000h,0aeh,0ffh,0ffh,000h,05eh,0ffh,0ffh	; f548  .....^.......^..
	defb 000h,02eh,0ffh,0ffh,000h,01eh,0ffh,0ffh,000h,03dh,0ffh,0ffh,000h,05dh,0ffh,0ffh	; f558  .........=...]..
	defb 000h,0adh,0ffh,0ffh,000h,05dh,0ffh,0ffh,000h,03dh,0ffh,0ffh,000h,05dh,0ffh,0ffh	; f568  .....]...=...]..
	defb 000h,0bdh,0ffh,0ffh,000h,05dh,0ffh,0ffh,000h,03dh,0ffh,0ffh,000h,05dh,0ffh,0ffh	; f578  .....]...=...]..
	defb 000h,0bdh,0ffh,0ffh,000h,05bh,0ffh,0ffh,000h,0bbh,0ffh,0ffh,000h,07bh,0ffh,0ffh	; f588  .....[.......{..
	defb 000h,0bbh,0ffh,0ffh,000h,07bh,0ffh,0ffh,000h,0bbh,0ffh,0ffh,001h,07bh,0ffh,0ffh	; f598  .....{.......{..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f5a8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f5b8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,0f0h,000h	; f5c8  ................
	defb 000h,006h,018h,000h,000h,00dh,0ech,000h,000h,00bh,034h,000h,000h,00ah,074h,000h	; f5d8  ..........4...t.
	defb 000h,00ah,0d4h,000h,000h,00bh,0b4h,000h,000h,00dh,0ech,000h,000h,006h,018h,000h	; f5e8  ................
	defb 000h,003h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f5f8  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f608  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; f618  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f628  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f638  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f648  ................
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h,03eh,0cfh,0e6h,0f4h,040h,0c0h,004h,002h	; f658  ........>...@...
	defb 054h,0dbh,066h,092h,054h,0dah,046h,022h,054h,09ah,066h,092h,056h,099h,062h,0b2h	; f668  T.f.T.F"T.f.V.b.
	defb 046h,0dbh,022h,000h,054h,0dbh,046h,022h,054h,0dbh,046h,032h,052h,0c9h,026h,090h	; f678  F.".T.F"T.F2R.&.
	defb 056h,0dbh,046h,0a2h,054h,043h,046h,032h,054h,09ah,046h,082h,044h,0dbh,022h,092h	; f688  V.F.TCF2T.F.D.".
	defb 054h,0d3h,066h,022h,040h,0c0h,006h,002h,03ah,0dfh,056h,0cch,000h,000h,000h,000h	; f698  T.f"@...:.V.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; f6a8  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,040h,000h,000h,000h	; f6b8  ............@...
	defb 03ch,0ffh,0e1h,0fch,040h,000h,000h,002h,04bh,0b6h,0d3h,03ah,053h,096h,05ah,072h	; f6c8  <...@...K..:S.Zr
	defb 05dh,0b6h,099h,0eah,04eh,017h,053h,08ah,043h,066h,0ceh,062h,011h,078h,09ch,06ah	; f6d8  ]...N.S.Cf.b.x.j
	defb 018h,0deh,079h,048h,05ah,0d7h,082h,06ah,059h,0b5h,0e3h,06ah,049h,0efh,06bh,048h	; f6e8  ..yHZ..jY..jI.kH
	defb 042h,075h,0d9h,06ah,05bh,01eh,0c3h,02ah,05ah,067h,0bbh,062h,058h,0e1h,09ch,06ah	; f6f8  Bu.j[..*Zg.bX..j
	defb 013h,0d6h,047h,06ah,045h,032h,0d3h,08ah,05eh,0b2h,0c8h,0eah,059h,0a6h,052h,072h	; f708  ..GjE2..^...Y.Rr
	defb 043h,0b6h,0dbh,01ah,040h,000h,000h,002h,03ch,0e3h,0ffh,0fch,003h,000h,000h,000h	; f718  C...@...<.......
	defb 000h,004h,000h,000h,03fh,0f9h,0ffh,0fch,040h,000h,000h,002h,053h,049h,096h,0dah	; f728  ....?...@...SI..
	defb 05bh,06dh,026h,0b2h,04dh,06dh,0b2h,062h,046h,06dh,0b2h,0cah,051h,069h,0b5h,09ah	; f738  [m&.Mm.bFm..Qi..
	defb 059h,0adh,0b0h,01ah,058h,0cdh,0b6h,052h,05ah,06dh,02ch,0dah,01bh,035h,098h,0cah	; f748  Y...X..RZm,..5..
	defb 05bh,011h,0b2h,098h,05bh,04dh,066h,0d8h,059h,066h,0c6h,0d0h,05bh,069h,092h,098h	; f758  [...[Mf.Yf..[i..
	defb 053h,023h,016h,0c0h,053h,066h,0d6h,0d8h,043h,06ch,066h,0dah,05bh,059h,036h,052h	; f768  S#..Sf..Clf.[Y6R
	defb 04bh,031h,098h,0c2h,04bh,045h,084h,0dah,05ah,0cdh,0a6h,0d2h,059h,08ch,0b3h,05ah	; f778  K1..KE..Z...Y..Z
	defb 05bh,02dh,0b1h,00ah,016h,025h,0b4h,0dah,00ch,065h,036h,062h,019h,06dh,092h,032h	; f788  [-...%...e6b.m.2
	defb 053h,06dh,0b6h,09ah,040h,000h,000h,002h,03ch,0ffh,0fbh,0fch,000h,000h,004h,000h	; f798  Sm..@...<.......
	defb 000h,000h,000h,000h,0f7h,0f3h,0f7h,0f3h,0f5h,0f5h,0f5h,0f5h,0a2h,0f2h,0a2h,0f2h	; f7a8  ................
	defb 000h,000h,000h,000h,07fh,07fh,073h,07fh,05fh,03fh,05fh,03fh,02ah,055h,02ah,055h	; f7b8  ......s._?_?*U*U
	defb 000h,000h,000h,000h,0f2h,0f5h,0f3h,0f5h,0f5h,0f3h,0f5h,0f3h,0a2h,0f2h,0a2h,0f2h	; f7c8  ................
	defb 000h,000h,000h,000h,07fh,07fh,07ch,07fh,03fh,05fh,03eh,05fh,045h,025h,055h,025h	; f7d8  ......|.?_>_E%U%
	defb 000h,000h,000h,000h,0f7h,0f3h,0f7h,0a3h,0f5h,0f5h,0f5h,0c5h,0a2h,0f2h,0a2h,0f2h	; f7e8  ................
	defb 000h,000h,000h,000h,07ch,07ch,07fh,07fh,05fh,03fh,05fh,03fh,02ah,055h,028h,055h	; f7f8  ....||.._?_?*U(U
	defb 000h,000h,000h,000h,073h,0f5h,0f3h,0f5h,0f5h,0f3h,0f5h,0f3h,0a2h,0f2h,0a2h,0f2h	; f808  ....s...........
	defb 000h,000h,000h,000h,07bh,067h,07fh,07fh,03ch,04fh,03eh,05fh,055h,025h,055h,025h	; f818  ....{g..<O>_U%U%
	defb 000h,000h,000h,000h,0f7h,0f3h,0f7h,0f3h,0f5h,0f5h,0f5h,0f5h,0a2h,0f2h,0a2h,0f2h	; f828  ................
	defb 000h,000h,000h,000h,07dh,0cfh,0c7h,0bfh,059h,0ffh,0f3h,08fh,027h,094h,0f5h,015h	; f838  ....}...Y...'...
	defb 007h,0ffh,0f6h,000h,0f7h,0a2h,0f7h,079h,0f7h,0ffh,0f5h,0bbh,0a7h,0ffh,0fah,018h	; f848  .......y........
	defb 007h,08fh,0ffh,040h,077h,027h,0ffh,0cfh,037h,077h,0ffh,0efh,047h,021h,011h,0e5h	; f858  ...@w'..7w..G!..
	defb 007h,0aeh,0eeh,0e0h,0fbh,0aah,0aah,0f3h,0fbh,0ach,0eeh,0f5h,0a3h,0b2h,091h,0f2h	; f868  ................
	defb 007h,0dch,0bfh,0f0h,077h,0e2h,0bfh,0f7h,057h,0feh,03fh,0f7h,027h,037h,0f9h,055h	; f878  ....w...W.?.'7.U
	defb 007h,0ffh,0ffh,0f0h,077h,02bh,0feh,055h,0f3h,0ffh,0f3h,0f7h,0a8h,07fh,0cdh,0eah	; f888  ....w+.U........
	defb 000h,000h,000h,000h,07bh,067h,07fh,07fh,03ch,04fh,03eh,05fh,055h,025h,055h,025h	; f898  ....{g..<O>_U%U%

; ----------------------------------------------------------------------
; DATOS textos_de_los_creditos: JOSE MANUEL MUÑOZ, GRAFISTA, ROBERTO P ACEBES,
;   MUSICO y GOMINOLAS
;   0xf8a8..0xf8e5  (61 bytes)
DATA_textos_de_los_creditos:
	defb 009h,00fh,013h,004h,020h,00ch,000h,00dh,015h,004h,00bh,020h,00ch,015h,00eh,00fh	; f8a8  .... ...... ....
	defb 01ah,0ffh,006h,012h,000h,005h,008h,013h,014h,000h,0ffh,012h,00fh,001h,004h,012h	; f8b8  ................
	defb 014h,00fh,020h,010h,020h,000h,002h,004h,001h,004h,013h,0ffh,00ch,015h,013h,008h	; f8c8  .. . ...........
	defb 002h,00fh,0ffh,006h,00fh,00ch,008h,00dh,00fh,00bh,000h,013h,0ffh	; f8d8  .............

; ----------------------------------------------------------------------
; DATOS relleno_F8E5: Lo que habia en la memoria al grabar la cinta: se lee
;   cont
;   0xf8e5..0xf900  (27 bytes)
DATA_relleno_F8E5:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,063h,06fh,06eh,074h,00dh,000h	; f8e5  ..........cont..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,06ch	; f8f5  ..........l

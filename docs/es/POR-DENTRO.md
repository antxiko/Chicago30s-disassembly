# Por dentro

## Las cifras

| | |
|---|---|
| Volcado | sha1 `6d808a2b7e905953ce9c51399c75cc7315c1ac58` |
| Bytes en los listados | 52.022 |
| Código | 11.442 bytes |
| Datos, todos con nombre | 40.580 bytes |
| Instrucciones | 5.778, comentadas 5.128: el 88,8 % |

Reensamblados, los nueve listados dan **la cinta entera, byte a byte**.

A mano van los nombres de las rutinas, de las variables y de los datos, y más de trescientos comentarios. Los demás los escribe un programa nuestro a partir de esos nombres.

## Los listados

| | |
|---|---|
| `topo.asm` | la presentación de Topo Soft |
| `cargador.asm`, `cargador2.asm`, `prueba.asm`, `ranuras.asm` | buscar los 64 KB de RAM y quitar el BASIC de en medio |
| `lectura.asm` | leer los cinco bloques grandes |
| `portada.asm` | la pantalla de carga |
| `graficos.asm` | el teatro y el mapa de las calles |
| `juego.asm` | el programa |

![la presentación](../imagenes/presentacion.gif)

## Todo es dibujo

El juego **no usa ni un sprite** del MSX. En cada vuelta pinta la escena entera en la memoria: decorado, gánsteres, balas y protagonista. Luego la manda completa a la pantalla. Así salen unas once imágenes por segundo.

![el teatro vacío](../imagenes/teatro.png)

*El teatro solo se pinta una vez. Después no se tocan más que el hueco del centro y las butacas del público.*

## 52 piezas

![las 52 piezas](../imagenes/piezas.png)

Cada calle es una rejilla de cuatro piezas de alto, de 32 por 32 puntos cada una. El mapa guarda un byte por pieza.

## Prepararlo todo antes

El decorado avanza de dos en dos puntos. Correr un dibujo dos puntos es lento, así que **lo hace antes de empezar**: de cada pieza de la calle guarda tres copias, corridas 2, 4 y 6 puntos. Solo caben 22 piezas distintas, y por eso ninguna calle usa más.

Las rutinas que las copian a la pantalla no tienen bucles: están **escritas 32 veces seguidas**, una por línea. Ocupan casi 900 bytes, pero ganan tiempo. Y como les faltan registros, guardan un número en el puntero de pila, SP.

| En `juego.asm` | |
|---|---|
| `una_vuelta` (0x80FA) | una vuelta entera de la partida |
| `corre_las_piezas` (0x8244) | preparar las piezas corridas de la calle |
| `pieza_en_su_sitio` (0x8313) | pintar una pieza, sin un solo bucle |
| `pinta_una_figura` (0x871A) | pintar una figura con su máscara |
| `mueve_a_los_enemigos` (0x8919) | mover a los gánsteres |
| `el_coche_de_los_gansteres` (0x8E21) | el coche de los gánsteres |
| `choques` (0x8FD4) | quién toca a quién |
| `mueve_al_protagonista` (0x9359) | mover al protagonista |
| `saca_enemigos` (0x96FA) | sacar enemigos |
| `pinta_las_balas` (0x9ACA) | pintar las balas, menos una |
| `una_vida_menos` (0x9B2C) | quitar una vida |
| `pinta_al_publico` (0x9B56) | el público de las butacas |
| `pinta_el_decorado` (0x9D26) | correr el decorado |
| `vidas_infinitas` (0xA2E0) | el truco de las vidas |
| `a_la_pantalla` (0xA302) | mandar la escena a la pantalla |
| `musica_del_principio` (0xA846) | la canción |


## Comprobado

- Los mapas de esta web, contra la pantalla del juego: ni un punto distinto en dieciséis sitios de las cuatro calles.
- La pantalla de carga, igual.
- El paso de una calle a otra, la vuelta al menú, el muro, la bomba, los dos coches y las vidas.
- El truco, la bala invisible, el disparo perdido y el cambio de la cinta inglesa.

**Sin comprobar:** no lo hemos probado en un MSX de verdad, ni con joystick. No hemos jugado una partida entera: a cada momento se ha llegado cambiando la memoria. Y nadie ha oído estos sonidos al lado de los originales.

## Rehacerlo

Pon tu cinta en la raíz como `chicago.tsx` y ejecuta `make`. Con la BIOS de un MSX1 en la variable `MSX_BIOS`, `make imagenes`, `make gif`, `make sonidos` y `make test_juego` rehacen lo demás.

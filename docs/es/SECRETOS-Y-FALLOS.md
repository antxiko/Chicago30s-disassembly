# Secretos y fallos

## Truco: vidas infinitas

Durante la partida, mantén pulsada la **V** y pulsa la **H**. El juego se queda en pausa, porque la H es la pausa. Suelta las dos y pulsa cualquier otra tecla para seguir. Desde ese momento mueres igual, pero **no se va ningún espectador**.

Si lo repites, se quita.

*Comprobado en el emulador, con las teclas.* El truco es curioso por dentro: el juego **cambia una de sus propias instrucciones** (0x9B2F), la que resta la vida, por otra que no hace nada.

## La bala que no se ve

Los gánsteres pueden tener cuatro balas en el aire. El juego **mueve ocho balas**, las cuatro tuyas y las cuatro suyas, pero al pintarlas **solo cuenta hasta siete** (`pinta_las_balas`, 0x9ACA).

Así que la cuarta bala de ellos vuela, y mata, **sin que se vea nada**. Solo pasa cuando ya hay otras tres en marcha, justo cuando más lío hay. Si alguna vez juraste que no te había dado nadie, a lo mejor tenías razón.

*Comprobado: con una bala puesta en ese hueco, la pantalla es idéntica a la de no haber bala, y mata lo mismo.*

## La bomba estropea un disparo

Al tirar una bomba, el juego deja puesto un aviso de "bala reservada" y se le olvida quitarlo. El siguiente enemigo asomado que dispara se lo encuentra, y **su bala no sale**: los datos acaban escritos encima de los tuyos. No se nota nada raro, pero te has ahorrado un tiro.

## No hay final

![acaba la cuarta calle](../imagenes/acaba_el_juego.gif)

*Se le pone cerca del final de la cuarta calle.* Llegas, la escena se deshace... y vuelve el menú. Ni un mensaje. Es lo mismo que pasa al quedarte sin vidas:

![se acaba la partida](../imagenes/se_acaba_la_partida.gif)

*Una bala, con la última vida.*

## Iban a ser seis calles

El juego tiene una lista de dibujos para preparar cada calle. Hay cuatro listas completas y **dos más casi vacías** (0xA4E6), y el programa sabe elegirlas. Pero no hay mapa para la quinta ni para la sexta.

## La cinta inglesa es más fácil

En 1989 US Gold sacó el juego en inglés. Hemos comparado las dos cintas byte a byte, y además de los textos cambian dos cosas:

- **Tocar a un gánster ya no mata.** Solo mata el coche. En la española, rozar a cualquiera te cuesta una vida.
- **Las balas son un poco más grandes**, para que se vean mejor.

La bala invisible sigue ahí.

Esa cinta inglesa acabó también en Italia: la revista *Super MSX* publicó en octubre de 1989 un juego llamado *Gangster* que es este, con los créditos **borrados** y las pintadas de "topo" tapadas.

## Ammonia Avenue

Es la calle que sale en los 15 letreros. También es el título de un disco de The Alan Parsons Project, de 1984. *Si es un guiño, la cinta no lo dice.*

Y en las paredes hay **40 pintadas con el logotipo de Topo**.

## Restos del Spectrum

- La pantalla de carga, los colores y la forma de leer la cinta son los del Spectrum, traducidos sobre la marcha.
- Queda un trozo de rutina que mira los colores de la pantalla en 0x5800, **donde están en un Spectrum**. En un MSX ahí no hay ninguna pantalla. Nadie la llama.

## Si la cinta falla, no te enteras

El cargador lee cinco bloques y **no mira si han salido bien**. Con un error de lectura, el juego arranca igual, con lo que haya llegado.

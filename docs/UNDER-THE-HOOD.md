# Under the hood

## The numbers

| | |
|---|---|
| Dump | sha1 `6d808a2b7e905953ce9c51399c75cc7315c1ac58` |
| Bytes in the listings | 52,022 |
| Code | 11,442 bytes |
| Data, all of it named | 40,580 bytes |
| Instructions | 5,778, 5,128 of them commented: 88.8% |

Reassembled, the nine listings give **the whole tape, byte for byte**.

The names of the routines, the variables and the data were written by hand, and so were over three hundred comments. The rest are written by a program of ours from those names.

## The listings

| | |
|---|---|
| `topo.asm` | the Topo Soft intro |
| `cargador.asm`, `cargador2.asm`, `prueba.asm`, `ranuras.asm` | finding the 64 KB of RAM and getting BASIC out of the way |
| `lectura.asm` | reading the five big blocks |
| `portada.asm` | the loading screen |
| `graficos.asm` | the theatre and the map of the streets |
| `juego.asm` | the program |

![the intro](imagenes/presentacion.gif)

## Everything is drawn

The game **does not use a single MSX sprite**. On every turn it paints the whole scene in memory: scenery, gangsters, bullets and player. Then it sends all of it to the screen. That gives about eleven pictures per second.

![the empty theatre](imagenes/teatro.png)

*The theatre is painted only once. After that nothing changes but the hole in the middle and the seats of the audience.*

## 52 pieces

![the 52 pieces](imagenes/piezas.png)

Each street is a grid four pieces high, each piece 32 by 32 pixels. The map keeps one byte per piece.

## Everything ready beforehand

The scenery moves two pixels at a time. Shifting a drawing by two pixels is slow, so **the game does it before starting**: for every piece in the street it keeps three copies, shifted by 2, 4 and 6 pixels. Only 22 different pieces fit, and that is why no street uses more.

The routines that copy them to the screen have no loops: they are **written out 32 times in a row**, once per line. They take almost 900 bytes, but they save time. And as they are short of registers, they keep a number in the stack pointer, SP.

| In `juego.asm` | |
|---|---|
| `una_vuelta` (0x80FA) | one whole turn of the game |
| `corre_las_piezas` (0x8244) | preparing the shifted pieces of the street |
| `pieza_en_su_sitio` (0x8313) | painting a piece, without a single loop |
| `pinta_una_figura` (0x871A) | painting a figure with its mask |
| `mueve_a_los_enemigos` (0x8919) | moving the gangsters |
| `el_coche_de_los_gansteres` (0x8E21) | the gangsters' car |
| `choques` (0x8FD4) | who touches whom |
| `mueve_al_protagonista` (0x9359) | moving the player |
| `saca_enemigos` (0x96FA) | sending enemies in |
| `pinta_las_balas` (0x9ACA) | painting the bullets, all but one |
| `una_vida_menos` (0x9B2C) | taking a life |
| `pinta_al_publico` (0x9B56) | the audience in the seats |
| `pinta_el_decorado` (0x9D26) | scrolling the scenery |
| `vidas_infinitas` (0xA2E0) | the lives cheat |
| `a_la_pantalla` (0xA302) | sending the scene to the screen |
| `musica_del_principio` (0xA846) | the song |


## Checked

- The maps on this site against the game's own screen: not one different pixel in sixteen places across the four streets.
- The loading screen, likewise.
- Going from one street to the next, the return to the menu, the wall, the bomb, both cars and the lives.
- The cheat, the invisible bullet, the lost shot and the change in the English tape.

**Not checked:** we have not tried it on a real MSX, nor with a joystick. We have not played a whole game: each moment was reached by changing the memory. And nobody has heard these sounds next to the originals.

## Rebuilding it

Put your tape in the root as `chicago.tsx` and run `make`. With an MSX1 BIOS in the `MSX_BIOS` variable, `make imagenes`, `make gif`, `make sonidos` and `make test_juego` rebuild the rest.

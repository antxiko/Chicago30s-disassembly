# Secrets and bugs

## Cheat: infinite lives

During the game, hold down **V** and press **H**. The game pauses, because H is the pause key. Let go of both and press any other key to go on. From then on you still die, but **no spectator leaves**.

Do it again and it is switched off.

*Checked on the emulator, with the keys.* The cheat is curious on the inside: the game **changes one of its own instructions** (0x9B2F), the one that takes a life away, for another that does nothing.

## The bullet you cannot see

The gangsters can have four bullets in the air. The game **moves eight bullets**, your four and their four, but when painting them **it only counts to seven** (`pinta_las_balas`, 0x9ACA).

So their fourth bullet flies, and kills, **with nothing to be seen**. It only happens when three others are already on their way, just when things are busiest. If you ever swore that nobody had hit you, you may have been right.

*Checked: with a bullet placed in that slot, the screen is identical to the one with no bullet, and it kills just the same.*

## The bomb spoils a shot

When you drop a bomb, the game sets a "bullet reserved" flag and forgets to clear it. The next enemy who shoots from a window finds it set, and **his bullet never comes out**: its data ends up written over yours. You notice nothing odd, but you have been spared a shot.

## There is no ending

![the fourth street ends](imagenes/acaba_el_juego.gif)

*Placed near the end of the fourth street.* You get there, the scene falls apart... and the menu comes back. Not one message. It is the same thing that happens when you run out of lives:

![the game is over](imagenes/se_acaba_la_partida.gif)

*One bullet, on the last life.*

## There were going to be six streets

The game has a list of drawings to prepare for each street. There are four full lists and **two more that are almost empty** (0xA4E6), and the program knows how to pick them. But there is no map for a fifth or a sixth street.

## The English tape is easier

In 1989 US Gold released the game in English. We have compared the two tapes byte by byte, and besides the texts two things change:

- **Touching a gangster no longer kills.** Only the car does. On the Spanish tape, brushing against anyone costs you a life.
- **The bullets are slightly bigger**, so they are easier to see.

The invisible bullet is still there.

That English tape ended up in Italy too: in October 1989 the magazine *Super MSX* published a game called *Gangster* which is this one, with the credits **erased** and the "topo" graffiti covered up.

## Ammonia Avenue

That is the street named on the 15 signs. It is also the title of a 1984 record by The Alan Parsons Project. *If it is a nod to it, the tape does not say so.*

And on the walls there are **40 graffiti with the Topo logo**.

## Spectrum leftovers

- The loading screen, the colours and the way the tape is read are the Spectrum's, translated on the fly.
- A piece of a routine remains that looks at the screen colours at 0x5800, **where a Spectrum keeps them**. On an MSX there is no screen there. Nothing calls it.

## If the tape fails, nobody tells you

The loader reads five blocks and **never checks whether they came through properly**. After a reading error the game starts anyway, with whatever has arrived.

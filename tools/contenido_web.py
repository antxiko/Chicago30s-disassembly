#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = "Chicago 30's"
EDITOR = 'Topo Soft'
ANIO = 1988
REPOSITORIO = 'https://github.com/antxiko/Chicago30s-disassembly'
SHA1 = '6d808a2b7e905953ce9c51399c75cc7315c1ac58'
TAM = 52022
CODIGO = 11442
DATOS = 40580
RUTINAS = 705
INSTRUCCIONES = 5778
COMENTARIOS = 5128


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': "<em>Chicago 30's</em> es un juego de Topo Soft de 1988 para MSX. Todos los derechos sobre el juego siguen siendo de sus "
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': "<em>Chicago 30's</em> is a 1988 Topo Soft game for the MSX. All rights in the game remain with their holders. This is "
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': "Chicago 30's - desensamblado comentado",
        'claim': 'Una de g&aacute;nsteres que se juega <b>en el escenario de un teatro</b>: tus vidas son los espectadores. Con '
                 '<b>las cuatro calles enteras</b>, <b>el truco de las vidas infinitas</b> y <b>una bala que mata sin verse</b>.',
        'ficha': ['Topo Soft - <b>1988</b>',
                  '<b>un</b> jugador',
                  '<b>cinta</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>6d808a2b...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': "Chicago 30's - commented disassembly",
        'claim': 'A gangster story played <b>on a theatre stage</b>: your lives are the audience. With <b>the four streets, '
                 'whole</b>, <b>the infinite lives cheat</b> and <b>a bullet that kills unseen</b>.',
        'ficha': ['Topo Soft - <b>1988</b>', '<b>one</b> player', '<b>tape</b>', '<b>MSX</b>, 64 KB', 'Dump <b>6d808a2b...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'data</b> or from <b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html', 'EL-JUEGO.html', 'The game', 'El juego', 'keys, lives and moves', 'teclas, vidas y movimientos'),
  ('THE-STREETS.html',
   'LAS-CALLES.html',
   'The streets',
   'Las calles',
   'the four, from end to end',
   'las cuatro, de punta a punta'),
  ('THE-GANGSTERS.html',
   'LOS-GANSTERES.html',
   'The gangsters',
   'Los g&aacute;nsteres',
   'on foot, at windows and by car',
   'a pie, en las ventanas y en coche'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'a song and a shot', 'una canci&oacute;n y un disparo'),
  ('THE-TEXTS.html', 'LOS-TEXTOS.html', 'The texts', 'Los textos', 'everything it says, translated', 'todo lo que dice')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'endless lives and the unseen bullet',
   'vidas infinitas y la bala que no se ve')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'how it is made', 'c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_carga.png'

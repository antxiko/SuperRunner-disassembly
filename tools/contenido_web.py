#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Super Runner'
EDITOR = 'Pony Canyon'
ANIO = 1987
REPOSITORIO = 'https://github.com/antxiko/SuperRunner-disassembly'
SHA1 = '3202af113265e67e130a0b948dc167a9f9e9cc79'
TAM = 131072
CODIGO = 29092
DATOS = 101980
RUTINAS = 1301
INSTRUCCIONES = 16568
COMENTARIOS = 7432


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Super Runner</em> es un juego de Pony Canyon de 1987 para MSX. Todos los derechos sobre el juego siguen siendo de '
       'sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Super Runner</em> is a 1987 Pony Canyon game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Super Runner (MSX2) - desensamblado comentado',
        'claim': 'Dos corredores, una pelota y una meta: gana quien la cruce con ella. Aqu&iacute; est&aacute;n <b>las veintiuna '
                 'etapas enteras</b>, las veinte claves y c&oacute;mo se le gana al ordenador. Y lo que no cuenta: <b>una etapa '
                 'que solo se juega con clave</b>, las teclas de los programadores y que, al final, <b>la chica puede besar a tu '
                 'rival</b>.',
        'ficha': ['&copy; <b>Pony Canyon</b>',
                  '<b>Miki &amp; Fujiwara Production</b>',
                  '<b>MSX2</b>, <b>128 KB</b>',
                  'Volcado <b>3202af11...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Super Runner (MSX2) - commented disassembly',
        'claim': 'Two runners, a ball and a goal: whoever crosses it with the ball wins. Here are <b>the twenty-one stages, '
                 'whole</b>, the twenty passwords and how to beat the computer. And what it does not tell: <b>a stage you can '
                 "only play with a password</b>, the programmers' keys and that, at the end, <b>the girl may kiss your "
                 'rival</b>.',
        'ficha': ['&copy; <b>Pony Canyon</b>',
                  '<b>Miki &amp; Fujiwara Production</b>',
                  '<b>MSX2</b>, <b>128 KB</b>',
                  'Dump <b>3202af11...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the ROM's own data</b> "
                 'or from <b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'what it is about, the controls and how you lose',
   'de qu&eacute; va, los controles y c&oacute;mo se pierde'),
  ('THE-STAGES.html', 'LAS-ETAPAS.html', 'The stages', 'Las etapas', 'all twenty-one, whole', 'las veintiuna, enteras'),
  ('THE-RIVAL.html',
   'EL-RIVAL.html',
   'The rival',
   'El rival',
   'how the computer thinks and how to beat it',
   'c&oacute;mo piensa el ordenador y c&oacute;mo se le gana'),
  ('THE-THINGS.html',
   'LOS-OBJETOS.html',
   'The things',
   'Los objetos',
   'a weapon for the one behind and a trap for the one in front',
   'un arma para el que va detr&aacute;s y una trampa para el que va delante'),
  ('THE-ENEMIES.html', 'LOS-ENEMIGOS.html', 'The enemies', 'Los enemigos', 'all of them, stage by stage', 'todos, etapa a etapa'),
  ('THE-PASSWORDS.html',
   'LAS-CLAVES.html',
   'The passwords',
   'Las claves',
   'the twenty, and where they lead',
   'las veinte, y a d&oacute;nde llevan'),
  ('THE-SCREENS.html',
   'LAS-PANTALLAS.html',
   'The screens',
   'Las pantallas',
   'the runner, the title and the ending',
   'el corredor, el t&iacute;tulo y el final'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'nine tunes and sixteen noises',
   'nueve m&uacute;sicas y diecis&eacute;is ruidos')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the hidden stage, the secret keys and the other ending',
   'la etapa escondida, las teclas secretas y el otro final')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'the figures and who signs it',
   'las cifras y qui&eacute;n lo firma')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'

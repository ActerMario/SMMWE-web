/// @description Final del aniversario (rm_victory de la 3.6.0): Mario llega hasta la princesa y salen los autores
audio_stop_all()
snd3dw_play(snd_music_ending, 0, false)
t = 0
px_m = 16
beso = 0
sig = 120
nubes = 0
negro = 0
sube = 0
fase = 0
linea = aniv_creditos()
alto = 0
for (var i = 0; i < array_length(linea); i++) alto += linea[i][3]
global.powerup = 0
if (global.apariencia == 3) global.apariencia = 2   // (New no tiene estos sprites; el último nivel es de World)
s_walk = scr_mariowalk()
s_idle = scr_marioidle()
secreto = 0   // entre las 3 y las 4 de la madrugada, otra cosa después de los créditos

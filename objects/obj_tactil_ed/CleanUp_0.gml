audio_stop_sound(s3dw_snd_NSMBU_editor_sky)
var _v = global.musica_voces
for (var _i = 0; _i < array_length(_v); _i++) if (audio_is_playing(_v[_i][0])) audio_sound_gain(_v[_i][0], _v[_i][1] * global.vol_musica, 200)

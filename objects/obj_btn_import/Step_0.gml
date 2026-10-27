// Tras importar: cuando el fundido a negro termina se recarga la sala (y vuelve a aparecer)
if (reiniciar && obj_persistent.done >= 1)
{
    global.import_toast = true
    with (obj_persistent) { mode = 0; done = 0 }
    room_restart()
    exit
}
// Web: esperar a que el navegador termine de leer el archivo elegido
if (!esperando)
    exit
var _r = web_import_result()
if (_r == "")
    exit
esperando = false
if (_r == chr(1))
    exit
var _salto = string_pos("\n", _r)
var _nombre = filename_name(string_copy(_r, 1, _salto - 1))
var _datos = string_trim(string_delete(_r, 1, _salto))
if (string_pos(".swe", string_lower(_nombre)) != string_length(_nombre) - 3)
    _nombre += ".swe"
// Comprobación básica: un .swe es base64 + hash de 40 caracteres
if (string_length(_datos) < 41)
{
    audio_play_sound(snd_wrong, 0, false)
    scr_toast(1, scr_language(103))
    exit
}
SaveStringToFile(global.directorio + _nombre, _datos)
if (LoadJSONFromFile(global.directorio + _nombre) == 0)
{
    web_file_delete(global.directorio + _nombre)
    audio_play_sound(snd_wrong, 0, false)
    scr_toast(1, scr_language(103))
    exit
}
importado()

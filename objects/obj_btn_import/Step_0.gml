// Tras importar: cuando el fundido a negro termina se recarga la sala (y vuelve a aparecer)
if (reiniciar && obj_persistent.done >= 1)
{
    global.import_toast = (global.repara_aviso == "")
    with (obj_persistent) { mode = 0; done = 0 }
    room_restart()
    exit
}
if (roto != "" && !instance_exists(obj_ventana_verificar))   // ha dicho que no
{
    web_file_delete(global.directorio + "_importado.tmp")
    roto = ""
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
    snd3dw_play(snd_wrong, 0, false)
    scr_toast(1, scr_language(103))
    exit
}
// Se mira en un archivo aparte: si está dañado no debe pisar un nivel que se llame igual
SaveStringToFile(global.directorio + "_importado.tmp", _datos)
if (nivel_roto(LoadJSONFromFile(global.directorio + "_importado.tmp")))
{
    // Dañado: se ofrece arreglarlo. Si no se quiere o no se puede, no se queda
    roto = _nombre
    snd3dw_play(snd_wrong, 0, false)
    repara_pregunta(function() {
        var _ok = (repara_guardado(roto, "_importado.tmp") != "")
        web_file_delete(global.directorio + "_importado.tmp")
        roto = ""
        if (_ok) importado()
    })
    exit
}
web_file_delete(global.directorio + "_importado.tmp")
SaveStringToFile(global.directorio + _nombre, _datos)
importado()

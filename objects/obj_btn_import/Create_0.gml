/// @description Guardabot: importar un nivel .swe (como en SMM:WE 3.5.1)
image_speed = 0
esperando = false

// Al importar hay un fundido: se oscurece, se recarga el Guardabot con el nivel nuevo y aparece
reiniciar = false
importado = function() {
    reiniciar = true
    with (obj_persistent) { mode = 1; done = 0 }
}
// El aviso de "Nivel descargado" se muestra después de recargar la sala
if (variable_global_exists("import_toast") && global.import_toast)
{
    global.import_toast = false
    scr_toast(0, scr_language(178))
}

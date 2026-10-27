if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (esperando || reiniciar || instance_exists(obj_settings_panel) || (instance_exists(obj_guardabot) && obj_guardabot.active != 1) || instance_exists(obj_gb_level) || instance_exists(obj_edit_menu))
    exit
audio_play_sound(snd_aceptar, 0, false)
if IS_WEB
{
    // En el navegador el selector de archivos lo abre la extensión WebImport
    web_import_start()
    esperando = true
}
else
{
    var _ruta = get_open_filename("SMM:WE (*.swe)|*.swe", "")
    if (_ruta != "")
    {
        if (!directory_exists(global.directorio))
            directory_create(global.directorio)
        file_copy(_ruta, global.directorio + filename_name(_ruta))
        importado()
    }
}

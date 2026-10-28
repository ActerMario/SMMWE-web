var antes = hover
var _bloq = (modo == 0 && instance_exists(obj_gb_level) && obj_gb_level.user != global.my1)
hover = (!_bloq && obj_guardabot.active == 1 && mouse_x >= x && mouse_y >= y && mouse_x < x + 109 && mouse_y < y + 21)
if (hover && !antes)
{
    audio_stop_sound(snd_panel_right_move)
    audio_play_sound(snd_panel_right_move, 0, false)
}
if (!hover || !mouse_check_button_pressed(mb_left) || req != -1 || global.levelguardabot == "")
    exit
var archivo = global.directorio + global.levelguardabot
// --- Exportar: guardar una copia del .swe fuera del juego ---
if (modo == 1)
{
    audio_play_sound(snd_aceptar, 0, false)
    if (IS_WEB)
    {
        var _b = buffer_load(archivo)
        web_export_file(global.levelguardabot, buffer_read(_b, buffer_string))
        buffer_delete(_b)
    }
    else
    {
        var destino = get_save_filename("SMM:WE (*.swe)|*.swe", global.levelguardabot)
        if (destino != "")
            file_copy(archivo, destino)
    }
    exit
}
// --- Publicar en el servidor online propio ---
if (!online_logged_in())
{
    audio_play_sound(snd_wrong, 0, false)
    scr_toast(1, tr("Inicia sesión en Niveles Mundiales", "Log in from Course World first", "Inicie sessão nos Níveis Mundiais", "Accedi dai Livelli Mondiali", "请先在世界关卡中登录"))
    exit
}
// Como en 3.5.1: hay que completar el nivel (Jugar desde el Guardabot) antes de publicarlo
if (!nivel_completado(global.levelguardabot))
{
    audio_play_sound(snd_wrong, 0, false)
    scr_toast(1, tr("Completa el nivel para poder publicarlo", "Clear the course to upload it", "Complete o nível para poder publicá-lo", "Completa il livello per poterlo pubblicare", "通关后才能发布关卡"))
    exit
}
var nombre = global.levelguardabot
if (string_pos(".swe", nombre) == string_length(nombre) - 3)
    nombre = string_copy(nombre, 1, string_length(nombre) - 4)
var datos = online_level_payload(archivo, nombre)
if (is_undefined(datos))
{
    audio_play_sound(snd_wrong, 0, false)
    scr_toast(1, online_error_text("nivel_invalido"))
    exit
}
audio_play_sound(snd_aceptar, 0, false)
req = online_request("POST", "/api/levels", datos)

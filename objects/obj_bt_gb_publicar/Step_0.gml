if (espera > 0) { espera--; exit }
var antes = hover
var _bloq = (modo == 0 && instance_exists(obj_gb_level) && !autor_es_propio(obj_gb_level.user))
hover = (!_bloq && obj_guardabot.active == 1 && mouse_x >= x && mouse_y >= y && mouse_x < x + 109 && mouse_y < y + 21)
if (hover && !antes)
{
    snd3dw_stop(snd_panel_right_move)
    snd3dw_play(snd_panel_right_move, 0, false)
}
if (!hover || !mouse_check_button_pressed(mb_left) || req != -1 || global.levelguardabot == "")
    exit
var archivo = global.directorio + global.levelguardabot
// --- Exportar: guardar una copia del .swe fuera del juego ---
if (modo == 1)
{
    snd3dw_play(snd_aceptar, 0, false)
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
// --- Reparar un nivel dañado: guarda una copia arreglada y vuelve a cargar la lista ---
if (modo == 2)
{
    repara_pregunta(function() {
        if (repara_guardado(global.levelguardabot) != "")
            with (obj_btn_import) importado()
    })
    exit
}
// --- Publicar en el servidor online propio ---
if (!online_logged_in())
{
    // Sin sesión: se abre la ventana de iniciar sesión (como desde el menú principal)
    snd3dw_play(snd_abrir_menu, 0, false)
    if (!instance_exists(obj_iname_control2))
        instance_create((camera_get_view_x(view_get_camera(0)) + 112), (camera_get_view_y(view_get_camera(0)) + 12), obj_iname_control2)
    exit
}
// Como en 3.5.1: hay que completar el nivel (Jugar desde el Guardabot) antes de publicarlo
if (!nivel_completado(global.levelguardabot))
{
    snd3dw_play(snd_abrir_menu, 0, false)
    instance_create_depth(0, 0, -1000, obj_ventana_verificar)
    exit
}
// Ya completado: "Publicando..." y la ventana con el ID (obj_publicar_nivel)
snd3dw_play(snd_aceptar, 0, false)
with (instance_create_depth(0, 0, -100000, obj_publicar_nivel))
{
    fase = 1           // (antes pregunta cuándo se pueden leer los comentarios)
    espera_envio = 60
}

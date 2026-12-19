var file;
if (os_type != os_android)
{
#macro DISCORD_APP_ID "699637175360421948"

pronto = false;

alarm[9] = room_speed * 5;
/*
if (!np_initdiscord(DISCORD_APP_ID, true, np_steam_app_id_empty))
{
	show_error("NekoPresence init fail.", true);
}
/**/
}
if (os_type == os_android)
	sleep_tm = 4

else
	sleep_tm = 10
if file_exists((working_directory + "Settings_new.dat"))
{
    file = file_text_open_read((working_directory + "Settings_new.dat"))
    fullscreen = real(file_text_read_string(file))
    file_text_readln(file)
    filter = real(file_text_read_string(file))
    file_text_readln(file)
    global.vsync = real(file_text_read_string(file))
    file_text_readln(file)
    global.lanzar_agarrar = real(file_text_read_string(file))
    file_text_readln(file)
    global.saltar = real(file_text_read_string(file))
    file_text_readln(file)
    global.saltar_spin = real(file_text_read_string(file))
    file_text_readln(file)
    global.pause = real(file_text_read_string(file))
    file_text_readln(file)
    global.jugador = real(file_text_read_string(file))
    file_text_readln(file)
    global.arriba = real(file_text_read_string(file))
    file_text_readln(file)
    global.abajo = real(file_text_read_string(file))
    file_text_readln(file)
    global.izquierda = real(file_text_read_string(file))
    file_text_readln(file)
    global.derecha = real(file_text_read_string(file))
    file_text_readln(file)
    global.last_level = file_text_read_string(file)
    file_text_readln(file)
    global.name_users = file_text_read_string(file)
    file_text_readln(file)
    global.idioma = real(file_text_read_string(file))
    file_text_readln(file)
    global.w_scale = real(file_text_read_string(file))
    file_text_readln(file)
    global.audiomaster = real(file_text_read_string(file))
    file_text_readln(file)
    global.sm4j_style = real(file_text_read_string(file))
    file_text_readln(file)
	global.effect_star = real(file_text_read_string(file))
    file_text_readln(file)
    global.my1 = file_text_read_string(file)
    autor_registrar(global.my1)
    file_text_readln(file)
    global.hd = real(file_text_read_string(file))
	file_text_readln(file)
    global.controller = real(file_text_read_string(file))
	file_text_readln(file)
    // Tecla "Restart" (no existe en ajustes antiguos)
    var _r = file_text_eof(file) ? "" : file_text_read_string(file)
    if (_r != "")
        global.reiniciar = real(_r)
    audio_master_gain(global.audiomaster)
}
else
{
    fullscreen = 0
    filter = 1
    global.vsync = 1
    global.jugador = 0
    global.derecha = 68
    global.izquierda = 65
    global.arriba = 87
    global.abajo = 83
    global.saltar = 38
    global.saltar_spin = 40
    global.lanzar_agarrar = 37
    global.pause = 32
    global.w_scale = 1
}
// Sesión del servidor online propio guardada en una partida anterior
aj_api_cargar()
online_load_session()
online_apply_session()
// Web dentro de la APK (parte en red): la app pasa la sesión, el personaje y el idioma, y se va
// directo al multijugador en red
if IS_WEB
{
    var _apk = web_apk_datos()
    if (_apk != "")
    {
        try
        {
            var _d = json_parse(_apk)
            global.apk_red = true
            global.apk_red_ir = true
            if (variable_struct_exists(_d, "idioma")) global.idioma = real(_d.idioma)
            if (variable_struct_exists(_d, "jugador")) global.jugador = clamp(real(_d.jugador), 0, 3)
            if (variable_struct_exists(_d, "token") && string(_d.token) != "")
            {
                global.online_token = string(_d.token)
                global.online_user = string(_d.user)
                online_apply_session()
            }
        }
        catch (_e) { }
    }
}
alarm[5] = 1
snd3dw_play(snd_coin, 0, false)
alarm[4] = 260
alarm[11] = 1
if (os_type == os_android && !IS_WEB)
{
    // ¿Hay un release más nuevo en GitHub? Si lo hay, la extensión pregunta, descarga el APK y lo instala
    apkBuscarActualizacion(string_replace(global.ver, "V", ""), global.idioma, APK_URL_ACTUALIZACION)
    // Permiso de la carpeta SMM_WE: unos segundos después, con el juego ya cargado. Pedirlo aquí abría la
    // pantalla de permisos a mitad de la carga de la primera sala y Android cerraba la app (ANR; en
    // Android TV, siempre)
    call_later(6, time_source_units_seconds, function() {
        if (os_check_permission("android.permission.WRITE_EXTERNAL_STORAGE") == os_permission_denied)
            os_request_permission("android.permission.WRITE_EXTERNAL_STORAGE");
    })
}
global.red_hay = false
global.red_mapa = ds_map_create()
global.red_guardadas = []
gml_release_mode(true);
init_shockwave()
audio_master_gain(0.25)
var gamepad;
randomise();
global.audiomaster = 0.25
airship = 0
port_y = 0
prev_hspeeds = 0
global.level_g = 0
global.online_return = 0
global.reiniciar = 82   // tecla "Restart" (R), como en SMM:WE 3.5.1
global.init_DSM = 0
global.vsync = 1
global.DSM_2 = 0
global.hardness = ""
global.mondi = 7
global.pp = 0
global.level_group = 0
global.levelguardabot = ""
global.nm_play = 0
global.repara_aviso = ""   // lo que se dice al volver a cargar la lista (scr_repara)
global.nm_voto = 0
global.level_id = ""
global.level_name = ""
global.intentos = ""
global.number_like = 0
global.level_like = 3
global.style_course = 0
global.map_consult = -4
global.type_consult = -4
global.id_CR = 0
global.liked_CR = 0
global.complete_CR = 0
global.pages_nm = 1
global.tabvalue = 2
global.ms_check = 0
global.nrecord = 0
global.record = 0
global.warp_item = -4
global.warp_x = 0
global.warp_y = 0
global.hd = 1
global.hd_hay = IS_WEB   // ¿lleva los gráficos HD dentro?
global.meteoritos = 0
global.shadows = 0
global.user_gb = ""
global.jump = 0
global.etiq_nm = ""
mode = 0
done = 0
ready = 0
s = 2
global.sounds_level = 0
global.powerup_editor = 0
global.star_flash = 0
global.scroll_perc = 0
global.sonidos = 1
global.completed_levels = 0
global.lives = 0
global.my1 = 0
global.my2 = 0
global.my3 = -1
global.my4 = -1
global.my5 = 0
global.my6 = -1
global.my7 = -1
global.desc = ""
global.ss = 0
global.name_user = ""
global.name_users = ""
global.last_level = ""
global.key_h = "clave765409"
global.played_levels = ds_list_create();
global.condiciones = 0
global.condiciones_clear = 0
global.condiciones_type = 0
global.condiciones_object = 0
global.condiciones_count = 0
global.cond_activa = false   // (scr_condiciones)
global.cond_n = 0
global.cond_coins = 0
global.cond_hay = []
global.cond_inf = []
global.controller = 1
vk_movimientos = 0
vk_saltos = 0
vk_pausa = 0    // el botón de pausa táctil está puesto
vk_lados = 0   // y lo que se veía de más por los lados
vk_ancho = 0   // ancho de la ventana con el que se colocaron los botones táctiles (web)
// En la web, desde un móvil o tableta también se usan los controles táctiles (como en la APK)
// (y en el navegador de una tele: así los campos de texto abren el teclado de la tele)
if (os_type == os_android || (IS_WEB && (web_es_tactil() == 1 || web_tv_activo() == 1))){
    modo_android = 1
	sleep_tm = 4
}
else{
    modo_android = 0
	sleep_tm = 10
}
global.save_changes = 0
global.controles_tactiles = tv_es_tele() ? 0 : 1   // en una tele no hay pantalla táctil
global.sm4j_style = 0
global.tactil = [tactil_nuevo(0), tactil_nuevo(1)]   // sitio, tamaño y opacidad de los mandos (scr_ajustes2)
global.yo_ritmo = -1
global.yo_voz = -1
global.yo_t = 0
global.yo_c = 0
if (!variable_global_exists("vol_musica")) { global.vol_musica = 1; global.musica_voces = [] }
if (!variable_global_exists("bucle_voz")) global.bucle_voz = {}
global.effect_star = 1
global.idioma = 0
global.apk_red = false      // web dentro de la APK (WebView) solo para el multijugador en red
global.apk_red_ir = false
global.ajustes_abrir = false
global.rueda_sonidos_sec = 0   // última sección abierta en la rueda de los sonidos   // (app nativa) abrir los Ajustes al volver de la web
global.apk_red_datos = ""
global.apk_red_visible = false   // (web) si la web de la APK está a la vista
tv_esc_soltar = false
global.modo_noche = 0
global.entorno = "ground"
global.apariencia = 2
global.dsm = 0
// Desafío de Mario Sin Fin (obj_sinfin)
global.sf_activo = 0       // hay una partida en marcha
global.sf_estrellas = 0    // dificultad 0-3
global.sf_superados = 0    // niveles superados en esta partida
global.sf_nodo = 0         // punto del camino del mapa
global.sf_saltados = 0     // niveles saltados con Skip!
global.sf_temas = [-1, -1, -1, -1, -1, -1]   // tema del nivel superado en cada punto del camino
global.sf_ultimo = undefined                 // nivel que toca (si se deja a medias, se sigue con el mismo)
global.pj_user = ""; global.pj_req = -1; global.pj_t = -100000; global.pj_sala = false   // tu personaje, de la cuenta (scr_web)
global.sf_carga = 0        // esperando la partida de la nube (desde cuándo)
global.sf_req = -1
global.sf_envios = {}
global.sf_jugados = ""     // códigos ya jugados (para no repetir)
global.vol_musica = 1; pegado_init()
global.sfx_vol = 1; global.sfx_vuelve = 0.1; global.sfx_tele = 0; global.musica_voces = []; global.camara_invertida = 0; global.cam_dif = 0; global.cam_dorm = []; global.camara_offset = 0   // (aj_api_cargar)
nj_iniciar()               // Contrarrelojes Ninji (scr_ninji)
hist_iniciar()             // Modo Historia (scr_historia)
sm_iniciar()               // Supermundos (scr_supermundo)
aniv_iniciar()             // Super Anniversary World (scr_aniversario)
global.sf_resultado = ""   // cómo acabó el último nivel: superado, skip, gameover, salir
global.difficultyd = -1
global.difficulty = 0
if (global.apariencia == 0)
	global.fade = 0.3
else if (global.apariencia == 1)
    global.fade = 0.5
else
    global.fade = 0.25
opacidad = 0.5
global.key_br = 0
back = -1
message = ""
port_y = 0
global.showfps = 0
scr_init_globals()
global.gw = 384
global.gh = 216
// Las letras del juego ya rasterizadas (font_add() con TTF no dibuja nada en HTML5, y en PC y Android no tendría la letra HD)
global.font_google_legacy = fnt_web_legacy
global.font_google = fnt_web_main
if IS_WEB window_set_cursor(cr_none)
prueba_red = false
permiso_t = -1   // fotogramas en la pantalla de título que faltan para pedir el permiso de Android
// Para probar en PC sin cuenta: SMMWE_PRUEBA=maker abre la pantalla del creador
prueba = (os_type == os_windows && !IS_WEB) ? environment_get_variable("SMMWE_PRUEBA") : ""
global.levelmusic = snd_gameover
global.drez = "2559F35097-2021"
global.ctor = "2026 | SMMWE WEB" // 
global.ver = "V6.0.0"   // versión de la web (la del último release)
global.quiz_sigue = false   // la canción del quiz sigue sonando al pasar a la otra zona (zona_viajar)
global.descver = "Build ver. 3.6.0 V2 Web " + global.ver + " - 31122026"   // como el "Build ver. 3.5.1 V1 - 24102025" del original
online_ping_id = -1      // petición del aviso (su respuesta trae los mensajes de los administradores)
admin_msgs = []          // mensajes de administradores por mostrar arriba {de, texto}
admin_msg_t = 0          // cuándo empezó a verse el primero (get_timer, ms)
online_ping_t = -60000   // último aviso de "sigo conectado" al servidor (Step_0)
global.wdigits_SMB = font_add_sprite_ext(spr_SMB_numbers, "0123456789", 0, 0)
global.wdigits_SMB3 = font_add_sprite_ext(spr_SMB3_numbers, "0123456789", 0, 0)
global.wdigits = font_add_sprite_ext(spr_numbers, "0123456789", 0, 0)
global.wdigits_NSMBU = font_add_sprite_ext(spr_NSMBU_numbers, "0123456789", 0, 0)
global.wdigits_NSMBU_points = font_add_sprite_ext(spr_NSMBU_numbers_points, "0123456789", 0, 0)
global.big_digits = font_add_sprite_ext(spr_numbers_big, "0123456789", 0, 0)
global.time_digits = font_add_sprite_ext(spr_numbers_time, "0123456789", 0, 0)
global.rue5_t = -99999
global.rue5_ok = 0
global.pan5_pinta = 0
global.sup5_x = [0, 0, 0, 0, 0]
global.sup5_y = [0, 0, 0, 0, 0]
global.sup5 = [-1, -1, -1, -1, -1]   // animaciones de la 5.0.0 (scr_anim_hover)
global.pan5_t = 0
global.pan5_dir = 0
global.pan5_spr = spr_cronometro
global.trans5 = 0
global.trans5_t = 0
global.time_digits_white = font_add_sprite_ext(spr_numbers_time_white, "0123456789", 0, 0)
global.numbers_lives = font_add_sprite_ext(spr_numbers_lives, "0123456789/", 0, 0)
directorio_temp = ""
if IS_WEB
{
    // En navegador los archivos van a localStorage; solo usamos prefijos de nombre.
    global.directorio_temp = "Niveles/"
    global.directorio = "Niveles/"
    global.directorio_temporal = "temp/"
}
else if (os_type == os_android)
{
    carpeta_niveles()   // (scr_online)
    global.directorio_temporal = (working_directory + "/temp/")
}
else
{
    global.directorio_temp = (working_directory + "Niveles\\")
    global.directorio = (working_directory + "Niveles\\")
    global.directorio_temporal = (working_directory + "temp\\")
}
gamepad = gamepad_is_connected(0)
leftstick[0] = 0
leftstick[1] = 0
leftstick[2] = 0
leftstick[3] = 0
global.data[0] = ""
global.data[1] = ""
global.data[2] = ""
global.data[3] = ""
global.subpixels = true;
for (var _gp = 0; _gp < 5; _gp++)
{
    gp_stick[_gp][0] = 0
    gp_stick[_gp][1] = 0
    gp_stick[_gp][2] = 0
    gp_stick[_gp][3] = 0
}
math_set_epsilon(0.00001)
application_surface_draw_enable(false)
suave_iniciar()   // movimiento fino (scr_suave)
global.mj_sala = false   // sala de Multijugador local abierta (ver obj_online_mundo)
mj_init()
tv_juego_antes = -1   // Android TV: si se está jugando un nivel
// Teles flojas: si jugando no llega a la velocidad normal durante unos segundos, se quitan las
// sombras (lo que más cuesta dibujar: repasa todo el nivel cada fotograma) para que no vaya a tirones
global.tv_ligero = false
global.rel_ks = relieve_3dw_ks()
sombra_tablas()
global.rel_vez = 0     // veces que ha salido o se ha ido el relieve de 3D World (ver relieve_3dw_pieza)
global.ligero = 0      // móvil que no llega a los fps: 1 sin relieve de 3D World, 2 tampoco sombras (ver Step)
if (!variable_global_exists("rendimiento")) global.rendimiento = 0
if (!variable_global_exists("perro_deshace")) global.perro_deshace = 0
rendim_antes = 0
ligero_t = 0
tv_lento = 0

// ---- Android TV: mando de la tele -------------------------------------------------------------
// Fuera de un nivel las flechas van saltando de botón en botón (el elegido lleva un marco) y el
// central lo pulsa (PickMe.java da el toque en pantalla). Jugando: flechas = Mario, central =
// saltar, atrás corto = pausa y atrás mantenido = B.
tv_bits_antes = 0
tv_sel = noone
tv_hover = noone   // al que se le ha dado el efecto de ratón encima
tv_usado = false
tv_atras_t = -1
tv_atras_b = false
tv_central_t = -1
tv_central_salto = false
#macro TV_MANTENER 500   // ms que hay que mantener atrás (B) o el central en Touch here (saltar)
tv_pausa_soltar = false
tv_es_boton = {}   // índice de objeto -> si es un botón (él o un padre tiene evento de ratón propio)
tv_botones_nombres = ["obj_aj_api", "obj_cubeta", "obj_aj_api_set", "obj_aj_flecha", "obj_aj_fps", "obj_aj_camara", "obj_aj_rendimiento", "obj_aj_perro", "obj_aj_musica", "obj_aj_offset", "obj_aj_textura", "obj_alert_button", "obj_alert_close", "obj_apariencia", "obj_autoavance", "obj_bg_selection", "obj_bl", "obj_bl2", "obj_bt_close_water", "obj_bt_gb_close", "obj_bt_gb_delete", "obj_bt_gb_edit", "obj_bt_gb_play", "obj_bt_rename", "obj_btn_header_1", "obj_btn_header_2", "obj_btn_header_3", "obj_btn_header_4", "obj_btn_header_parent", "obj_btn_import", "obj_aniv_seta", "obj_aniv_boton", "obj_btn_iniciar", "obj_btn_invitado", "obj_btn_reload", "obj_btn_settings_hd", "obj_btn_social", "obj_button_autoavance", "obj_button_back", "obj_button_close", "obj_button_close_menu", "obj_button_creditos", "obj_button_home", "obj_button_meteoritos", "obj_button_notification_aceptar", "obj_button_notification_cancelar", "obj_button_ok", "obj_button_parent", "obj_button_save_changes", "obj_button_save_load", "obj_button_sdog", "obj_button_settings_close", "obj_button_settings_close2", "obj_button_settings_controls", "obj_button_settings_estrella", "obj_button_settings_idioma", "obj_button_settings_sm4j", "obj_button_tactil", "obj_button_settings_sombras", "obj_button_sombras", "obj_button_speed_water", "obj_button_superado", "obj_button_time", "obj_button_trail", "obj_button_wings", "obj_card_autoavance", "obj_card_bg", "obj_card_block_sounds", "obj_card_bout", "obj_card_circle", "obj_card_condiciones", "obj_card_item", "obj_card_logo", "obj_card_rocket", "obj_zona_boton", "obj_ccred", "obj_change_view", "obj_condiciones", "obj_condiciones_button", "obj_configurar_controles", "obj_configurar_controles_reset", "obj_continue_btn", "obj_create_account", "obj_creator_jugar_editar", "obj_etiquetas", "obj_expand", "obj_expand_paneles_top", "obj_expand_panels", "obj_expand_panels_left", "obj_gb_button", "obj_iname", "obj_iname_close", "obj_input", "obj_input_desc", "obj_input_rename", "obj_load_btn_c", "obj_logo_game", "obj_lp", "obj_lun", "obj_menu_editor", "obj_menu_editor_ext", "obj_next_before", "obj_night_change", "obj_noti_load_button", "obj_panel_save_load", "obj_panel_time", "obj_pausa_button", "obj_play_screen", "obj_profile", "obj_rename", "obj_rename_button2", "obj_rename_button3", "obj_rename_close", "obj_rename_input", "obj_selecting_fps", "obj_selecting_player", "obj_semisolid_platform1", "obj_settings_button", "obj_settings_controls", "obj_settings_custom", "obj_sm4j_jump", "obj_tabs_condiciones", "obj_time", "obj_title_oprime", "obj_vsync", "obj_aj_sombras", "obj_aj_autoguardado", "obj_window_button", "obj_window_mario_button", "obj_window_select", "obj_zoomclose"]
tv_botones_set = {}
tv_con_hover_set = {}   // objetos con efecto propio de ratón encima (evento Mouse Enter)
var _tvh = ["obj_aj_api", "obj_cubeta", "obj_aj_api_set", "obj_aj_fps", "obj_aj_camara", "obj_aj_rendimiento", "obj_aj_perro", "obj_aj_textura", "obj_bg1", "obj_bl", "obj_bl2", "obj_bt_gb_delete", "obj_bt_gb_edit", "obj_bt_gb_play", "obj_bt_rename", "obj_btn_header_1", "obj_btn_header_2", "obj_btn_header_3", "obj_btn_header_4", "obj_btn_header_parent", "obj_btn_settings_hd", "obj_btn_social", "obj_button_autoavance", "obj_button_creditos", "obj_button_home", "obj_button_meteoritos", "obj_button_parent", "obj_button_save_changes", "obj_button_save_load", "obj_button_sdog", "obj_button_settings_controls", "obj_button_settings_estrella", "obj_button_settings_idioma", "obj_button_settings_sm4j", "obj_button_tactil", "obj_button_settings_sombras", "obj_button_sombras", "obj_button_speed_water", "obj_button_trail", "obj_button_wings", "obj_card_autoavance", "obj_card_bg", "obj_card_block_sounds", "obj_card_bout", "obj_card_circle", "obj_card_condiciones", "obj_card_item", "obj_card_logo", "obj_card_rocket", "obj_zona_boton", "obj_configurar_controles", "obj_configurar_controles_reset", "obj_create_account", "obj_creator_jugar_editar", "obj_dog", "obj_erase", "obj_etiquetas", "obj_expand", "obj_gb_button", "obj_logo_game", "obj_mario_editor", "obj_menu_editor", "obj_menu_editor_ext", "obj_night_change", "obj_panel_time", "obj_parent_resource", "obj_parent_sounds", "obj_play_screen", "obj_profile", "obj_rename_button3", "obj_robot", "obj_selecting_fps", "obj_selecting_player", "obj_settings_button", "obj_settings_controls", "obj_settings_custom", "obj_tabs_condiciones", "obj_vsync", "obj_aj_sombras", "obj_aj_autoguardado", "obj_window_button", "obj_window_mario_button", "obj_window_select"]
for (var _i = 0; _i < array_length(_tvh); _i++) tv_con_hover_set[$ _tvh[_i]] = true
tv_con_hover = {}
tv_tiene_hover = function(_obj)
{
    var _k = string(_obj)
    if (variable_struct_exists(tv_con_hover, _k)) return tv_con_hover[$ _k]
    var _r = false, _o = _obj
    while (_o >= 0) { if (variable_struct_exists(tv_con_hover_set, object_get_name(_o))) { _r = true; break } _o = object_get_parent(_o) }
    tv_con_hover[$ _k] = _r
    return _r
}
for (var _i = 0; _i < array_length(tv_botones_nombres); _i++) tv_botones_set[$ tv_botones_nombres[_i]] = true
tv_boton_ok = function(_obj)
{
    var _k = string(_obj)
    if (variable_struct_exists(tv_es_boton, _k)) return tv_es_boton[$ _k]
    var _r = false, _o = _obj
    while (_o >= 0) { if (variable_struct_exists(tv_botones_set, object_get_name(_o))) { _r = true; break } _o = object_get_parent(_o) }
    tv_es_boton[$ _k] = _r
    return _r
}
tv_vista = function()
{
    if (view_enabled && view_visible[0])
    {
        var _cam = view_get_camera(0)
        return [camera_get_view_x(_cam), camera_get_view_y(_cam), camera_get_view_width(_cam), camera_get_view_height(_cam)]
    }
    return [0, 0, room_width, room_height]
}
tv_sel_r = undefined   // rectángulo del botón elegido [x1, y1, x2, y2] (si no es un objeto)
tv_candidatos = function()
{
    // [x1, y1, x2, y2, instancia o noone]
    var _v = tv_vista(), _r = []
    if (instance_exists(obj_rueda_sonidos))
    {
        // la rueda de los sonidos tapa todo lo demás
        var _ru = instance_find(obj_rueda_sonidos, 0), _rz = _ru.zonas(), _rx = _ru.x, _ry = _ru.y
        for (var _i = 0; _i < array_length(_rz); _i++) array_push(_r, [_rx + _rz[_i][0], _ry + _rz[_i][1], _rx + _rz[_i][2], _ry + _rz[_i][3], noone])
        return _r
    }
    with (all)
    {
        if (visible && sprite_index >= 0 && bbox_right - bbox_left > 2 && bbox_right > _v[0] && bbox_left < _v[0] + _v[2] && bbox_bottom > _v[1] && bbox_top < _v[1] + _v[3] && other.tv_boton_ok(object_index))
            array_push(_r, [bbox_left, bbox_top, bbox_right, bbox_bottom, id])
    }
    var _z = tv_zonas_extra()
    for (var _i = 0; _i < array_length(_z); _i++) array_push(_r, [_z[_i][0], _z[_i][1], _z[_i][2], _z[_i][3], noone])
    return _r
}
tv_zonas_extra = function()
{
    // zonas dibujadas a mano que se pueden elegir: Course World (o el login encima, que tapa lo de detrás)
    if (instance_exists(obj_rueda_sonidos))
    {
        var _ru = instance_find(obj_rueda_sonidos, 0), _rz = _ru.zonas(), _rx = _ru.x, _ry = _ru.y, _rr = []
        for (var _i = 0; _i < array_length(_rz); _i++) array_push(_rr, [_rx + _rz[_i][0], _ry + _rz[_i][1], _rx + _rz[_i][2], _ry + _rz[_i][3]])
        return _rr
    }
    if (instance_exists(obj_iname_control2)) return obj_iname_control2.tv_zonas
    // con un menú encima (el menú principal, ajustes, ventanas...) lo del Course World de detrás no cuenta
    if (instance_exists(obj_edit_menu) || instance_exists(obj_settings_panel) || instance_exists(obj_ventana) || instance_exists(obj_window_alert)) return []
    if (instance_exists(obj_online_mundo)) return obj_online_mundo.tv_zonas
    return []
}
tv_rect_sel = function()
{
    // rectángulo actual del elegido (o undefined si ya no está)
    if (instance_exists(tv_sel)) return [tv_sel.bbox_left, tv_sel.bbox_top, tv_sel.bbox_right, tv_sel.bbox_bottom]
    if (is_undefined(tv_sel_r)) return undefined
    var _z = tv_zonas_extra()
    for (var _i = 0; _i < array_length(_z); _i++)
        if (_z[_i][0] == tv_sel_r[0] && _z[_i][1] == tv_sel_r[1] && _z[_i][2] == tv_sel_r[2] && _z[_i][3] == tv_sel_r[3]) return tv_sel_r
    return undefined
}
tv_mover = function(_dx, _dy)
{
    var _c = tv_candidatos(), _n = array_length(_c)
    if (_n == 0) { tv_sel = noone; tv_sel_r = undefined; return }
    var _v = tv_vista()
    var _act = tv_rect_sel()
    if (is_undefined(_act))
    {
        // sin elegido: el más cercano a donde estaba (o al centro de la pantalla)
        var _mx = _v[0] + _v[2] / 2, _my = _v[1] + _v[3] / 2, _bd = infinity, _bi = 0
        if (!is_undefined(tv_sel_r)) { _mx = (tv_sel_r[0] + tv_sel_r[2]) / 2; _my = (tv_sel_r[1] + tv_sel_r[3]) / 2 }
        for (var _i = 0; _i < _n; _i++)
        {
            var _d = point_distance(_mx, _my, (_c[_i][0] + _c[_i][2]) / 2, (_c[_i][1] + _c[_i][3]) / 2)
            if (_d < _bd) { _bd = _d; _bi = _i }
        }
        tv_sel = _c[_bi][4]; tv_sel_r = [_c[_bi][0], _c[_bi][1], _c[_bi][2], _c[_bi][3]]
        exit
    }
    var _sx = (_act[0] + _act[2]) / 2, _sy = (_act[1] + _act[3]) / 2
    var _mejor = -1, _bs = infinity
    for (var _i = 0; _i < _n; _i++)
    {
        var _o = _c[_i]
        if (_o[0] == _act[0] && _o[1] == _act[1] && _o[2] == _act[2] && _o[3] == _act[3]) continue
        var _ex = (_o[0] + _o[2]) / 2 - _sx, _ey = (_o[1] + _o[3]) / 2 - _sy
        var _a = _ex * _dx + _ey * _dy
        if (_a <= 2) continue
        var _p = abs(_ex * _dy - _ey * _dx)
        var _s = _a + _p * 2.5
        if (_s < _bs) { _bs = _s; _mejor = _i }
    }
    if (_mejor >= 0) { tv_sel = _c[_mejor][4]; tv_sel_r = [_c[_mejor][0], _c[_mejor][1], _c[_mejor][2], _c[_mejor][3]] }
    else if (_dy != 0 && instance_exists(obj_online_mundo)) obj_online_mundo.tv_rueda_pend = _dy   // nada más abajo/arriba: bajar/subir la lista
}
tv_pulsar = function()
{
    var _v = tv_vista(), _px = _v[0] + _v[2] / 2, _py = _v[1] + _v[3] / 2
    var _act = tv_rect_sel()
    if (!is_undefined(_act)) { _px = (_act[0] + _act[2]) / 2; _py = (_act[1] + _act[3]) / 2 }
    var _p = tv_a_ventana(_px, _py)
    tv_tocar(_p[0], _p[1])
}
// Editor: cursor del juego movido con las flechas (posición relativa a la vista)
tv_rx = -1
tv_ry = -1
tv_ed_t = [0, 0, 0, 0]   // cuándo se empezó a mantener cada flecha
tv_ed_toque = false
tv_ed_camara = false   // atrás en el editor: las flechas mueven la cámara en vez del cursor
tv_a_ventana = function(_x, _y)
{
    var _v = tv_vista(), _ap = application_get_position()
    return [_ap[0] + (_x - _v[0]) / _v[2] * (_ap[2] - _ap[0]), _ap[1] + (_y - _v[1]) / _v[3] * (_ap[3] - _ap[1])]
}
tv_boton_play = function()
{
    if (!instance_exists(obj_creator_jugar_editar)) exit
    var _o = instance_find(obj_creator_jugar_editar, 0)
    var _p = tv_a_ventana((_o.bbox_left + _o.bbox_right) / 2, (_o.bbox_top + _o.bbox_bottom) / 2)
    tv_tocar(_p[0], _p[1])
}
tv_tecla = function(_ahora, _antes, _bit, _tecla)
{
    var _a = (_ahora & _bit) != 0, _b = (_antes & _bit) != 0
    if (_a && !_b) keyboard_key_press(_tecla)
    else if (!_a && _b) keyboard_key_release(_tecla)
}

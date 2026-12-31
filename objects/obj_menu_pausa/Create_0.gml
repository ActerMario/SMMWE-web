image_speed = 0
image_index = 0
rain = obj_lighting
if instance_exists(obj_rainmaker)
{
    with (obj_rainmaker)
    {
        other.rain = object_index
        instance_destroy()
    }
}
music = obj_levelmanager.levelmusic
var sx = obj_persistent.s
// Dónde estabas (los comentarios salen ahí)
com_x = camera_get_view_x(view_get_camera(0)) + 192
com_y = camera_get_view_y(view_get_camera(0)) + 108
if (instance_exists(obj_mario)) { com_x = obj_mario.x; com_y = obj_mario.y }
back = background_create_from_surface(application_surface, 0, 0, (global.gw * 2), (global.gh * 2), false, false)
instance_deactivate_all(true)
/*
audio_bus_main.effects[0] = undefined;
/**/
instance_activate_object(obj_persistent)
if snd3dw_playing(music)
    snd3dw_pause(music)
if snd3dw_playing(scr_snd_starman())
    snd3dw_pause(scr_snd_starman())
if snd3dw_playing(scr_music_link())
    snd3dw_pause(scr_music_link())
if snd3dw_playing(scr_snd_switchsong())
    snd3dw_pause(scr_snd_switchsong())
if snd3dw_playing(scr_snd_dead())
    snd3dw_pause(scr_snd_dead())
if snd3dw_playing(scr_snd_dead())
    snd3dw_pause(scr_snd_dead())
if snd3dw_playing(scr_snd_hurryup())
    snd3dw_pause(scr_snd_hurryup())
if snd3dw_playing(bgm_sm1clear)
    snd3dw_pause(bgm_sm1clear)
if snd3dw_playing(snd_n64)
    snd3dw_pause(snd_n64)
if snd3dw_playing(snd_SMB_clear_superball)
    snd3dw_pause(snd_SMB_clear_superball)
if snd3dw_playing(snd_SMB3_course_clear)
    snd3dw_pause(snd_SMB3_course_clear)
if snd3dw_playing(bgm_smwclear)
    snd3dw_pause(bgm_smwclear)
if snd3dw_playing(snd_SMB_course_clear_castle)
    snd3dw_pause(snd_SMB_course_clear_castle)
if snd3dw_playing(snd_SMB3_course_clear_castle)
    snd3dw_pause(snd_SMB3_course_clear_castle)
if snd3dw_playing(bgm_smwclear_castle)
    snd3dw_pause(bgm_smwclear_castle)
if snd3dw_playing(scr_snd_skid())
    snd3dw_pause(scr_snd_skid())
if snd3dw_playing(snd_pmeter)
    snd3dw_pause(snd_pmeter)
if snd3dw_playing(snd_boomboom_ruleta)
    snd3dw_pause(snd_boomboom_ruleta)
snd3dw_stop(scr_snd_bowserjr_shell())
snd3dw_stop(snd_skewer1)
snd3dw_stop(snd_skewer2)
snd3dw_stop(snd_skewer3)
snd3dw_stop(snd_skewer4)
snd3dw_stop(snd_skewer5)
snd3dw_stop(snd_NSMBU_desllizarse_walljump);
snd3dw_stop(snd_NSMBU_helice_planear)
snd3dw_stop(snd_NSMBU_squirrel_plan)
snd3dw_stop(snd_NSMBU_vine_up)
snd3dw_play(scr_snd_pausa(), 0, false)

// Pausa de Niveles Mundiales (como en 3.5.1): arriba los votos ¡Genial! / ¡Así No!, los botones más
// abajo y el botón "!" para reportar el nivel junto a la llave de ajustes
pausa_nm = (global.nm_play != 0 && global.postnivel == 0)   // también en el Desafío de Mario Sin Fin
var _bdy = pausa_nm ? 24 : 0
// Con comentarios (scr_comentarios): los votos suben, y entre ellos y los botones, "Comentar"
com_boton = (pausa_nm && com_hay())
com_hover = 0   // 1 Comentar, 2 Comentarios sí / no
voto_y = com_boton ? 57 : 71
com_ver_leer()
var _bpa = com_boton ? 23 : 26
if (com_boton) _bdy = 30
voto_hover = 0
voto_anim = 0
reporte_hover = 0
req_voto = -1
if (global.postnivel == 0)
{
    instance_create((camera_get_view_x(view_get_camera(0)) + 255), (camera_get_view_y(view_get_camera(0)) + 81 + _bdy), obj_pausa_button)
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 255), (camera_get_view_y(view_get_camera(0)) + 81 + _bpa + _bdy), obj_pausa_button))
    {
        type = 1
		text = scr_language(150)
        bloqueado = (global.dsm == 1 && !global.aniv_activo)   // en el Desafío no se puede volver a empezar (como en 3.5.1)
        sprite_index = spr_bt_parent
    }
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 255), (camera_get_view_y(view_get_camera(0)) + 81 + 2 * _bpa + _bdy), obj_pausa_button))
    {
        type = 2
		text = scr_language(161)
        sprite_index = spr_bt_parent
    }
}
else
{
    instance_create((camera_get_view_x(view_get_camera(0)) + 255), (camera_get_view_y(view_get_camera(0)) + 94), obj_pausa_button)
    with (instance_create((camera_get_view_x(view_get_camera(0)) + 255), (camera_get_view_y(view_get_camera(0)) + 120), obj_pausa_button))
    {
        type = 2
		text = scr_language(161)
        sprite_index = spr_bt_parent
    }
}
with (instance_create((camera_get_view_x(view_get_camera(0)) + 352), (camera_get_view_y(view_get_camera(0)) + 183), obj_settings_button))
{
    image_index = 2
    x = (camera_get_view_x(view_get_camera(0)) + 352)
    y = (camera_get_view_y(view_get_camera(0)) + 183)
    depth = -17
}
pausa_cx = camera_get_view_x(view_get_camera(0))
pausa_cy = camera_get_view_y(view_get_camera(0))
pausa_colocar = function()
{
    vista_anclar(obj_pausa_button, 0.5, 0)
    vista_anclar(obj_settings_button, 1, 1)
}
pausa_colocar()
// Desafío de Mario Sin Fin: botón Skip! (lo maneja el Step de esta pausa)
skip_hover = 0
if instance_exists(obj_persistent)
{
    if (obj_persistent.modo_android == 0)
        instance_create((x + 100), (y + 100), obj_cursor)
    else
    {
        with (instance_create((x + 100), (y + 100), obj_cursor))
            visible = false
    }
}
textcnd[0] = scr_language(46)
textcnd[1] = scr_language(47)
textcnd[2] = scr_language(48)
textcnd[3] = scr_language(49)

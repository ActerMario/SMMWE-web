// Tiempos de obj_superado_bg de SMM:WE (código de la 3.3.3): spr_superado_bg a image_speed 0.5,
// se queda en la última imagen con el texto animándose (+0.5 por paso) durante alarm[0] = 60 y
// después spr_superado_bg2 (también a 0.5) forma la franja
t++
if (fase == 0 && t >= 52) { fase = 1; t = 0 }
else if (fase == 1 && t >= 60) { fase = 2; t = 0 }
else if (fase == 2 && t >= 26) { fase = 3; t = 0 }
if (fase != 3)
    exit
// Desafío de Mario Sin Fin: de vuelta al mapa (Mario avanza un punto)
if (global.dsm == 1)
{
    global.sf_resultado = "superado"
    global.online_return = 0
    instance_activate_all()
    scr_init_globals()
    room_goto(rm_course_world)
    instance_destroy()
    exit
}
// Botones "Volver a empezar" y "Salir" (obj_button_superado)
if (!botones)
{
    botones = true
    with (instance_create_depth(x, y, depth - 1, obj_button_superado))
    {
        type = 0
        x1 = 18
        text = scr_language(150)
    }
    with (instance_create_depth(x, y, depth - 1, obj_button_superado))
    {
        type = 1
        x1 = 142
        text = scr_language(161)
    }
}
// Votos (solo Niveles Mundiales): ¡Así No! a la izquierda y ¡Genial! a la derecha
if (global.nm_play == 0)
    exit
var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
var mx = mouse_x - cx, my = mouse_y - cy
var _antes = voto_hover
voto_hover = 0
if (point_distance(mx, my, 279, 109) < 27) voto_hover = -1
else if (point_distance(mx, my, 341, 109) < 27) voto_hover = 1
var _puede = online_logged_in() && string_lower(string(global.author)) != string_lower(global.online_user)
if (!_puede)
    voto_hover = 0
if (voto_hover != 0 && voto_hover != _antes)
{
    audio_stop_sound(snd_paloma_move)
    audio_play_sound(snd_paloma_move, 0, false)
}
if (voto_hover != 0 && mouse_check_button_pressed(mb_left))
{
    var _nuevo = (global.nm_voto == voto_hover) ? 0 : voto_hover
    if (global.nm_voto == 1) global.number_like = max(0, real(global.number_like) - 1)
    if (_nuevo == 1) global.number_like = real(global.number_like) + 1
    global.nm_voto = _nuevo
    audio_play_sound((_nuevo == 0) ? snd_back : snd_aceptar, 0, false)
    req_voto = online_request("POST", "/api/levels/" + string(global.level_id) + "/vote", { vote: _nuevo })
}

// Rampa suave: su pieza en vez de la normal (ver scr_auto_tile_slope)
var _sv = (suave_i >= 0 || suave_o >= 0) ? suave_spr(sprite_index) : -1
if (_sv >= 0 && suave_i >= 0)
{
    var _s0 = sprite_index, _f0 = image_index
    sprite_index = _sv
    image_index = suave_i
    event_inherited()
    sprite_index = _s0
    image_index = _f0
    exit
}
event_inherited()
// Esquinas de rampa encima de la pieza normal (ver scr_auto_tile_slope)
if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) || outside_view())
    exit
if (!variable_instance_exists(id, "rampa_ov1"))
    exit
if (variable_instance_exists(id, "puesto_q") && puesto_q != 0)   // (naciendo, scr_artilugios)
    exit
if (rampa_ov1 >= 0)
    draw_sprite_ext(sprite_index, rampa_ov1, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)
if (rampa_ov2 >= 0)
    draw_sprite_ext(sprite_index, rampa_ov2, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)
if (_sv >= 0 && suave_o >= 0)
    draw_sprite_ext(_sv, suave_o, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)

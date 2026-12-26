image_speed = 0
expand = 0
expand2 = 0
expand3 = 0
xx = 0
yy = 0
item_inside = 0
mydepth = -60
drag = 0
drop_lock = 0
if (object_index == obj_oneway_res || object_index == obj_nube_res || object_index == obj_grinder || object_index == obj_vine_res || object_index == obj_bumper_res || object_index == obj_semisolid_platform1 || object_index == obj_mushroom_platform_res || object_index == obj_platform_res || object_index == obj_platform_blue_res || object_index == obj_puente_res)
    unlocked = 1
else
    unlocked = 0
laller = depth
x_start = 0
y_start = 0
x_draw = x
y_draw = y
posx = 0
posy = 0
prev_x = (floor((x / 16)) * 16)
prev_y = (floor((y / 16)) * 16)
play_sound = 0
exception = 0
exepcion = 0
grid_selected = spr_grid_selected_16x16
mouse_up = 0
sprout = 0
inup = 0
rotacion = 0
s_scalex = 1
s_scaley = 1
ventana = 0
wings = 0
w_sprite = spr_wings_editor
wings_x = 0
wings_y = 0
paracaidas = 0
p_sprite = spr_paracaidas_editor
para_x = 0
para_y = 16
size = 0
color = 0
direct_t = 0
transform = 0
progresivo = 0
elem = 0   // elementales, color del bloque de pinchos o tipo de botón (scr_artilugios)
inup = 0
modo_water = 0
key = 0
pos_cal = 1
if (object_index == obj_ground)
    alarm[6] = 5
else
    alarm[5] = 5
m_alpha = 1
shake_cards = 0
// 3.5.1: al colocar el primer bloque de una carta elegida, esa carta pasa al hueco 11 (el más
// reciente), las demás se corren un puesto y la barra tiembla. El bloque musical no lo hace.
if (object_index != obj_musicblock_res && global.selected_card != -1 && instance_exists(obj_card_item) && shake_cards == 0 && drag == 0)
{
    snd3dw_stop(snd_shaking_cards)
    snd3dw_play(snd_shaking_cards, 0, false)
    shake_cards = 1
    var _c = array_create(12, noone)
    with (obj_card_item)
        if (value >= 0 && value <= 11) _c[value] = id
    var _s = global.selected_card
    var _ok = (_s < 11)
    for (var _i = 0; _i <= 11; _i++)
        if (_c[_i] == noone) _ok = false
    if (_ok)
    {
        with (obj_card_item)
        {
            shake_cards = 1
            shaking_timer = 10
        }
        var _o = _c[_s].obj, _od = _c[_s].obj_draw, _bg = _c[_s].bg_color, _ac = _c[_s].active
        for (var _k = _s; _k <= 10; _k++)
        {
            _c[_k].obj = _c[_k + 1].obj
            _c[_k].obj_draw = _c[_k + 1].obj_draw
            _c[_k].bg_color = _c[_k + 1].bg_color
            _c[_k].active = _c[_k + 1].active
        }
        _c[11].obj = _o
        _c[11].obj_draw = _od
        _c[11].bg_color = _bg
        _c[11].active = _ac
    }
    global.selected_card = -1
}

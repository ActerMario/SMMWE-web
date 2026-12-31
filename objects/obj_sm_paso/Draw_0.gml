if (!instance_exists(obj_supermundo) || !instance_exists(obj_online_mundo)) exit
if (!capas)   // una foto de cada cosa al empezar
{
	capas = true
	sm_capa(0, function() { with (obj_online_mundo) { var _p = pantalla; pantalla = "hub"; capa_hub = 1; event_perform(ev_draw, 0); capa_hub = 0; pantalla = _p } })
	sm_capa(2, function() { with (obj_online_mundo) { var _p = pantalla; pantalla = "hub"; capa_hub = 2; event_perform(ev_draw, 0); capa_hub = 0; pantalla = _p } })
}
// (los planetas pueden llegar a mitad de camino: su foto se rehace)
sm_capa(1, function() { with (obj_supermundo) { en_capa = true; zonas = []; draw_set_font(global.font_google); lista_dentro(); en_capa = false; zonas = [] } })
var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, _l = floor(global.vdx), _b = floor(global.vdy)
with (obj_supermundo) lista_fondo()
var _f, _p, _bk, _ba, _ck, _ca, _sal
if (entra)
{
	_f = sm_curva(t, 0, 25); _p = sm_frena(t, 0, 15)
	_bk = lerp(1, 1.2, sm_frena(t, 0, 10)); _ba = 1 - t / 10
	_ck = lerp(0.2, 1, sm_curva(t, 0, 25)); _ca = _f
	_sal = 57 * (1 - sm_frena(t, 11, 19))
}
else
{
	_f = 1 - sm_curva(t, 0, 20); _p = 1 - sm_curva(t, 10, 20)
	_bk = lerp(0.95, 1, sm_curva(t, 9, 20)); _ba = (t - 12) / 8
	_ck = lerp(1, 0.2, sqr(clamp(t / 12, 0, 1))); _ca = 1 - t / 12
	_sal = 57 * sm_curva(t, 0, 8)
}
sm_capa_pinta(global.sm_capas[0], lerp(1, 1.5, _f), 1 - _f, 2 * _f)
planeta(spr_nm_planet_3, cx + 110, cy + 18, -52 * _p, -59 * _p, 1 + 0.5 * _p, 1 + 0.5 * _p, 0)
planeta(spr_nm_planet_2, cx + 275, cy + 71, 126.5 * _p + _l * _p, 13 * _p, 1 - 0.1 * _p, 1 + 0.1 * _p, 10.6 * _p)
planeta(spr_nm_planet_1, cx + 14, cy + 106, -143 * _p - _l * _p, 62 * _p, 1 + 0.5 * _p, 1 + 0.5 * _p, -45 * _p)
sm_capa_pinta(global.sm_capas[1], _ck, clamp(_ca, 0, 1), 0)
with (obj_supermundo) lista_marco(_sal)
sm_capa_pinta(global.sm_capas[2], _bk, clamp(_ba, 0, 1), 0)
draw_sprite_ext(spr_menu, 0, cx + 360 + _l, cy + 4 - _b, 1, 1, 0, c_white, clamp(1 - _ba, 0, 1))

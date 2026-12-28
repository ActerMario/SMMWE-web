var index = obj_panel_expand.header
var c_color = tex_col("PanelCircleColor", make_colour_rgb(89, 15, 16))
var posy = 3
var _moviendo = rueda_moviendo(), _sde = rueda_seccion(obj_panel_expand.rde), _sa = rueda_seccion(obj_panel_expand.ra)
if (_moviendo && _sde != _sa)
	cab_anima(sprite_index, spr_header_icons, 4, obj_panel_expand.rt, _sde, _sa, x - 133, y, scr_language(66 + _sde), scr_language(66 + _sa))
else
{
if (global.hd) draw_sprite_ext(sprite_index, index, x, y + 2, image_xscale, image_yscale, 0, c_black, 0.22)   // sombra de la 5.0.0
draw_sprite_ext(sprite_index,index,x,y,image_xscale,image_yscale,0,c_white,image_alpha);
draw_set_font(global.font_google);
draw_set_color(c_color);
draw_set_halign(fa_center);
draw_set_valign(fa_top);
switch index
{
	case 0:
	draw_text((x + (sprite_width / 2)), (y + posy + 1), scr_language(66))
	break
	case 1:
	draw_text((x + (sprite_width / 2)), (y + posy + 1), scr_language(67))
	break
	case 2:
	draw_text((x + (sprite_width / 2)), (y + posy + 1), scr_language(68))
	break
	case 3:
	draw_text((x + (sprite_width / 2)), (y + posy + 1), scr_language(69))
	break
}
}
draw_set_halign(fa_left);
draw_set_valign(fa_top);
// Puntitos debajo, como en SMM2: cuántas ruedas tiene la sección y en cuál estás
var _pag = obj_panel_expand.value, _ini = 1, _num = 2, _col = make_colour_rgb(18, 212, 237)
if (_pag == 3) { _ini = 3; _num = 1 }
else if (_pag >= 4 && _pag <= 9) { _ini = 4; _num = 6; _col = make_colour_rgb(110, 250, 32) }
else if (_pag >= 10) { _ini = 10; _num = 5; _col = make_colour_rgb(242, 239, 8) }
if (_num > 1)
{
	var _px = x + round(sprite_width / 2) - (_num - 1) * 4, _py = y + sprite_height + 5
	if (global.hd)   // como en la 5.0.0: redondos, todos igual de grandes y con su sombra
	{
		_px = x + round(sprite_width / 2) - (_num - 1) * 6
		_py = y + sprite_height + 8
		for (var i = 0; i < _num; i++)
		{
			draw_sprite_ext(spr_punto_rueda, 0, _px + i * 12, _py + 1, 1, 1, 0, c_black, (_ini + i == _pag) ? 0.22 : 0.1)
			draw_sprite_ext(spr_punto_rueda, 0, _px + i * 12, _py, 1, 1, 0, _col, (_ini + i == _pag) ? 1 : 0.45)
		}
	}
	else
	for (var i = 0; i < _num; i++)
	{
		var _cx = _px + i * 8, _es = (_ini + i == _pag)
		draw_set_color(_es ? _col : merge_colour(_col, c_black, 0.35))
		var _r = _es ? 2 : 1
		draw_rectangle(_cx - _r, _py - 1, _cx + _r, _py + 1, false)
		draw_rectangle(_cx - _r + 1, _py - _r, _cx + _r - 1, _py + _r, false)
	}
	draw_set_color(c_white)
}

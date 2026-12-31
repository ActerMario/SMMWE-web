/// @description Paso entre Niveles Mundiales y los Supermundos, como en SMM2 (curvas de Nwk_Title y Nwk_MyWTitle)
entra = true
t = 0
capas = false
with (obj_online_mundo) visible = false
with (obj_supermundo) visible = false
planeta = function(_s, _x, _y, _dx, _dy, _kx, _ky, _g) {   // gira y crece alrededor de su centro
	var _w = sprite_get_width(_s) / 2, _h = sprite_get_height(_s) / 2, _mx = _x + _w + _dx, _my = _y + _h + _dy
	draw_sprite_ext(_s, 0, _mx + lengthdir_x(_w * _kx, _g + 180) + lengthdir_x(_h * _ky, _g + 90), _my + lengthdir_y(_w * _kx, _g + 180) + lengthdir_y(_h * _ky, _g + 90), _kx, _ky, _g, c_white, 1)
}

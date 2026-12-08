// Animación de muerte de los que reaparecen (como obj_deadmario, sin reiniciar el nivel)
for (var i = 0; i < array_length(muertes); i++) draw_sprite(muertes[i].s, muertes[i].img, round(muertes[i].x), muertes[i].y)
// Encima de cada Mario, el número de jugador con su color
if (!global.mj_activo || instance_exists(obj_menu_pausa)) exit
var _cols = [make_colour_rgb(228, 32, 32), make_colour_rgb(20, 176, 30), make_colour_rgb(24, 84, 222), make_colour_rgb(238, 84, 160)]
draw_set_font(global.font_google)
draw_set_halign(fa_center); draw_set_valign(fa_bottom)
with (obj_mario)
{
	if (!visible || !variable_instance_exists(id, "mj_j")) continue
	var _pj = global.mj_jug[mj_j].pj
	// Justo encima del píxel más alto del sprite (se dibuja en y + 1); la punta de la flecha queda
	// a un píxel del dibujo
	var _arriba = round(y) + 1 + (sprite_get_bbox_top(sprite_index) - sprite_get_yoffset(sprite_index)) * abs(image_yscale)
	var _ty = _arriba - 6
	draw_set_colour(c_black)
	draw_text(x + 1, _ty + 1, "J" + string(mj_j + 1))
	draw_set_colour(_cols[_pj])
	draw_text(x, _ty, "J" + string(mj_j + 1))
	draw_triangle(x - 3, _ty + 1, x + 3, _ty + 1, x, _ty + 4, false)
}
draw_set_valign(fa_top); draw_set_halign(fa_left); draw_set_colour(c_white)

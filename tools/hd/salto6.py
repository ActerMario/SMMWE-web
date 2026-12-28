src=open('D:/Temp/hd/anim5.py',encoding='utf8').read();exec(src[:src.index("fin('scripts/scr_anim")])
fin('scripts/scr_anim_hover/scr_anim_hover.gml','''// Lo que hay dentro de la tarjeta elegida: dos saltitos de 2 píxeles y un descanso (medido en la 5.0.0)
function salto_carta() {
	if (!global.hd) return 0;
	var _t = current_time mod 1600
	if (_t >= 333) _t -= 333
	if (_t >= 290) return 0;
	return round(4.4 * sin(_t * pi / 290)) / 2;
}
''')
cam('objects/obj_card_item/Draw_0.gml','draw_sprite_ext(sprite_card, obj_draw, (camera_get_view_x(view_get_camera(0)) + suave(x_ver)), ((camera_get_view_y(view_get_camera(0)) - etop_ver)','var _salto = 0\nif (active == 1 && disabled == 0) _salto = salto_carta()   // (scr_anim_hover)\ndraw_sprite_ext(sprite_card, obj_draw, (camera_get_view_x(view_get_camera(0)) + suave(x_ver)), ((camera_get_view_y(view_get_camera(0)) - etop_ver - _salto)')
for p,t in F.items():open(B+p,'w',encoding='utf8',newline='').write(t)

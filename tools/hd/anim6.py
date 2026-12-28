# Desvanecimiento al cerrar la rueda (código fuente): solo una vez
src=open('D:/Temp/hd/anim5.py',encoding='utf8').read();exec(src[:src.index("fin('scripts/scr_anim")])
fin('scripts/scr_anim_hover/scr_anim_hover.gml','''// Al cerrar la ruedita se desvanece; la carta elegida y su porción aguantan hasta el final
function rueda5_cierra(_sonidos) {
	if (!global.hd || global.rue5_ok == 0) exit
	global.rue5_t = current_time
	global.rue5_ok = 0
	global.rue5_carta = -1
	global.rue5_hueco = -1
	if (_sonidos || !instance_exists(obj_panel_circle)) exit
	global.rue5_carta = obj_panel_circle.sprite_selected
	global.rue5_img = obj_panel_circle.image_selected
	with (obj_card_circle)
	{
		if (active == 1 && disabled == 0)
		{
			global.rue5_hueco = draw_hover
			global.rue5_val = value
		}
	}
}
function rueda5_dibuja() {
	if (!global.hd) exit
	var _son = false
	if (instance_exists(obj_rueda_sonidos)) _son = (obj_rueda_sonidos.cerrando == 0)
	if (instance_exists(obj_panel_expand) || _son)
	{
		sup5_copia(3)
		global.rue5_ok = 1
		exit
	}
	global.rue5_ok = 0
	var _a = 1 - (current_time - global.rue5_t) / 170
	if (_a <= 0 || !surface_exists(global.sup5[3])) exit
	var _x = camera_get_view_x(view_get_camera(0)), _y = camera_get_view_y(view_get_camera(0))
	draw_surface_ext(global.sup5[3], vista_x(), vista_y(), vista_w() / surface_get_width(global.sup5[3]), vista_h() / surface_get_height(global.sup5[3]), 0, c_white, _a)
	if (global.rue5_hueco != -1) draw_sprite(global.rue5_hueco, global.rue5_val, _x + 192, _y + 125)
	if (global.rue5_carta != -1) draw_sprite(global.rue5_carta, global.rue5_img, _x + 181, _y + 107)
}
''')
cam('objects/obj_persistent/Create_0.gml','global.sup5 = [-1, -1, -1]','''global.rue5_t = -99999
global.rue5_ok = 0
global.rue5_carta = -1
global.rue5_hueco = -1
global.rue5_img = 0
global.rue5_val = 0
global.sup5 = [-1, -1, -1, -1]''')
ini('objects/obj_panel_expand/Destroy_0.gml','rueda5_cierra(false)   // (scr_anim_hover)\n')
cam('objects/obj_rueda_sonidos/Create_0.gml','	cerrando = 15 ','	rueda5_cierra(true)   // (scr_anim_hover)\n	cerrando = 15 ')
ini('objects/obj_cursor/Draw_0.gml','rueda5_dibuja()\n')
for p,t in F.items():open(B+p,'w',encoding='utf8',newline='').write(t)
print(len(F))

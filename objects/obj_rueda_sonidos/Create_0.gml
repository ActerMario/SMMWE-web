// Rueda de los sonidos (la lupa en el modo Sonidos): cinco secciones, como la rueda de objetos.
// Un hueco sin objeto (objs = -1) saldría en gris.
image_speed = 0
pag = global.rueda_sonidos_sec
t = 0
esc = global.hd ? 0.08 : 0.6
rt = 1        // animación al cambiar de página (scr_rueda)
rde = pag
rdir = 1
anim = 0
encima = ""      // lo que hay debajo del ratón: "boton", "flecha", "cerrar", "carta"
encima_v = -1
porcion = -1
cerrando = 0
pend = -1
// Páginas, como en el vídeo: Emociones, Sobresaltos y Música tienen dos
cartas = [[0, 1, 2, 24, 25],
	[4, 3, 26, 5, 27],
	[28, 29, 6, 7, 8, 16],
	[9, 30, 31, 32, 33],
	[10, 11, 34, 35, 12, 13],
	[14, 36, 37, 17, 38, 39, 40, 41, 15],
	[42, 43, 20, 21, 44],
	[23, 22, 45, 18, 46, 19]]
pag_sec = [0, 0, 1, 1, 2, 3, 4, 4]
pag_ini = [0, 2, 4, 5, 6]   // primera página de cada sección
primera = [0, 5, 10, 16, 21, 27, 36, 41]   // primera porción de cada página en spr_rueda_sonidos_porcion
sitios = [[[181, 64], [228, 98], [210, 153], [152, 153], [134, 98]],
	[[181, 64], [228, 98], [210, 153], [152, 153], [134, 98]],
	[[181, 64], [224, 88], [224, 138], [181, 162], [138, 138], [138, 88]],
	[[181, 64], [228, 98], [210, 153], [152, 153], [134, 98]],
	[[181, 64], [224, 88], [224, 138], [181, 162], [138, 138], [138, 88]],
	[[181, 64], [213, 75], [230, 104], [224, 138], [198, 160], [164, 160], [138, 138], [132, 104], [149, 75]],
	[[181, 64], [228, 98], [210, 153], [152, 153], [134, 98]],
	[[181, 64], [224, 88], [224, 138], [181, 162], [138, 138], [138, 88]]]
objs = [obj_ubsi_snd_res, obj_ahh_snd_res, obj_risas_snd_res, obj_bebe_snd_res, obj_serpentina_snd_res, obj_aplausos_snd_res,
	obj_uhh_snd_res, obj_auh_snd_res, obj_bocina_snd_res, obj_cerdito_snd_res, obj_bombilla_snd_res, obj_error_snd_res,
	obj_nota_musical_snd_res, obj_remolino_snd_res, obj_fuegos_snd_res, obj_destello_snd_res, obj_golpe_gato_snd_res,
	obj_chisporreteo_snd_res, obj_n64_snd_res, -1, obj_bonus_snd_res, -1, obj_boss_snd_res, -1]
clics = [snd_circle_1, snd_circle_2, snd_circle_3, snd_circle_4, snd_circle_5, snd_circle_6, snd_circle_7, snd_circle_8]
switch (global.idioma)
{
	case 1: nombres = ["Emotions", "Surprises", "Reactions", "Animations", "Music"]; break
	case 2: nombres = ["Emoções", "Sustos", "Reações", "Animações", "Música"]; break
	case 3: nombres = ["Emozioni", "Sorprese", "Reazioni", "Animazioni", "Musica"]; break
	case 4: nombres = ["情感", "惊吓", "反应", "动画", "音乐"]; break
	default: nombres = ["Emociones", "Sobresaltos", "Reacciones", "Animaciones", "Música"]; break
}
sec = pag_sec[pag]
while (array_length(objs) < 48) array_push(objs, -1)
// Los de Super Mario Maker 2 (scr_sfx)
objs[19] = obj_galaxia_snd_res
objs[23] = obj_jefe_snd_res
objs[31] = obj_tele_snd_res
objs[32] = obj_ninja_snd_res
objs[45] = obj_karts_snd_res
objs[46] = obj_sunshine_snd_res
objs[21] = obj_latido_snd_res
objs[24] = obj_carcajadas_snd_res
objs[25] = obj_buu_snd_res
objs[26] = obj_lanzaconfeti_snd_res
objs[27] = obj_casi_snd_res
objs[28] = obj_derrumbe_snd_res
objs[29] = obj_drama_snd_res
objs[30] = obj_tambor_snd_res
objs[33] = obj_rayo_snd_res
objs[34] = obj_gloria_snd_res
objs[35] = obj_maldad_snd_res
objs[36] = obj_publico_snd_res
objs[37] = obj_cantante_snd_res
objs[38] = obj_fiesta_snd_res
objs[39] = obj_guitarra_snd_res
objs[40] = obj_remix_snd_res
objs[41] = obj_mareo_snd_res
objs[42] = obj_tranquila_snd_res
objs[43] = obj_terror_snd_res
objs[44] = obj_silencio_snd_res
objs[47] = obj_cucaracha_snd_res
// Huevo de pascua: tocando cinco veces el centro de la rueda de Música sale La cucaracha
dib = [0, 1, 2, 3, 4, 5, 6, 7]   // qué dibujo de rueda usa cada página
toques = 0
cucaracha = function()
{
	if (array_length(cartas[6]) > 5) exit
	cartas[6] = [42, 43, 20, 21, 44, 47]
	sitios[6] = sitios[7]
	primera[6] = 41
	dib[6] = 7
}
if (!variable_global_exists("cucaracha_ok")) global.cucaracha_ok = false
if (global.cucaracha_ok) cucaracha()
primero_ok = function()
{
	var _c = cartas[pag]
	for (var _i = 0; _i < array_length(_c); _i++)
	{
		if (objs[_c[_i]] != -1) return _c[_i]
	}
	return _c[0]
}
elegida = primero_ok()
// x del botón redondo de la sección _i
boton_x = function(_i)
{
	return cab_x(_i, sec)
}
// La X: si a los lados hay sitio (pantalla completa), en la fila de los botones, a la derecha del todo. Si no,
// en su sitio de siempre; con cuatro botones a la derecha no cabe ahí y baja un poco
cerrar_x = function()
{
	if (global.vdx >= 14) return 350 + max(30, global.vdx)
	return 350
}
cerrar_y = function()
{
	if (sec == 0 && global.vdx < 14) return 45 - global.vdy
	return 17 - global.vdy
}
// Zonas que se pueden pulsar, relativas a la vista: [x1, y1, x2, y2, tipo, valor] (también para el mando)
zonas = function()
{
	var _r = []
	if (cerrando > 0) return _r
	for (var _i = 0; _i < 5; _i++)
	{
		if (_i == sec) continue
		var _bx = boton_x(_i)
		array_push(_r, [_bx, 13 - global.vdy, _bx + 22, 35 - global.vdy, "boton", _i])
	}
	var _cx = cerrar_x(), _cy = cerrar_y()
	array_push(_r, [_cx, _cy, _cx + 15, _cy + 15, "cerrar", 0])
	array_push(_r, [30, 91, 100, 161, "flecha", -1])
	array_push(_r, [284, 91, 354, 161, "flecha", 1])
	var _s = sitios[pag]
	for (var _i = 0; _i < array_length(_s); _i++)
	{
		var _p = _s[_i]
		array_push(_r, [_p[0], _p[1], _p[0] + 22, _p[1] + 22, "carta", _i])
	}
	return _r
}
// Los ocho clics de la rueda de objetos: suena uno distinto según el sitio (trozo de la rueda, sección o página)
clic = function(_k)
{
	for (var _i = 0; _i < 8; _i++) snd3dw_stop(clics[_i])
	snd3dw_play(clics[clamp(_k, 0, 7)], 0, false)
}
cambiar = function(_n, _flecha)
{
	if (rt < 1) exit   // hasta que no acaba de girar, no se le puede dar otra vez
	var _antes = sec
	rde = pag
	rdir = (_flecha != 0) ? _flecha : ((_n > pag) ? 1 : -1)
	rt = global.hd ? 0 : 0.999   // sin HD cambia de golpe, sin animación
	pag = (_n + 8) mod 8
	sec = pag_sec[pag]
	global.rueda_sonidos_sec = pag
	elegida = primero_ok()
	encima = ""
	encima_v = -1
	porcion = -1
	// Como en la rueda de objetos: en la misma sección suena distinto al avanzar y al retroceder, y otro al cambiar de sección
	var _s = snd_palette_page2
	if (_flecha != 0 && sec == _antes) _s = (_flecha > 0) ? snd_page_enemies : snd_page_enemies2
	snd3dw_stop(snd_palette_page2)
	snd3dw_stop(snd_page_enemies)
	snd3dw_stop(snd_page_enemies2)
	snd3dw_play(_s, 0, false)
}
cerrar = function()
{
	rueda5_cierra(true)   // (scr_anim_hover)
	cerrando = 15   // los clics no llegan al nivel hasta que se quita del todo
	with (obj_cursor)
	{
		if (cont_panel_right == 3 || cont_panel_right == 1)
			cont_panel_right = 2
		if (cont_panel_left == 3 || cont_panel_left == 1)
			cont_panel_left = 2
		if (cont_panel_top == 3 || cont_panel_top == 1)
			cont_panel_top = 2
		cont_panel_creator = 2
	}
	with (obj_expand) { visible = true; active = 0 }
	if (obj_persistent.modo_android == 1)
		obj_creator_jugar_editar.visible = true
}
elegir = function(_f)
{
	var _o = objs[_f]
	if (_o == -1)
	{
		snd3dw_stop(snd_wrong)
		snd3dw_play(snd_wrong, 0, false)
		exit
	}
	var _c = array_create(12, noone), _ya = noone
	with (obj_card_item)
	{
		_c[value] = id
		if (obj == _o) _ya = id
		active = 0
	}
	if (_ya == noone)
	{
		// las cartas corren un sitio y la nueva entra en la última, como con los objetos
		for (var _i = 0; _i < 11; _i++)
		{
			_c[_i].obj = _c[_i + 1].obj
			_c[_i].obj_draw = _c[_i + 1].obj_draw
			_c[_i].bg_color = _c[_i + 1].bg_color
		}
		_ya = _c[11]
		_ya.obj = _o
		_ya.obj_draw = _f
		_ya.bg_color = sec
	}
	barra_sonidos_guarda()
	_ya.active = 1
	global.selected_card = -1
	if (_ya.value < 11) global.selected_card = _ya.value
	pend = _o
	snd3dw_play(snd_select_tile, 0, false)
	cerrar()
}

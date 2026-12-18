// Bloques on/off (los punteados): 0 rojo, 1 azul (interruptor rojo/azul), 2 verde, 3 rosa
// (interruptor verde/rosa). Los sprites verde/rosa y las cartas 246/247 los hace
// tools/plataformas_verde_rosa.py

function onoff_plat_sprite(_c) {
	var _suf = ""
	switch (_c) { case 1: _suf = "_blue"; break; case 2: _suf = "_verde"; break; case 3: _suf = "_rosa"; break }
	var _pre = "spr_"
	switch (global.apariencia)
	{
		case 0: _pre = "spr_SMB_"; break
		case 1: _pre = "spr_SMB3_"; break
		case 3: _pre = "spr_NSMBU_"; break
	}
	return asset_get_index(_pre + "onoffplatform" + _suf)
}

function onoff_plat_res(_c) {
	switch (_c)
	{
		case 1: return obj_onoffplatform_blue_res
		case 2: return obj_onoffplatform_verde_res
		case 3: return obj_onoffplatform_rosa_res
	}
	return obj_onoffplatform_res
}

function onoff_plat_juego(_res) {
	switch (_res)
	{
		case obj_onoffplatform_blue_res: return obj_onoffplatform_blue
		case obj_onoffplatform_verde_res: return obj_onoffplatform_verde
		case obj_onoffplatform_rosa_res: return obj_onoffplatform_rosa
	}
	return obj_onoffplatform
}

function onoff_plat_es_res(_o) {
	return (_o == obj_onoffplatform_res || _o == obj_onoffplatform_blue_res || _o == obj_onoffplatform_verde_res || _o == obj_onoffplatform_rosa_res)
}

// Carta de cada color (si un paquete de texturas trae hojas de cartas sin las nuevas, rojo/azul)
function onoff_plat_carta(_c) {
	var _n = sprite_get_number(spr_cards_SMW)
	switch (_c)
	{
		case 1: return 14
		case 2: return (_n > 247) ? 246 : 13
		case 3: return (_n > 247) ? 247 : 14
	}
	return 13
}

// Ventana de 4 (rojo, azul, verde, rosa); _sel es el color del bloque apretado
function onoff_plat_ventana(_sel) {
	with (instance_create((x + 8), (y + 9), obj_ventana))
	{
		sprite_index = spr_windows_4
		id_object = other.id
		index_object1 = onoff_plat_carta(0)
		index_object2 = onoff_plat_carta(1)
		index_object3 = onoff_plat_carta(2)
		index_object4 = onoff_plat_carta(3)
		selected_1 = (_sel == 0)
		selected_2 = (_sel == 1)
		selected_3 = (_sel == 2)
		selected_4 = (_sel == 3)
		number = 11
	}
}

// Cambiar este bloque del editor por el del color _c (y la carta de la barra de abajo)
function onoff_plat_cambiar(_c) {
	with (instance_create(x, y, obj_smoke))
	{
		sprite_index = spr_effect_transform
		image_speed = 0.3
	}
	global.onoff = _c
	instance_create(x, y, onoff_plat_res(_c))
	if instance_exists(obj_card_item)
	{
		with (obj_card_item)
		{
			if onoff_plat_es_res(obj)
			{
				obj = onoff_plat_res(_c)
				obj_draw = onoff_plat_carta(_c)
			}
		}
	}
	instance_destroy()
}

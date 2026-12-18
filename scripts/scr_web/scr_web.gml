// Utilidades para la versión web (HTML5).
// En navegador no hay sistema de archivos real: GameMaker guarda los archivos en
// localStorage y file_find_* no funciona, así que llevamos un índice de niveles.

#macro IS_WEB (os_browser != browser_not_a_browser)
#macro WEB_LEVEL_INDEX "levels_index.txt"
// APK de Android: de aquí se saca el último release para avisar de actualizaciones (ver folderPick/PickMe.java)
#macro APK_URL_ACTUALIZACION "https://api.github.com/repos/ActerMario/SMMWE-web/releases/latest"

function web_index_read() {
	var _list = ds_list_create()
	if file_exists(WEB_LEVEL_INDEX)
	{
		var _file = file_text_open_read(WEB_LEVEL_INDEX)
		while (!file_text_eof(_file))
		{
			var _name = file_text_read_string(_file)
			file_text_readln(_file)
			if (_name != "" && ds_list_find_index(_list, _name) == -1)
				ds_list_add(_list, _name)
		}
		file_text_close(_file)
	}
	return _list;
}

function web_index_write(_list) {
	var _file = file_text_open_write(WEB_LEVEL_INDEX)
	for (var i = 0; i < ds_list_size(_list); i++)
	{
		file_text_write_string(_file, _list[| i])
		file_text_writeln(_file)
	}
	file_text_close(_file)
}

function web_index_add(_filename) {
	if (!IS_WEB)
		return;
	var _name = filename_name(_filename)
	var _list = web_index_read()
	if (ds_list_find_index(_list, _name) == -1)
	{
		ds_list_add(_list, _name)
		web_index_write(_list)
	}
	ds_list_destroy(_list)
}

function web_index_remove(_filename) {
	if (!IS_WEB)
		return;
	var _name = filename_name(_filename)
	var _list = web_index_read()
	var _pos = ds_list_find_index(_list, _name)
	if (_pos != -1)
	{
		ds_list_delete(_list, _pos)
		web_index_write(_list)
	}
	ds_list_destroy(_list)
}

// Sustituto de file_find_first/next: añade a _out los niveles guardados que existan.
function web_index_list(_dir, _out) {
	var _list = web_index_read()
	for (var i = 0; i < ds_list_size(_list); i++)
	{
		if file_exists(_dir + _list[| i])
			ds_list_add(_out, _list[| i])
	}
	ds_list_destroy(_list)
}

// Wrapper de file_delete que mantiene el índice web al día.
function web_file_delete(_filename) {
	file_delete(_filename)
	web_index_remove(_filename)
}

// Borra ajustes, progreso y niveles guardados (botón "Borrar datos" del título).
function scr_borrar_datos() {
	file_delete(working_directory + "Settings_new.dat")
	file_delete(working_directory + "dsm_342.dat")
	file_delete(working_directory + "online_session.dat")
	file_delete(global.directorio + "_online_tmp.swe")
	var _niveles = ds_list_create()
	if IS_WEB
		web_index_list(global.directorio, _niveles)
	else
	{
		for (var _f = file_find_first((global.directorio + "*.swe"), 0); _f != ""; _f = file_find_next())
			ds_list_add(_niveles, _f)
		file_find_close()
	}
	for (var i = 0; i < ds_list_size(_niveles); i++)
		file_delete(global.directorio + _niveles[| i])
	ds_list_destroy(_niveles)
	if IS_WEB
		file_delete(WEB_LEVEL_INDEX)
}

// En las salas convertidas de GMS1, "Compatibility_Colour" y "Compatibility_Background_N" comparten
// profundidad. El runner de escritorio dibuja el fondo encima, pero HTML5 no; lo forzamos.
function web_fix_background_layers() {
	var _capas = layer_get_all()
	for (var i = 0; i < array_length(_capas); i++)
	{
		var _nombre = layer_get_name(_capas[i])
		if (string_pos("Compatibility_Background_", _nombre) == 1 && layer_get_depth(_capas[i]) >= 16777216)
			layer_depth(_capas[i], 16777215)
	}
}

// Hace que el lienzo ocupe toda la ventana del navegador manteniendo 16:9.
// El tamaño de la GUI no cambia (lo fija event_user(1)), así que todo se escala solo.
function web_fit_window() {
	var _bw = browser_width
	var _bh = browser_height
	if (_bw <= 0 || _bh <= 0)
		return;
	// En el móvil, al abrir el teclado (cuadros de texto) o al mostrarse/ocultarse la barra de
	// direcciones solo cambia el alto de la página: el juego se encogía y se veía cortado. Solo se
	// vuelve a ajustar si cambia el ancho (girar el móvil) o si es la primera vez.
	if (instance_exists(obj_persistent) && obj_persistent.modo_android == 1)
	{
		static _ultimo_ancho = -1
		if (_bw == _ultimo_ancho && window_get_width() > 0)
			return;
		_ultimo_ancho = _bw
	}
	var _s = min(_bw / global.gw, _bh / global.gh)
	var _w = floor(global.gw * _s)
	var _h = floor(global.gh * _s)
	if (window_get_width() != _w || window_get_height() != _h)
		window_set_size(_w, _h)
}

// Texto en el idioma del juego: 0 español, 1 inglés, 2 portugués, 3 italiano, 4 chino
function tr(_es, _en, _pt, _it, _zh) {
	switch (global.idioma)
	{
		case 0: return _es;
		case 2: return _pt;
		case 3: return _it;
		case 4: return _zh;
	}
	return _en;
}

// ¿Hay un menú abierto delante de algo que está a la profundidad _d? (los ajustes o el menú
// principal amarillo). Sirve para que los botones de detrás no reaccionen al ratón ni a los clics.
function menu_tapa(_d) {
	if (instance_exists(obj_settings_panel) && _d > obj_settings_panel.depth)
		return true;
	if (instance_exists(obj_edit_menu) && _d > obj_edit_menu.depth)
		return true;
	// Ventana de confirmación (Sí / X) por delante
	if (instance_exists(obj_ventana_verificar) && _d > obj_ventana_verificar.depth)
		return true;
	return false;
}

// Código fuente de esta versión (licencia GNU AGPL 3.0 de OpenWE: hay que ofrecerlo a quien juegue
// por internet). Cambiar por la dirección del repositorio público cuando esté subido.
#macro CODIGO_FUENTE_URL "https://github.com/ActerMario/SMMWE-web"

// Cuesta abajo Mario no llega a "aterrizar" (siempre está en el suelo), así que no se actualizaba
// yview, la altura a la que va la cámara: la cámara se quedaba arriba y Mario salía cortado por
// abajo. Con Mario en el suelo, si ha bajado más de una casilla desde su yview, se actualiza.
function camara_rampa() {
	if (state < 2 && vspeed >= 0 && (y + 32) > (yview + 16))
		yview = (y + 32)
}

// ---------- Thwomp: hacia arriba, Thwomp rojo, choques entre Thwomps y objetos encima ----------

// ¿Choca el Thwomp con algo sólido (o con otro Thwomp) en este rectángulo?
function thwomp_choca(_x1, _y1, _x2, _y2, _gate)
{
	return collision_rectangle(_x1, _y1, _x2, _y2, obj_solid, 0, 0) || collision_rectangle(_x1, _y1, _x2, _y2, obj_physicssolid, 0, 0)
		|| collision_rectangle(_x1, _y1, _x2, _y2, obj_solidphy, 0, 0) || collision_rectangle(_x1, _y1, _x2, _y2, obj_bullebill_base, 0, 0)
		|| (_gate != noone && collision_rectangle(_x1, _y1, _x2, _y2, _gate, 0, 0))
		|| collision_rectangle(_x1, _y1, _x2, _y2, obj_thwomp, 0, 1)
}

// Thwomp rojo en «todas las direcciones»: hacia dónde está Mario (sin diagonales). 0 = no ataca
// 1 abajo, 2 izquierda, 3 derecha, 4 arriba (los mismos valores que direct_t)
function thwomp_dir_mario()
{
	if (!instance_exists(obj_mario))
		return 0
	var _m = instance_nearest(x, y, obj_mario)
	// En su columna: abajo o arriba
	if (_m.x > (bbox_left - 24) && _m.x < (bbox_right + 24))
	{
		if (_m.y > (bbox_bottom - 7))
			return 1
		if (_m.y < (bbox_top + 2) && _m.y > (bbox_top - 200))
			return 4
	}
	// A su altura: izquierda o derecha
	if (_m.y > (bbox_top - 40) && _m.y < (bbox_bottom - 7))
	{
		if (_m.x < (bbox_left + 4) && _m.x > (bbox_left - 176))
			return 2
		if (_m.x > (bbox_right - 4) && _m.x < (bbox_right + 176))
			return 3
	}
	// En diagonal (cerca): primero en vertical hasta su altura, luego irá hacia los lados
	if (abs(_m.x - x) < 176)
	{
		if (_m.y > (bbox_bottom - 7) && _m.y < (bbox_bottom + 200))
			return 1
		if (_m.y < (bbox_top - 40) && _m.y > (bbox_top - 200))
			return 4
	}
	return 0
}

// Convierte el Thwomp recién creado en el juego en un Thwomp rojo
function thwomp_hacer_rojo()
{
	rojo = 1
	switch global.apariencia
	{
		case 0: s_thwomp = spr_SMB_thwomp_rojo; s_thwomp_h = spr_SMB_thwomp_h_rojo; break
		case 1: s_thwomp = spr_SMB3_thwomp_rojo; s_thwomp_h = spr_SMB3_thwomp_h_rojo; break
		case 2: s_thwomp = spr_thwomp_rojo; s_thwomp_h = spr_thwomp_h_rojo; break
		default: s_thwomp = spr_NSMBU_thwomp_rojo; s_thwomp_h = spr_NSMBU_thwomp_h_rojo; break
	}
	sprite_index = s_thwomp
	if (direct_t == 2 || direct_t == 3)
		sprite_index = s_thwomp_h
}

// Convierte el Thwomp recién creado en el juego en un Thwomp de hielo: como uno normal, pero no
// hace daño (por ningún lado se le puede tocar) y se puede ir encima
function thwomp_hacer_hielo()
{
	hielo = 1
	switch global.apariencia
	{
		case 0: s_thwomp = spr_SMB_thwomp_hielo; s_thwomp_h = spr_SMB_thwomp_h_hielo; break
		case 1: s_thwomp = spr_SMB3_thwomp_hielo; s_thwomp_h = spr_SMB3_thwomp_h_hielo; break
		case 2: s_thwomp = spr_thwomp_hielo; s_thwomp_h = spr_thwomp_h_hielo; break
		default: s_thwomp = spr_NSMBU_thwomp_hielo; s_thwomp_h = spr_NSMBU_thwomp_h_hielo; break
	}
	sprite_index = s_thwomp
	if (direct_t == 2 || direct_t == 3)
		sprite_index = s_thwomp_h
}

// Thwomp morado (fuego + hielo): hace las dos cosas, la del rojo y la del de hielo
function thwomp_hacer_morado()
{
	rojo = 1
	hielo = 1
	switch global.apariencia
	{
		case 0: s_thwomp = spr_SMB_thwomp_morado; s_thwomp_h = spr_SMB_thwomp_h_morado; break
		case 1: s_thwomp = spr_SMB3_thwomp_morado; s_thwomp_h = spr_SMB3_thwomp_h_morado; break
		case 2: s_thwomp = spr_thwomp_morado; s_thwomp_h = spr_thwomp_h_morado; break
		default: s_thwomp = spr_NSMBU_thwomp_morado; s_thwomp_h = spr_NSMBU_thwomp_h_morado; break
	}
	sprite_index = s_thwomp
	if (direct_t == 2 || direct_t == 3)
		sprite_index = s_thwomp_h
}

// Editor: a qué Thwomp se convierte este (self = obj_thwomp_res) al soltarle fuego (_fuego) o hielo
function thwomp_res_destino(_fuego)
{
	var _r = (object_index == obj_thwomp_rojo_res || object_index == obj_thwomp_morado_res)
	var _h = (object_index == obj_thwomp_hielo_res || object_index == obj_thwomp_morado_res)
	if (_fuego) _r = true
	else _h = true
	if (_r && _h) return obj_thwomp_morado_res
	if (_r) return obj_thwomp_rojo_res
	return obj_thwomp_hielo_res
}

// Thwomp de hielo tocando a Mario (self = Thwomp): no hace daño; hace de pared por los lados y de
// techo por abajo (encima ya está thwomp_tope_llevar)
function thwomp_hielo_mario(_m)
{
	if (_m.bbox_bottom <= (bbox_top + 4))
		exit
	// Bajando encima de Mario: lo empuja hacia abajo (contra el suelo lo aplasta)
	if ((y - yprevious) > 0 && _m.y > y && _m.x > (bbox_left - 4) && _m.x < (bbox_right + 4))
	{
		_m.y += ((bbox_bottom + 1) - _m.bbox_top)
		thwomp_aplasta(_m)
		exit
	}
	if (_m.bbox_top >= (bbox_bottom - 6) && _m.vspeed < 0)
	{
		_m.vspeed = 0
		_m.y += ((bbox_bottom + 1) - _m.bbox_top)
		thwomp_aplasta(_m)
		exit
	}
	if (_m.x < x)
		_m.x -= ((_m.bbox_right - bbox_left) + 1)
	else
		_m.x += ((bbox_right - _m.bbox_left) + 1)
	_m.hspeed = 0
	thwomp_aplasta(_m)
}

// Mario empujado por un Thwomp de hielo / morado: si queda metido en una pared, el suelo o el techo
// (entre el Thwomp y lo sólido), muere aplastado
function thwomp_aplasta(_m)
{
	if (!instance_exists(_m))
		exit
	var _yo = id
	var _dentro = false
	with (_m)
	{
		var _l = bbox_left + 1, _t = bbox_top + 2, _r = bbox_right - 1, _b = bbox_bottom - 1
		if (collision_rectangle(_l, _t, _r, _b, obj_solid, 0, 1) || collision_rectangle(_l, _t, _r, _b, obj_physicssolid, 0, 1) || collision_rectangle(_l, _t, _r, _b, obj_bullebill_base, 0, 1))
			_dentro = true
		var _o = collision_rectangle(_l, _t, _r, _b, obj_thwomp, 0, 1)
		if (_o != noone && _o != _yo)
			_dentro = true
	}
	if (_dentro)
		thwomp_mario_muere(_m)
}
function thwomp_mario_muere(_m)
{
	if (!instance_exists(_m) || instance_exists(obj_deadmario))
		exit
	instance_create(_m.x, _m.y, obj_deadmario)
	with (_m)
		instance_destroy()
}

// Editor: fuego (-> rojo) o hielo (-> de hielo) soltado encima de un Thwomp (self = obj_thwomp_res)
function thwomp_rojo_res_crear()
{
	thwomp_res_convertir(obj_thwomp_rojo_res)
}

function thwomp_res_convertir(_obj)
{
	if (object_index == _obj)
	{
		snd3dw_play(snd_wrong, 0, false)
		exit
	}
	with (instance_create(x, y, obj_smoke))
	{
		sprite_index = spr_effect_transform
		image_speed = 0.3
	}
	snd3dw_play(scr_snd_powerup(), 0, false)
	var _dt = direct_t, _rot = rotacion
	with (instance_create(x, y, _obj))
	{
		wings = other.wings
		paracaidas = other.paracaidas
		progresivo = other.progresivo
		if (_obj == obj_thwomp_rojo_res || _obj == obj_thwomp_morado_res)
		{
			direct_t = 0   // el rojo (y el morado) empieza en todas las direcciones
			rotacion = 0
		}
		else
		{
			if (_dt == 0) { _dt = 1; _rot = 0 }   // el de hielo no tiene «todas las direcciones»
			direct_t = _dt
			rotacion = _rot
		}
	}
	instance_destroy()
}

// Fin del paso del Thwomp: la parte de arriba es un suelo semisólido (obj_thwomp_tope) para que los
// objetos (trampolín, enemigos, objetos...) se queden encima en vez de atravesarlo, y se mueven con él.
// Si al moverse algo que sobresale choca con una pared, se queda ahí.
function thwomp_tope_llevar()
{
	if (!variable_instance_exists(id, "thw_tope"))
		thw_tope = noone
	if (!instance_exists(thw_tope))
	{
		thw_tope = instance_create_depth(bbox_left, bbox_top, depth, obj_thwomp_tope)
		thw_tope.dueno = id
	}
	var _dx = x - xprevious
	var _dy = y - yprevious
	if (_dx != 0 || _dy != 0)
	{
		var _top = thw_tope.bbox_top
		var _l = thw_tope.bbox_left
		var _r = thw_tope.bbox_right
		var _yo = id
		// Mario de pie encima se mueve con él
		with (obj_mario)
		{
			if (state < 2 && vspeed >= 0 && bbox_right >= _l && bbox_left <= _r && bbox_bottom >= (_top - 2) && bbox_bottom <= (_top + 2))
			{
				if (_dx != 0 && (!collision_rectangle((bbox_left + _dx), (bbox_top + 1), (bbox_right + _dx), (bbox_bottom - 3), obj_solid, 0, 0)))
					x += _dx
				if (_dy > 0 || (_dy < 0 && (!collision_rectangle(bbox_left, (bbox_top + _dy), bbox_right, (bbox_top - 1), obj_solid, 0, 0))))
					y += _dy
				else if (_dy < 0)
				{
					// subiendo contra el techo: aplastado
					with (_yo)
						thwomp_mario_muere(other)
				}
			}
		}
		with (obj_physicsparent)
		{
			if (id != _yo && object_index != obj_thwomp && (!object_is_ancestor(object_index, obj_thwomp)) && bbox_right >= _l && bbox_left <= _r && bbox_bottom >= (_top - 2) && bbox_bottom <= (_top + 2) && vspeed >= 0)
			{
				var _cogido = variable_instance_exists(id, "held") && held == 1
				if (!_cogido)
				{
					if (_dx != 0 && (!collision_rectangle((bbox_left + _dx), (bbox_top + 1), (bbox_right + _dx), (bbox_bottom - 3), obj_solid, 0, 0)))
						x += _dx
					if (_dy > 0 || (_dy < 0 && (!collision_rectangle(bbox_left, (bbox_top + _dy), bbox_right, (bbox_top - 1), obj_solid, 0, 0))))
						y += _dy
				}
			}
		}
	}
	thw_tope.x = bbox_left
	thw_tope.y = bbox_top
	thw_tope.image_xscale = (bbox_right - bbox_left + 1) / 16
}

// Donut: un Thwomp encima también lo hace caer, como Mario
function donut_thwomp()
{
	var _t = collision_rectangle(bbox_left, (bbox_top - 3), bbox_right, (bbox_top + 1), obj_thwomp, 0, 0)
	return (_t != noone && _t.bbox_bottom <= (bbox_top + 1))
}

// Thwomp con estrellas (editor: progresivo 0-2; juego: velocidad): 1 estrella x1.5, 2 estrellas x2
function thw_v()
{
	if (!variable_instance_exists(id, "velocidad"))
		return 1
	return 1 + (0.5 * velocidad)
}

// Editor: estrella soltada encima de un Thwomp (self = obj_thwomp_res): sube la velocidad (máximo 2)
function thwomp_res_estrella()
{
	if (progresivo >= 2)
	{
		snd3dw_play(snd_wrong, 0, false)
		exit
	}
	progresivo++
	snd3dw_play(scr_snd_powerup(), 0, false)
	with (instance_create(x, y, obj_smoke))
	{
		sprite_index = spr_effect_transform
		image_speed = 0.3
	}
}

// Thwomp cayendo sobre una rampa: se apoya en el punto más alto de la rampa que tiene debajo
function thwomp_rampa()
{
	if (vspeed < 0 || !instance_exists(obj_slopeparent))
		return false
	var _y1 = bbox_bottom + max(vspeed, 0) + 2
	var _a = rampa_superficie(bbox_left + 1, bbox_bottom - 14, _y1)
	var _b = rampa_superficie(bbox_right - 1, bbox_bottom - 14, _y1)
	var _s = _a
	if (_s < 0 || (_b >= 0 && _b < _s))
		_s = _b
	if (_s >= 0 && (bbox_bottom + max(vspeed, 0)) >= (_s - 1))
	{
		y += ((_s - 1) - bbox_bottom)
		vspeed = 0
		gravity = 0
		return true
	}
	return false
}

// Editor: fuego, hielo o estrella soltado encima de un Thwomp (la casilla sale en rojo porque está
// ocupada): se mete en él en vez de volver a su sitio. Como tuberia_meter.
function thwomp_soltar_encima()
{
	var _o = object_index
	if (_o != obj_fireflower_res && _o != obj_podoboo_res && _o != obj_ice_res && _o != obj_star_res)
		return false
	var _t = collision_rectangle(x + 4, y + 4, x + 11, y + 11, obj_thwomp_res, false, true)
	if (_t == noone)
		return false
	if (_o == obj_star_res)
	{
		with (_t)
			thwomp_res_estrella()
	}
	else
	{
		var _fuego = (_o == obj_fireflower_res || _o == obj_podoboo_res)
		with (_t)
			thwomp_res_convertir(thwomp_res_destino(_fuego))
	}
	instance_destroy()
	return true
}

// Editor (arrastrando): objeto en el que se puede meter lo que se arrastra (Thwomp: fuego, hielo,
// estrella; tubería: enemigos y objetos). noone si no hay ninguno
function editor_meter_destino()
{
	var _o = object_index
	var _t
	if (_o == obj_fireflower_res || _o == obj_podoboo_res || _o == obj_ice_res || _o == obj_star_res)
	{
		_t = collision_rectangle(x + 4, y + 4, x + 11, y + 11, obj_thwomp_res, false, true)
		if (_t != noone)
			return _t
	}
	_t = base_destino()
	if (_t != noone)
		return _t
	if (_o != obj_tuberia_res && !is_undefined(tuberia_juego(object_get_name(_o))))
	{
		_t = collision_rectangle(x + 4, y + 4, x + 11, y + 11, obj_tuberia_res, false, true)
		if (_t != noone && _t.warp == 0 && _t.plant == 0)
			return _t
	}
	return noone
}

// El destino se agranda (expand2, como al pasar el ratón) mientras se arrastra algo encima que se puede meter
function editor_meter_marcar(_dst)
{
	if (!variable_instance_exists(id, "meter_dst"))
		meter_dst = noone
	if (_dst == meter_dst)
		exit
	if (meter_dst != noone && instance_exists(meter_dst))
	{
		with (meter_dst)
			expand2 = 2
	}
	meter_dst = _dst
	if (_dst != noone)
	{
		with (_dst)
		{
			crece_centro = 1
			expand2 = 1
		}
	}
}

// Marcador: con 6 llaves o más sale su contador debajo del de monedas (icono de llave, "x" y número).
// _tx es donde va el número (como el de monedas); _y la fila
function hud_llaves(_tx, _y)
{
	if (global.keys < 6)
		exit
	var _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
	draw_sprite_ext(spr_keyhud, global.apariencia, (_cx + 15), (_cy + _y), 1, 1, 0, c_white, 1)
	draw_text((_cx + _tx), (_cy + _y), string_hash_to_newline(string_add_zeros(global.keys, 2)))
}

// ---------------------------------------------------------------------------------------------
// Coinbase / Keybase. En el editor, la base vacía (obj_base_res) se convierte en Coinbase al soltarle
// monedas encima (obj_coinbase_res) o en Keybase con llaves (obj_keybase_res); progresivo = cuántas
// pide. Jugando (obj_base), al acercarse Mario se lleva sus monedas / llaves de una en una (las
// monedas mucho más rápido) y cuando las tiene todas desaparece. Con Coinbase hay un segundo contador
// de monedas en el marcador (global.base_monedas), que es lo que va gastando; se queda aunque la base
// desaparezca.

// Carta de la base vacía (248; la hoja de SMB2 no la tiene: la de la llave)
function base_carta()
{
	return (global.apariencia == 4) ? 146 : 248
}

// Monedas que vale un recurso de moneda soltado en un Coinbase (0 si no es moneda)
function base_valor_moneda(_o)
{
	if (_o == obj_coin_res) return 1
	if (_o == obj_coin10_res) return 10
	if (_o == obj_coin30_res) return 30
	if (_o == obj_coin50_res) return 50
	return 0
}

// Editor: base (Coinbase / Keybase, o la caja gris vacía) debajo de lo que se arrastra en la que se puede meter (noone si no hay)
function base_destino()
{
	var _llave = (object_index == obj_key_res)
	if (!_llave && base_valor_moneda(object_index) == 0)
		return noone
	// la base vacía es la caja gris que ya había (obj_pipebase_res)
	var _t = collision_rectangle(x + 4, y + 4, x + 11, y + 11, obj_base_res, false, true)
	if (_t == noone)
		_t = collision_rectangle(x + 4, y + 4, x + 11, y + 11, obj_pipebase_res, false, true)
	if (_t == noone)
		return noone
	if (_t.object_index == (_llave ? obj_coinbase_res : obj_keybase_res))
		return noone
	return _t
}

// Editor: mete esta moneda / llave en la base _dst (la convierte si está vacía) y se borra
function base_meter(_dst)
{
	var _llave = (object_index == obj_key_res)
	var _n = _llave ? 1 : base_valor_moneda(object_index)
	with (_dst)
	{
		if (object_index == obj_base_res || object_index == obj_pipebase_res)
		{
			with (instance_create(x, y, _llave ? obj_keybase_res : obj_coinbase_res))
			{
				progresivo = _n
				expand = 1
			}
			with (instance_create(x + 8, y + 8, obj_smoke))
			{
				sprite_index = spr_effect_transform
				image_speed = 0.3
			}
			instance_destroy()
		}
		else
		{
			progresivo = min(999, progresivo + _n)
			expand2 = 0
			expand = 1
		}
	}
	snd3dw_play(snd_colocar_item_bloque, 0, false)
	instance_destroy()
	return true
}

// Editor (Alarm_0 al soltar, casilla en rojo): ¿se ha metido en una base?
function base_soltar_encima()
{
	var _t = base_destino()
	if (_t == noone)
		return false
	return base_meter(_t)
}

// Editor: bocadillo con el icono (moneda / llave) y el número, arriba a la derecha del bloque
function base_burbuja(_x, _y, _llave, _n)
{
	switch global.apariencia
	{
		case 0: draw_set_font(global.wdigits_SMB); break
		case 1: draw_set_font(global.wdigits_SMB3); break
		case 4: draw_set_font(global.wdigits_SMB2); break
		default: draw_set_font(global.wdigits)
	}
	var _s = string(_n)
	var _w = 14 + string_width(_s)
	var _bx = round(_x) + 17, _by = round(_y) - 8, _h = 14
	draw_set_alpha(0.8)
	draw_set_colour(make_colour_rgb(52, 54, 66))
	draw_roundrect_ext(_bx, _by, _bx + _w, _by + _h, 8, 8, false)
	draw_triangle(_bx + 4, _by + _h - 1, _bx + 10, _by + _h - 1, _bx + 1, _by + _h + 6, false)
	draw_set_alpha(1)
	draw_set_colour(c_white)
	draw_sprite_part((_llave ? spr_keyhud : spr_coinhud), clamp(global.apariencia, 0, 2), 0, 0, 8, 8, _bx + 3, _by + 3)
	draw_text(_bx + 12, _by + 3, _s)
}

// Ventana de la carta (mantener pulsado en la llave o en la base vacía): llave / base vacía
function base_ventana(_es_llave)
{
	with (instance_create((x + 8), (y + 9), obj_ventana))
	{
		sprite_index = spr_windows_2
		id_object = other.id
		index_object1 = 146
		index_object2 = base_carta()
		selected_1 = _es_llave
		selected_2 = !_es_llave
		number = 2.1
	}
}

// Ventana: cambia la llave por la base vacía o al revés (y la carta elegida)
function base_llave_cambiar(_obj)
{
	with (instance_create((x - 8), (y - 8), obj_smoke))
	{
		sprite_index = spr_effect_transform
		image_speed = 0.3
	}
	global.llave_base = (_obj == obj_base_res)
	var _de = object_index
	instance_create(x, y, _obj)
	with (obj_card_item)
	{
		if (obj == _de)
		{
			obj = _obj
			obj_draw = (_obj == obj_base_res) ? base_carta() : 146
		}
	}
	if (global.select_resource == _de)
		global.select_resource = _obj
	instance_destroy()
}

// Juego: llaves que aún piden los Keybase (para poder coger más llaves que puertas)
function base_llaves_faltan()
{
	var _n = 0
	with (obj_base)
	{
		if (tipo == 1)
			_n += cantidad
	}
	return _n
}

// Juego (obj_levelmanager, fin de paso): las monedas que se cogen también suman al contador de las bases
function base_monedas_seguir()
{
	if (!variable_global_exists("base_prev"))
		global.base_prev = global.coins
	var _d = global.coins - global.base_prev
	if (_d < 0)
		_d += 100   // al llegar a 100 vuelve a 0 (vida extra)
	if (_d > 0 && _d < 60 && editor == 0)
		global.base_monedas = min(999, global.base_monedas + _d)
	global.base_prev = global.coins
}

// Marcador: contador de las monedas para los Coinbase (al lado del de monedas)
function hud_base_monedas(_x, _y)
{
	if (!variable_global_exists("base_hud") || !global.base_hud)
		exit
	if (global.condiciones == 1 && obj_levelmanager.editor == 0)
		_x += 34
	draw_text((camera_get_view_x(view_get_camera(0)) + _x), (camera_get_view_y(view_get_camera(0)) + _y), string_hash_to_newline(string_add_zeros(global.base_monedas, 3)))
}

// Juego: moneda / llave volando de Mario a la base
function base_vuela(_m, _spr)
{
	with (instance_create(_m.x, _m.y - 16, obj_base_vuela))
	{
		sprite_index = _spr
		destino = other.id
		x0 = x
		y0 = y
	}
}

// Juego (obj_base, paso)
function base_paso()
{
	if (fin > 0)
	{
		fin++
		if (fin > 24)
			instance_destroy()
		exit
	}
	if (tipo < 0)
		exit
	fx = x
	fy = y
	if (cantidad <= 0)
	{
		// Se abre: deja de ser sólido (escala 0: su máscara no ocupa nada; sacarlo del nivel lo
		// desactivaría) y se dibuja desvaneciéndose (base_dibujar dibuja a tamaño normal)
		fin = 1
		image_xscale = 0
		image_yscale = 0
		if (global.apariencia == 3)
			snd3dw_play(snd_NSMBU_doorlock_open, 0, false)
		else
			snd3dw_play(snd_SMB3_doorlock_open, 0, false)
		exit
	}
	if (espera > 0)
	{
		espera--
		exit
	}
	if (!instance_exists(obj_mario))
		exit
	var _m = instance_nearest(x + 16, y + 16, obj_mario)
	if (_m.state >= 2 || _m.bbox_right < (x - 24) || _m.bbox_left > (x + 56) || _m.bbox_bottom < (y - 24) || _m.bbox_top > (y + 56))
		exit
	if (tipo == 0 && global.base_monedas > 0)
	{
		global.base_monedas--
		cantidad--
		espera = 4
		base_vuela(_m, [spr_SMB_coin, spr_SMB3_coin, spr_coin, spr_NSMBU_coin, spr_SMB_coin][clamp(global.apariencia, 0, 4)])
		snd3dw_stop(scr_snd_coin())
		snd3dw_play(scr_snd_coin(), 0, false)
	}
	else if (tipo == 1 && global.keys > 0)
	{
		global.keys--
		if (global.keys <= 0)
		{
			with (obj_key_fallow)
				instance_destroy()
		}
		else
		{
			with (obj_key_fallow)
				followers = global.keys + 1
		}
		cantidad--
		espera = 24
		base_vuela(_m, [spr_SMB_key, spr_SMB3_key, spr_key, spr_NSMBU_key, spr_SMB_key][clamp(global.apariencia, 0, 4)])
		if (global.apariencia == 3)
			snd3dw_play(snd_NSMBU_getkey, 0, false)
		else
			snd3dw_play(snd_SMB3_getkey, 0, false)
	}
}

// Juego (obj_base, dibujo): el bloque, el bocadillo con lo que falta y, al abrirse, un destello que se va
function base_dibujar()
{
	var _spr = sprite_index
	if (fin > 0)
	{
		var _a = 1 - fin / 24
		draw_sprite_ext(_spr, 0, fx, fy, 1, 1, 0, c_white, _a * 0.6)
		draw_set_alpha(_a * 0.5)
		draw_set_colour(c_white)
		draw_rectangle(fx, fy, fx + 31, fy + 31, false)
		draw_set_alpha(1)
		exit
	}
	draw_sprite(_spr, 0, x, y)
	if (tipo >= 0 && cantidad > 0)
		base_burbuja(x, y, (tipo == 1), cantidad)
}

// El objeto en el que se va a meter algo crece desde su centro (no desde la esquina)
function crece_dx()
{
	if (!variable_instance_exists(id, "crece_centro"))
		return 0
	return (sprite_get_width(sprite_index) / 2 - sprite_get_xoffset(sprite_index)) * (1 - s_scalex)
}
function crece_dy()
{
	if (!variable_instance_exists(id, "crece_centro"))
		return 0
	return (sprite_get_height(sprite_index) / 2 - sprite_get_yoffset(sprite_index)) * (1 - s_scaley)
}

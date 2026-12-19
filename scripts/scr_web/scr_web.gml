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
	thw_alinear = false
	if (!instance_exists(obj_mario))
		return 0
	var _m = instance_nearest(x, y, obj_mario)
	// Con el cuerpo de Mario (su caja), no con su y: la y de Mario está muy por encima de sus pies y
	// a su lado parecía que estaba encima (el Thwomp se iba para arriba)
	var _mx = (_m.bbox_left + _m.bbox_right) / 2
	var _my = (_m.bbox_top + _m.bbox_bottom) / 2
	var _cx = (bbox_left + bbox_right) / 2
	// A su altura (se tocan en vertical): izquierda o derecha
	if (_m.bbox_bottom > (bbox_top + 2) && _m.bbox_top < (bbox_bottom - 2))
	{
		if (_mx < _cx && _mx > (bbox_left - 176))
			return 2
		if (_mx >= _cx && _mx < (bbox_right + 176))
			return 3
	}
	// En su columna: abajo o arriba
	if (_m.bbox_right > (bbox_left - 4) && _m.bbox_left < (bbox_right + 4))
	{
		if (_my > bbox_bottom && _my < (bbox_bottom + 200))
			return 1
		if (_my < bbox_top && _my > (bbox_top - 200))
			return 4
	}
	// En diagonal (cerca): primero en vertical hasta su altura (ahí se para: thwomp_alinear) y luego
	// va hacia los lados
	if (abs(_mx - _cx) < 176)
	{
		thw_alinear = true
		if (_my > bbox_bottom && _my < (bbox_bottom + 200))
			return 1
		if (_my < bbox_top && _my > (bbox_top - 200))
			return 4
		thw_alinear = false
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
	// El suelo de arriba es para los objetos: Mario encima cuenta como tocarlo (como en 3.5.1, hace
	// daño salvo con salto giratorio, que rebota), aunque esté de pie sin llegar a solaparse
	var _thw = id, _tt = thw_tope.bbox_top, _tl = thw_tope.bbox_left, _tr = thw_tope.bbox_right
	with (obj_mario)
	{
		if (state < 2 && vspeed >= 0 && bbox_right >= _tl && bbox_left <= _tr && bbox_bottom >= (_tt - 2) && bbox_bottom <= (_tt + 1) && !place_meeting(x, y, _thw))
			with (_thw) event_perform(ev_collision, obj_mario)   // dentro: other = este Mario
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
function hud_llaves(_tx, _y, _esc = 1)
{
	if (global.keys < 6)
		exit
	var _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
	if (_esc != 1)   // NSMBU / 3D World: su llave (22x16) al tamaño de la moneda de su marcador
		draw_sprite_ext(spr_keyhud, 3, (_cx + 13), (_cy + _y - 2), 0.75, 0.75, 0, c_white, 1)
	else
		draw_sprite_ext(spr_keyhud, global.apariencia, (_cx + 15), (_cy + _y), 1, 1, 0, c_white, 1)
	draw_text_transformed((_cx + _tx), (_cy + _y), string_hash_to_newline(string_add_zeros(global.keys, 2)), _esc, _esc, 0)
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
function hud_base_monedas(_x, _y, _esc = 1)
{
	if (!variable_global_exists("base_hud") || !global.base_hud)
		exit
	if (global.condiciones == 1 && obj_levelmanager.editor == 0)
		_x += 34
	draw_text_transformed((camera_get_view_x(view_get_camera(0)) + _x), (camera_get_view_y(view_get_camera(0)) + _y), string_hash_to_newline(string_add_zeros(global.base_monedas, 3)), _esc, _esc, 0)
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
	if (_m.state > 2 || _m.bbox_right < (x - 24) || _m.bbox_left > (x + 56) || _m.bbox_bottom < (y - 24) || _m.bbox_top > (y + 56))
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
		draw_sprite_ext(_spr, base_subimagen(), fx, fy, 1, 1, 0, c_white, _a * 0.6)
		draw_set_alpha(_a * 0.5)
		draw_set_colour(c_white)
		draw_rectangle(fx, fy, fx + 31, fy + 31, false)
		draw_set_alpha(1)
		exit
	}
	draw_sprite(_spr, base_subimagen(), x, y)
	// (la burbuja va en Draw End, base_dibujar_burbuja: encima de todo)
}
function base_dibujar_burbuja()
{
	if (fin > 0)
		exit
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

// Multijugador: un Mario entra en una tubería (self = obj_tuberia). Guarda de qué jugador es para
// el Mario que saldrá por el otro lado (si no, ese jugador se daba por muerto y volvía al inicio)
function tuberia_mj_entra(_m, _warp)
{
	mj_sal = undefined
	if (!global.mj_activo || !instance_exists(_m) || !variable_instance_exists(_m, "mj_j"))
		exit
	with (_m)
	{
		mj_cargar()
		mj_guardar_en(id)
		mj_pasar_a(_warp)
	}
	mj_sal = _warp
	mj_sal_d = [_m.mj_j, _m.mj_powerup, _m.mj_yoshi, _m.mj_ef, _m.mj_jugador]
}
// (self = el obj_player_warp que sale) copia el jugador de _de (la tubería o el warp anterior)
function tuberia_mj_sale(_de)
{
	if (!global.mj_activo)
		exit
	if (variable_instance_exists(_de, "mj_j"))
	{
		mj_j = _de.mj_j; mj_powerup = _de.mj_powerup; mj_yoshi = _de.mj_yoshi; mj_ef = _de.mj_ef; mj_jugador = _de.mj_jugador
	}
	else if (variable_instance_exists(_de, "mj_sal_d") && is_array(_de.mj_sal_d))
	{
		var _d = _de.mj_sal_d
		mj_j = _d[0]; mj_powerup = _d[1]; mj_yoshi = _d[2]; mj_ef = _d[3]; mj_jugador = _d[4]
	}
}
// (self = obj_player_warp) el Mario _nm que sale de la tubería pasa a ser este jugador
function tuberia_mj_nuevo(_nm)
{
	if (instance_exists(global.mj_dueno) && mj_es_mario(global.mj_dueno.object_index) && variable_instance_exists(global.mj_dueno, "mj_j"))
		mj_guardar_en(global.mj_dueno)
	mj_pasar_a(_nm)
	global.mj_dueno = noone
	with (_nm)
		mj_cargar()
}

// Fotograma de spr_base_vacia / spr_coinbase / spr_keybase: los mismos que la caja gris de OpenWE
// (spr_pipebase, obj_pipebase): 0 SMB (y SMB2), 1-4 SMB3 según el fondo, 5 SMW, 6 NSMBU
function base_subimagen()
{
	switch global.apariencia
	{
		case 1:
			var _n = (global.modo_noche == 1)
			switch global.bg_level
			{
				case "underground": case "ghost": return 2;
				case "castle": return 3;
				case "mountain": return _n ? 3 : 1;
				case "snow": return _n ? 4 : 1;
			}
			return _n ? 2 : 1;
		case 2: return 5;
		case 3: return 6;
	}
	return 0;
}

// Burbuja de una base en el editor (self = obj_base_res, obj_coinbase_res u obj_keybase_res)
function base_burbuja_editor()
{
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
		exit
	if (object_index != obj_base_res && drag == 0)
		base_burbuja(x_draw, y_draw, (object_index == obj_keybase_res), progresivo)
}
// Las burbujas de las bases encima de todos los objetos pero debajo de la mano (obj_cursor, Draw)
function burbujas_bajo_cursor()
{
	// Con un menú abierto (círculo de objetos, menú, ajustes, Guardabot, ventanas) el nivel queda
	// detrás: las burbujas también (los menús van a la misma profundidad que los objetos)
	if (instance_exists(obj_panel_circle) || instance_exists(obj_edit_menu) || instance_exists(obj_settings_panel)
		|| instance_exists(obj_ventana_verificar) || instance_exists(obj_gb_level)
		|| instance_exists(obj_panelparent))   // apariencia, entorno, tiempo, autoavance, condiciones, guardar
		exit
	with (obj_base_res) base_burbuja_editor()
	with (obj_base) base_dibujar_burbuja()
}

// Thwomp rojo que va en vertical porque Mario está en diagonal: al quedar a su altura se para ahí
// (se queda pegado, como al chocar) y ataca hacia el lado de Mario. Devuelve la dirección nueva o -1
function thwomp_alinear(_d)
{
	if (!variable_instance_exists(id, "thw_alinear") || !thw_alinear || ready != 1 || (_d != 1 && _d != 4) || !instance_exists(obj_mario))
		return -1
	var _m = instance_nearest(x, y, obj_mario)
	if (_m.bbox_bottom <= (bbox_top + 6) || _m.bbox_top >= (bbox_bottom - 6))
		return -1
	vspeed = 0
	hspeed = 0
	gravity = 0
	ready = 0
	xstart = x
	ystart = y
	return thwomp_dir_mario()
}

// ---------- Tu personaje del creador al jugar (sh_skin) ----------
// global.skin_jugar: 1 = al jugar se usan los colores de tu ropa y tu piel. Se guarda en un archivo
#macro SKIN_JUGAR_FILE "nm_skin_jugar.dat"
function skin_cargar()
{
	if (!variable_global_exists("skin_jugar"))
	{
		global.skin_jugar = 0
		if file_exists(working_directory + SKIN_JUGAR_FILE)
		{
			var _ft = file_text_open_read(working_directory + SKIN_JUGAR_FILE)
			global.skin_jugar = (string_trim(file_text_read_string(_ft)) == "1") ? 1 : 0
			file_text_close(_ft)
		}
	}
	// La ropa (si todavía no se ha abierto el modo online): los valores del archivo del creador
	if (!variable_global_exists("nm_ropa"))
	{
		global.nm_ropa = [0, 1, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 4, 4, 4, 4]
		global.nm_piel = 0
		if file_exists(working_directory + "nm_ropa.dat")
		{
			var _ft = file_text_open_read(working_directory + "nm_ropa.dat")
			var _p = string_split(file_text_read_string(_ft), ",")
			file_text_close(_ft)
			if (array_length(_p) >= 20)
			{
				try
				{
					for (var _i = 0; _i < 19; _i++) global.nm_ropa[_i] = real(_p[_i])
					global.nm_piel = clamp(real(_p[19]), 0, 4)
					for (var _i = 20; _i < min(array_length(_p), 24); _i++) global.nm_ropa[_i - 1] = real(_p[_i])
				}
				catch (_e) { global.nm_piel = 0 }
			}
		}
	}
}
function skin_guardar()
{
	var _ft = file_text_open_write(working_directory + SKIN_JUGAR_FILE)
	file_text_write_string(_ft, string(global.skin_jugar))
	file_text_close(_ft)
}
function skin_color(_v)
{
	var _cols = [c_white, make_colour_rgb(228, 24, 24), make_colour_rgb(40, 170, 60), make_colour_rgb(40, 100, 230), make_colour_rgb(250, 200, 0),
		make_colour_rgb(250, 120, 20), make_colour_rgb(250, 110, 180), make_colour_rgb(140, 60, 200), make_colour_rgb(40, 40, 48),
		make_colour_rgb(245, 245, 245), make_colour_rgb(140, 140, 150), make_colour_rgb(130, 80, 40), make_colour_rgb(110, 200, 250)]
	return _cols[clamp(_v, 0, 12)]
}
function skin_uniforme(_nombre, _col, _activo)
{
	shader_set_uniform_f(shader_get_uniform(sh_skin, _nombre), colour_get_red(_col) / 255, colour_get_green(_col) / 255, colour_get_blue(_col) / 255, _activo ? 1 : 0)
}
// Pone el shader para dibujar el sprite _spr del jugador (si es uno de los marcados por
// tools/skin_marcar.py: cada píxel lleva qué prenda es). Devuelve true si lo ha puesto (luego hay que
// llamar a shader_reset)
function skin_poner(_spr, _img = 0, _ropa = true)
{
	skin_cargar()
	if (!shader_is_compiled(sh_skin)) return false
	if (!variable_global_exists("skin_marcados"))
	{
		// 1: Mario o Luigi; 2: Toad o Toadette
		global.skin_marcados = ds_map_create()
		var _l = skin_lista()
		for (var _i = 0; _i < array_length(_l); _i++)
		{
			var _s = asset_get_index(_l[_i])
			if (_s >= 0) ds_map_add(global.skin_marcados, _s, (string_pos("toad", _l[_i]) > 0) ? 2 : 1)
		}
	}
	if (!ds_map_exists(global.skin_marcados, _spr)) return false
	// En el tema glitch, Mario y Luigi van sin gorra
	var _sin_gorra = glitch_activo() && ds_map_find_value(global.skin_marcados, _spr) == 1
	_ropa = _ropa && global.skin_jugar == 1
	if (!_ropa && !_sin_gorra) return false
	shader_set(sh_skin)
	if (_ropa)
	{
		var _r = global.nm_ropa
		var _pieles = [make_colour_rgb(255, 183, 98), make_colour_rgb(255, 214, 170), make_colour_rgb(232, 160, 100), make_colour_rgb(176, 112, 64), make_colour_rgb(112, 68, 38)]
		var _cpiel = _pieles[global.nm_piel]
		skin_uniforme("u_gorra", skin_color(_r[0]), _r[0] > 0 && _r[0] < 13)
		var _cami = _cpiel
		if (_r[1] != 13) _cami = skin_color(_r[1])
		skin_uniforme("u_cami", _cami, _r[1] > 0)
		// Sin peto: del color de la camiseta (si se ha cambiado)
		if (_r[2] == 13) skin_uniforme("u_peto", _cami, _r[1] > 0)
		else skin_uniforme("u_peto", skin_color(_r[2]), _r[2] > 0)
		skin_uniforme("u_zapa", skin_color(_r[4]), _r[4] > 0 && _r[4] < 13)
		skin_uniforme("u_piel", _cpiel, global.nm_piel > 0)
		skin_uniforme("u_pant", skin_color(_r[3]), _r[3] > 0 && _r[3] < 13)
	}
	else
	{
		var _no = ["u_gorra", "u_cami", "u_peto", "u_zapa", "u_piel", "u_pant"]
		for (var _i = 0; _i < 6; _i++) skin_uniforme(_no[_i], c_white, false)
	}
	shader_set_uniform_f(shader_get_uniform(sh_skin, "u_sin_gorra"), _sin_gorra ? 1 : 0)
	skin_uniforme("u_pelo", make_colour_rgb(110, 60, 24), true)
	var _tex = sprite_get_texture(_spr, _img)
	shader_set_uniform_f(shader_get_uniform(sh_skin, "u_tx"), texture_get_texel_width(_tex), texture_get_texel_height(_tex))
	return true
}

// draw_sprite_ext del jugador con su ropa del creador (si está activado y el sprite está marcado)
function skin_dibujar(_spr, _img, _x, _y, _xs, _ys, _rot, _col, _a)
{
	// En multijugador solo el jugador 1 lleva su ropa (los demás, la de siempre)
	var _otro = (variable_global_exists("mj_activo") && global.mj_activo && variable_instance_exists(id, "mj_j") && mj_j != 0)
	var _sk = skin_poner(_spr, _img, !_otro)
	draw_sprite_ext(_spr, _img, _x, _y, _xs, _ys, _rot, _col, _a)
	if _sk
		shader_reset()
}

// ---- Tema glitch ----
// Por dentro el nivel es de cielo ("sky", así funciona todo igual; sus gráficos se cambian por los glitch)
// con global.glitch = 1. En el archivo se guarda como "glitch": la 3.5.1 y las versiones viejas, que no
// lo conocen, lo abren como suelo.
function es_glitch()
{
	return variable_global_exists("glitch") && global.glitch == 1 && global.bg_level == "sky"
}
function entorno_guardar()
{
	if (es_glitch()) return "glitch"
	return global.bg_level
}
function entorno_cargar(_e)
{
	global.glitch = 0
	if (_e == "glitch")
	{
		global.glitch = 1
		return "sky"
	}
	return _e
}

// El tema glitch solo cambia las cosas dentro de un nivel (en el editor o jugando), no en los menús
function glitch_activo()
{
	return es_glitch() && instance_exists(obj_levelmanager)
}

// Cambia cada sprite de nivel por su versión glitch (sgl_<nombre>, de tools/glitch_sprites.py) al entrar
// en un nivel glitch, y lo deja como estaba al salir. Como estilo_3dw_sync: sprite_assign solo copia
// referencias; el contenido de antes (normal o de 3D World) se guarda en un sprite diminuto duplicado
function glitch_sync()
{
	if (!variable_global_exists("gl_activo"))
	{
		global.gl_activo = false
		global.gl_copias = []
	}
	var _quiero = glitch_activo()
	if (_quiero == global.gl_activo) exit
	if (!_quiero)
	{
		glitch_quitar()
		exit
	}
	var _l = glitch_lista()
	var _n = array_length(_l)
	// (-1: sin copia; si no, al rellenar el hueco GML pondría 0, que es un sprite de verdad)
	if (array_length(global.gl_copias) < _n) global.gl_copias = array_create(_n, -1)
	var _3dw = variable_global_exists("e3dw_activo") && global.e3dw_activo
	for (var i = 0; i < _n; i++)
	{
		var _s = asset_get_index(_l[i])
		if (_s < 0) continue
		var _g = -1
		if (_3dw) _g = asset_get_index("sgl_s3dw_" + _l[i])
		if (_g < 0) _g = asset_get_index("sgl_" + _l[i])
		if (_g < 0) continue
		if (global.gl_copias[i] < 0)
			global.gl_copias[i] = sprite_duplicate(spr_firemaker)
		sprite_assign(global.gl_copias[i], _s)
		sprite_assign(_s, _g)
	}
	global.gl_activo = true
}

function glitch_quitar()
{
	if (!variable_global_exists("gl_activo") || !global.gl_activo) exit
	var _l = glitch_lista()
	var _n = min(array_length(_l), array_length(global.gl_copias))
	for (var i = 0; i < _n; i++)
	{
		var _s = asset_get_index(_l[i])
		if (_s >= 0 && global.gl_copias[i] >= 0)
			sprite_assign(_s, global.gl_copias[i])
	}
	global.gl_activo = false
}

// Prefijo de los fondos glitch de cada estilo ("" es el de SMW): bg_glitch_<prefijo><capa>
function glitch_estilo()
{
	if (global.apariencia == 0 || global.apariencia == 4) return "smb1_"
	if (global.apariencia == 1) return "smb3_"
	if (global.apariencia == 3)
	{
		if (variable_global_exists("estilo_3dw") && global.estilo_3dw == 1) return "3dw_"
		return "nsmbu_"
	}
	return ""
}

// Música del tema glitch de cada estilo: la de Cielo a 0,6 de velocidad (tools/musica_glitch.py); la de
// SMW es la que trajo el usuario
function glitch_musica(_editor)
{
	var _e = glitch_estilo()   // "smb1_", "smb3_", "nsmbu_", "3dw_" o "" (SMW)
	var _n = "snd_music_glitch"
	if (_e != "") _n += "_" + string_copy(_e, 1, string_length(_e) - 1)
	if (_editor) _n += "_editor"
	var _s = asset_get_index(_n)
	if (_s < 0) _s = snd_music_glitch
	return _s
}

// Mando de la tele: en la APK lo lleva PickMe.java (tv*) y en la web web_import.js (web_tv_*).
// Ojo: la web en un móvil Android también da os_type == os_android, por eso el !IS_WEB.
#macro TV_NATIVO (os_type == os_android && !IS_WEB)
function tv_activo() {
	if (TV_NATIVO) return true;
	if (IS_WEB) return web_tv_activo() == 1;
	return false;
}
function tv_estado() { return TV_NATIVO ? tvEstado() : web_tv_estado(); }
function tv_pulsados() { return TV_NATIVO ? tvPulsados() : web_tv_pulsados(); }
function tv_leer() { return TV_NATIVO ? tvLeer() : web_tv_leer(); }
function tv_cursor(_menu) { if (TV_NATIVO) tvCursor(_menu); }
function tv_tocar(_x, _y) { if (TV_NATIVO) tvTocar(_x, _y); else web_tv_tocar(_x, _y); }
function tv_toque_ed(_a, _x, _y) { if (TV_NATIVO) tvToqueEd(_a, _x, _y); else web_tv_toque_ed(_a, _x, _y); }

// ---- Multijugador en red de la APK (la web en la misma ventana, WebCapa.java) ----
// Lo que la app nativa le pasa a la web: sesión, personaje e idioma
function apk_red_json()
{
    return json_stringify({ token: online_logged_in() ? global.online_token : "", user: online_logged_in() ? global.online_user : "", jugador: global.jugador, idioma: global.idioma })
}
// (web) aplica esos datos
function apk_red_aplicar(_apk)
{
    global.apk_red_datos = _apk
    try
    {
        var _d = json_parse(_apk)
        if (variable_struct_exists(_d, "idioma")) global.idioma = real(_d.idioma)
        if (variable_struct_exists(_d, "jugador")) global.jugador = clamp(real(_d.jugador), 0, 3)
        if (variable_struct_exists(_d, "token") && string(_d.token) != "")
        {
            global.online_token = string(_d.token)
            global.online_user = string(_d.user)
            online_apply_session()
        }
    }
    catch (_e) { }
}

// ¿Se juega en una tele? (Android TV o la web en una tele): sin controles táctiles
function tv_es_tele()
{
    if (TV_NATIVO) return apkEsTele() == 1
    if (IS_WEB) return web_tv_activo() == 1
    return false
}

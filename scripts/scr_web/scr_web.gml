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
	// En ordenador el lienzo va en píxeles reales de la pantalla (Windows al 125 %, zoom de la página...)
	var _real = (os_browser != browser_not_a_browser && instance_exists(obj_persistent) && obj_persistent.modo_android == 0)
	global.lienzo_d = 1
	if (_real)
	{
		global.lienzo_d = web_lienzo_escala()
		_bw = floor(_bw * global.lienzo_d + 0.01)
		_bh = floor(_bh * global.lienzo_d + 0.01)
	}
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
	// Opción de Pantalla de los ajustes: 1 16:9, 2 4:3, 3 estirada a toda la ventana, 4 completa sin estirar (se ve
	// más por los lados). En el móvil y la tele, siempre la primera
	var _modo = (_real && !global.tv_ligero) ? clamp(global.w_scale, 1, 4) : 1
	var _dx = 0, _dy = 0
	if (_modo == 2) _dy = 36
	var _llena = false   // el lienzo tapa toda la ventana
	if (_modo == 3 || _modo == 4)
	{
		// Hacia arriba: si no, quedaba una rayita sin tapar por los bordes (lo que sobra se sale de la página)
		_bw = ceil(browser_width * global.lienzo_d - 0.01)
		_bh = ceil(browser_height * global.lienzo_d - 0.01)
		var _nl = ceil(_bw / 1920)
		_bw = ceil(_bw / _nl)
		_bh = ceil(_bh / _nl)
		if (_bw mod global.gw != 0 && _bw mod 2 == 0) _bw += 1
		if (_bh mod global.gh != 0) while (_bh mod 2 == 0 || _bh mod 3 == 0) _bh += 1
		_bw *= _nl
		_bh *= _nl
		_llena = true
	}
	if (_modo == 4)
	{
		if (_bw / _bh > global.gw / global.gh) _dx = (global.gh * _bw / _bh - global.gw) / 2
		else _dy = (global.gw * _bh / _bw - global.gh) / 2
	}
	var _gw = global.gw + 2 * _dx, _gh = global.gh + 2 * _dy   // lo que mide el lienzo en píxeles del juego
	if (global.vista_modo != _modo || global.pant_dx != _dx || global.pant_dy != _dy)
	{
		global.vista_modo = _modo
		global.pant_dx = _dx
		global.pant_dy = _dy
		web_vista_raton(_gw / global.gw, _gh / global.gh)
		pantalla_gui()
	}
	var _s = min(_bw / _gw, _bh / _gh)
	var _w = floor(_gw * _s)
	var _h = floor(_gh * _s)
	if (_llena) { _w = _bw; _h = _bh }
	// La imagen se dibuja justo a este tamaño, sin suavizar (scr_suave). Salvo que sea un múltiplo exacto, se
	// usan medidas impares: así el borde de un píxel del juego nunca cae justo en el centro de uno de la pantalla
	// (ahí el redondeo bailaba y los dibujos cambiaban de forma al moverse)
	if (!_llena && (!instance_exists(obj_persistent) || obj_persistent.modo_android == 0))
	{
		var _n = ceil(_w / 1920)
		_w = floor(_w / _n)
		_h = floor(_h / _n)
		if (_w mod _gw != 0 && _w > _gw)
		{
			if (_w mod 2 == 0) _w -= 1
			_h = floor(_w * _gh / _gw)
			while (_h mod 2 == 0 || _h mod 3 == 0) _h -= 1
		}
		_w *= _n
		_h *= _n
	}
	// Si solo faltan unos píxeles para llegar al borde de la ventana, se llega (quedaba una rayita negra)
	if (_real && !_llena && (!instance_exists(obj_persistent) || obj_persistent.modo_android == 0))
	{
		var _nv = ceil(_bw / 1920)
		if (_bh > _h && _bh - _h <= 6 * _nv)
		{
			_h = ceil(_bh / _nv)
			if (_h mod _gh != 0) while (_h mod 2 == 0 || _h mod 3 == 0) _h += 1
			_h *= _nv
		}
		if (_bw > _w && _bw - _w <= 6 * _nv)
		{
			_w = ceil(_bw / _nv)
			if (_w mod _gw != 0 && _w mod 2 == 0) _w += 1
			_w *= _nv
		}
	}
	if (window_get_width() != _w || window_get_height() != _h)
		window_set_size(_w, _h)
	if (_real)
	{
		web_lienzo(_w, _h)
		global.lienzo_x = web_lienzo_x()
		global.lienzo_y = web_lienzo_y()
	}
	else
	{
		global.lienzo_x = (_bw - _w) / 2
		global.lienzo_y = (_bh - _h) / 2
	}
}

// La interfaz (GUI) cubre el lienzo entero; pantalla_gk() son sus píxeles por cada uno del juego
function pantalla_gui() {
	if (!instance_exists(obj_persistent)) exit
	var _s = obj_persistent.filter + 1
	display_set_gui_size((global.gw + 2 * global.pant_dx) * _s, (global.gh + 2 * global.pant_dy) * _s)
}
function pantalla_gk() { return display_get_gui_width() / (global.gw + 2 * global.pant_dx) }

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
// Ajustes se acaba de abrir: el mismo clic (o dedo) que lo abre no puede pulsar además lo que aparece debajo
function aj_recien() {
	return (instance_exists(obj_settings_panel) && current_time - obj_settings_panel.abierto_t < 150);
}
function menu_tapa(_d) {
	if (aj_recien()) return true
	if (instance_exists(obj_edit_menu) && obj_edit_menu.cerrando) return true   // el menú se está yendo
	if (instance_exists(obj_tactil_ed) && _d > obj_tactil_ed.depth) return true   // colocando los mandos táctiles
	if (instance_exists(obj_settings_panel) && _d > obj_settings_panel.depth)
		return true;
	if (instance_exists(obj_edit_menu) && _d > obj_edit_menu.depth)
		return true;
	// Ventana de confirmación (Sí / X) por delante
	if (instance_exists(obj_ventana_verificar) && _d > obj_ventana_verificar.depth)
		return true;
	if (instance_exists(obj_rueda_sonidos) && _d > obj_rueda_sonidos.depth)
		return true;
	if (carro_tapa_boton()) return true   // (scr_carrito)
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
			if (_dt == 0 && progresivo < 10) { _dt = 1; _rot = 0 }   // el de hielo no tiene «todas las direcciones»
			direct_t = _dt
			rotacion = _rot
		}
	}
	instance_destroy()
}

// Mario encima de un Thwomp que hace daño (self = Thwomp). El salto giratorio y Yoshi rebotan; thw_spin
// (obj_mario, Step) recuerda si venía girando, porque al tocar suelo stompstyle ya se ha puesto a 0
function thwomp_mario_encima(_m)
{
	if (!instance_exists(_m) || _m.invincible == -1 || instance_exists(obj_slider))
		exit
	var _giro = (_m.stompstyle == 1 || (variable_instance_exists(_m, "thw_spin") && _m.thw_spin == 1))
	if (_giro || global.yoshi == 1 || global.yoshi == 2)
	{
		if (_giro)
			_m.stompstyle = 1
		with (_m)
			event_user(1)
		snd3dw_stop(scr_snd_stomp())
		snd3dw_play(scr_snd_stomp(), 0, false)
		instance_create(_m.x, (_m.y + 22), obj_spinthump)
	}
	else
	{
		with (_m)
			event_user(0)
	}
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
		{
			with (_thw)
			{
				mj_ctx_otro()   // dentro: other = este Mario
				if (!variable_instance_exists(id, "hielo") || hielo == 0)
					thwomp_mario_encima(other)
			}
		}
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
	if ((progresivo mod 10) >= 2)   // (las decenas son el aire)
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

// ---------- Thwomp de aire (torbellino metido en cualquier Thwomp, también con rayo) ----------
// Se mueve cuando el jugador se mueve, esté donde esté: derecha, izquierda, saltar o mirar arriba =
// arriba, agacharse = abajo. Con una sola dirección solo hace caso a esa; con todas (direct_t 0) a las
// cuatro. No vuelve a moverse hasta que ha vuelto a su sitio (el rojo se queda donde choca, como siempre). En el editor se guarda en progresivo: +10 (las unidades siguen siendo las estrellas).
#macro THW_AIRE_ESC 1.2
#macro THW_AIRE_SALE 6

function thwomp_res_aire()
{
	if (progresivo >= 10)
	{
		snd3dw_play(snd_wrong, 0, false)
		exit
	}
	progresivo += 10
	direct_t = 0
	rotacion = 0
	snd3dw_play(scr_snd_powerup(), 0, false)
	with (instance_create(x, y, obj_smoke))
	{
		sprite_index = spr_effect_transform
		image_speed = 0.3
	}
}

// ¿Es un Thwomp de aire del editor?
function progresivo_aire()
{
	return (object_index == obj_thwomp_res || object_is_ancestor(object_index, obj_thwomp_res)) && progresivo >= 10
}

// Jugando: el Thwomp recién creado es de aire (se apunta para que no se duerma lejos de la cámara)
function thwomp_hacer_aire()
{
	aire = 1
	array_push(global.thw_aires, id)
}

// Silueta transparente: más grande y alrededor con todas las direcciones (_xs, _ys: escala del Thwomp)
function thwomp_aire_silueta(_x, _y, _xs, _ys, _col, _alpha)
{
	// Con una sola dirección: del mismo tamaño y asomando hacia donde apunta la flecha
	if (direct_t != 0)
	{
		var _ox = 0, _oy = 0
		if (direct_t == 1) _oy = THW_AIRE_SALE
		if (direct_t == 2) _ox = -THW_AIRE_SALE
		if (direct_t == 3) _ox = THW_AIRE_SALE
		if (direct_t == 4) _oy = -THW_AIRE_SALE
		draw_sprite_ext(sprite_index, image_index, _x + _ox * _ys, _y + _oy * _ys, _xs, _ys, 0, _col, _alpha)
		exit
	}
	var _dx = (sprite_get_width(sprite_index) / 2 - sprite_get_xoffset(sprite_index)) * (1 - THW_AIRE_ESC) * _xs
	var _dy = (sprite_get_height(sprite_index) / 2 - sprite_get_yoffset(sprite_index)) * (1 - THW_AIRE_ESC) * _ys
	draw_sprite_ext(sprite_index, image_index, _x + _dx, _y + _dy, _xs * THW_AIRE_ESC, _ys * THW_AIRE_ESC, 0, _col, _alpha)
}

// Tecla de una dirección (1 abajo, 2 izquierda, 3 derecha, 4 arriba): 0 suelta, 1 pulsada, 2 recién pulsada.
// En multijugador vale la de cualquier jugador
function thwomp_aire_tecla(_d)
{
	var _k = global.abajo, _k2 = global.abajo, _k3 = global.abajo
	if (_d == 2) { _k = global.izquierda; _k2 = _k; _k3 = _k }
	if (_d == 3) { _k = global.derecha; _k2 = _k; _k3 = _k }
	if (_d == 4) { _k = global.saltar; _k2 = global.saltar_spin; _k3 = global.arriba }
	_k = mj_vuelta(_k); _k2 = mj_vuelta(_k2); _k3 = mj_vuelta(_k3)
	if (!global.mj_activo)
	{
		if (keyboard_check_pressed(_k) || keyboard_check_pressed(_k2) || keyboard_check_pressed(_k3)) return 2
		if (keyboard_check(_k) || keyboard_check(_k2) || keyboard_check(_k3)) return 1
		return 0
	}
	var _b = mj_bit(_k), _b2 = mj_bit(_k2), _b3 = mj_bit(_k3), _r = 0
	for (var _j = 0; _j < array_length(global.mj_in); _j++)
	{
		var _e = global.mj_in[_j]
		if ((mj_tiene(_e.c, _b) && !mj_tiene(_e.p, _b)) || (mj_tiene(_e.c, _b2) && !mj_tiene(_e.p, _b2)) || (mj_tiene(_e.c, _b3) && !mj_tiene(_e.p, _b3))) return 2
		if (mj_tiene(_e.c, _b) || mj_tiene(_e.c, _b2) || mj_tiene(_e.c, _b3)) _r = 1
	}
	return _r
}

// ¿Tiene sitio para ir hacia allí? (si no, con la tecla pulsada daría golpes sin parar contra la pared)
function thwomp_aire_libre(_d)
{
	if (_d == 1)
	{
		if (instance_exists(obj_slopeparent) && (rampa_superficie(bbox_left + 1, bbox_bottom - 14, bbox_bottom + 2) >= 0 || rampa_superficie(bbox_right - 1, bbox_bottom - 14, bbox_bottom + 2) >= 0))
			return false
		return !(thwomp_choca(bbox_left + 1, bbox_bottom + 1, bbox_right - 1, bbox_bottom + 2, obj_onewaygate_top) || collision_rectangle(bbox_left, bbox_bottom + 1, bbox_right, bbox_bottom + 2, obj_solidtop, 0, 0))
	}
	if (_d == 2)
		return !(bbox_left <= 1 || thwomp_choca(bbox_left - 2, bbox_top + 1, bbox_left, bbox_bottom - 2, obj_onewaygate_right))
	if (_d == 3)
		return !(bbox_right >= room_width - 2 || thwomp_choca(bbox_right, bbox_top + 1, bbox_right + 2, bbox_bottom - 2, obj_onewaygate_left))
	return !(bbox_top <= 1 || thwomp_choca(bbox_left + 1, bbox_top - 2, bbox_right - 1, bbox_top - 1, obj_onewaygate_bottom))
}

// Cada paso: mira hacia dónde se mueve el jugador. Devuelve true si tiene que salir ahora (y en dir_act
// hacia dónde, con todas las direcciones). Manda la última tecla pulsada
function thwomp_aire_mover()
{
	aire_t++
	var _mejor = 0
	for (var _d = 1; _d <= 4; _d++)
	{
		var _p = thwomp_aire_tecla(_d)
		if (_p == 2) aire_orden[_d] = aire_t
		if (_p == 0 || (direct_t != 0 && direct_t != _d)) continue
		if (ready != 0 || !thwomp_aire_libre(_d)) continue
		if (_mejor == 0 || aire_orden[_d] > aire_orden[_mejor]) _mejor = _d
	}
	// Moviéndose, esperando tras el golpe o volviendo a su sitio: no hace caso
	if (ready != 0 || !instance_exists(obj_mario)) return false
	if (direct_t == 0) dir_act = _mejor
	return (_mejor != 0)
}

// Lejos de la cámara el juego duerme casi todo. Los Thwomps de aire siguen despiertos, con el terreno que
// tienen alrededor (obj_levelmanager, End Step: primero la zona y al final ellos; los enemigos no)
function thwomp_aire_zona()
{
	if (!variable_global_exists("thw_aires")) global.thw_aires = []
	for (var _i = 0; _i < array_length(global.thw_aires); _i++)
	{
		var _t = global.thw_aires[_i]
		if (instance_exists(_t))
			instance_activate_region(_t.x - 80, _t.y - 80, 160, 160, true)
	}
}
function thwomp_aire_despertar()
{
	for (var _i = 0; _i < array_length(global.thw_aires); _i++)
		instance_activate_object(global.thw_aires[_i])
}

// Thwomp cayendo sobre una rampa: se apoya en el punto más alto de la rampa que tiene debajo
function thwomp_rampa()
{
	if (vspeed < 0 || !instance_exists(obj_slopeparent))
		return false
	var _y1 = bbox_bottom + max(vspeed, 0) + 2
	var _a = rampa_superficie(bbox_left + 1, bbox_bottom - 14, _y1)
	var _b = rampa_superficie(bbox_right - 1, bbox_bottom - 14, _y1)
	var _bq = global.bal_quien
	var _s = _a
	if (_s < 0 || (_b >= 0 && _b < _s))
		_s = _b
	if (_s >= 0 && (bbox_bottom + max(vspeed, 0)) >= (_s - 1))
	{
		if (_bq != noone) balancin_golpazo(_bq, (bbox_left + bbox_right) / 2)
		y += ((_s - 1) - bbox_bottom)
		vspeed = 0
		gravity = 0
		return true
	}
	return false
}

// Editor: Podoboo (fuego), hielo o estrella soltado encima de un Thwomp (la casilla sale en rojo porque está
// ocupada): se mete en él en vez de volver a su sitio. Como tuberia_meter.
function thwomp_soltar_encima()
{
	var _o = object_index
	if (_o != obj_podoboo_res && _o != obj_ice_res && _o != obj_star_res && _o != obj_torbellino_res)
		return false
	var _t = collision_rectangle(x + 4, y + 4, x + 11, y + 11, obj_thwomp_res, false, true)
	if (_t == noone)
		return false
	if (_o == obj_star_res)
	{
		with (_t)
			thwomp_res_estrella()
	}
	else if (_o == obj_torbellino_res)
	{
		with (_t)
			thwomp_res_aire()
	}
	else
	{
		var _fuego = (_o == obj_podoboo_res)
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
	if (_o == obj_podoboo_res || _o == obj_ice_res || _o == obj_star_res || _o == obj_torbellino_res)
	{
		_t = collision_rectangle(x + 4, y + 4, x + 11, y + 11, obj_thwomp_res, false, true)
		if (_t != noone)
			return _t
	}
	_t = elem_destino()
	if (_t != noone)
		return _t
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
	px_roundrect(_bx, _by, _bx + _w, _by + _h, 8, 8, false)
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

// ---------------------------------------------------------------------------------------------------
// Keyflip: la llave tumbada. Andando se empuja, con el botón de correr se coge y se lanza (como el
// trampolín, obj_holdparent) y abre un Keybase al tocarlo: vale por una llave y se gasta.
function keyflip_sprite()
{
	switch global.apariencia
	{
		case 1: return spr_SMB3_keyflip
		case 2: return spr_keyflip
		case 3: return spr_NSMBU_keyflip
	}
	return spr_SMB_keyflip
}

function keyflip_ventana(_flip)
{
	with (instance_create((x + 8), (y + 9), obj_ventana))
	{
		sprite_index = spr_windows_2
		id_object = other.id
		index_object1 = 146
		index_object2 = 249
		selected_1 = !_flip
		selected_2 = _flip
		number = 2.1
	}
}

function keyflip_cambiar(_obj)
{
	with (instance_create(x, y, obj_smoke))
	{
		sprite_index = spr_effect_transform
		image_speed = 0.3
	}
	global.keyflip = (_obj == obj_keyflip_res)
	var _de = object_index
	instance_create(x, y, _obj)
	with (obj_card_item)
	{
		if (obj == _de)
		{
			obj = _obj
			obj_draw = global.keyflip ? 249 : 146
		}
	}
	if (global.select_resource == _de)
		global.select_resource = _obj
	instance_destroy()
}

// Juego (obj_keyflip, principio de paso): lo de encima, para poder subirse. Es fina (3 píxeles) para que la
// llave no se apoye en ella misma, y no está mientras se lleva en la mano o se acaba de lanzar
function keyflip_cima()
{
	var _hay = (cima != noone && instance_exists(cima))
	if (held == 1 || inmune == 1)
	{
		if (_hay)
		{
			with (cima)
				instance_destroy()
		}
		cima = noone
		exit
	}
	if (!_hay)
	{
		cima = instance_create(x, bbox_top, obj_solidtop)
		cima.image_yscale = 3 / 16
		cima.visible = false
	}
	cima.x = x
	cima.y = bbox_top
}

// Juego (obj_keyflip, fin de paso): si cae sobre un Mario se queda apoyada en su cabeza (no hace daño); no va
// con él, así que al andar se cae por un lado
function keyflip_cabeza()
{
	if (held == 1 || inmune == 1 || inwall == 1 || modo_lava == 1 || vspeed < 0)
		exit
	var _n = instance_number(obj_mario)
	for (var i = 0; i < _n; i++)
	{
		var _m = instance_find(obj_mario, i)
		if (_m.state > 2 || _m.bbox_right < bbox_left + 3 || _m.bbox_left > bbox_right - 3)
			continue
		var _q = bbox_bottom + 1 - _m.bbox_top
		if (_q < 0 || _q > 9)
			continue
		// sin sitio encima (techo) no sube
		if (_q > 0 && collision_rectangle(bbox_left + 1, bbox_top - _q, bbox_right - 1, bbox_top - 1, obj_solid, 0, 1))
			continue
		y = _m.bbox_top - 1 - (sprite_get_bbox_bottom(sprite_index) - sprite_get_yoffset(sprite_index))   // justo encima, sin temblar
		vspeed = 0
		gravity = 0
		bouncy = 0
		exit
	}
}

// Mario (nadando): ¿lleva la Keyflip? Con ella no flota hacia arriba, como sí hace con lo demás en 3.5.1
function keyflip_llevo()
{
	if (holding != 2) return false
	var _n = instance_number(obj_keyflip)
	for (var i = 0; i < _n; i++)
	{
		var _k = instance_find(obj_keyflip, i)
		if (_k.held == 1) return true
	}
	return false
}

// Dibuja lo que se lleva en la mano; la Keyflip se da la vuelta mirando a la izquierda (se coge por el aro)
function cogido_dibujar(_spr, _idx, _x, _y, _dir)
{
	if (_dir < 0 && (_spr == spr_SMB_keyflip || _spr == spr_SMB3_keyflip || _spr == spr_keyflip || _spr == spr_NSMBU_keyflip))
		draw_sprite_ext(_spr, _idx, _x + 16, _y, -1, 1, 0, c_white, 1)
	else
		draw_sprite(_spr, _idx, _x, _y)
}

// ¿Hay pared en ese lado de la llave? (_d: 1 derecha, -1 izquierda)
function keyflip_pared(_d)
{
	var _x = (_d > 0) ? bbox_right + 1 : bbox_left - 1
	var _y1 = bbox_top + 4, _y2 = bbox_bottom - 4 - rampa_pie()
	if (collision_rectangle(_x, _y1, _x, _y2, obj_solid, 0, 1)) return true
	if (collision_rectangle(_x, _y1, _x, _y2, obj_physicssolid, 0, 1)) return true
	if (collision_rectangle(_x, _y1, _x, _y2, obj_solidphy, 0, 1)) return true
	if (collision_rectangle(_x, _y1, _x, _y2, obj_bullebill_base, 0, 1)) return true
	return false
}

// Juego (obj_keyflip, fin de paso): Mario la empuja al andar contra ella; si no puede moverse, le para
function keyflip_empujar()
{
	if (held == 1 || inmune == 1 || inwall == 1)
		exit
	var _n = instance_number(obj_mario)
	for (var i = 0; i < _n; i++)
	{
		var _m = instance_find(obj_mario, i)
		if (_m.hspeed == 0 || _m.state > 2 || _m.bbox_bottom <= bbox_top + 5 || _m.bbox_top >= bbox_bottom - 1)
			continue
		var _d = sign(_m.hspeed)
		// tiene que ir hacia ella
		if ((x + 8 - _m.x) * _d <= 0)
			continue
		var _ov = (_d > 0) ? (_m.bbox_right + 1 - bbox_left) : (bbox_right + 1 - _m.bbox_left)
		if (_ov <= 0 || _ov > 12)
			continue
		var _q = min(_ov, abs(_m.hspeed) + 1)
		while (_q > 0 && !keyflip_pared(_d))
		{
			var _p = min(1, _q)
			x += _p * _d
			_q -= _p
			_ov -= _p
		}
		if (_q > 0)
		{
			_m.x -= min(_ov, abs(_m.hspeed) + 1) * _d
			_m.hspeed = 0
		}
	}
}

// Juego (obj_base, Keybase): la Keyflip que lo toque (en la mano, empujada o lanzada) cuenta como una llave
function keyflip_abrir()
{
	var _k = collision_rectangle(x - 3, y - 3, x + 34, y + 34, obj_keyflip, false, true)
	if (_k == noone)
		return false
	var _desde = { x: _k.x, y: _k.y + 16 }
	var _s = _k.sprite_index
	with (_k)
	{
		if (held == 1)
		{
			with (mj_cual(true)) repeat (mj_cargar())
			{
				holding = 0
				isduckhold = 0
			}
		}
		instance_destroy()
	}
	cantidad--
	espera = 24
	base_vuela(_desde, _s)
	if (global.apariencia == 3)
		snd3dw_play(snd_NSMBU_getkey, 0, false)
	else
		snd3dw_play(snd_SMB3_getkey, 0, false)
	return true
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
	var _w = 0   // una llave abre las dos Warp Box de la pareja
	with (obj_warpbox) if (elem >= 10) _w++
	return _n + ceil(_w / 2)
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
		_x += (global.condiciones_type == 1) ? 56 : 34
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
	if (tipo == 1 && keyflip_abrir())
		exit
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
	if (instance_exists(obj_panel_circle) || instance_exists(obj_rueda_sonidos) || instance_exists(obj_edit_menu) || instance_exists(obj_settings_panel)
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
// ---- El personaje, la ropa y el "al jugar" van con la cuenta (3.0.0): iguales en todos los dispositivos ----
// Lo que hay en los archivos es solo una copia; manda lo de la cuenta. Se baja al iniciar sesión y al volver a
// entrar en Niveles Mundiales
function pj_ropa_texto()
{
	var _s = ""
	for (var _i = 0; _i < 19; _i++) _s += string(global.nm_ropa[_i]) + ","
	_s += string(global.nm_piel)
	for (var _i = 19; _i < array_length(global.nm_ropa); _i++) _s += "," + string(global.nm_ropa[_i])
	return _s + mii_sufijo()   // tu Mii, detrás del último número
}
function pj_subir()
{
	global.pj_req = -1   // si se estaba bajando, ya no vale: esto es más nuevo
	if (online_logged_in()) online_request("POST", "/api/me/outfit", { outfit: pj_ropa_texto(), play: global.skin_jugar })
}
// Cada paso, en obj_persistent
function pj_cuenta_paso()
{
	if (!online_logged_in()) { global.pj_user = ""; exit }
	var _sala = (room == rm_course_world), _entra = (_sala && !global.pj_sala)
	global.pj_sala = _sala
	if (_entra && current_time - global.pj_t > 15000) global.pj_user = ""
	if (global.pj_user == global.online_user || instance_exists(obj_mario) || aj_api_externo() != "") exit
	if (current_time - global.pj_t < 5000) exit   // (si falló, se reintenta)
	global.pj_t = current_time
	global.pj_req = online_request("GET", "/api/me/outfit", undefined)
}
// Respuesta (en obj_persistent). Devuelve si era suya
function pj_cuenta_respuesta()
{
	if (global.pj_req == -1 || async_load[? "id"] != global.pj_req) return false
	if (async_load[? "status"] == 1) return true
	global.pj_req = -1
	var _r = online_parse_response()
	if (!_r.ok || !variable_struct_exists(_r, "play"))
	{
		// Con un servidor de los de antes se queda lo de este dispositivo
		if (variable_struct_exists(_r, "error") && _r.error == "ruta_no_encontrada") global.pj_user = global.online_user
		return true
	}
	if (instance_exists(obj_mario)) return true   // jugando no se cambia: se vuelve a pedir después
	global.pj_user = global.online_user
	skin_cargar()
	var _falta = (_r.play < 0)
	if (_r.play >= 0) { global.skin_jugar = _r.play; skin_guardar() }
	var _p = string_split(_r.outfit, ",")
	if (array_length(_p) >= 20)
	{
		var _min = [0, 0, 0, 0, 0, 0, 0, 0, 0, -20, -20, -20, 0, 0, -20, -20, -20, -20, -20, 0, 0, 0, 0]
		var _max = [12, 13, 13, 12, 12, 9, 6, 6, 6, 20, 20, 20, 4, 4, 20, 20, 20, 20, 20, 6, 6, 6, 6]
		var _n = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 4, 4, 4, 4], _piel = 0
		try
		{
			for (var _i = 0; _i < 19; _i++) _n[_i] = clamp(real(_p[_i]), _min[_i], _max[_i])
			_piel = clamp(real(_p[19]), 0, 4)
			for (var _i = 20; _i < min(array_length(_p), 24); _i++) _n[_i - 1] = clamp(real(_p[_i]), _min[_i - 1], _max[_i - 1])
			global.nm_ropa = _n
			mii_lee(_r.outfit)
			global.nm_piel = _piel
			var _ft = file_text_open_write(working_directory + "nm_ropa.dat")
			file_text_write_string(_ft, pj_ropa_texto())
			file_text_close(_ft)
		}
		catch (_e) { _falta = true }
		if (global.jugador != _r.character)
		{
			global.jugador = clamp(_r.character, 0, 3)
			with (obj_persistent) event_user(7)
		}
	}
	else
	{
		_falta = true
		online_send_character()
	}
	if (_falta) pj_subir()   // la cuenta aún no lo tenía: vale lo de este dispositivo para todos
	return true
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
// _ropa: [ropa, piel] de quien se dibuja, o undefined si va con la de siempre. _dib: el sprite que se
// dibuja de verdad si no es _spr (Luigi en NSMBU; ver jug_spr)
function skin_poner(_spr, _img = 0, _ropa = undefined, _dib = _spr)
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
	// (en NSMBU y Newer ya hay dibujos sin gorra; ver pj_sin_gorra)
	var _sin_gorra = glitch_activo() && !pj_sin_gorra() && ds_map_find_value(global.skin_marcados, _spr) == 1
	var _con = is_array(_ropa)
	if (!_con && !_sin_gorra) return false
	shader_set(sh_skin)
	if (_con)
	{
		var _r = _ropa[0], _npiel = _ropa[1]
		var _pieles = [make_colour_rgb(255, 183, 98), make_colour_rgb(255, 214, 170), make_colour_rgb(232, 160, 100), make_colour_rgb(176, 112, 64), make_colour_rgb(112, 68, 38)]
		var _cpiel = _pieles[_npiel]
		skin_uniforme("u_gorra", skin_color(_r[0]), _r[0] > 0 && _r[0] < 13)
		var _cami = _cpiel
		if (_r[1] != 13) _cami = skin_color(_r[1])
		skin_uniforme("u_cami", _cami, _r[1] > 0)
		// Sin peto: del color de la camiseta (si se ha cambiado)
		if (_r[2] == 13) skin_uniforme("u_peto", _cami, _r[1] > 0)
		else skin_uniforme("u_peto", skin_color(_r[2]), _r[2] > 0)
		skin_uniforme("u_zapa", skin_color(_r[4]), _r[4] > 0 && _r[4] < 13)
		skin_uniforme("u_piel", _cpiel, _npiel > 0)
		skin_uniforme("u_pant", skin_color(_r[3]), _r[3] > 0 && _r[3] < 13)
	}
	else
	{
		var _no = ["u_gorra", "u_cami", "u_peto", "u_zapa", "u_piel", "u_pant"]
		for (var _i = 0; _i < 6; _i++) skin_uniforme(_no[_i], c_white, false)
	}
	shader_set_uniform_f(shader_get_uniform(sh_skin, "u_sin_gorra"), _sin_gorra ? 1 : 0)
	skin_uniforme("u_pelo", make_colour_rgb(110, 60, 24), true)
	var _tex = sprite_get_texture(_dib, _img)
	shader_set_uniform_f(shader_get_uniform(sh_skin, "u_tx"), texture_get_texel_width(_tex), texture_get_texel_height(_tex))
	return true
}

// draw_sprite_ext del jugador con su ropa del creador (si está activado y el sprite está marcado)
function skin_dibujar(_spr, _img, _x, _y, _xs, _ys, _rot, _col, _a)
{
	// En multijugador cada uno va con su personaje y su ropa (ver jug_spr y skin_de)
	var _j = jug_num(), _dib = jug_spr(_spr)
	if (_dib != _spr) _img = jug_img(_spr, _dib, _img)
	var _otro_apl = (variable_global_exists("mj_activo") && global.mj_activo && variable_instance_exists(id, "mj_aplasta") && mj_aplasta > 0)
	var _sk = false
	// Otro jugador acaba de rebotar encima: se aplasta un poco y vuelve a su tamaño, sin despegar los pies
	if (_otro_apl)
	{
		var _f = 0.35 * sin(pi * mj_aplasta / MJ_APLASTA_T)
		_y += 32 * _f
		_ys *= 1 - _f
		_xs *= 1 + _f * 0.5
	}
	if (a3_dibuja(_spr, _img, _x, _y, _xs, _ys, _rot, _col, _a, _j)) exit   // 3D World: animaciones oficiales (scr_anim3d)
	_sk = skin_poner(_spr, _img, skin_de(_j), _dib)
	var _tuyo = pj_tex_spr(_spr, _dib, _j)   // tu personaje importado
	if (_tuyo >= 0)
	{
		if _sk shader_reset()
		_sk = false
		_dib = _tuyo
	}
	draw_sprite_ext(_dib, _img, _x, _y, _xs, _ys, _rot, _col, _a)
	if _sk
		shader_reset()
}

// ---- Tu personaje importado (Niveles Mundiales → Maker) ----
// Un pack con las imágenes de Mario, Luigi, Toad o Toadette (extensions/WebImport/web_import.js). Los sprites del juego
// no se tocan: skin_dibujar cambia los de tu jugador por los del pack, así se puede quitar sin recargar.
// global.pj_tex: ds_map sprite → sprite del pack; pj_tex_n: cuántas trae; pj_tex_pj: a quién cambia; pj_tex_usar: al jugar
#macro PJ_TEX_FILE "nm_pj_tex.dat"
function pj_tex_hay()
{
	return (variable_global_exists("pj_tex_n") && global.pj_tex_n > 0)
}
function pj_tex_guardar()
{
	var _ft = file_text_open_write(working_directory + PJ_TEX_FILE)
	file_text_write_string(_ft, string(global.pj_tex_usar))
	file_text_close(_ft)
}
// (en cada paso, desde obj_persistent)
function pj_tex_paso()
{
	if (!variable_global_exists("pj_tex"))
	{
		global.pj_tex = ds_map_create()
		global.pj_tex_n = 0
		global.pj_tex_pj = 0
		global.pj_tex_usar = 1
		if file_exists(working_directory + PJ_TEX_FILE)
		{
			var _ft = file_text_open_read(working_directory + PJ_TEX_FILE)
			global.pj_tex_usar = (string_trim(file_text_read_string(_ft)) == "0") ? 0 : 1
			file_text_close(_ft)
		}
	}
	var _e = web_pj_estado()
	if (_e == "error" || _e == "ok 0")
		scr_toast(1, tr("Ahí no hay imágenes de Mario, Luigi, Toad ni Toadette", "No Mario, Luigi, Toad or Toadette images there", "Aí não há imagens de Mario, Luigi, Toad nem Toadette", "Lì non ci sono immagini di Mario, Luigi, Toad o Toadette", "没有马力欧、路易吉、奇诺比奥或奇诺比珂的图片"))
	else if (_e != "")
	{
		// Uno nuevo: fuera el de antes, y se pone el personaje al que cambia (el tuyo si lo trae)
		pj_tex_vaciar()
		var _c = string_split(web_pj_cuantos(), ","), _k = global.jugador
		if (_k > 3 || real(_c[_k]) == 0)
		{
			_k = 0
			for (var i = 1; i < 4; i++) if (real(_c[i]) > real(_c[_k])) _k = i
			global.jugador = _k
			with (obj_persistent) event_user(7)
			online_send_character()
		}
		global.pj_tex_usar = 1
		pj_tex_guardar()
		scr_toast(0, tr("¡Personaje importado!", "Character imported!", "Personagem importado!", "Personaggio importato!", "角色已导入！"))
	}
	repeat (40)
	{
		var _t = web_pj_siguiente()
		if (_t == "") exit
		var _p = string_split(_t, "\n")
		if (array_length(_p) < 3) continue
		var _s = asset_get_index(_p[0])
		if (_s < 0 || asset_get_type(_p[0]) != asset_sprite) continue
		if (ds_map_exists(global.pj_tex, _s)) sprite_delete(ds_map_find_value(global.pj_tex, _s))
		else global.pj_tex_n++
		ds_map_set(global.pj_tex, _s, sprite_add(_p[2], max(1, tex_num(_p[1], 1)), false, false, sprite_get_xoffset(_s), sprite_get_yoffset(_s)))
	}
}
function pj_tex_vaciar()
{
	var _k = ds_map_find_first(global.pj_tex)
	while (!is_undefined(_k))
	{
		sprite_delete(ds_map_find_value(global.pj_tex, _k))
		_k = ds_map_find_next(global.pj_tex, _k)
	}
	ds_map_clear(global.pj_tex)
	global.pj_tex_n = 0
}
function pj_tex_borrar()
{
	web_pj_borrar()
	pj_tex_vaciar()
}
// Sprite del pack con el que se dibuja al jugador _j, o -1 si va con el de siempre
function pj_tex_spr(_spr, _dib, _j)
{
	if (!pj_tex_hay() || global.pj_tex_usar == 0) return -1
	if (global.mj_activo)
	{
		if (_j < 0 || _j >= array_length(global.mj_jug)) return -1
		var _g = global.mj_jug[_j]
		if (global.mp_red) { if (_g.pad != MJ_RED_LOCAL) return -1 }
		else if (_j != 0) return -1
	}
	var _q = _dib
	if (!ds_map_exists(global.pj_tex, _q)) _q = _spr
	if (!ds_map_exists(global.pj_tex, _q)) return -1
	// (Luigi usa en NSMBU los mismos sprites que Mario)
	if (global.jugador == 1 && string_pos("spr_NSMBU_mario", sprite_get_name(_q)) == 1) return -1
	var _n = ds_map_find_value(global.pj_tex, _q)
	return (sprite_get_width(_n) > 0) ? _n : -1
}
// Para los menús: [sprite, x, y, ancho, alto] del dibujo de estar quieto, o undefined
function pj_tex_vista()
{
	if (!pj_tex_hay()) return undefined
	var _v = web_pj_vista(clamp(global.jugador, 0, 3))
	if (_v == "") return undefined
	var _p = string_split(_v, ","), _s = asset_get_index(_p[0])
	if (_s < 0 || !ds_map_exists(global.pj_tex, _s)) return undefined
	var _n = ds_map_find_value(global.pj_tex, _s)
	if (sprite_get_width(_n) <= 0) return undefined
	return [_n, real(_p[1]), real(_p[2]), real(_p[3]), real(_p[4])]
}

// ---- Personaje y ropa de cada jugador en multijugador ----
// Tu ropa en texto (los 19 valores de nm_ropa, la piel y los tamaños), para mandarla a la sala. Vacío
// si no juegas con tu personaje del creador
function skin_texto()
{
	skin_cargar()
	if (global.skin_jugar != 1 || pj_tex_hay()) return ""
	var _s = ""
	for (var _i = 0; _i < 19; _i++) _s += string(global.nm_ropa[_i]) + ","
	return _s + string(global.nm_piel)
}
// Texto de otro jugador → [ropa, piel], o undefined si no lleva o no vale
function skin_leer(_s)
{
	if (!is_string(_s) || _s == "") return undefined
	var _p = string_split(_s, ","), _r = []
	if (array_length(_p) < 20) return undefined
	try
	{
		// (colores: 0-13; el resto no se usa al jugar)
		for (var _i = 0; _i < 19; _i++) _r[_i] = (_i < 5) ? clamp(floor(real(_p[_i])), 0, 13) : 0
		return [_r, clamp(floor(real(_p[19])), 0, 4)]
	}
	catch (_e) { }
	return undefined
}
// Ropa con la que se dibuja el jugador _j: en red cada uno la suya; en el mismo PC solo hay un
// personaje del creador y es del jugador 1
function skin_de(_j)
{
	skin_cargar()
	var _mia = undefined
	if (global.skin_jugar == 1 && !pj_tex_hay()) _mia = [global.nm_ropa, global.nm_piel]
	if (!variable_global_exists("mj_activo") || !global.mj_activo) return _mia
	if (_j < 0 || _j >= array_length(global.mj_jug)) return undefined
	var _g = global.mj_jug[_j]
	if (global.mp_red)
	{
		if (_g.pad == MJ_RED_LOCAL) return _mia
		if (variable_struct_exists(_g, "ropa")) return _g.ropa
		return undefined
	}
	if (_j == 0) return _mia
	return undefined
}
// (en el Create de los objetos que sustituyen a un Mario: meta, puerta, muerte...) recuerda de qué
// jugador es, para dibujarlo con su personaje y su ropa
function jug_marcar()
{
	if (!global.mj_activo) exit
	var _m = noone
	try { if (instance_exists(other) && mj_es_mario(other.object_index)) _m = other.id } catch (_e) { }
	if (_m == noone && instance_exists(global.mj_ctx) && variable_instance_exists(global.mj_ctx, "mj_j")) _m = global.mj_ctx
	if (_m == noone && instance_exists(global.mj_dueno)) _m = global.mj_dueno
	if (_m != noone && variable_instance_exists(_m, "mj_j")) jug_j = _m.mj_j
}
// (en el contexto de lo que se dibuja) número de jugador
function jug_num()
{
	if (!variable_global_exists("mj_activo") || !global.mj_activo) return 0
	if (variable_instance_exists(id, "mj_j")) return mj_j
	if (variable_instance_exists(id, "jug_j")) return jug_j
	return 0
}
// Sprite de NSMBU o 3D World con el que se dibuja a este jugador. Esos estilos cambian los sprites de
// Mario por los de Luigi para todos a la vez (luigi_nsmbu_sync); aquí se coge el del personaje de cada uno
function jug_spr(_spr, _j = jug_num())
{
	if (!variable_global_exists("mj_activo") || !global.mj_activo || global.apariencia != 3) return _spr
	if (_j < 0 || _j >= array_length(global.mj_jug)) return _spr
	var _pjj = global.mj_jug[_j].pj
	if (_pjj < 0 || _pjj > 3) _pjj = 0
	if (_pjj <= 1 && pj_sin_gorra()) _pjj += 4
	if (_pjj == global.lui_puesto div 10) return _spr
	if (!variable_global_exists("jug_sprs")) global.jug_sprs = ds_map_create()
	var _clave = string(real(_spr)) + ":" + string(_pjj) + ":" + string(global.estilo_3dw)
	if (ds_map_exists(global.jug_sprs, _clave)) return ds_map_find_value(global.jug_sprs, _clave)
	var _n = sprite_get_name(_spr), _r = -1
	if (_pjj > 0) _r = pj_sprite(_n, _pjj, global.estilo_3dw)
	else
	{
		if (global.estilo_3dw == 1) _r = asset_get_index("s3dw_" + _n)
		else if (global.estilo_3dw == 2) _r = asset_get_index("snw_" + _n)
	}
	if (_r < 0) _r = jug_copia(luigi_nsmbu_lista(), global.lui_copias, _n)
	if (_r < 0) _r = _spr
	ds_map_add(global.jug_sprs, _clave, _r)
	return _r
}
function jug_copia(_l, _copias, _n)
{
	for (var _i = 0; _i < min(array_length(_l), array_length(_copias)); _i++)
		if (_l[_i] == _n) return _copias[_i]
	return -1
}
// Fotograma equivalente si el dibujo del otro personaje tiene más o menos fotogramas
function jug_img(_spr, _dib, _img)
{
	if (_img < 0) _img = image_index
	var _a = sprite_get_number(_spr), _b = sprite_get_number(_dib)
	if (_a == _b || _a < 1) return _img
	return floor((floor(_img) mod _a) * _b / _a)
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
	var _nw = newer_es()
	for (var i = 0; i < _n; i++)
	{
		var _s = asset_get_index(_l[i])
		if (_s < 0) continue
		var _g = -1
		if (_nw) _g = asset_get_index("sgl_snw_" + _l[i])
		if (_3dw) _g = asset_get_index("sgl_s3dw_" + _l[i])
		if (_g < 0) _g = asset_get_index("sgl_" + _l[i])
		if (_g < 0) continue
		if (global.gl_copias[i] < 0)
			global.gl_copias[i] = sprite_hueco()
		sprite_assign(global.gl_copias[i], _s)
		sprite_assign(_s, _g)
	}
	global.gl_activo = true
}

// Un sprite diminuto para guardar otro con sprite_assign. En PC y Android duplicar un sprite del juego lee su
// textura entera (65 s en el móvil con los 2500 del glitch), y duplicar un duplicado no: solo se lee la primera vez
function sprite_hueco()
{
	if (IS_WEB) return sprite_duplicate(spr_firemaker)
	if (!variable_global_exists("spr_hueco")) global.spr_hueco = sprite_duplicate(spr_firemaker)
	return sprite_duplicate(global.spr_hueco)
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
	if (newer_es()) _e = "newer_"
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
// (web de la APK) un botón del menú principal: la web se cierra, lista otra vez en el multijugador en red, y la
// app nativa va a esa pantalla
function apk_red_salir(_destino)
{
    snd3dw_play(snd_modo_historia, 0, false)
    web_apk_ir(_destino)
    room_restart()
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

// draw_sprite_ext sin girar, pintando solo lo que cae dentro del rectángulo (_x1, _y1) - (_x2, _y2)
function dibujar_recortado(_spr, _img, _x, _y, _sx, _sy, _x1, _y1, _x2, _y2) {
	var _px = _x - sprite_get_xoffset(_spr) * _sx, _py = _y - sprite_get_yoffset(_spr) * _sy
	var _l = max(0, (_x1 - _px) / _sx), _t = max(0, (_y1 - _py) / _sy)
	var _r = min(sprite_get_width(_spr), (_x2 - _px) / _sx), _b = min(sprite_get_height(_spr), (_y2 - _py) / _sy)
	if (_r <= _l || _b <= _t) exit
	draw_sprite_part_ext(_spr, _img, _l, _t, _r - _l, _b - _t, _px + _l * _sx, _py + _t * _sy, _sx, _sy, c_white, 1)
}

// Formas hechas con píxeles del juego, con el color y la transparencia puestos (draw_set_colour, draw_set_alpha).
// Las de GameMaker salen lisas desde que la pantalla se dibuja a la resolución de la ventana (scr_suave).
function px_caja(_x, _y, _w, _h) {
	if (_w > 0 && _h > 0) draw_sprite_ext(spr_carro_punto, 0, _x, _y, _w, _h, 0, draw_get_colour(), draw_get_alpha())
}
function px_borde(_x1, _y1, _x2, _y2) {
	px_caja(_x1, _y1, _x2 - _x1 + 1, 1)
	px_caja(_x1, _y2, _x2 - _x1 + 1, 1)
	px_caja(_x1, _y1 + 1, 1, _y2 - _y1 - 1)
	px_caja(_x2, _y1 + 1, 1, _y2 - _y1 - 1)
}
// Cada fila de la forma empieza en _in[fila]; el borde llega hasta donde empieza la fila de fuera
function px_filas(_x, _y, _w, _in, _borde) {
	var _n = array_length(_in)
	for (var i = 0; i < _n; i++)
	{
		var _a = _in[i]
		if (!_borde) { px_caja(_x + _a, _y + i, _w - _a * 2, 1); continue }
		if (i == 0 || i == _n - 1) { px_caja(_x + _a, _y + i, _w - _a * 2, 1); continue }
		var _l = max(1, max(_in[i - 1], _in[i + 1]) - _a)
		px_caja(_x + _a, _y + i, _l, 1)
		px_caja(_x + _w - _a - _l, _y + i, _l, 1)
	}
}
// Óvalo de _w x _h con la esquina en (_x, _y)
function px_ovalo(_x, _y, _w, _h, _borde) {
	if (global.hd == 1 && !_borde)   // en HD, la curva a medio píxel (los pequeños, a cuarto)
	{
		var _S = (_h > 40) ? 0.5 : 0.25, _y0 = 0, _e0 = -1, _n = round(_h / _S)
		for (var i = 0; i <= _n; i++)   // (las filas iguales, de una vez)
		{
			var _q = ((i + 0.5) * _S - _h / 2) / (_h / 2), _e = (i == _n) ? -2 : round((_w / 2 - _w / 2 * sqrt(max(0, 1 - _q * _q))) / _S) * _S
			if (_e == _e0) continue
			if (_e0 >= 0 && _w - 2 * _e0 > 0) px_caja(_x + _e0, _y + _y0 * _S, _w - 2 * _e0, (i - _y0) * _S)
			_e0 = _e; _y0 = i
		}
		exit
	}
	var _in = []
	for (var i = 0; i < _h; i++)
	{
		var _d = (i + 0.5 - _h / 2) / (_h / 2)
		array_push(_in, min(round(_w / 2 - _w / 2 * sqrt(max(0, 1 - _d * _d))), floor((_w - 1) / 2)))
	}
	px_filas(_x, _y, _w, _in, _borde)
}
function px_circulo(_x, _y, _r, _borde) {
	px_ovalo(round(_x - _r), round(_y - _r), round(_r * 2), round(_r * 2), _borde)
}
function px_elipse(_x1, _y1, _x2, _y2, _borde) {
	px_ovalo(round(_x1), round(_y1), max(1, round(_x2 - _x1)), max(1, round(_y2 - _y1)), _borde)
}
// Como draw_roundrect_ext (los dos últimos tamaños son el diámetro de la esquina)
function px_roundrect(_x1, _y1, _x2, _y2, _dx, _dy, _borde) {
	if (global.hd == 1)   // en HD, la curva a cuarto de píxel
	{
		var _S = 0.25, _W = _x2 - _x1 + 1, _H = _y2 - _y1 + 1, _R = min(_dx / 2, floor(_H / 2)) / _S
		for (var i = 0; i < _R; i++)
		{
			var _e = (_R - round(sqrt(_R * _R - (_R - i - 0.5) * (_R - i - 0.5)))) * _S, _L = _W - _e * 2
			if (_borde && i * _S >= 1)
			{
				var _q = _R - 1 / _S, _k = i - 1 / _S, _f = 1 + (_q - round(sqrt(max(0, _q * _q - (_q - _k - 0.5) * (_q - _k - 0.5))))) * _S - _e
				px_caja(_x1 + _e, _y1 + i * _S, _f, _S)
				px_caja(_x1 + _e, _y2 + 1 - (i + 1) * _S, _f, _S)
				px_caja(_x2 + 1 - _e - _f, _y1 + i * _S, _f, _S)
				px_caja(_x2 + 1 - _e - _f, _y2 + 1 - (i + 1) * _S, _f, _S)
			}
			else
			{
				px_caja(_x1 + _e, _y1 + i * _S, _L, _S)
				px_caja(_x1 + _e, _y2 + 1 - (i + 1) * _S, _L, _S)
			}
		}
		var _m = _R * _S
		if (_borde)
		{
			px_caja(_x1, _y1 + _m, 1, _H - _m * 2)
			px_caja(_x2, _y1 + _m, 1, _H - _m * 2)
		}
		else px_caja(_x1, _y1 + _m, _W, _H - _m * 2)
		exit
	}
	var _w = _x2 - _x1 + 1, _h = _y2 - _y1 + 1, _r = min(floor(_dx / 2), floor(_h / 2))
	var _in = []
	for (var i = 0; i < _r; i++) array_push(_in, _r - round(sqrt(_r * _r - (_r - i - 0.5) * (_r - i - 0.5))))
	for (var i = 0; i < _r; i++)
	{
		var _a = _in[i], _l = _w - _a * 2
		if (_borde && i > 0) _l = max(1, _in[i - 1] - _a)
		px_caja(_x1 + _a, _y1 + i, _l, 1)
		px_caja(_x1 + _a, _y2 - i, _l, 1)
		if (_borde && i > 0)
		{
			px_caja(_x2 + 1 - _a - _l, _y1 + i, _l, 1)
			px_caja(_x2 + 1 - _a - _l, _y2 - i, _l, 1)
		}
	}
	if (_borde)
	{
		px_caja(_x1, _y1 + _r, 1, _h - _r * 2)
		px_caja(_x2, _y1 + _r, 1, _h - _r * 2)
	}
	else px_caja(_x1, _y1 + _r, _w, _h - _r * 2)
}
// Línea de cuadritos de 2x2
function px_linea(_x1, _y1, _x2, _y2) {
	var _n = max(1, abs(_x2 - _x1), abs(_y2 - _y1))
	for (var i = 0; i <= _n; i++) px_caja(round(_x1 + (_x2 - _x1) * i / _n) - 1, round(_y1 + (_y2 - _y1) * i / _n) - 1, 2, 2)
}
// La X de cerrar: _n x _n
function px_equis(_x, _y, _n) {
	for (var i = 0; i < _n - 1; i++)
	{
		px_caja(_x + i, _y + i, 2, 2)
		px_caja(_x + _n - 2 - i, _y + i, 2, 2)
	}
}
// Estrellita de 5x5 o, si no es grande, de 3x3
function px_estrella(_x, _y, _grande) {
	if (_grande)
	{
		px_caja(_x + 2, _y, 1, 1)
		px_caja(_x, _y + 1, 5, 1)
		px_caja(_x + 1, _y + 2, 3, 2)
		px_caja(_x, _y + 4, 2, 1)
		px_caja(_x + 3, _y + 4, 2, 1)
		exit
	}
	px_caja(_x + 1, _y, 1, 1)
	px_caja(_x, _y + 1, 3, 1)
	px_caja(_x + 1, _y + 2, 1, 1)
}

// ---- Dibujar tu personaje con su ropa ----
// Da al objeto que la llama las funciones del personaje (dibujar_pj, dibujar_icono...). La lista de la ropa está
// explicada en obj_online_mundo
#macro NM_ROPA_FILE "nm_ropa.dat"
#macro NM_QUITAR 13
#macro NM_N_ROPA 23
function pj_funciones()
{
nm_cols = [c_white, make_colour_rgb(228, 24, 24), make_colour_rgb(40, 170, 60), make_colour_rgb(40, 100, 230), make_colour_rgb(250, 200, 0),
    make_colour_rgb(250, 120, 20), make_colour_rgb(250, 110, 180), make_colour_rgb(140, 60, 200), make_colour_rgb(40, 40, 48),
    make_colour_rgb(245, 245, 245), make_colour_rgb(140, 140, 150), make_colour_rgb(130, 80, 40), make_colour_rgb(110, 200, 250)]
nm_cols_piel = [make_colour_rgb(255, 183, 98), make_colour_rgb(255, 214, 170), make_colour_rgb(232, 160, 100), make_colour_rgb(176, 112, 64), make_colour_rgb(112, 68, 38)]
// Color de la camiseta de siempre de cada personaje (se ve al quitarse el chaleco)
nm_camiseta_orig = [make_colour_rgb(140, 115, 24), make_colour_rgb(26, 145, 46), c_white, c_white]
nm_estampados = [-1, 9, 8, 2, 10, 7, -2, -3, -4]   // -1 logo de Noentiendo, -2 Super Hermanos Mauricio, -3 la carita, -4 el fantasma (solo Acter_Mario, el último); si no, fotograma de spr_nm_icons (en grande)
nm_chapas = [9, 8, 10, 7, 5, 2]
// Centro del dibujo de cada fotograma de spr_nm_icons (no todos están centrados en sus 10x9)
nm_icon_cen = [[5, 4], [5, 4], [4.5, 4], [4.5, 4], [5, 4], [6, 4], [5, 4], [4.5, 4.5], [3.5, 4.5], [5, 4], [5, 4], [3.5, 4]]
if (!variable_global_exists("nm_surf_base")) global.nm_surf_base = -1   // superficie de 32x32 donde se juntan las capas del personaje
if (!variable_global_exists("nm_surf")) global.nm_surf = -1   // superficie para recortar los accesorios por el borde de la camiseta   // fotogramas de spr_nm_icons: corazón, estrella, corazón azul, meta, bandera, calavera
// Límites de cada valor de nm_ropa y la ropa de siempre
nm_ropa_min = [0, 0, 0, 0, 0, 0, 0, 0, 0, -20, -20, -20, 0, 0, -20, -20, -20, -20, -20, 0, 0, 0, 0]
nm_ropa_max = [12, 13, 13, 12, 12, 9, 6, 6, 6, 20, 20, 20, 4, 4, 20, 20, 20, 20, 20, 6, 6, 6, 6]
nm_ropa_def = function() { return [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 4, 4, 4, 4] }
// Tamaño del estampado o de un accesorio (0 estampado, 1-3 accesorios): 0-6, 4 = normal
nm_tam_f = [0.4, 0.55, 0.7, 0.85, 1, 1.15, 1.3]
nm_tam = function(_ropa, _el) {
    var _v = 4
    if (array_length(_ropa) > 19 + _el) _v = _ropa[19 + _el]
    return nm_tam_f[_v]
}
// Texto de la ropa (el archivo y el servidor): los 19 valores de antes, la piel y luego los tamaños,
// para que las versiones de antes lo sigan entendiendo igual
ropa_texto = function(_r, _piel) {
    var _s = ""
    for (var _i = 0; _i < 19; _i++) _s += string(_r[_i]) + ","
    _s += string(_piel)
    for (var _i = 19; _i < NM_N_ROPA; _i++) _s += "," + string(_r[_i])
    return _s
}
// Texto → [ropa, piel], o undefined si no vale (con o sin los tamaños)
ropa_leer = function(_s) {
    var _p = string_split(_s, ","), _n = array_length(_p)
    if (_n != 20 && _n != NM_N_ROPA + 1) return undefined
    var _r = nm_ropa_def(), _piel = 0
    try
    {
        for (var _i = 0; _i < 19; _i++) _r[_i] = clamp(real(_p[_i]), nm_ropa_min[_i], nm_ropa_max[_i])
        _piel = clamp(real(_p[19]), 0, 4)
        if (_n > 20) for (var _i = 19; _i < NM_N_ROPA; _i++) _r[_i] = clamp(real(_p[_i + 1]), nm_ropa_min[_i], nm_ropa_max[_i])
        // Sale con su Mii: el código va en un hueco de más
        var _mi = mii_de_texto(_s)
        if (!is_undefined(_mi) && _mi[0] == 1) _r[NM_N_ROPA] = mii_codigo(_mi[1])
    }
    catch (_e) { return undefined }
    return [_r, _piel]
}
if (!variable_global_exists("nm_ropa"))
{
    global.nm_ropa = nm_ropa_def()
    global.nm_ropa[1] = 1
    global.nm_ropa[5] = 1
    global.nm_piel = 0
    if file_exists(working_directory + NM_ROPA_FILE)
    {
        var _ft = file_text_open_read(working_directory + NM_ROPA_FILE)
        var _tx = file_text_read_string(_ft), _lr = ropa_leer(_tx)
        mii_lee(_tx)
        file_text_close(_ft)
        if (!is_undefined(_lr)) { global.nm_ropa = _lr[0]; array_resize(global.nm_ropa, NM_N_ROPA); global.nm_piel = _lr[1] }
    }
}
// (por si venía de antes sin los tamaños)
while (array_length(global.nm_ropa) < NM_N_ROPA) array_push(global.nm_ropa, 4)
guardar_ropa = function() {
    // El fantasma (el último estampado) solo lo puede llevar Acter_Mario
    if (global.nm_ropa[5] == array_length(nm_estampados) && !nm_es_acter()) global.nm_ropa[5] = 0
    var _s = ropa_texto(global.nm_ropa, global.nm_piel) + mii_sufijo()
    var _ft = file_text_open_write(working_directory + NM_ROPA_FILE)
    file_text_write_string(_ft, _s)
    file_text_close(_ft)
    // En el servidor, para que los demás vean tu personaje
    skin_cargar()
    pj_subir()
}
// Accesorios (0 centro, 1 manga izquierda, 2 manga derecha): dónde van sin mover (columna y fila del
// sprite) y cuánto pueden subir o bajar sin salirse de la camiseta
nm_acc_base = function(_pj, _h) { return (_pj < 2) ? [[16, 17], [10, 16.5], [21, 16.5]][_h] : [[16, 21.5], [10, 20], [22, 20]][_h] }
// Lo que se puede mover (0 estampado, 1-3 accesorios): dónde está sin mover [columna, fila], cuánto
// puede moverse sin salirse del cuerpo [arriba, abajo, izquierda, derecha], en qué índices de nm_ropa
// se guarda [vertical, horizontal] y dónde queda
nm_el_base = function(_pj, _el) { return (_el == 0) ? ((_pj < 2) ? [16, 14.5] : [16, 19]) : nm_acc_base(_pj, _el - 1) }
nm_el_lim = function(_pj, _el) {
    if (_el == 0) return (_pj < 2) ? [-1, 4, -1, 1] : [-1, 3, -1, 1]
    return (_pj < 2) ? [[-4, 1, -3, 3], [-2, 2, -1, 1], [-2, 2, -1, 1]][_el - 1] : [[-1, 1, -2, 2], [-2, 2, -1, 1], [-2, 2, -1, 1]][_el - 1]
}
nm_el_idx = function(_el) { return (_el == 0) ? [14, 15] : [8 + _el, 15 + _el] }
nm_el_pos = function(_pj, _el, _ropa) {
    var _b = nm_el_base(_pj, _el), _l = nm_el_lim(_pj, _el), _i = nm_el_idx(_el)
    return [_b[0] + clamp(_ropa[_i[1]], _l[2], _l[3]), _b[1] + clamp(_ropa[_i[0]], _l[0], _l[1])]
}
// Parte (_l, _t, _w, _h) del personaje personalizado con escala _e (_ey en vertical, si es distinta),
// con su esquina en (_x, _y)
dibujar_pj_parte = function(_pj, _l, _t, _w, _h, _x, _y, _e, _ropa = global.nm_ropa, _piel = global.nm_piel, _ey = _e) {
    _pj = clamp(_pj, 0, 3)
    // Las capas (personaje, piel y ropa) se juntan primero a tamaño real en una superficie de 32x32 y
    // luego se escala todo de una vez: escaladas por separado no casaban en los bordes y asomaba el
    // rojo del sprite de debajo
    var _fx = _x, _fy = _y, _fe = _e, _fey = _ey, _fl = _l, _ft = _t, _fw = _w, _fh = _h
    if (!surface_exists(global.nm_surf_base)) global.nm_surf_base = surface_create(32, 32)
    surface_set_target(global.nm_surf_base)
    draw_clear_alpha(c_black, 0)
    _x = 0; _y = 0; _e = 1; _ey = 1; _l = 0; _t = 0; _w = 32; _h = 32
    var _spr = [spr_SMB_mario_big_idle, spr_SMB_luigi_big_idle, spr_SMB_toad_big_idle, spr_SMB_toadette_big_idle][_pj]
    draw_sprite_part_ext(_spr, 0, _l, _t, _w, _h, _x, _y, _e, _ey, c_white, 1)
    var _cpiel = nm_cols_piel[_piel]
    if (_piel > 0) draw_sprite_part_ext(spr_nm_piel, _pj, _l, _t, _w, _h, _x, _y, _e, _ey, _cpiel, 1)
    // Color con el que se ve la camiseta (sin camiseta, la piel)
    var _ccam = (_ropa[1] == NM_QUITAR) ? _cpiel : ((_ropa[1] == 0) ? nm_camiseta_orig[_pj] : nm_cols[_ropa[1]])
    // Gorra, camiseta y zapatos
    var _pr = [0, 1, 4]
    for (var _i = 0; _i < 3; _i++)
    {
        var _c = _pr[_i], _v = _ropa[_c]
        if (_v > 0) draw_sprite_part_ext(spr_nm_ropa, _c * 4 + _pj, _l, _t, _w, _h, _x, _y, _e, _ey, (_v == NM_QUITAR) ? _cpiel : nm_cols[_v], 1)
    }
    // Peto (spr_nm_ropa: 2 = de cintura para arriba, 3 = pantalón). En Mario y Luigi el peto tapa el
    // pantalón: sin peto, arriba se ve la camiseta y abajo el pantalón. Toad y Toadette llevan chaleco y
    // pantalón por separado
    var _peto = _ropa[2], _pant = _ropa[3], _cubre = (_pj < 2)
    if (_peto == NM_QUITAR)
    {
        draw_sprite_part_ext(spr_nm_ropa, 2 * 4 + _pj, _l, _t, _w, _h, _x, _y, _e, _ey, _ccam, 1)
        // Sin peto tampoco se ven sus botones (Mario y Luigi: dos píxeles en la fila 19)
        if (_pj < 2 && _t <= 19 && _t + _h > 19)
        {
            draw_set_colour(_ccam)
            var _bts = [13, 18]
            for (var _b = 0; _b < 2; _b++)
                if (_bts[_b] >= _l && _bts[_b] < _l + _w)
                    draw_rectangle(_x + (_bts[_b] - _l) * _e, _y + (19 - _t) * _ey, _x + (_bts[_b] + 1 - _l) * _e - 1, _y + (20 - _t) * _ey - 1, false)
            draw_set_colour(c_white)
        }
    }
    else if (_peto > 0) draw_sprite_part_ext(spr_nm_ropa, 2 * 4 + _pj, _l, _t, _w, _h, _x, _y, _e, _ey, nm_cols[_peto], 1)
    if (_cubre && _peto != NM_QUITAR)
    {
        if (_peto > 0) draw_sprite_part_ext(spr_nm_ropa, 3 * 4 + _pj, _l, _t, _w, _h, _x, _y, _e, _ey, nm_cols[_peto], 1)
    }
    else if (_pant > 0) draw_sprite_part_ext(spr_nm_ropa, 3 * 4 + _pj, _l, _t, _w, _h, _x, _y, _e, _ey, nm_cols[_pant], 1)
    surface_reset_target()
    draw_surface_part_ext(global.nm_surf_base, _fl, _ft, _fw, _fh, _fx, _fy, _fe, _fey, c_white, 1)
    _x = _fx; _y = _fy; _e = _fe; _ey = _fey; _l = _fl; _t = _ft; _w = _fw; _h = _fh
    // Lo de encima (logo y chapas) solo si se ve esa parte del personaje
    var _dentro = function(_px, _py, _l, _t, _w, _h) { return (_px >= _l && _px <= _l + _w && _py >= _t && _py <= _t + _h) }
    // Estampado en el pecho: el logo de Noentiendo o un dibujo
    if (_ropa[5] > 0)
    {
        var _ps = nm_el_pos(_pj, 0, _ropa), _est = nm_estampados[_ropa[5] - 1], _te = nm_tam(_ropa, 0)
        if _dentro(_ps[0], _ps[1], _l, _t, _w, _h)
        {
            var _ex0 = _x + (_ps[0] - _l) * _e, _ey0 = _y + (_ps[1] - _t) * _ey
            // (recortado a la parte que se ve: en los retratos asomaba por debajo del recuadro)
            if (_est == -1) dibujar_recortado(spr_nm_noentiendo, 0, _ex0, _ey0, 10 * _te * _e / 120, 10 * _te * _ey / 120, _x, _y, _x + _w * _e, _y + _h * _ey)
            else if (_est == -2) dibujar_recortado(spr_nm_mauricio, 0, _ex0, _ey0, 10 * _te * _e / 120, 10 * _te * _ey / 120, _x, _y, _x + _w * _e, _y + _h * _ey)
            else if (_est == -4) dibujar_recortado(spr_nm_fantasma, (current_month == 12) ? 1 : 0, _ex0, _ey0, 7 * _te * _e / 48, 7 * _te * _ey / 48, _x, _y, _x + _w * _e, _y + _h * _ey)   // en Navidad, el gorro
            else if (_est == -3) dibujar_recortado(spr_nm_carita, 0, _ex0, _ey0, 7 * _te * _e / 48, 7 * _te * _ey / 48, _x, _y, _x + _w * _e, _y + _h * _ey)
            else dibujar_recortado(spr_nm_icons, _est, _ex0 - nm_icon_cen[_est][0] * 0.5 * _te * _e, _ey0 - nm_icon_cen[_est][1] * 0.5 * _te * _ey, 0.5 * _te * _e, 0.5 * _te * _ey, _x, _y, _x + _w * _e, _y + _h * _ey)
        }
    }
    // Accesorios en la camiseta, pequeñitos; los de las mangas un poco girados. Se pintan en una superficie
    // (el personaje entero a escala 4) y se les resta spr_nm_recorte: lo que se sale de la camiseta se corta
    if (_ropa[6] > 0 || _ropa[7] > 0 || _ropa[8] > 0)
    {
        if (!surface_exists(global.nm_surf)) global.nm_surf = surface_create(128, 128)
        surface_set_target(global.nm_surf)
        draw_clear_alpha(c_black, 0)
        for (var _hu = 0; _hu < 3; _hu++)
        {
            if (_ropa[6 + _hu] <= 0) continue
            var _pp = nm_el_pos(_pj, _hu + 1, _ropa), _fr = nm_chapas[_ropa[6 + _hu] - 1]
            var _ang = [0, 20, -20][_hu], _es = 0.32 * 4 * nm_tam(_ropa, _hu + 1)
            // spr_nm_icons tiene el origen arriba a la izquierda: se compensa para girarlo por el centro del dibujo
            var _ox = nm_icon_cen[_fr][0] * _es, _oy = nm_icon_cen[_fr][1] * _es
            var _rx = lengthdir_x(_ox, _ang) + lengthdir_x(_oy, _ang - 90), _ry = lengthdir_y(_ox, _ang) + lengthdir_y(_oy, _ang - 90)
            draw_sprite_ext(spr_nm_icons, _fr, _pp[0] * 4 - _rx, _pp[1] * 4 - _ry, _es, _es, _ang, c_white, 1)
        }
        gpu_set_blendmode(bm_subtract)
        draw_sprite_ext(spr_nm_recorte, _pj, 0, 0, 4, 4, 0, c_white, 1)
        gpu_set_blendmode(bm_normal)
        surface_reset_target()
        draw_surface_part_ext(global.nm_surf, _l * 4, _t * 4, _w * 4, _h * 4, _x, _y, _e / 4, _ey / 4, c_white, 1)
    }
}
// Tamaño (alto) y gordura (ancho): 0-4, 2 = normal
nm_esc_alto = function(_ropa) { return 1 + (_ropa[12] - 2) * 0.1 }
nm_esc_ancho = function(_ropa) { return 1 + (_ropa[13] - 2) * 0.12 }
// Personaje entero con su sombra; _x = centro, _y = arriba (con tamaño normal: los pies se quedan
// siempre en el mismo sitio)
// Tu personaje importado (si lo hay y lo que se dibuja eres tú: tu personaje con tu ropa). _x/_y: centro y pies
pj_mio = function(_pj, _ropa) { return (_pj == global.jugador && _ropa == global.nm_ropa) ? pj_tex_vista() : undefined }
dibujar_pj = function(_pj, _x, _y, _e, _ropa = global.nm_ropa, _piel = global.nm_piel) {
    var _mc = mii_de_ropa(_ropa)
    if (_mc != "")
    {
        draw_set_alpha(0.18); draw_set_colour(c_black)
        m3_ini()
        if (31 * _e > 90 && global.m3_mesa) { }   // en su peana, la sombra ya va con ella
        else if (31 * _e > 90) { m3_disco(_x, _y + 16.5 * _e, 15.25 * _e, 7 * _e, 0, global.m3_giro.pit, c_black, c_black, c_black, false) }   // (gira con él)
        else px_elipse(_x - 7 * _e, _y + 30.5 * _e, _x + 7 * _e, _y + 33 * _e, false)
        draw_set_alpha(1)
        if (mii_dibujar_cuerpo(_mc, _x, _y + 32 * _e, 31 * _e)) exit
    }
    var _v = pj_mio(_pj, _ropa)
    if (!is_undefined(_v))
    {
        var _es = _e * min(1, 32 / max(_v[3], _v[4]))
        draw_set_alpha(0.18); draw_set_colour(c_black)
        px_elipse(_x - 7 * _e, _y + 30.5 * _e, _x + 7 * _e, _y + 33 * _e, false)
        draw_set_alpha(1)
        draw_sprite_part_ext(_v[0], 0, _v[1], _v[2], _v[3], _v[4], _x - _v[3] * _es / 2, _y + 32 * _e - _v[4] * _es, _es, _es, c_white, 1)
        exit
    }
    var _ex = _e * nm_esc_ancho(_ropa), _ey = _e * nm_esc_alto(_ropa)
    draw_set_alpha(0.18); draw_set_colour(c_black)
    px_elipse(_x - 7 * _ex, _y + 30.5 * _e, _x + 7 * _ex, _y + 33 * _e, false)
    draw_set_alpha(1)
    dibujar_pj_parte(_pj, 0, 0, 32, 32, _x - 16 * _ex, _y + 32 * (_e - _ey), _ex, _ropa, _piel, _ey)
}
// Cabeza y hombros (16x16 del sprite) con la esquina en (_x, _y)
dibujar_cabeza = function(_pj, _x, _y, _ropa = global.nm_ropa, _piel = global.nm_piel, _e = 1) {
    var _mc = mii_de_ropa(_ropa)
    if (_mc != "" && mii_dibujar_cara(_mc, _x - 2 * _e, _y - 1 * _e, 20 * _e, 16 * _e)) exit
    var _v = pj_mio(_pj, _ropa)
    if (!is_undefined(_v)) { pj_busto(_v, _x, _y, 16 * _e, 16 * _e); exit }
    dibujar_pj_parte(_pj, 8, (_pj < 2) ? 0 : 2, 16, 16, _x, _y, _e, _ropa, _piel)
}
// Busto de tu personaje importado: la parte de arriba, apoyada abajo en un hueco de _w x _h
pj_busto = function(_v, _x, _y, _w, _h) {
    var _s = min(1, _w / _v[3]), _al = min(_v[4], floor(_h / _s))
    draw_sprite_part_ext(_v[0], 0, _v[1], _v[2], _v[3], _al, _x + (_w - _v[3] * _s) / 2, _y + _h - _al * _s, _s, _s, c_white, 1)
}
// Tu icono: cuadro amarillo de 24x24 (sin fondo azul) con la esquina en (_x, _y); el busto (16x16, a
// tamaño normal para que no se deforme) centrado, apoyado abajo y llegando por encima de la mitad
dibujar_icono = function(_x, _y, _pj = global.jugador, _ropa = global.nm_ropa, _piel = global.nm_piel) {
    draw_set_colour(make_colour_rgb(255, 214, 0)); px_roundrect(_x, _y, _x + 23, _y + 23, 4, 4, false)
    // Como la 5.0.0: fondo blanco con el marco amarillo
    draw_set_colour(c_white); px_roundrect(_x + 2, _y + 2, _x + 21, _y + 21, 2, 2, false)
    var _mc = mii_de_ropa(_ropa)
    if (_mc != "" && mii_dibujar_cara(_mc, _x + 2, _y + 3, 20, 19)) exit
    var _v = pj_mio(_pj, _ropa)
    if (!is_undefined(_v)) { pj_busto(_v, _x + 2, _y + 5, 20, 19); exit }
    // (más que el busto: cabeza y pecho, de 20x19, apoyado abajo y sin llegar arriba)
    dibujar_pj_parte(_pj, 6, (_pj < 2) ? 0 : 2, 20, 19, _x + 2, _y + 5, 1, _ropa, _piel)
}
}

// (web) El navegador le ha quitado la gráfica al juego (web_import.js): se guarda dónde estaba y se recarga la página.
// En el editor, también jugando, va el nivel entero con sus dos zonas
function grafica_paso()
{
	if (web_grafica_perdida() == 0) exit
	var _donde = "titulo", _zona = 0, _save = "", _txt = ""
	if (room == rm_editor && !global.ed_red && instance_exists(obj_levelmanager) && !instance_exists(obj_load_level))
	{
		global.instance_deactivate = 0
		zona_guardar_tmp()
		_donde = "editor"
		_zona = global.zona
		_save = string(global.zona_save)
		_txt = global.zona_txt
	}
	else if (room == rm_guardabot || room == rm_guardabot_play) _donde = "guardabot"
	else if (room == rm_course_world) _donde = "mundiales"
	else if (room == rm_logo) _donde = ""
	web_volver_poner((_donde == "") ? "" : json_stringify({donde: _donde, zona: _zona, save: _save, txt: _txt}))
}
// Al arrancar de nuevo, sin la intro. (_t = lo que se guardó)
function grafica_volver(_t)
{
	var _d = json_parse(_t)
	if (_d.donde == "editor")
	{
		global.zona_txt = _d.txt
		global.zona_save = (_d.save == "0") ? 0 : _d.save
		global.zona = _d.zona
		global.zona_otra = ""
		global.zona_forma = ""
		global.zona_pend = true
		room_goto(rm_editor)
	}
	else if (_d.donde == "guardabot") room_goto(rm_guardabot)
	else if (_d.donde == "mundiales") room_goto(rm_course_world)
	else room_goto(rm_title)
}


// (obj_creator_jugar_editar) ¿vale ahora el Enter para jugar / editar? No mientras se escribe en el chat,
// ni con un menú o una ventanita delante, ni con el botón escondido
function enter_puede() {
	if (!visible || room != rm_editor || keyboard_check(vk_alt)) return false
	if (instance_exists(obj_edit_menu) || instance_exists(obj_settings_panel) || instance_exists(obj_ventana_verificar)) return false
	if (instance_exists(obj_ventana) || instance_exists(obj_rueda_sonidos) || instance_exists(obj_menu_pausa)) return false
	if (variable_global_exists("mp_red") && global.mp_red)
	{
		if (IS_WEB) { if (web_chat_abierto()) return false }
		else if (instance_exists(obj_mj_control) && !is_undefined(obj_mj_control.chat_txt)) return false
	}
	return true
}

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

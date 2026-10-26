// Utilidades para la versión web (HTML5).
// En navegador no hay sistema de archivos real: GameMaker guarda los archivos en
// localStorage y file_find_* no funciona, así que llevamos un índice de niveles.

#macro IS_WEB (os_browser != browser_not_a_browser)
#macro WEB_LEVEL_INDEX "levels_index.txt"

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

// Modo Historia: reconstruir el castillo de Peach. Cada encargo es un nivel; los 120 van comprimidos, con su nombre y
// lo que cuenta quien lo pide, en datafiles/historia.pak (<u32 n><json de n bytes><niveles en zlib>);
// las monedas pagan las partes del castillo, y una parte en obras se termina al superar el siguiente encargo.
#macro HIST_ARCHIVO "historia.dat"
#macro HIST_N 120      // encargos
#macro HIST_P 12       // partes del castillo
function hist_iniciar() {
	global.hist_activo = 0   // se está jugando un encargo
	global.hist_abrir = 0    // al entrar en Niveles Mundiales, abrir la obra
	global.hist_nivel = 0
	global.hist_res = undefined
	global.hist = hist_nueva()
	global.hist_user = ""       // la cuenta con la que ya se ha puesto al día
	global.hist_req = -1
	global.hist_envio = -1
	global.hist_envio_n = 0
	global.hist_cambios = 0
	global.hist_t = -100000
	global.hist_buf = -1
	global.hist_lista = []
	global.hist_dif = array_create(HIST_N, 1)
	global.hist_premio = array_create(HIST_N, 0)
	// Lo que cuesta cada parte, en el orden en que se construyen
	global.hist_coste = [100, 200, 300, 300, 500, 600, 500, 500, 1000, 800, 800, 1200]
	// La parte que tiene que estar terminada antes que cada una
	global.hist_antes = [-1, 0, 0, 0, 1, 4, 2, 3, 5, 6, 7, 1]
	// Dónde sale el precio de cada una, en el mundo (sitios del mapa oficial)
	global.hist_punto = [[0, 60, -180], [0, 150, -180], [-368, 150, -340], [368, 150, -340], [0, 180, -360], [0, 300, -420], [-368, 280, -350], [368, 280, -350], [0, 420, -480], [-368, 350, -350], [368, 350, -350], [0, 95, -170]]
	var _g = hist_leer(HIST_ARCHIVO)
	if (is_struct(_g)) global.hist = _g
}
function hist_leer(_a) {   // una partida guardada, o undefined
	if (!file_exists(working_directory + _a)) return undefined;
	var _f = file_text_open_read(working_directory + _a)
	var _t = file_text_read_string(_f)
	file_text_close(_f)
	try
	{
		var _d = json_parse(_t), _n = hist_nueva()
		_n.m = clamp(floor(real(_d.m)), 0, 99999)
		_n.fin = clamp(floor(real(_d.fin)), 0, 1)
		_n.visto = clamp(floor(real(_d.visto)), 0, 2)   // 2: ya ha visto la presentación
		for (var _i = 0; _i < HIST_N; _i++)
		{
			// (las primeras versiones tenían 11 encargos; solo el primero sigue siendo el mismo)
			if (_i < ((array_length(_d.h) == HIST_N) ? HIST_N : 1)) _n.h[_i] = clamp(floor(real(_d.h[_i])), 0, 1)
		}
		// (en las primeras versiones había 11 partes, sin los cimientos y con las alas en otro orden)
		if (array_length(_d.p) == HIST_P) { for (var _i = 0; _i < HIST_P; _i++) _n.p[_i] = clamp(floor(real(_d.p[_i])), 0, 2) }
		if (variable_struct_exists(_d, "cuenta")) { _n.cuenta = string(_d.cuenta); _n.pend = clamp(floor(real(_d.pend)), 0, 1) }
		else _n.pend = 1   // de antes de guardarse en la cuenta
		return _n;
	}
	catch (_e) { show_debug_message("historia: partida ilegible") }
	return undefined;
}
function hist_nueva() { return { m: 0, h: array_create(HIST_N, 0), p: array_create(HIST_P, 0), fin: 0, visto: 0, cuenta: "", pend: 0 }; }   // p: 0 sin empezar, 1 en obras, 2 terminada
function hist_escribir(_a, _g) {
	var _f = file_text_open_write(working_directory + _a)
	file_text_write_string(_f, json_stringify(_g))
	file_text_close(_f)
}
function hist_guardar() {
	global.hist.pend = 1
	global.hist_cambios++
	hist_escribir(HIST_ARCHIVO, global.hist)
	hist_subir()
}
// ---- La partida va con la cuenta: igual en todos los dispositivos. El archivo de aquí es una copia, que vale sin conexión ----
function hist_texto(_v) { var _s = ""; for (var _i = 0; _i < array_length(_v); _i++) _s += string(_v[_i]); return _s; }
function hist_subir() {
	if (!online_logged_in() || global.hist_user == "" || global.hist_user != string_lower(global.online_user)) exit
	var _d = global.hist
	global.hist_t = current_time
	global.hist_envio_n = global.hist_cambios
	global.hist_envio = online_request("POST", "/api/me/story", { m: floor(_d.m), h: hist_texto(_d.h), p: hist_texto(_d.p), fin: _d.fin, seen: _d.visto })
}
// Cada paso, en obj_persistent
function hist_cuenta_paso() {
	if (!online_logged_in()) { global.hist_user = ""; exit }
	if (current_time - global.hist_t < 8000) exit   // (si falló, se reintenta)
	if (global.hist_user == string_lower(global.online_user))
	{
		if (global.hist.pend == 1 && global.hist_envio != -2 && current_time - global.hist_t > 30000) hist_subir()
		exit
	}
	if (!hist_puede_cambiar()) exit
	global.hist_t = current_time
	global.hist_req = online_request("GET", "/api/me/story", undefined)
}
// Jugando, en la presentación o hablando no se cambia la partida
function hist_puede_cambiar() {
	if (instance_exists(obj_mario) || global.hist_activo == 1) return false;
	if (!instance_exists(obj_historia)) return true;
	return (obj_historia.modo == "campo" && is_undefined(obj_historia.charla) && is_undefined(obj_historia.premio));
}
// Respuesta (en obj_persistent). Devuelve si era suya
function hist_cuenta_respuesta() {
	var _id = async_load[? "id"], _u = string_lower(global.online_user), _i
	if (global.hist_envio >= 0 && _id == global.hist_envio)
	{
		if (async_load[? "status"] == 1) return true;
		global.hist_envio = -1
		var _e = online_parse_response()
		if (_e.ok && global.hist_envio_n == global.hist_cambios) { global.hist.pend = 0; hist_escribir(HIST_ARCHIVO, global.hist) }
		return true;
	}
	if (global.hist_req < 0 || _id != global.hist_req) return false;
	if (async_load[? "status"] == 1) return true;
	global.hist_req = -1
	var _r = online_parse_response()
	if (!_r.ok || !variable_struct_exists(_r, "h"))
	{
		// Con un servidor de los de antes se queda lo de este dispositivo
		if (variable_struct_exists(_r, "error")) { if (_r.error == "ruta_no_encontrada") { global.hist_user = _u; global.hist_envio = -2 } }
		return true;
	}
	global.hist_envio = -1
	if (!hist_puede_cambiar()) return true;   // se vuelve a pedir después
	var _d = global.hist
	if (_d.cuenta != "" && _d.cuenta != _u)
	{
		// La de aquí es de otra cuenta: se aparta y se coge la de esta
		hist_escribir("historia_" + _d.cuenta + ".dat", _d)
		_d = hist_leer("historia_" + _u + ".dat")
		if (!is_struct(_d)) _d = hist_nueva()
	}
	var _h0 = hist_texto(_d.h) + hist_texto(_d.p)
	if (string_length(_r.h) == HIST_N && string_length(_r.p) == HIST_P)
	{
		// Se juntan: lo hecho en cualquiera de los dos sitios vale
		for (_i = 0; _i < HIST_N; _i++) if (string_char_at(_r.h, _i + 1) == "1") _d.h[_i] = 1
		for (_i = 0; _i < HIST_P; _i++) _d.p[_i] = max(_d.p[_i], clamp(real(string_char_at(_r.p, _i + 1)), 0, 2))
		if (_d.pend == 0) _d.m = _r.m
		else if (_d.cuenta == "") _d.m = max(_d.m, _r.m)
		_d.fin = max(_d.fin, _r.fin)
		_d.visto = max(_d.visto, _r.seen)
		if (_h0 != _r.h + _r.p) _d.pend = 1
		if (_h0 == hist_texto(_d.h) + hist_texto(_d.p) && _h0 == _r.h + _r.p && _d.m == _r.m && _d.visto == _r.seen) _d.pend = 0
	}
	else _d.pend = 1   // la cuenta aún no la tenía
	_d.cuenta = _u
	global.hist = _d
	global.hist_user = _u
	hist_escribir(HIST_ARCHIVO, _d)
	if (_d.pend == 1) hist_subir()
	return true;
}
function hist_hechos() { var _n = 0; for (var _i = 0; _i < HIST_N; _i++) _n += global.hist.h[_i]; return _n; }
function hist_obras(_v) { var _n = 0; for (var _i = 0; _i < HIST_P; _i++) if (global.hist.p[_i] == _v) _n++; return _n; }
function hist_abierto(_i) { return (_i < 6 + hist_obras(2) * 10 || global.hist.h[_i] == 1); }   // cada parte terminada trae diez encargos más
function hist_se_puede() {   // las partes que se pueden pagar ya
	var _r = [], _a
	for (var _i = 0; _i < HIST_P; _i++)
	{
		_a = global.hist_antes[_i]
		if (global.hist.p[_i] != 0) continue
		if (_a >= 0) { if (global.hist.p[_a] != 2) continue }
		array_push(_r, _i)
	}
	return _r;
}
function hist_globo(_i) {   // dónde cae en la vista el precio de una parte, con la cámara de elegir obra
	var _p = global.hist_punto[_i], _q = h3_sitio({ x: 0, y: 150, z: 1010, p: 0.045, f: 520 }, _p[0], _p[1], _p[2])
	return [_q[0], _q[1]];
}
function hist_frase(_t) {
	switch (_t)
	{
		case "hola1": return tr("¡Mario, qué desastre! Perrazo ha pisado el botón de reiniciar y el castillo de la princesa... ¡ha desaparecido!", "Mario, what a disaster! Undodog stepped on the reset button and the princess's castle... is gone!", "Mario, que desastre! O Undodog pisou o botão de reiniciar e o castelo da princesa... desapareceu!", "Mario, che disastro! Cancane ha premuto il pulsante di reset e il castello della principessa... è sparito!", "马力欧，糟糕了！撤销狗踩到了重置按钮，公主的城堡……不见了！")
		case "hola2": return tr("Habla con el encargado, a tu derecha: hay trabajos que dan monedas. Con ellas levantaremos el castillo otra vez.", "Talk to the taskmaster on your right: he has jobs that pay coins. With those we'll raise the castle again.", "Fala com o encarregado, à tua direita: há trabalhos que dão moedas. Com elas reconstruiremos o castelo.", "Parla con il responsabile, alla tua destra: ha incarichi che danno monete. Con quelle ricostruiremo il castello.", "去跟你右边的委托管理员谈谈吧：完成委托就能得到金币。有了金币，我们就能重建城堡。")
	}
	return tr("¡El castillo está terminado! Ha quedado más bonito que antes. ¡Gracias, Mario!", "The castle is finished! It looks even better than before. Thank you, Mario!", "O castelo está terminado! Ficou mais bonito do que antes. Obrigada, Mario!", "Il castello è finito! È venuto più bello di prima. Grazie, Mario!", "城堡建好了！比以前还漂亮。谢谢你，马力欧！");
}
function hist_pak() {   // la lista de encargos: n nombres y t textos por idioma, d dificultad, p premio, o [desde, bytes]
	// (se lee la primera vez que hace falta, para no alargar el arranque)
	if (global.hist_buf >= 0) exit
	var _b = buffer_load("historia.pak")
	if (_b < 0) exit
	global.hist_buf = _b
	var _n = buffer_peek(_b, 0, buffer_u32), _t = buffer_create(_n + 1, buffer_fixed, 1)
	buffer_copy(_b, 4, _n, _t, 0)
	buffer_poke(_t, _n, buffer_u8, 0)
	buffer_seek(_t, buffer_seek_start, 0)
	global.hist_lista = json_parse(buffer_read(_t, buffer_string))
	buffer_delete(_t)
	for (var _i = 0; _i < HIST_N; _i++)
	{
		var _e = global.hist_lista[_i]
		global.hist_dif[_i] = _e.d
		global.hist_premio[_i] = _e.p
	}
}
function hist_nivel_texto(_i) {   // el .swe de un encargo ("" si no se puede leer)
	hist_pak()
	if (_i >= array_length(global.hist_lista)) return "";
	var _b = global.hist_buf, _e = global.hist_lista[_i], _o = _e.o, _t = buffer_create(_o[1], buffer_fixed, 1)
	buffer_copy(_b, 4 + buffer_peek(_b, 0, buffer_u32) + _o[0], _o[1], _t, 0)
	var _r = buffer_decompress(_t)
	buffer_delete(_t)
	if (_r < 0) return "";
	buffer_seek(_r, buffer_seek_start, 0)
	var _s = buffer_read(_r, buffer_text)
	buffer_delete(_r)
	return _s;
}
function hist_en_idioma(_a) { return _a[(global.idioma >= 0 && global.idioma <= 4) ? global.idioma : 1]; }
function hist_nombre(_i) {
	if (_i >= array_length(global.hist_lista)) return "";
	var _e = global.hist_lista[_i]
	return hist_en_idioma(_e.n);
}
function hist_pide(_i) {   // lo que cuenta quien hace el encargo
	if (_i >= array_length(global.hist_lista)) return "";
	var _e = global.hist_lista[_i]
	return hist_en_idioma(_e.t);
}
// Condición especial de un encargo: c = [tipo, número de la tabla, cuántos] en la lista
function hist_cond(_i) {
	if (_i < 0 || _i >= array_length(global.hist_lista)) return undefined;
	var _e = global.hist_lista[_i]
	return variable_struct_exists(_e, "c") ? _e.c : undefined;
}
function hist_condicion(_i) {
	var _c = hist_cond(_i)
	if (is_undefined(_c)) exit
	global.condiciones = 1
	global.condiciones_type = _c[0]
	global.condiciones_object = _c[1]
	global.condiciones_count = _c[2]
}
function hist_mision(_i, _t) {   // lo que hay que hacer: la condición o, si no hay, llegar a la meta
	var _c = hist_cond(_i)
	return is_undefined(_c) ? _t : cond_texto(_c[0], _c[1], _c[2]);
}
function hist_parte(_i) {
	switch (_i)
	{
		case 0: return tr("Los cimientos", "Foundations", "As fundações", "Le fondamenta", "地基")
		case 1: return tr("Castillo: planta baja", "Castle: ground floor", "Castelo: rés do chão", "Castello: pianterreno", "城堡：一层")
		case 2: return tr("Torre oeste: planta baja", "West tower: ground floor", "Torre oeste: rés do chão", "Torre ovest: pianterreno", "西塔：一层")
		case 3: return tr("Torre este: planta baja", "East tower: ground floor", "Torre este: rés do chão", "Torre est: pianterreno", "东塔：一层")
		case 4: return tr("Castillo: segundo piso", "Castle: second floor", "Castelo: segundo piso", "Castello: secondo piano", "城堡：二层")
		case 5: return tr("Castillo: tercer piso", "Castle: third floor", "Castelo: terceiro piso", "Castello: terzo piano", "城堡：三层")
		case 6: return tr("Torre oeste: piso alto", "West tower: upper floor", "Torre oeste: piso alto", "Torre ovest: piano alto", "西塔：上层")
		case 7: return tr("Torre este: piso alto", "East tower: upper floor", "Torre este: piso alto", "Torre est: piano alto", "东塔：上层")
		case 8: return tr("Castillo: tejado", "Castle: roof", "Castelo: telhado", "Castello: tetto", "城堡：屋顶")
		case 9: return tr("Torre oeste: tejado", "West tower: roof", "Torre oeste: telhado", "Torre ovest: tetto", "西塔：屋顶")
		case 10: return tr("Torre este: tejado", "East tower: roof", "Torre este: telhado", "Torre est: tetto", "东塔：屋顶")
	}
	return tr("La vidriera", "Stained glass", "O vitral", "La vetrata", "彩色玻璃窗")
}
function hist_estrellas(_x, _y, _n) {   // de derecha a izquierda, como mucho cinco
	for (var _i = 0; _i < _n; _i++) { draw_set_colour(make_colour_rgb(240, 130, 0)); px_estrella(_x - (_n - _i) * 10, _y, true) }
}
function hist_para_musica() {
	var _m = [snd_hi_field_01, snd_hi_field_02, snd_hi_field_05, snd_hi_build_02, snd_hi_jingle_03, snd_hi_fanfare_a_01, snd_hi_fanfare_b, snd_hi_op_1, snd_hi_op_2, snd_hi_op_3]
	for (var _i = 0; _i < array_length(_m); _i++) snd3dw_stop(_m[_i])
}
function hist_jugar(_i) {
	var _txt = hist_nivel_texto(_i)
	if (_txt == "") { scr_toast(1, tr("No se pudo abrir el nivel.", "Couldn't open the course.", "Não foi possível abrir o nível.", "Impossibile aprire il livello.", "无法打开关卡。")); return false; }
	carpeta_niveles()
	online_write_level(global.directorio + ONLINE_TMP_LEVEL, _txt)
	global.hist_nivel = _i
	global.hist_activo = 1
	global.levelguardabot = ONLINE_TMP_LEVEL
	global.level_g = 1
	global.online_return = 0
	global.nm_play = 0
	global.dsm = 0
	global.sm_activo = 0
	global.sf_activo = 0
	global.postnivel = 0
	global.verpub = 0
	global.checkpoint = -4
	global.checkpointroom = -4
	global.ms = 0
	global.ms_check = 0
	global.level_name = hist_nombre(_i)
	global.powerup = 0   // (con el traje de otro estilo no había dibujo y se paraba el juego)
	room_goto(rm_guardabot_play)
	return true;
}
// Se ha llegado a la meta: monedas recogidas, el premio (la primera vez) y la obra que estaba en marcha
function hist_superado() {
	var _i = global.hist_nivel, _d = global.hist, _c = clamp(floor(global.coins), 0, 999), _p = (_d.h[_i] == 0) ? global.hist_premio[_i] : 0, _o = []
	for (var _k = 0; _k < HIST_P; _k++) if (_d.p[_k] == 1) { _d.p[_k] = 2; array_push(_o, _k) }
	_d.h[_i] = 1
	_d.m = min(99999, _d.m + _c + _p)
	global.hist_res = { n: _i, monedas: _c, premio: _p, obras: _o }
	hist_guardar()
}

// Los encargos con más trampa llevan su propia música, en vez de la del entorno (la canción la puso el autor de la web)
function hist_musica(_snd) {
	if (global.hist_activo != 1) return _snd;
	switch (global.hist_nivel) { case 9: case 58: case 83: case 88: case 98: return snd_hi_quiz; }
	return _snd;
}

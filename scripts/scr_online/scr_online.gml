// Cliente del servidor online propio (Cloudflare Worker, ver online-server/).

#macro ONLINE_URL "https://smmwe-online.smmwe-online.workers.dev"
#macro ONLINE_SESSION_FILE "online_session.dat"
#macro ONLINE_LOGIN_FILE "online_login.dat"
#macro ONLINE_TMP_LEVEL "_online_tmp.swe"

function online_load_session() {
	if (!variable_global_exists("online_token")) global.online_token = ""
	if (!variable_global_exists("online_user")) global.online_user = ""
	exit
	if file_exists(working_directory + ONLINE_SESSION_FILE)
	{
		var _f = file_text_open_read(working_directory + ONLINE_SESSION_FILE)
		global.online_token = file_text_read_string(_f)
		file_text_readln(_f)
		global.online_user = file_text_read_string(_f)
		file_text_close(_f)
	}
}

function online_save_session(_token, _user) {
	global.online_token = _token
	global.online_user = _user
	var _f = file_text_open_write(working_directory + ONLINE_SESSION_FILE)
	file_text_write_string(_f, _token)
	file_text_writeln(_f)
	file_text_write_string(_f, _user)
	file_text_close(_f)
}

function online_clear_session() {
	global.online_token = ""
	global.online_user = ""
	file_delete(working_directory + ONLINE_SESSION_FILE)
}

function online_logged_in() {
	return (variable_global_exists("online_token") && global.online_token != "")
}

// Lanza una petición HTTP al servidor. _body es un struct (o undefined). Devuelve el id de la petición.
// En qué menú está el jugador (para el panel /admin): "sala/pantalla"
function online_menu() {
	var _s = ""
	if (room == rm_course_world && instance_exists(obj_online_mundo)) _s = obj_online_mundo.pantalla
	else if (room == rm_guardabot_play)
	{
		if (global.mp_red) _s = "red"
		else if (global.mj_activo) _s = "mj"
	}
	return (_s == "") ? room_get_name(room) : room_get_name(room) + "/" + _s
}

function online_request(_method, _path, _body) {
	var _headers = ds_map_create()
	ds_map_add(_headers, "Content-Type", "application/json")
	if online_logged_in()
		ds_map_add(_headers, "Authorization", "Bearer " + global.online_token)
	// API manual con un servidor hecho para el 3.5.1: el worker hace de puente
	var _ext = aj_api_externo()
	if (_ext != "")
	{
		ds_map_add(_headers, "X-Servidor", _ext)
		if (variable_global_exists("api_token") && global.api_token != "")
			ds_map_add(_headers, "X-Servidor-Token", global.api_token)
	}
	var _data = is_undefined(_body) ? "" : json_stringify(_body)
	var _id = http_request(ONLINE_URL + _path, _method, _headers, _data)
	ds_map_destroy(_headers)
	return _id
}

// Convierte la respuesta de una petición (async_load) en un struct; añade .ok y .error.
function online_parse_response() {
	var _res = {}
	var _text = async_load[? "result"]
	if (is_string(_text) && _text != "")
	{
		try { _res = json_parse(_text) } catch (_e) { _res = {} }
	}
	if (!is_struct(_res))
		_res = {}
	var _code = async_load[? "http_status"]
	_res.ok = (async_load[? "status"] == 0 && _code >= 200 && _code < 300)
	_res.status = _code
	if (!_res.ok && !variable_struct_exists(_res, "error"))
		_res.error = (async_load[? "status"] < 0) ? "sin_conexion" : "error_" + string(_code)
	return _res
}

// Mensaje legible para los códigos de error del servidor
function online_error_text(_code) {
	var _es = (global.idioma == 0)
	switch (_code)
	{
		case "usuario_invalido": return tr("Usuario: 3-20 letras, números o _", "Username: 3-20 letters, numbers or _", "Usuário: 3-20 letras, números ou _", "Utente: 3-20 lettere, numeri o _", "用户名：3-20个字母、数字或_");
		case "contrasena_invalida": return tr("La contraseña necesita 6 caracteres o más", "Password needs 6+ characters", "A senha precisa de 6 caracteres ou mais", "La password deve avere almeno 6 caratteri", "密码至少需要6个字符");
		case "usuario_ocupado": return tr("Ese usuario ya existe", "That username is taken", "Esse usuário já existe", "Questo utente esiste già", "该用户名已被使用");
		case "credenciales_incorrectas": return tr("Usuario o contraseña incorrectos", "Wrong username or password", "Usuário ou senha incorretos", "Utente o password errati", "用户名或密码错误");
		case "sesion_invalida": case "sin_sesion": return tr("Inicia sesión otra vez", "Please log in again", "Inicie sessão novamente", "Accedi di nuovo", "请重新登录");
		case "demasiados_intentos": return tr("Demasiados intentos. Espera 5 minutos", "Too many attempts. Wait 5 minutes", "Muitas tentativas. Espere 5 minutos", "Troppi tentativi. Attendi 5 minuti", "尝试次数过多，请等待5分钟");
		case "nivel_invalido": return tr("El nivel está dañado", "The level file is damaged", "O nível está danificado", "Il livello è danneggiato", "关卡文件已损坏");
		case "nivel_demasiado_grande": return tr("El nivel es demasiado grande", "The level is too big", "O nível é grande demais", "Il livello è troppo grande", "关卡太大");
		case "demasiadas_publicaciones": return tr("Has publicado muchos niveles; espera un rato", "Too many uploads, wait a bit", "Muitas publicações; espere um pouco", "Troppe pubblicazioni, aspetta un po'", "发布过多，请稍后再试");
		case "nivel_no_encontrado": return tr("Ese nivel ya no existe", "That level no longer exists", "Esse nível não existe mais", "Questo livello non esiste più", "该关卡已不存在");
		case "usuario_no_encontrado": return tr("No hay ningún jugador con ese ID", "No player with that ID", "Nenhum jogador com esse ID", "Nessun giocatore con questo ID", "没有该ID的玩家");
		case "eres_tu": return tr("Ese ID es el tuyo", "That ID is yours", "Esse ID é o teu", "Questo ID è il tuo", "这是你自己的ID");
		case "ya_amigos": return tr("Ya sois amigos", "You are already friends", "Já são amigos", "Siete già amici", "你们已经是好友了");
		case "solicitud_enviada": return tr("Ya le has mandado una solicitud", "Request already sent", "Já enviaste um pedido", "Richiesta già inviata", "已发送过请求");
		case "demasiados_amigos": return tr("Tienes demasiados amigos", "Too many friends", "Tens amigos demais", "Troppi amici", "好友太多了");
		case "no_sois_amigos": return tr("Ya no sois amigos", "You are not friends", "Não são amigos", "Non siete amici", "你们不是好友");
		case "demasiados_mensajes": return tr("Vas muy rápido; espera un poco", "Slow down a bit", "Muito rápido; espera um pouco", "Rallenta un po'", "发送太快了");
		case "no_disponible": return tr("No disponible en este servidor", "Not available on this server", "Indisponível neste servidor", "Non disponibile su questo server", "此服务器不可用");
		case "sin_conexion": return tr("No se pudo conectar con el servidor", "Could not reach the server", "Não foi possível conectar ao servidor", "Impossibile connettersi al server", "无法连接服务器");
	}
	// Algo que un administrador le ha bloqueado a esta cuenta (bloqueado_publicar, bloqueado_votar...)
	if (string_pos("bloqueado_", string(_code)) == 1)
		return tr("Un administrador te ha bloqueado esto", "An admin has blocked this for you", "Um administrador bloqueou isto para você", "Un amministratore ti ha bloccato questa funzione", "管理员已禁止你使用此功能")
	if (_code == "cuenta_bloqueada")
		return tr("Tu cuenta está bloqueada", "Your account is blocked", "Sua conta está bloqueada", "Il tuo account è bloccato", "你的账号已被封禁")
	return (_es ? "Error: " : "Error: ") + string(_code)
}

// Lee un .swe local y devuelve los datos para publicarlo (o undefined si está dañado).
function online_level_payload(_file, _name) {
	var _data = scr_verify_pub(_file)
	if (!is_string(_data))
		return undefined
	var _mundos = LoadJSONFromFile(_file)
	if (_mundos == 0)
		return undefined
	var _map = ds_list_find_value(ds_map_find_value(ds_map_find_value(_mundos, "MAIN"), "AJUSTES"), 0)
	// Estilo en Niveles Mundiales: 4 = 3D World (en el nivel es apariencia 3 + estilo_3dw, scr_estilo_3dw)
	var _estilo = ds_map_find_value(_map, "apariencia")
	if (_estilo == 3 && estilo_3dw_de(_map) == 1)
		_estilo = 4
	var _payload = {
		name: _name,
		description: ds_map_exists(_map, "description") ? string(ds_map_find_value(_map, "description")) : "",
		style: _estilo,
		theme: online_theme_index(ds_map_find_value(_map, "entorno"), ds_map_find_value(_map, "modo_noche")),
		tag1: ds_map_find_value(_map, "etiqueta1"),
		tag2: ds_map_find_value(_map, "etiqueta2"),
		lang: global.idioma,
		data: _data
	}
	ds_map_destroy(_mundos)
	return _payload
}

// Mismo orden que spr_cards_entorno / obj_gb_level
function online_theme_index(_entorno, _noche) {
	switch (_entorno)
	{
		case "ground": return 0;
		case "underground": return 1;
		case "underwater": return 2;
		case "desert": return 3;
		case "snow": return 4;
		case "sky": return 5;
		case "forest": return 6;
		case "ghost": return 7;
		case "airship": return 8;
		case "castle": return 9;
		case "fall": return 10;
		case "beach": return 11;
		case "mountain": return 12 + ((_noche == 1) ? 1 : 0);
		case "glitch": return 14;
	}
	return 0;
}

// Guarda los datos descargados como .swe sin añadirlos al índice de Guardabot
function online_write_level(_file, _data) {
	// Se borra el anterior para que, si falla la escritura, nunca se cargue un nivel viejo
	if (file_exists(_file))
		file_delete(_file)
	var _buffer = buffer_create(string_byte_length(_data) + 1, buffer_fixed, 1)
	buffer_write(_buffer, buffer_string, _data)
	buffer_save(_buffer, _file)
	buffer_delete(_buffer)
}

// Envía usuario y contraseña de la ventana de inicio de sesión (obj_iname_control2)
function online_send_credentials(_win, _path) {
	var _u = instance_exists(obj_lun) ? string_trim(obj_lun.new_texto) : ""
	// La ventana de inicio de sesión puede tener dos recuadros de contraseña (crear cuenta): se usa el primero
	var _p = (variable_instance_exists(_win, "campo_clave") && instance_exists(_win.campo_clave)) ? _win.campo_clave.new_texto : (instance_exists(obj_lp) ? obj_lp.new_texto : "")
	with (_win)
	{
		if (_u == "" || _p == "")
		{
			mensaje = tr("Escribe usuario y contraseña", "Enter username and password", "Digite usuário e senha", "Inserisci utente e password", "请输入用户名和密码")
			snd3dw_play(snd_wrong, 0, false)
			exit
		}
		mensaje = ""
		req = online_request("POST", _path, { username: _u, password: _p })
	}
}

// Marca la sesión como iniciada en las variables que usa el resto del juego (global.my1..my6)
function online_apply_session() {
	if online_logged_in()
	{
		global.my1 = global.online_user
		autor_registrar(global.my1)
		global.my2 = global.online_token
		global.my3 = 1
		global.my4 = 1
		global.my5 = 1
		global.my6 = 1
	}
}

// Manda al servidor el personaje elegido (Mario, Luigi, Toad o Toadette) para que lo vea el panel /admin
function online_send_character() {
	if online_logged_in()
		online_request("POST", "/api/me/character", { character: clamp(global.jugador, 0, 3) })
}

function online_login_success(_token, _user, _remember, _password) {
	// La sesión solo vive mientras el juego está abierto, como en el original
	global.online_token = _token
	global.online_user = _user
	online_apply_session()
	online_send_character()
	// Se recuerda siempre el usuario; la contraseña solo con "Guardar contraseña"
	var _f = file_text_open_write(working_directory + ONLINE_LOGIN_FILE)
	file_text_write_string(_f, _user)
	file_text_writeln(_f)
	file_text_write_string(_f, _remember ? base64_encode(_password) : "")
	file_text_close(_f)
}

// Devuelve [usuario, contraseña] recordados ("" si no hay)
function online_remembered_login() {
	var _u = "", _p = ""
	if file_exists(working_directory + ONLINE_LOGIN_FILE)
	{
		var _f = file_text_open_read(working_directory + ONLINE_LOGIN_FILE)
		_u = file_text_read_string(_f)
		file_text_readln(_f)
		var _enc = file_text_read_string(_f)
		file_text_close(_f)
		if (_enc != "") _p = base64_decode(_enc)
	}
	return [_u, _p]
}

function online_logout() {
	if online_logged_in()
		online_request("POST", "/api/logout", undefined)
	online_clear_session()
	global.my2 = 0
	global.my3 = -1
	global.my4 = -1
	global.my5 = 0
	global.my6 = -1
}

// Estado de la casilla "Guardar contraseña" (se guarda al pulsarla). Si nunca se ha pulsado, _defecto.
#macro ONLINE_CASILLA_FILE "online_recordar.dat"
function online_recordar_casilla(_defecto) {
	if (!file_exists(working_directory + ONLINE_CASILLA_FILE))
		return _defecto;
	var _f = file_text_open_read(working_directory + ONLINE_CASILLA_FILE)
	var _v = file_text_read_string(_f)
	file_text_close(_f)
	return (_v == "1");
}

function online_guardar_casilla(_valor) {
	var _f = file_text_open_write(working_directory + ONLINE_CASILLA_FILE)
	file_text_write_string(_f, _valor ? "1" : "0")
	file_text_close(_f)
}

// ---- Niveles completados (para poder publicarlos, como en SMM:WE 3.5.1) ----
// Se guarda el nombre del nivel con una huella de su contenido: si se edita, hay que volver a completarlo.
#macro NIVELES_COMPLETADOS_FILE "niveles_completados.dat"
function nivel_huella(_nombre) {
	var _ruta = global.directorio + _nombre
	if (!file_exists(_ruta))
		return "";
	var _b = buffer_load(_ruta)
	var _h = buffer_md5(_b, 0, buffer_get_size(_b))
	buffer_delete(_b)
	return _h;
}

function niveles_completados_leer() {
	var _m = {}
	if (file_exists(working_directory + NIVELES_COMPLETADOS_FILE))
	{
		var _f = file_text_open_read(working_directory + NIVELES_COMPLETADOS_FILE)
		var _t = file_text_read_string(_f)
		file_text_close(_f)
		try { _m = json_parse(_t) } catch (_e) { _m = {} }
		if (!is_struct(_m)) _m = {}
	}
	return _m;
}

function nivel_marcar_completado(_nombre) {
	if (_nombre == "" || _nombre == ONLINE_TMP_LEVEL)
		return;
	var _m = niveles_completados_leer()
	_m[$ _nombre] = nivel_huella(_nombre)
	var _f = file_text_open_write(working_directory + NIVELES_COMPLETADOS_FILE)
	file_text_write_string(_f, json_stringify(_m))
	file_text_close(_f)
}

function nivel_completado(_nombre) {
	var _m = niveles_completados_leer()
	return (variable_struct_exists(_m, _nombre) && _m[$ _nombre] == nivel_huella(_nombre));
}


// ---- Desafío de Mario Sin Fin: partida guardada por dificultad ----
// Las vidas cuentan siempre: se guardan en cuanto se pierde una (aunque cierres el juego a mitad de nivel)
function sinfin_archivo(_d) { return working_directory + "sinfin_" + string(_d) + ".dat"; }
function sinfin_guardar()
{
	var _f = file_text_open_write(sinfin_archivo(global.sf_estrellas))
	file_text_write_string(_f, json_stringify({ vidas: global.lives, superados: global.sf_superados, nodo: global.sf_nodo, jugados: global.sf_jugados }))
	file_text_close(_f)
}
// Game Over: se borra la partida y cambia la secuencia de niveles (la siguiente partida empieza por otro)
function sinfin_game_over()
{
	if (file_exists(sinfin_archivo(global.sf_estrellas)))
		file_delete(sinfin_archivo(global.sf_estrellas))
	var _n = sinfin_num_partida() + 1
	var _f = file_text_open_write(working_directory + "sinfin_n_" + string(global.sf_estrellas) + ".dat")
	file_text_write_string(_f, string(_n))
	file_text_close(_f)
}
// Nueva partida: se pierde el progreso de las demás dificultades (como avisa SMM:WE 3.5.1)
function sinfin_borrar_otras()
{
	for (var _d = 0; _d < 4; _d++)
		if (_d != global.sf_estrellas && file_exists(sinfin_archivo(_d)))
			file_delete(sinfin_archivo(_d))
}
// ¿Hay alguna partida guardada, en cualquier dificultad?
function sinfin_hay_alguna()
{
	for (var _d = 0; _d < 4; _d++)
		if (file_exists(sinfin_archivo(_d)))
			return true;
	return false;
}
// Cuántas partidas se han perdido en esta dificultad (cambia el nivel con el que se empieza)
function sinfin_num_partida()
{
	var _a = working_directory + "sinfin_n_" + string(global.sf_estrellas) + ".dat"
	if (!file_exists(_a))
		return 0;
	var _f = file_text_open_read(_a)
	var _t = file_text_read_string(_f)
	file_text_close(_f)
	var _n = 0
	try { _n = real(_t) } catch (_e) { _n = 0 }
	return _n;
}

// Imagen de spr_nm_card_image para un tema (los fotogramas van en otro orden que online_theme_index:
// suelo, subterráneo, castillo, agua, fantasmas, aeronave, bosque, cielo, desierto, nieve, otoño, playa, montaña, volcán)
function online_theme_imagen(_theme) {
	var _img = [0, 1, 3, 8, 9, 7, 6, 4, 5, 2, 10, 11, 12, 13, 14]
	return _img[clamp(_theme, 0, 14)];
}

// ---- Autores propios ----
// Los niveles guardan el nombre de quien los creó ("user") y solo se pueden editar si es el tuyo.
// Como puedes haberlos hecho como invitado o con otra cuenta, se recuerdan todos los nombres que
// se han usado en este ordenador y cualquiera de ellos cuenta como propio.
function autores_archivo() { return working_directory + "autores_propios.dat"; }
function autores_leer() {
	var _l = []
	if (file_exists(autores_archivo()))
	{
		var _f = file_text_open_read(autores_archivo())
		var _t = file_text_read_string(_f)
		file_text_close(_f)
		try { _l = json_parse(_t) } catch (_e) { _l = [] }
		if (!is_array(_l)) _l = []
	}
	return _l;
}
function autor_registrar(_nombre) {
	_nombre = string(_nombre)
	if (_nombre == "" || _nombre == "0") return;
	var _l = autores_leer()
	for (var i = 0; i < array_length(_l); i++)
		if (_l[i] == _nombre) return;
	array_push(_l, _nombre)
	var _f = file_text_open_write(autores_archivo())
	file_text_write_string(_f, json_stringify(_l))
	file_text_close(_f)
}
function autor_es_propio(_nombre) {
	_nombre = string(_nombre)
	if (_nombre == string(global.my1)) return true;
	var _l = autores_leer()
	for (var i = 0; i < array_length(_l); i++)
		if (_l[i] == _nombre) return true;
	return false;
}

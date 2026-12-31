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

// Durante el fundido de entrada a una pantalla todo está desactivado y las respuestas del servidor se perderían:
// obj_persistent las guarda y las reparte al terminar. red_resp() da la que toca, la guardada o la que acaba de llegar.
function red_resp() {
	if (global.red_hay) return global.red_mapa
	return async_load
}
function red_guarda() {
	if (array_length(global.red_guardadas) < 40)
		array_push(global.red_guardadas, [async_load[? "id"], async_load[? "status"], async_load[? "result"], async_load[? "http_status"]])
}
function red_reparte() {
	var _g = global.red_guardadas
	global.red_guardadas = []
	for (var _i = 0; _i < array_length(_g); _i++)
	{
		var _r = _g[_i]
		global.red_mapa[? "id"] = _r[0]
		global.red_mapa[? "status"] = _r[1]
		global.red_mapa[? "result"] = _r[2]
		global.red_mapa[? "http_status"] = _r[3]
		global.red_hay = true
		with (obj_online_mundo) event_perform(ev_other, 62)
		with (obj_supermundo) event_perform(ev_other, 62)
		with (obj_nj_menu) event_perform(ev_other, 62)
		with (obj_sinfin) event_perform(ev_other, 62)
		with (obj_comentarios) event_perform(ev_other, 62)
		with (obj_com_nivel) event_perform(ev_other, 62)
		with (obj_guardabot) event_perform(ev_other, 62)
		with (obj_superado_bg) event_perform(ev_other, 62)
		global.red_hay = false
	}
}

// Convierte la respuesta de una petición (async_load) en un struct; añade .ok y .error.
function online_parse_response() {
	var _res = {}, _al = red_resp()
	var _text = _al[? "result"]
	if (is_string(_text) && _text != "")
	{
		try { _res = json_parse(_text) } catch (_e) { _res = {} }
	}
	if (!is_struct(_res))
		_res = {}
	var _code = _al[? "http_status"]
	_res.ok = (_al[? "status"] == 0 && _code >= 200 && _code < 300)
	_res.status = _code
	if (!_res.ok && !variable_struct_exists(_res, "error"))
		_res.error = (_al[? "status"] < 0) ? "sin_conexion" : "error_" + string(_code)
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
		case "nivel_ajeno": return tr("En tus mundos solo puedes poner niveles tuyos", "You can only use your own courses in your worlds", "Nos teus mundos só podes pôr níveis teus", "Nei tuoi mondi puoi mettere solo livelli tuoi", "你的世界里只能放自己的关卡");
		case "nivel_invalido": return tr("El nivel está dañado", "The level file is damaged", "O nível está danificado", "Il livello è danneggiato", "关卡文件已损坏");
		case "mundo_invalido": return tr("El supermundo no está completo", "The Super World is not complete", "O supermundo não está completo", "Il super mondo non è completo", "超级世界不完整");
		case "mundo_no_encontrado": return tr("Ese supermundo ya no existe", "That Super World no longer exists", "Esse supermundo já não existe", "Questo super mondo non esiste più", "该超级世界已不存在");
		case "nivel_demasiado_grande": return tr("El nivel es demasiado grande", "The level is too big", "O nível é grande demais", "Il livello è troppo grande", "关卡太大");
		case "demasiadas_publicaciones": return tr("Has publicado muchos niveles; espera un rato", "Too many uploads, wait a bit", "Muitas publicações; espere um pouco", "Troppe pubblicazioni, aspetta un po'", "发布过多，请稍后再试");
		case "nivel_no_encontrado": return tr("Ese nivel ya no existe", "That level no longer exists", "Esse nível não existe mais", "Questo livello non esiste più", "该关卡已不存在");
		case "usuario_no_encontrado": return tr("No hay ningún jugador con ese ID", "No player with that ID", "Nenhum jogador com esse ID", "Nessun giocatore con questo ID", "没有该ID的玩家");
		case "solicitud_no_encontrada": return tr("Esa solicitud ha caducado", "That request has expired", "Esse pedido expirou", "Questa richiesta è scaduta", "该请求已过期");
		case "eres_tu": return tr("Ese ID es el tuyo", "That ID is yours", "Esse ID é o teu", "Questo ID è il tuo", "这是你自己的ID");
		case "ya_amigos": return tr("Ya sois amigos", "You are already friends", "Já são amigos", "Siete già amici", "你们已经是好友了");
		case "solicitud_enviada": return tr("Ya le has mandado una solicitud", "Request already sent", "Já enviaste um pedido", "Richiesta già inviata", "已发送过请求");
		case "demasiados_amigos": return tr("Tienes demasiados amigos", "Too many friends", "Tens amigos demais", "Troppi amici", "好友太多了");
		case "no_sois_amigos": return tr("Ya no sois amigos", "You are not friends", "Não são amigos", "Non siete amici", "你们不是好友");
		case "demasiados_mensajes": return tr("Vas muy rápido; espera un poco", "Slow down a bit", "Muito rápido; espera um pouco", "Rallenta un po'", "发送太快了");
		case "ruta_no_encontrada": case "no_disponible": return tr("No disponible en este servidor", "Not available on this server", "Indisponível neste servidor", "Non disponibile su questo server", "此服务器不可用");
		case "comentario_vacio": return tr("Primero escribe o dibuja algo", "Write or draw something first", "Escreva ou desenhe algo primeiro", "Prima scrivi o disegna qualcosa", "请先写点或画点什么");
		case "dibujo_invalido": case "sello_invalido": case "datos_no_validos": return tr("No se pudo publicar el comentario", "The comment could not be posted", "Não foi possível publicar o comentário", "Impossibile pubblicare il commento", "评论发布失败");
		case "comentario_no_encontrado": return tr("Ese comentario ya no existe", "That comment no longer exists", "Esse comentário já não existe", "Questo commento non esiste più", "该评论已不存在");
		case "demasiados_comentarios": return tr("Vas muy rápido: espera un poco para comentar", "Slow down: wait a bit before commenting", "Muito rápido: espere um pouco para comentar", "Rallenta: aspetta un po' prima di commentare", "评论太快了，请稍等");
		case "sin_permiso": return tr("No puedes hacer eso", "You can't do that", "Você não pode fazer isso", "Non puoi farlo", "没有权限");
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
	// Estilo en Niveles Mundiales: 4 = 3D World y 5 = Newer (en el nivel es apariencia 3 + estilo_3dw, scr_estilo_3dw)
	var _estilo = ds_map_find_value(_map, "apariencia")
	if (_estilo == 3) _estilo += estilo_3dw_de(_map)
	var _payload = {
		name: _name,
		description: ds_map_exists(_map, "description") ? string(ds_map_find_value(_map, "description")) : "",
		style: _estilo,
		theme: online_theme_index(ds_map_find_value(_map, "entorno"), ds_map_find_value(_map, "modo_noche")),
		theme2: online_tema_zona2(_mundos),
		tag1: ds_map_find_value(_map, "etiqueta1"),
		tag2: ds_map_find_value(_map, "etiqueta2"),
		lang: global.idioma,
		data: _data
	}
	ds_map_destroy(_mundos)
	return _payload
}

// Tema de la zona secundaria (-1 si no hay ninguna tubería que lleve a ella)
function online_tema_zona2(_mundos) {
	if (!ds_map_exists(_mundos, "SUB1")) return -1
	var _sub = ds_map_find_value(_mundos, "SUB1")
	if (!zona_es_area(_sub)) return -1
	var _t = ds_map_find_value(ds_map_find_value(_mundos, "MAIN"), "TUBERIAS")
	for (var i = 0; i < ds_list_size(_t); i++)
		if (ds_map_find_value(ds_list_find_value(_t, i), "warp") == 3)
		{
			var _a = zona_ajuste(_sub)
			return online_theme_index(ds_map_find_value(_a, "entorno"), ds_map_find_value(_a, "modo_noche"))
		}
	return -1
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
// Android: carpeta de los niveles. Es SMM_WE, a la vista en el almacenamiento del móvil; mientras no haya permiso para
// escribir ahí se usa una carpeta propia del juego (si no, el nivel no se guardaba y la partida empezaba vacía y se
// cerraba). Al dar el permiso, los niveles guardados en la propia se pasan a SMM_WE
function carpeta_niveles() {
	if (IS_WEB || os_type != os_android) exit
	var _dentro = game_save_id + "Niveles", _ok = false
	if (os_check_permission("android.permission.WRITE_EXTERNAL_STORAGE") == os_permission_granted)
	{
		var _fuera = getDire1("SMM_WE")
		if (_fuera != "")
		{
			var _p = _fuera + "/_prueba.tmp", _b = buffer_create(1, buffer_fixed, 1)
			buffer_write(_b, buffer_u8, 49)
			buffer_save(_b, _p)
			buffer_delete(_b)
			if (file_exists(_p))
			{
				_ok = true
				file_delete(_p)
			}
		}
	}
	if (!_ok)
	{
		if (!directory_exists(_dentro)) directory_create(_dentro)
		global.directorio_temp = _dentro
		global.directorio = _dentro + "/"
		exit
	}
	global.directorio_temp = _fuera
	global.directorio = _fuera + "/"
	if (!directory_exists(_dentro)) exit
	var _l = []
	for (var _f = file_find_first(_dentro + "/*.swe", 0); _f != ""; _f = file_find_next()) array_push(_l, _f)
	file_find_close()
	for (var i = 0; i < array_length(_l); i++)
	{
		var _de = _dentro + "/" + _l[i], _a = global.directorio + _l[i]
		if (_l[i] != ONLINE_TMP_LEVEL)   // (nunca encima de otro nivel con el mismo nombre)
			for (var n = 2; file_exists(_a); n++) _a = global.directorio + string_replace(_l[i], ".swe", " (" + string(n) + ").swe")
		else if (file_exists(_a)) file_delete(_a)
		file_copy(_de, _a)
		if (file_exists(_a)) file_delete(_de)
	}
}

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
	// (el personaje y la ropa se bajan de la cuenta: pj_cuenta_paso, en scr_web)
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
// Desde la 3.0.0 la partida va con la cuenta (como en la 3.6.0): aquí queda una copia, y "pend" dice que aún no se
// ha podido subir (sin conexión); al volver a entrar se sube
function sinfin_archivo(_d) { return working_directory + "sinfin_" + string(_d) + ".dat"; }
function sinfin_leer(_d)
{
	if (!file_exists(sinfin_archivo(_d))) return undefined;
	var _f = file_text_open_read(sinfin_archivo(_d))
	var _t = file_text_read_string(_f)
	file_text_close(_f)
	var _p = undefined
	try { _p = json_parse(_t) } catch (_e) { _p = undefined }
	if (!is_struct(_p)) return undefined;
	if (!variable_struct_exists(_p, "vidas")) _p.vidas = 10
	if (!variable_struct_exists(_p, "superados")) _p.superados = 0
	if (!variable_struct_exists(_p, "nodo")) _p.nodo = 0
	if (!variable_struct_exists(_p, "jugados")) _p.jugados = ""
	if (!variable_struct_exists(_p, "saltados")) _p.saltados = 0
	if (!variable_struct_exists(_p, "pend")) _p.pend = 1
	if (!variable_struct_exists(_p, "temas")) _p.temas = [-1, -1, -1, -1, -1, -1]
	if (!is_array(_p.temas)) _p.temas = [-1, -1, -1, -1, -1, -1]
	if (!variable_struct_exists(_p, "ultimo")) _p.ultimo = undefined
	if (!is_struct(_p.ultimo)) _p.ultimo = undefined
	if (!variable_struct_exists(_p, "cuenta")) _p.cuenta = global.online_user   // de antes de la nube: de quien entra
	return _p;
}
function sinfin_escribir(_d, _p)
{
	var _f = file_text_open_write(sinfin_archivo(_d))
	file_text_write_string(_f, json_stringify(_p))
	file_text_close(_f)
}
function sinfin_guardar()
{
	var _p = { vidas: global.lives, superados: global.sf_superados, nodo: global.sf_nodo, jugados: global.sf_jugados, saltados: global.sf_saltados, cuenta: global.online_user, pend: 1, temas: global.sf_temas, ultimo: is_struct(global.sf_ultimo) ? global.sf_ultimo : "" }
	sinfin_record_guardar(global.sf_estrellas, global.sf_superados)
	sinfin_escribir(global.sf_estrellas, _p)
	sinfin_subir(global.sf_estrellas, _p)
}
function sinfin_subir(_d, _p)
{
	if (!online_logged_in()) exit
	// (solo los últimos 40 niveles jugados: los demás no hacen falta para no repetir)
	var _j = _p.jugados
	while (string_count(",", _j) >= 40) _j = string_delete(_j, 1, string_pos(",", _j))
	var _tm = ""
	for (var i = 0; i < 6; i++)
		_tm += ((i > 0) ? "," : "") + string((variable_struct_exists(_p, "temas") && i < array_length(_p.temas)) ? _p.temas[i] : -1)
	if (!variable_struct_exists(_p, "ultimo")) _p.ultimo = undefined
	var _r = online_request("POST", "/api/endless/run", { stars: _d + 1, lives: _p.vidas, cleared: _p.superados, node: _p.nodo, played: _j, skipped: _p.saltados, lost: sinfin_num_partida_de(_d), themes: _tm, last: is_struct(_p.ultimo) ? json_stringify(_p.ultimo) : "" })
	global.sf_envios[$ string(_r)] = [_d, _p.vidas, _p.superados, _p.saltados]
}
// Game Over: se borra la partida y cambia la secuencia de niveles (la siguiente partida empieza por otro)
function sinfin_game_over()
{
	sinfin_num_partida_poner(global.sf_estrellas, sinfin_num_partida() + 1)
	// (se guarda sin vidas, que es "no hay partida", hasta que la nube lo sepa)
	var _p = { vidas: 0, superados: 0, nodo: 0, jugados: "", saltados: 0, cuenta: global.online_user, pend: 1 }
	sinfin_escribir(global.sf_estrellas, _p)
	sinfin_subir(global.sf_estrellas, _p)
}
// ¿Hay partida en esta dificultad? (de esta cuenta y con vidas)
function sinfin_hay(_d)
{
	var _p = sinfin_leer(_d)
	return is_struct(_p) && _p.vidas > 0 && string_lower(_p.cuenta) == string_lower(global.online_user);
}
// Pide a la nube las partidas de las cuatro dificultades
function sinfin_nube_pedir()
{
	global.sf_carga = max(1, current_time)
	global.sf_req = online_request("GET", "/api/endless/runs", undefined)
}
function sinfin_nube_fallo()
{
	global.sf_carga = 0
	global.sf_req = -1
	scr_toast(1, tr("No se pudo confirmar el progreso del desafío", "Could not confirm challenge progress", "Não foi possível confirmar o progresso do desafio", "Impossibile confermare i progressi della sfida", "无法确认挑战进度"))
}
// Respuestas de la nube (en obj_persistent, que está en todas las salas). Devuelve si era suya
function sinfin_nube_respuesta()
{
	var _id = async_load[? "id"], _k = string(_id)
	if (_id == global.sf_req && global.sf_req != -1)
	{
		if (async_load[? "status"] == 1) return true;
		var _r = online_parse_response()
		if (!_r.ok || !variable_struct_exists(_r, "runs"))
		{
			// (con un servidor de los de antes, sin partidas en la nube, se sigue con la de aquí)
			if (!_r.ok && _r.error == "ruta_no_encontrada") { global.sf_carga = 0; global.sf_req = -1 }
			else sinfin_nube_fallo()
			return true;
		}
		global.sf_carga = 0
		global.sf_req = -1
		var _nube = [undefined, undefined, undefined, undefined]
		for (var i = 0; i < array_length(_r.runs); i++) _nube[_r.runs[i].stars - 1] = _r.runs[i]
		for (var _d = 0; _d < 4; _d++)
		{
			var _p = sinfin_leer(_d), _n = _nube[_d]
			var _mia = is_struct(_p) && string_lower(_p.cuenta) == string_lower(global.online_user)
			if (_mia && _p.pend) { sinfin_subir(_d, _p); continue }   // lo último se hizo sin conexión
			if (is_struct(_n))
			{
				// (temas de los puntos superados y nivel dejado a medias; un servidor de los de antes no los da)
				var _tms = [-1, -1, -1, -1, -1, -1], _ult = ""
				if (variable_struct_exists(_n, "themes"))
				{
					var _tp = string_split(string(_n.themes), ",")
					for (var i = 0; i < min(6, array_length(_tp)); i++)
					{
						try { array_set(_tms, i, real(_tp[i])) } catch (_e) { array_set(_tms, i, -1) }
					}
				}
				else if (_mia) { _tms = _p.temas; if (is_struct(_p.ultimo)) _ult = _p.ultimo }
				if (variable_struct_exists(_n, "last"))
					{
					if (string_length(_n.last) > 2)
					{
						try { _ult = json_parse(_n.last) } catch (_e) { _ult = "" }
					}
				}
				sinfin_escribir(_d, { vidas: _n.lives, superados: _n.cleared, nodo: _n.node, jugados: _n.played, saltados: _n.skipped, cuenta: global.online_user, pend: 0, temas: _tms, ultimo: _ult })
				sinfin_num_partida_poner(_d, _n.lost)
			}
			else if (is_struct(_p)) file_delete(sinfin_archivo(_d))   // era de otra cuenta, o en la nube ya no está
		}
		return true;
	}
	if (variable_struct_exists(global.sf_envios, _k))
	{
		if (async_load[? "status"] == 1) return true;
		var _e = global.sf_envios[$ _k]
		variable_struct_remove(global.sf_envios, _k)
		var _r = online_parse_response()
		if (_r.ok)
		{
			// Subida: si desde entonces no ha cambiado, ya no está pendiente
			var _p = sinfin_leer(_e[0])
			if (is_struct(_p) && _p.vidas == _e[1] && _p.superados == _e[2] && _p.saltados == _e[3]) { _p.pend = 0; sinfin_escribir(_e[0], _p) }
		}
		return true;
	}
	return false;
}
// Cuántas partidas se han perdido en esta dificultad (cambia el nivel con el que se empieza)
function sinfin_num_partida() { return sinfin_num_partida_de(global.sf_estrellas); }
function sinfin_num_partida_poner(_d, _n)
{
	var _f = file_text_open_write(working_directory + "sinfin_n_" + string(_d) + ".dat")
	file_text_write_string(_f, string(_n))
	file_text_close(_f)
}
function sinfin_num_partida_de(_d)
{
	var _a = working_directory + "sinfin_n_" + string(_d) + ".dat"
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

// Imagen del tema de un nivel. Si por sus tuberías se va a una zona con otro tema, el icono cuadrado de cada
// uno con una barrita en medio
function online_tema_dibujar(_n, _x, _y) {
	var _a = online_theme_imagen(_n.theme), _b = _a
	if (variable_struct_exists(_n, "theme2"))
		if (is_real(_n.theme2) && _n.theme2 >= 0) _b = online_theme_imagen(_n.theme2)
	if (_a == _b)
	{
		draw_sprite(spr_nm_card_image, _a, _x, _y)
		exit
	}
	draw_sprite(spr_nm_tema_cuadrado, _a, _x, _y)
	draw_sprite(spr_nm_tema_cuadrado, _b, _x + 38, _y)
	var _col = draw_get_colour()
	draw_set_colour(c_white)
	draw_rectangle(_x + 36, _y, _x + 37, _y + 37, false)
	draw_set_colour(_col)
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

// Récord de Sin Fin guardado también aquí (por cuenta), para que no salga un 0 mientras contesta el servidor
function sinfin_record_archivo(_d) { return working_directory + "sinfin_r_" + string(_d) + ".dat"; }
function sinfin_record(_d)
{
	if (!file_exists(sinfin_record_archivo(_d))) return 0;
	var _f = file_text_open_read(sinfin_record_archivo(_d))
	var _t = file_text_read_string(_f)
	file_text_close(_f)
	var _p = undefined
	try { _p = json_parse(_t) } catch (_e) { _p = undefined }
	if (!is_struct(_p)) return 0;
	return (_p.cuenta == string_lower(global.online_user)) ? _p.n : 0;
}
function sinfin_record_guardar(_d, _n)
{
	if (_n <= sinfin_record(_d)) exit
	var _f = file_text_open_write(sinfin_record_archivo(_d))
	file_text_write_string(_f, json_stringify({ cuenta: string_lower(global.online_user), n: _n }))
	file_text_close(_f)
}

// ¿El nivel tiene récord de tiempo? (los servidores de antes no lo mandan)
function online_tiene_record(_n) {
	if (!variable_struct_exists(_n, "record_ms") || !variable_struct_exists(_n, "record_name")) return false
	return (is_real(_n.record_ms) && _n.record_ms > 0 && is_string(_n.record_name))
}
// Un tiempo como en el juego original: 00:29:060 (minutos, segundos y milésimas)
function online_tiempo(_ms) {
	var _m = _ms div 60000, _s = (_ms div 1000) mod 60, _r = _ms mod 1000
	return ((_m < 10) ? "0" : "") + string(_m) + ":" + ((_s < 10) ? "0" : "") + string(_s) + ":" + string_replace_all(string_format(_r, 3, 0), " ", "0")
}

// ¿Se puede leer ese archivo de nivel? (lo mismo que comprueba obj_load_level al abrirlo)
function nivel_se_lee(_archivo) {
	var _m = LoadJSONFromFile(_archivo)
	if (!swe_351_es_mapa(_m)) return false
	var _ok = ds_map_exists(_m, "MAIN")
	if (_ok) _ok = swe_351_es_mapa(ds_map_find_value(_m, "MAIN"))
	ds_map_destroy(_m)
	return _ok
}

// Texto en varias líneas que nunca se sale de su caja: si no cabe, se hace más pequeño
function texto_en_caja(_x, _y, _t, _sep, _w, _h) {
	var _e = 1
	while (_e > 0.5 && string_height_ext(_t, _sep, _w / _e) * _e > _h) _e -= 0.05
	draw_text_ext_transformed(_x, _y, _t, _sep, _w / _e, _e, _e, 0)
}

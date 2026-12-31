// Deshacer en Crear (el perro de la derecha y Ctrl+Z).
// Al soltar el ratón se hace una foto del nivel (la del editor en red, scr_editor_red) y se apunta cómo volver
// a la anterior: { s: piezas que hay que poner como estaban, b: piezas que hay que quitar }.
// Entran las piezas, el decorado, la salida, la meta y el largo del nivel. Al cambiar de apariencia, entorno o zona se
// empieza de cero, porque las piezas guardan el dibujo de cada estilo.
#macro DES_MAX 100
global.des_base = undefined   // última foto
global.des_h = []             // lo que se puede deshacer, lo último al final
global.des_firma = ""
global.des_pend = 0           // pasos que faltan para la foto (0: ninguna)
global.des_fuera = false      // se ha estado jugando
global.des_t = 0
global.des_aviso = 0          // el aviso de la primera vez: 0 sin salir, 1 abierto, 2 ya ha salido
global.des_si = false

function deshacer_nuevo()
{
	global.des_base = undefined
	global.des_h = []
	global.des_pend = 0
	global.des_t = 20
}
// Se está editando y no hay nada a medias
function deshacer_quieto()
{
	if (room != rm_editor || !instance_exists(obj_levelmanager) || instance_exists(obj_load_level)) return false
	if (obj_levelmanager.editor != 1 || obj_levelmanager.editor_sonidos != 0 || global.editor_activity != 1 || is_struct(global.cubeta)) return false
	if (instance_exists(obj_creator_jugar_editar) && obj_creator_jugar_editar.image_speed != 0) return false
	var _r = true
	with (obj_parent_resource) if (drag != 0) { _r = false; break }
	return _r
}
function deshacer_foto()
{
	var _f = ed_foto()
	if (instance_exists(obj_ground2) && instance_exists(obj_ground3))
		variable_struct_set(_f, "Z|nivel|0|0", json_stringify(["Z", "nivel", 0, 0, obj_ground2.y, obj_ground2.size_y, obj_ground3.x, obj_ground3.y, obj_ground3.size_y, room_width, room_height]))
	return _f
}
// ¿Ha cambiado algo más que el dibujo del suelo (que se ajusta solo)?
function deshacer_vale(_d, _f)
{
	if (array_length(_d.b) > 0) return true
	for (var _i = 0; _i < array_length(_d.s); _i++)
	{
		var _a = json_parse(_d.s[_i])
		if (_a[0] != "S") return true
		var _k = ed_clave(_a)
		if (!variable_struct_exists(_f, _k)) return true
		var _n = json_parse(variable_struct_get(_f, _k))
		if (_n[5] != _a[5]) return true
	}
	return false
}
function deshacer_apunta()
{
	global.des_pend = 0
	var _f = deshacer_foto(), _v = global.des_base
	global.des_base = _f
	if (is_undefined(_v)) exit
	if (global.des_fuera) { global.des_fuera = false; exit }   // al volver de jugar
	var _d = ed_diferencias(_f, _v)
	if (is_undefined(_d)) exit
	if (!deshacer_vale(_d, _f)) exit
	array_push(global.des_h, _d)
	if (array_length(global.des_h) > DES_MAX) array_delete(global.des_h, 0, 1)
}
// Vuelve un paso atrás. false: no había nada que deshacer
function deshacer_hace()
{
	if (is_undefined(global.des_base) || !deshacer_quieto()) return false
	deshacer_apunta()
	if (array_length(global.des_h) == 0) return false
	var _d = array_pop(global.des_h), _s = [], _b = []
	for (var _i = 0; _i < array_length(_d.b); _i++) if (string_char_at(_d.b[_i], 1) != "Z") array_push(_b, _d.b[_i])
	for (var _i = 0; _i < array_length(_d.s); _i++)
	{
		var _a = json_parse(_d.s[_i])
		if (_a[0] != "Z") { array_push(_s, _d.s[_i]); continue }
		if (global.ed_red) continue
		room_width = _a[9]
		room_height = _a[10]
		obj_ground2.y = _a[4]
		obj_ground2.size_y = _a[5]
		obj_ground3.x = _a[6]
		obj_ground3.y = _a[7]
		obj_ground3.size_y = _a[8]
		with (obj_mario_editor) if (y > obj_ground2.y && x >= obj_ground2.x && x < obj_ground2.x + obj_ground2.size_x * 16) y = obj_ground2.y
	}
	var _q = { s: _s, b: _b }
	if (global.ed_red) mp_enviar({ t: "ed", d: _q })
	ed_aplicar(_q)
	global.des_base = deshacer_foto()
	global.des_pend = 0
	perro_ladra()
	return true
}
// La primera vez que se pulsa el perro desde que se abrió el juego, y si hay algo que deshacer, se pregunta antes
function deshacer_avisa()
{
	if (global.des_aviso != 0 || is_undefined(global.des_base) || !deshacer_quieto()) return false
	deshacer_apunta()
	if (array_length(global.des_h) == 0) return false
	global.des_aviso = 1
	global.des_si = false
	global.editor_activity = 0   // detrás de la ventana no se pone ni se borra nada
	with (instance_create_depth(0, 0, -1000, obj_ventana_verificar))
	{
		texto = tr("Se va a deshacer lo último que has hecho.\n¿Quieres continuar?", "Your last action will be undone.\nDo you want to continue?",
			"Sua última ação será desfeita.\nQuer continuar?", "L'ultima azione verrà annullata.\nVuoi continuare?", "将撤销你的上一步操作。\n要继续吗？")
		accion = function() { global.des_si = true }
	}
	snd3dw_play(snd_open_windows, 0, false)
	return true
}
// Al contestar se espera a soltar el botón: si no, el mismo clic pondría una pieza debajo
function deshacer_avisado()
{
	if (instance_exists(obj_ventana_verificar) || mouse_check_button(mb_left) || mouse_check_button(mb_right)) exit
	global.des_aviso = 2
	global.editor_activity = 1
	if (global.des_si) deshacer_hace()
}
// Los tres ladridos del botón de deshacer de SMM2
function perro_ladra()
{
	snd3dw_stop(snd_perro_1)
	snd3dw_stop(snd_perro_2)
	snd3dw_stop(snd_perro_3)
	snd3dw_play(choose(snd_perro_1, snd_perro_2, snd_perro_3), 0, false)
}
// (Begin Step de obj_cursor)
function deshacer_paso()
{
	if (room != rm_editor || !instance_exists(obj_levelmanager)) exit
	if (instance_exists(obj_load_level)) { deshacer_nuevo(); exit }
	if (global.des_aviso == 1) { deshacer_avisado(); exit }
	var _fi = string(global.apariencia) + "|" + string(global.estilo_3dw) + "|" + string(global.bg_level) + "|" + string(global.modo_noche) + "|" + string(global.zona)
	if (_fi != global.des_firma)
	{
		global.des_firma = _fi
		deshacer_nuevo()
	}
	if (obj_levelmanager.editor != 1) { global.des_fuera = true; exit }
	if (global.des_t > 0) { global.des_t--; exit }
	var _ap = mouse_check_button(mb_left) || mouse_check_button(mb_right)
	var _pu = mouse_check_button_pressed(mb_left) || mouse_check_button_pressed(mb_right)
	if (is_undefined(global.des_base))
	{
		if ((!_ap || _pu) && deshacer_quieto()) { global.des_base = deshacer_foto(); global.des_fuera = false }
		exit
	}
	if (mouse_check_button_released(mb_left) || mouse_check_button_released(mb_right)) global.des_pend = 8
	else if (global.des_pend > 1) global.des_pend--
	// Si se vuelve a pulsar antes de tiempo, la foto se hace antes de poner lo siguiente
	if (((global.des_pend == 1 && !_ap) || (global.des_pend > 0 && _pu)) && deshacer_quieto()) deshacer_apunta()
	if (keyboard_check(vk_control) && keyboard_check_pressed(ord("Z")) && !_ap && obj_editormanager.expand_open == 0 && obj_editormanager.zoom == 0 && obj_levelmanager.editor_water == 0
		&& !instance_exists(obj_panelparent) && !instance_exists(obj_ventana) && !instance_exists(obj_ventana_mario) && !menu_tapa(0)) deshacer_hace()
}

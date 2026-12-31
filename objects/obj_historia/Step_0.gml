/// @description Mario, las conversaciones, la lista de encargos y la obra
var _vx = vista_x() + global.vdx, _vy = vista_y() + global.vdy, _d = global.hist, _i, _q
var mx = mouse_x - _vx, my = mouse_y - _vy, clic = mouse_check_button_pressed(mb_left)
if (snd3dw_playing(snd_super_experto)) snd3dw_stop(snd_super_experto)
if (entra > 0) { if (h3e_listo() && (modo != "intro" || h3o_listo())) entra--; else exit }
if (modo == "intro") { op_paso(mx, my); exit }   // la presentación (scr_hist_op)
pon_musica((hist_obras(2) == HIST_P) ? snd_hi_field_05 : ((hist_obras(1) > 0) ? snd_hi_build_02 : ((hist_hechos() >= 5) ? snd_hi_field_02 : snd_hi_field_01)))
modo_t++
gente_coloca()
if (feliz > 0) feliz--
if (cinta > 0) cinta--
if (is_undefined(premio))
{
	m_ver += (_d.m - m_ver) * 0.08
	if (abs(_d.m - m_ver) < 0.6) m_ver = _d.m
}
// Partes que aparecen terminadas
for (_i = 0; _i < HIST_P; _i++)
{
	if (nuevas[_i] == 0) continue
	nuevas[_i]++
	if (nuevas[_i] == 0) nuevas[_i] = 1
	if (nuevas[_i] == 1) { snd3dw_play(snd_hi_fanfare_b, 0, false); feliz = 200 }
	if (nuevas[_i] >= 45) nuevas[_i] = 0
}
// La cámara: sigue a Mario, o se aleja para enseñar el castillo entero
if (modo == "obra") _q = [0, 150, 1010, 0.045, 520]
else _q = [clamp(px, -640, 760), 102.2, 405.9, -0.0646, HIST_F]
var _s = (modo == "obra" || cam.z > 410) ? 0.07 : 0.16
cam.x += (_q[0] - cam.x) * _s
cam.y += (_q[1] - cam.y) * _s
cam.z += (_q[2] - cam.z) * _s
cam.p += (_q[3] - cam.p) * _s
cam.f += (_q[4] - cam.f) * _s
var _bloqueo = (instance_exists(obj_edit_menu) || instance_exists(obj_settings_panel) || instance_exists(obj_iname_control))
if (_bloqueo || bloqueado_antes) { bloqueado_antes = _bloqueo; hover = ""; exit }
if (espera > 0)
{
	espera--
	if (espera == 0) { pon_musica(-1); hist_para_musica(); if (!hist_jugar(sel)) pon_modo("campo") }
	exit
}
var _libre = (modo == "campo" && is_undefined(charla) && is_undefined(premio)), _toque = teclado_movil()
var _ok = keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space), _atras = keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_backspace)
var _hx = (keyboard_check(vk_right) || keyboard_check(ord("D"))) - (keyboard_check(vk_left) || keyboard_check(ord("A")))
var _hz = (keyboard_check(vk_down) || keyboard_check(ord("S"))) - (keyboard_check(vk_up) || keyboard_check(ord("W")))
var _tx = (keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"))) - (keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A")))
var _tz = (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) - (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W")))
// La ventana con lo ganado: se cierra con Intro o tocando
if (!is_undefined(premio))
{
	premio.t++
	if (premio.sal >= 0) premio.sal++
	else if (premio.t > 15 && (_ok || _atras || clic)) { premio.sal = 0; snd3dw_play(snd_aceptar, 0, false) }
	if (premio.sal >= 6) { _q = premio; premio = undefined; tras_premio(_q) }
	hover = ""
	exit
}
// Sobre qué está el ratón. En el campo no hay cursor que valga: solo el botón del menú (y, en pantallas táctiles, hablar)
hover = ""
for (_i = 0; _i < array_length(zonas); _i++) { _q = zonas[_i]; if (dentro(mx, my, _q[1], _q[2], _q[3], _q[4])) hover = _q[0] }
if (hover != hover_antes && hover != "" && hover != "nada") { snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false) }
hover_antes = hover
if (clic && hover == "menu") { snd3dw_play(snd_abrir_menu, 0, false); instance_create(_vx, _vy, obj_edit_menu); exit }
// ---------- Mario ----------
var _ix = 0, _iz = 0, _ok_t = false
if (_libre)
{
	_ix = _hx
	_iz = _hz
	if (_toque && global.controles_tactiles == 1)
	{
		// Palanca a la izquierda y un botón a la derecha (saltar, o hablar si hay alguien cerca). Cada dedo, por su lado
		movil = true
		pal_a = max(0, pal_a - 1)
		var _pcx = 50 - global.vdx, _pcy = 160 + global.vdy, _bax = 336 + global.vdx, _bay = 168 + global.vdy, _tdx, _tdy
		for (_i = 0; _i < 5; _i++)
		{
			_tdx = device_mouse_x(_i) - _vx
			_tdy = device_mouse_y(_i) - _vy
			if (device_mouse_check_button_pressed(_i, mb_left))
			{
				if (pal == -1 && point_distance(_tdx, _tdy, _pcx, _pcy) < 48) pal = _i
				else if (point_distance(_tdx, _tdy, _bax, _bay) < 26) { _ok_t = true; pal_a = 8; pal_b = _i }
			}
			if (pal_b == _i) { if (device_mouse_check_button(_i, mb_left)) pal_a = max(pal_a, 2); else pal_b = -1 }
			if (pal == _i)
			{
				if (!device_mouse_check_button(_i, mb_left)) { pal = -1; palx = 0; paly = 0 }
				else
				{
					var _pd = min(1, point_distance(_pcx, _pcy, _tdx, _tdy) / 24), _pa = point_direction(_pcx, _pcy, _tdx, _tdy)
					palx = dcos(_pa) * _pd
					paly = -dsin(_pa) * _pd
				}
			}
		}
		if (pal != -1 && point_distance(0, 0, palx, paly) > 0.2) { _ix = palx; _iz = paly }
	}
	else movil = false
	var _lg = sqrt(_ix * _ix + _iz * _iz)
	if (_lg > 1) { _ix /= _lg; _iz /= _lg }
}
else { pal = -1; palx = 0; paly = 0; pal_b = -1; movil = false }
vx += (_ix * 2.5 - vx) * 0.22
vz += (_iz * 2.5 - vz) * 0.22
if (abs(vx) < 0.05) vx = 0
if (abs(vz) < 0.05) vz = 0
if (_ix != 0 || _iz != 0) pyaw = darctan2(_ix, _iz)
px = clamp(px + vx, -700, 900)
pz = clamp(pz + vz, -128, 56)
// No se atraviesa a nadie, ni los tablones
for (_i = 0; _i < array_length(gente); _i++)
{
	_q = gente[_i]
	var _ds = point_distance(_q.x, _q.z, px, pz), _rr = (_q.id == "perro") ? 30 : 17
	if (_q.y < 20 && _ds < _rr && _ds > 0.01) { px = _q.x + (px - _q.x) / _ds * _rr; pz = _q.z + (pz - _q.z) / _ds * _rr }
}
var _vel = sqrt(vx * vx + vz * vz)
panda += _vel / 2.5
if (py > 0 || vy > 0) { vy -= 0.2; py += vy; paire++; if (py <= 0) { py = 0; vy = 0; pcae = 14 } }
else { paire = 0; if (pcae > 0) pcae-- }
// Con quién se puede hablar
cerca = -1
if (_libre && py == 0)
{
	var _me = 1000
	for (_i = 0; _i < array_length(gente); _i++)
	{
		_q = gente[_i]
		var _di = point_distance(_q.x, _q.z * 0.3, px, pz * 0.3)   // hacia el fondo se cuenta menos: basta con ponerse delante
		if (_di < _q.r && _di < _me) { _me = _di; cerca = _i }
	}
	if (cerca >= 0 && (_ok || _ok_t || (clic && hover == "hablar")))
	{
		_q = gente[cerca]
		pyaw = darctan2(_q.x - px, _q.z - pz)
		habla_con(cerca)
		exit
	}
	if (cerca < 0 && (_ok_t || keyboard_check_pressed(vk_space))) { vy = 4.4; snd3dw_play(snd_jump, 0, false) }
}
if (_libre)
{
	if (keyboard_check_pressed(vk_escape)) { snd3dw_play(snd_abrir_menu, 0, false); instance_create(_vx, _vy, obj_edit_menu) }
	exit
}
// ---------- Conversación ----------
if (!is_undefined(charla))
{
	charla.e++
	charla.n += 1.1
	if (preguntando())
	{
		if (_tz != 0) { charla.op = (charla.op + _tz + array_length(charla.ops)) mod array_length(charla.ops); snd3dw_play(snd_panel_right_move, 0, false) }
		if (string_copy(hover, 1, 2) == "op") charla.op = real(string_delete(hover, 1, 2))
		if (_atras) { charla.op = array_length(charla.ops) - 1; sigue(); exit }
		if (_ok || (clic && string_copy(hover, 1, 2) == "op")) sigue()
	}
	else if (_ok || clic) sigue()
	exit
}
// ---------- La lista ----------
if (modo == "tareas")
{
	var _np = ceil(HIST_N / 6), _pp = pagina
	if (_tz != 0) { fila += _tz; if (fila < 0) { fila = 5; pagina-- } if (fila > 5) { fila = 0; pagina++ } snd3dw_play(snd_panel_right_move, 0, false) }
	pagina += _tx + mouse_wheel_down() - mouse_wheel_up()
	if (clic && hover == "der") pagina++
	if (clic && hover == "izq") pagina--
	pagina = (pagina + _np) mod _np
	if (pagina != _pp) { modo_t = 8; snd3dw_stop(snd_panel_right_move); snd3dw_play(snd_panel_right_move, 0, false) }
	if (string_copy(hover, 1, 1) == "f") fila = real(string_delete(hover, 1, 1))
	fila = min(fila, min(5, HIST_N - 1 - pagina * 6))
	if (_atras || (clic && (hover == "volver" || hover == ""))) { snd3dw_play(snd_back, 0, false); pon_modo("campo"); exit }
	if (_ok || (clic && string_copy(hover, 1, 1) == "f"))
	{
		var _n = pagina * 6 + fila
		if (hist_abierto(_n)) { sel = _n; snd3dw_play(snd_aceptar, 0, false); pon_modo("encargo") }
		else { snd3dw_play(snd_back, 0, false); scr_toast(1, tr("Construye más partes del castillo para recibir este encargo.", "Build more of the castle to get this job.", "Constrói mais partes do castelo para receber esta encomenda.", "Costruisci altre parti del castello per ricevere questo incarico.", "继续建造城堡才能接到这个委托。")) }
	}
	exit
}
if (modo == "encargo")
{
	if (_atras || (clic && (hover == "cerrar" || hover == "volver"))) { snd3dw_play(snd_back, 0, false); pon_modo("tareas"); exit }
	if (_ok || (clic && hover == "jugar")) juega()
	exit
}
// ---------- Elegir la obra ----------
if (modo == "obra")
{
	if (_tx != 0 || _tz != 0) obra_mueve(_tx, _tz)
	if (string_copy(hover, 1, 1) == "p") obra_sel = real(string_delete(hover, 1, 1))
	if (_atras || (clic && hover == "volver")) { snd3dw_play(snd_back, 0, false); pon_modo("campo"); exit }
	if (modo_t > 40 && (_ok || (clic && string_copy(hover, 1, 1) == "p")))
	{
		dice("jefa", txt.n_jefa, [hist_parte(obra_sel) + ": " + string(global.hist_coste[obra_sel]) + tr(" monedas. ¿La construimos?", " coins. Shall we build it?", " moedas. Construímos?", " monete. La costruiamo?", " 枚金币。要建吗？")], [txt.si, txt.no], function(_o) { if (_o == 0) paga(obra_sel) })
	}
}

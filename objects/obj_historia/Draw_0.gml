/// @description La escena en 3D y, encima, los paneles de Super Mario Maker 2
var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, _l = floor(global.vdx), _b = floor(global.vdy), t = current_time * 0.06, _d = global.hist, _i, _j, _q, _k
var _ma = make_colour_rgb(93, 34, 34), _cr = make_colour_rgb(255, 253, 237), _am = make_colour_rgb(255, 203, 0), _dy = texto_dy()
zonas = []
draw_set_font(global.font_google); draw_set_alpha(1); draw_set_halign(fa_left); draw_set_valign(fa_top)
if (!h3e_listo() || (modo == "intro" && !h3o_listo()))
{
	draw_set_colour(c_black); draw_rectangle(cx - _l - 1, cy - _b - 1, cx + 385 + _l, cy + 217 + _b, false); draw_set_colour(c_white)
	exit
}
// ---------- La escena ----------
var _est = array_create(HIST_P, 0), _luz = 0
for (_i = 0; _i < HIST_P; _i++)
{
	_k = nuevas[_i]
	_j = 1
	if (_k > 0) _j = 1 + 0.1 * sin(_k / 45 * pi * 3) * (1 - _k / 45)   // al terminarse, un rebote
	_est[_i] = [(_k < 0) ? 1 : _d.p[_i], _j]
	if (_d.p[_i] == 2 && _i < 11) _luz += 1 / 11
}
if (modo == "intro")
{
	op_pon()
	_luz = 0
	for (_i = 0; _i < HIST_P; _i++) _est[_i] = [0, 1]
}
else for (_i = 0; _i < array_length(gente); _i++)
{
	_q = gente[_i]
	var _an = "WaitKinopio", _yw = _q.g, _tt = t + _i * 37
	if (_q.id == "jefa") _an = "WaitBuildChief"
	else if (_q.id == "perro") _an = "HouseWait"
	else if (_q.id == "duerme") _an = "WaitSleepKinopio"
	else if (_q.id == "t2") _an = "ThinkKinopio"
	if (feliz > 0 && _q.id != "duerme" && _q.id != "perro") _an = (_q.id == "jefa") ? "HappyBuildChief" : ((_i & 1) ? "HappyKinopio" : "CheerKinopio")
	if (!is_undefined(charla))
	{
		if (charla.id == _q.id && _q.id != "duerme")
		{
			_yw = darctan2(px - _q.x, pz - _q.z)
			if (_q.id == "jefa") _an = (charla.n < largo()) ? "TalkBuildChief" : "WaitBuildChief"
			if (_q.id == "perro") { _an = "HouseTalk"; _yw = _q.g }
		}
	}
	// Los que están de obra martillean, si no se les está hablando
	var _mo = _q.q
	if ((_q.id == "t1" || _q.id == "t2" || _q.id == "t3") && _q.obra && feliz <= 0 && (is_undefined(charla) || charla.id != _q.id)) { _mo = "obrero"; _an = (_q.id == "t2") ? "Build02Kinopio" : "Build01Kinopio" }
	h3_pon(_q.id, _mo, _an, _tt, true, _q.x, _q.y, _q.z, _yw)
}
var _vel = sqrt(vx * vx + vz * vz)
if (modo == "intro") _vel = 0
else if (py > 0) h3_pon("mario", "mario", (vy > 0) ? "Jump_Quest" : "Fall_Quest", paire * 1.2, false, px, 0, pz, pyaw, py)
else if (_vel > 0.3) h3_pon("mario", "mario", "Run_Quest", panda * 1.7, true, px, 0, pz, pyaw)
else if (pcae > 0) h3_pon("mario", "mario", "Land_Quest", 18 - pcae, false, px, 0, pz, pyaw)
else if (feliz > 0 && is_undefined(charla)) h3_pon("mario", "mario", "Success_Quest", t, true, px, 0, pz, 0)
else h3_pon("mario", "mario", "Wait_Quest", t, true, px, 0, pz, pyaw)
h3_escena(cam, _est, _luz, (modo == "intro") ? false : (hist_obras(2) == HIST_P), cx - ceil(global.vdx), cy - ceil(global.vdy), 384 + ceil(global.vdx) * 2, 216 + ceil(global.vdy) * 2, (modo == "intro") ? op.castillo : false)
draw_set_colour(c_white)
// Humo donde aparece una parte
for (_k = 0; _k < HIST_P; _k++)
{
	if (nuevas[_k] < 1 || nuevas[_k] > 30) continue
	_q = h3_sitio(cam, global.hist_punto[_k][0], global.hist_punto[_k][1], global.hist_punto[_k][2])
	for (_j = 0; _j < 10; _j++) draw_sprite_ext(spr_smoke, min(sprite_get_number(spr_smoke) - 1, nuevas[_k] div 5), cx + _q[0] + lengthdir_x(20 + nuevas[_k] * 1.6, _j * 36) - 8, cy + _q[1] + lengthdir_y(14 + nuevas[_k], _j * 36) - 8, 1, 1, 0, c_white, 1)
}
var _s = 0.5
// ---------- Encima de cada uno: el aviso y «Hablar» ----------
if (modo == "campo" && is_undefined(charla) && is_undefined(premio))
{
	for (_i = 0; _i < array_length(gente); _i++)
	{
		_q = gente[_i]
		var _av = (_q.id == "tareas") || (_q.id == "jefa" && array_length(hist_se_puede()) > 0)
		if (!_av && cerca != _i) continue
		var _pt = h3_sitio(cam, _q.x, _q.y + _q.alto + 6, _q.z)
		if (cerca == _i)
		{
			var _te = !teclado_movil(), _bx, _yc
			_j = string_width(txt.hablar) + (_te ? 32 : 16)   // en el móvil se toca el cartel, sin tecla
			_bx = cx + round(_pt[0] - _j / 2)
			draw_set_alpha(0.62); draw_set_colour(make_colour_rgb(20, 24, 20)); px_roundrect(cx + round(_pt[0] - _j / 2), cy + round(_pt[1]) - 17, cx + round(_pt[0] - _j / 2) + _j, cy + round(_pt[1]) - 1, 8, 8, false); draw_set_alpha(1)
			if (_te)
			{
				tecla_intro(_bx + 5, cy + round(_pt[1]) - 15)   // la que hay que pulsar
			}
			draw_set_colour(c_white); draw_text(_bx + (_te ? 25 : 8), cy + round(_pt[1]) - 14 + _dy, txt.hablar)
			zona("hablar", _pt[0] - _j / 2, _pt[1] - 18, _j, 19)
			if (hover == "hablar") esquinas(_bx - 1, cy + round(_pt[1]) - 18, _j + 2, 18)
		}
		else draw_sprite_ext(spr_qs_globo, 0, cx + _pt[0] - 8, cy + _pt[1] - 15 + sin(current_time / 260) * 1.5, _s, _s, 0, c_white, 1)
	}
}
// ---------- Arriba: monedas y cuánto castillo hay ----------
if (modo != "encargo" && modo != "intro")
{
	draw_sprite_ext(spr_qs_monedas, 0, cx - _l + 13.8, cy - _b + 7.2, _s, _s, 0, c_white, 1)
	draw_set_colour(c_white); draw_set_halign(fa_right); draw_text(cx - _l + 58, cy - _b + 10 + _dy, string(round(m_ver))); draw_set_halign(fa_left)
	draw_sprite_ext(spr_qs_castillo, 0, cx - _l + 23.4, cy - _b + 25.8, _s, _s, 0, c_white, 1)
	_q = hist_obras(2) / HIST_P
	draw_set_colour(_am)
	for (_i = 0; _i < 40 * _q; _i++) { _j = 90 - _i * 9; px_circulo(cx - _l + 38.4 + lengthdir_x(13.4, _j), cy - _b + 40.8 + lengthdir_y(13.4, _j), 1, false) }
	draw_set_colour(c_white); draw_set_halign(fa_center); draw_text_transformed(cx - _l + 38.5, cy - _b + 43.5 + _dy, string(floor(_q * 100)) + "%", 0.75, 0.75, 0); draw_set_halign(fa_left)
}
if (modo == "campo" && is_undefined(charla))
{
	draw_set_colour(c_white); draw_sprite(spr_menu, 0, cx + 361 + _l, cy - _b + 4)
	zona("menu", 359 + _l, 2 - _b, 22, 20)
	if (hover == "menu") esquinas(cx + 359 + _l, cy - _b + 2, 21, 19)
}
// ---------- Los botones de las pantallas táctiles: palanca y salto, con el dibujo elegido en Ajustes ----------
if (movil && modo == "campo" && is_undefined(charla))
{
	var _pcx = cx + 50 - _l, _pcy = cy + 160 + _b, _sm = (global.sm4j_style == 1)
	draw_set_alpha(0.22)
	draw_set_colour(_sm ? c_black : c_white); px_circulo(_pcx, _pcy, 32, false)
	draw_set_alpha(0.4)
	draw_set_colour(c_white); px_circulo(_pcx, _pcy, 32, true)
	draw_set_alpha((pal != -1) ? 0.75 : 0.45)
	draw_set_colour(_sm ? c_black : c_white); px_circulo(_pcx + palx * 20, _pcy + paly * 20, 14, false)
	draw_set_colour(_sm ? c_white : make_colour_rgb(40, 40, 40)); px_circulo(_pcx + palx * 20, _pcy + paly * 20, 11, true)
	draw_set_alpha(1)
	if (_sm) draw_sprite_ext(spr_key_a_sm4j, (pal_a > 0) ? 1 : 0, cx + 304 + _l, cy + 136 + _b, 1, 1, 0, c_white, (pal_a > 0) ? 0.75 : 0.45)
	else draw_sprite_ext(spr_nkey_a, (pal_a > 0) ? 1 : 0, cx + 320 + _l, cy + 152 + _b, 1, 1, 0, c_white, (pal_a > 0) ? 0.75 : 0.45)
	draw_set_colour(c_white)
}
// ---------- Elegir la obra ----------
if (modo == "obra" && modo_t > 30)
{
	if (is_undefined(charla))
	{
		draw_sprite(spr_back_button_white, 0, cx + 5 - _l, cy + 185 + _b)
		zona("volver", 3 - _l, 183 + _b, 28, 28)
		if (hover == "volver") esquinas(cx + 4 - _l, cy + 184 + _b, 26, 26)
	}
	var _li = hist_se_puede()
	for (_i = 0; _i < array_length(_li); _i++)
	{
		_k = _li[_i]
		_q = h3_sitio(cam, global.hist_punto[_k][0], global.hist_punto[_k][1], global.hist_punto[_k][2])
		var _o = (obra_sel == _k), _w = max(77, string_width(hist_parte(_k)) + 14), _gx = round(_q[0]), _gy = round(_q[1]) - (_o ? 2 : 0), _bj = (_o && is_undefined(charla)) ? sin(current_time / 200) : 0
		_gx = clamp(_gx, 4 + _w / 2 - _l, 380 - _w / 2 + _l)
		draw_set_colour(make_colour_rgb(60, 50, 20)); draw_set_alpha(0.35); px_roundrect(cx + _gx - _w / 2 + 1, cy + _gy - 33 + _bj, cx + _gx + _w / 2 + 1, cy + _gy - 5 + _bj, 4, 4, false); draw_set_alpha(1)
		draw_set_colour(_o ? _am : _cr); px_roundrect(cx + _gx - _w / 2, cy + _gy - 35 + _bj, cx + _gx + _w / 2, cy + _gy - 7 + _bj, 4, 4, false)
		draw_triangle(cx + _gx - 5, cy + _gy - 8 + _bj, cx + _gx + 5, cy + _gy - 8 + _bj, cx + _gx, cy + _gy - 1 + _bj, false)
		draw_set_colour(_ma); draw_set_halign(fa_center)
		draw_text(cx + _gx, cy + _gy - 32 + _bj + _dy, hist_parte(_k))
		draw_set_alpha(0.4); px_caja(cx + _gx - _w / 2 + 4, cy + _gy - 21 + _bj, _w - 8, 0.5); draw_set_alpha(1)
		draw_text(cx + _gx + 6, cy + _gy - 18 + _bj + _dy, string(global.hist_coste[_k])); draw_set_halign(fa_left)
		draw_sprite_ext(spr_qs_moneda, 0, cx + _gx - 20, cy + _gy - 20 + _bj, _s, _s, 0, c_white, 1)
		if (is_undefined(charla))
		{
			zona("p" + string(_k), _gx - _w / 2, _gy - 36, _w, 34)
			if (hover == "p" + string(_k)) esquinas(cx + _gx - _w / 2 - 1, cy + _gy - 36 + _bj, _w + 2, 30)
		}
	}
	if (is_undefined(charla))
	{
		draw_set_colour(_am); px_roundrect(cx + 122, cy - _b + 8, cx + 262, cy - _b + 24, 4, 4, false)
		draw_set_colour(_ma); draw_set_halign(fa_center); draw_text(cx + 192, cy - _b + 11 + _dy, txt.elige); draw_set_halign(fa_left)
	}
}
// ---------- La lista de encargos ----------
if (modo == "tareas" || modo == "encargo")
{
	_k = sm_curva(min(modo_t, 10), 0, 10)
	if (modo == "encargo") _k = 1
	draw_set_alpha(0.35 * _k); draw_set_colour(c_black); draw_rectangle(cx - _l - 2, cy - _b - 2, cx + 386 + _l, cy + 218 + _b, false); draw_set_alpha(1)
}
if (modo == "tareas")
{
	var _y0 = cy + (1 - _k) * 24
	draw_sprite_ext(spr_qs_lista, 0, cx + 70.2, _y0 + 9.6, _s, _s, 0, c_white, 1)
	zona("nada", 70, 9, 245, 181)
	draw_set_colour(_ma); draw_text(cx + 92, _y0 + 13 + _dy, txt.tareas + "  " + string(hist_hechos()) + "/" + string(HIST_N))
	draw_set_colour(c_white); draw_set_halign(fa_center); draw_text(cx + 282.5, _y0 + 13 + _dy, string(pagina + 1) + "/" + string(ceil(HIST_N / 6))); draw_set_halign(fa_left)
	for (_i = 0; _i < 6; _i++)
	{
		_j = pagina * 6 + _i
		if (_j >= HIST_N) break
		var _yc = _y0 + 42.3 + _i * 26.4, _on = hist_abierto(_j), _he = (_d.h[_j] == 1), _se = (fila == _i), _x0 = cx + 192 - 109.4
		if (_on) draw_sprite_ext(spr_qs_fila, _he ? 1 : 0, cx + 192 - 109.4, _yc - 12.5, 0.4, 0.4, 0, c_white, 1)
		else { draw_set_colour(make_colour_rgb(205, 200, 190)); px_roundrect(cx + 84, _yc - 10.5, cx + 300, _yc + 10.5, 3, 3, false) }
		draw_set_colour(_on ? _ma : make_colour_rgb(140, 132, 124))
		draw_set_halign(fa_center); draw_text_transformed(cx + 107.4, _yc - 9 + _dy, string(_j + 1), 0.85, 0.85, 0); draw_set_halign(fa_left)
		texto_cabe(cx + 117, _yc - 10 + _dy, _on ? hist_nombre(_j) : "? ? ?", 142)
		if (_on) hist_estrellas(cx + 262, _yc + 1.5, global.hist_dif[_j])
		draw_set_colour(_on ? _ma : make_colour_rgb(140, 132, 124)); draw_set_halign(fa_right)
		draw_text(cx + 296, _yc - 4 + _dy, _on ? string(global.hist_premio[_j]) : ""); draw_set_halign(fa_left)
		if (_on) draw_sprite_ext(spr_qs_moneda, 0, cx + 268, _yc - 6, _s, _s, 0, c_white, _he ? 0.45 : 1)
		if (_on && !_he) draw_sprite_ext(spr_qs_globo, 0, cx + 84.5, _yc - 7, 0.42, 0.45, 0, c_white, 1)
		zona("f" + string(_i), 84, 42.3 + _i * 26.4 - 11, 216, 22)
		if (_se) esquinas(cx + 83, _yc - 12, 218, 24)
	}
	draw_sprite_ext(spr_mw_flecha, 0, cx + 324, _y0 + 108, 0.3, 0.3, 0, c_white, 1)
	draw_sprite_ext(spr_mw_flecha, 0, cx + 60, _y0 + 108, -0.3, 0.3, 0, c_white, 1)
	zona("der", 316, 88, 22, 40); zona("izq", 46, 88, 22, 40)
}
// ---------- Un encargo ----------
if (modo == "encargo")
{
	_k = curva(modo_t * 16, [0, 0.9, 100, 1.02, 180, 1])
	var _ex = cx + 192, _ey = cy + 108
	draw_sprite_ext(spr_qs_encargo, 0, _ex + (28.2 - 192) * _k, _ey + (4.2 - 108) * _k, _s * _k, _s * _k, 0, c_white, 1)
	zona("nada", 28, 4, 328, 208)
	draw_set_colour(_ma); draw_text(cx + 44, cy + 14 + _dy, txt.tareas)
	draw_set_halign(fa_center); draw_text(cx + 50.4, cy + 36 + _dy, string(sel + 1)); draw_set_halign(fa_left)
	draw_set_colour(c_white); draw_text(cx + 66, cy + 36 + _dy, hist_nombre(sel))
	draw_set_colour(_ma); texto_en_caja(cx + 49, cy + 57 + _dy, hist_pide(sel), 13, 287, 62)
	texto_cabe(cx + 102, cy + 132 + _dy, hist_mision(sel, txt.mision), 232)
	draw_text(cx + 55, cy + 154 + _dy, txt.dif)
	hist_estrellas(cx + 160, cy + 155, global.hist_dif[sel]); draw_set_colour(_ma)
	draw_set_halign(fa_right); draw_text(cx + 299, cy + 154 + _dy, txt.premio)
	draw_text(cx + 336, cy + 154 + _dy, (_d.h[sel] == 1) ? "0" : string(global.hist_premio[sel])); draw_set_halign(fa_left)
	draw_sprite_ext(spr_qs_moneda, 0, cx + 306, cy + 152, _s, _s, 0, c_white, 1)
	// El botón y la equis
	var _h = (hover == "jugar"), _p = (espera > 30) ? 2 : 0
	draw_set_colour(make_colour_rgb(178, 120, 0)); px_roundrect(cx + 144, cy + 176, cx + 240, cy + 201, 7, 7, false)
	draw_set_colour(_h ? make_colour_rgb(255, 225, 90) : _am); px_roundrect(cx + 144, cy + 173 + _p, cx + 240, cy + 198 + _p, 7, 7, false)
	draw_set_colour(_ma); draw_set_halign(fa_center); draw_text(cx + 192, cy + 180 + _p + _dy, (_d.h[sel] == 1) ? txt.otra : txt.aceptar); draw_set_halign(fa_left)
	zona("jugar", 144, 173, 97, 29); esquinas(cx + 143, cy + 172, 98, 30)
	draw_set_colour(_ma); px_circulo(cx + 338.5, cy + 21, 8, false); draw_set_colour(c_white)
	draw_set_halign(fa_center); draw_text(cx + 339, cy + 15 + _dy, "x"); draw_set_halign(fa_left)
	zona("cerrar", 328, 11, 22, 21)
	if (hover == "cerrar") esquinas(cx + 328, cy + 11, 21, 20)
}
// Volver, abajo a la izquierda: de la ficha a la lista y de la lista al campo
if (modo == "tareas" || modo == "encargo")
{
	draw_set_colour(c_white)
	draw_sprite(spr_back_button_white, 0, cx + 1 - _l, cy + 185 + _b)
	zona("volver", -_l, 183 + _b, 28, 28)
	if (hover == "volver") esquinas(cx - _l, cy + 184 + _b, 26, 26)
}
// ---------- Conversación ----------
if (!is_undefined(charla))
{
	// Qst_MessageWindow: entra creciendo de 0,9 a 1 en 8 fotogramas
	var _yb = cy + _b, _en = min(1, charla.e / 8), _es = 0.9 + 0.1 * sin(_en * pi / 2), _vy0 = _yb + 182.4
	// Las respuestas: todas del ancho de la más larga, y si no caben hasta el borde se corren a la izquierda. El cuadro se aparta lo mismo
	var _w2 = 73
	for (_i = 0; _i < array_length(charla.ops); _i++) _w2 = max(_w2, string_width(charla.ops[_i]) + 18)
	var _xo = min(308, 378 + _l - _w2), _bd = min(308 - _xo, 76 + _l), _vx0 = cx + 192 - _bd
	draw_sprite_ext(spr_qs_nombre, 0, _vx0 - 96.6 * _es, _vy0 - 38.4 * _es, _s * _es, _s * _es, 0, c_white, _en)
	draw_sprite_ext(spr_qs_mensaje, 0, _vx0 - 110.4 * _es, _vy0 - 25.2 * _es, _s * _es, _s * _es, 0, c_white, _en)
	draw_set_alpha(_en)
	draw_set_colour(_ma); draw_set_halign(fa_center); draw_text_transformed(_vx0 - 59 * _es, _vy0 - 36.9 * _es + _dy, charla.nombre, _es, _es, 0); draw_set_halign(fa_left)
	_k = floor(charla.n)
	for (_i = 0; _i < array_length(charla.lin) && _k > 0; _i++)
	{
		draw_text(cx + 99 - _bd, _yb + 162 + _i * 11 + _dy, string_copy(charla.lin[_i], 1, _k))
		_k -= string_length(charla.lin[_i])
	}
	draw_set_alpha(1)
	if (charla.n >= largo() && !preguntando())
	{
		_j = sin(current_time / 160) * 1.5
		if (!teclado_movil()) tecla_intro(cx + 277 - _bd, round(_yb + 191 + _j))
		else { draw_set_colour(_am); draw_triangle(cx + 284 - _bd, _yb + 196 + _j, cx + 294 - _bd, _yb + 196 + _j, cx + 289 - _bd, _yb + 202 + _j, false) }
	}
	if (preguntando())
	{
		for (_i = 0; _i < array_length(charla.ops); _i++)
		{
			var _yo = 156 + (_i - array_length(charla.ops) + 1) * 20 + 26 + _b, _on2 = (charla.op == _i)
			draw_set_colour(_am); px_roundrect(cx + _xo, cy + _yo, cx + _xo + _w2, cy + _yo + 17, 9, 9, false)
			draw_set_colour(_on2 ? _am : _cr); px_roundrect(cx + _xo + 1, cy + _yo + 1, cx + _xo - 1 + _w2, cy + _yo + 16, 8, 8, false)
			draw_set_colour(_ma); draw_set_halign(fa_center); draw_text(cx + _xo + _w2 / 2, cy + _yo + 4 + _dy, charla.ops[_i]); draw_set_halign(fa_left)
			zona("op" + string(_i), _xo, _yo, _w2, 19)
			if (_on2) esquinas(cx + _xo - 1, cy + _yo - 1, _w2 + 2, 19)
		}
	}
}
// ---------- La cinta de encargo completado ----------
if (cinta > 0)
{
	_k = curva((150 - cinta) * 16, [0, 0, 200, 1.05, 320, 1, 2100, 1, 2400, 0])
	draw_sprite_ext(spr_qs_cinta, 0, cx + 192 - 155.4, cy + 72 - 12 * _k, _s, _s * _k, 0, c_white, 1)
	if (_k > 0.9) { draw_set_colour(_ma); draw_set_halign(fa_center); draw_text(cx + 192, cy + 67 + _dy, txt.completado); draw_set_halign(fa_left) }
}
if (!is_undefined(premio)) ventana_premio(cx, cy, _dy)
if (modo == "intro") op_encima(cx, cy, _l, _b)
if (entra > 0 || (espera > 0 && espera < 20))
{
	draw_set_alpha(clamp((entra > 0) ? entra / 30 : 1 - espera / 20, 0, 1)); draw_set_colour(c_black)
	draw_rectangle(cx - _l - 2, cy - _b - 2, cx + 386 + _l, cy + 218 + _b, false); draw_set_alpha(1)
}
draw_set_colour(c_white)

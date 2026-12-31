// ---------- La presentación del Modo Historia ----------
// La de Super Mario Maker 2, plano a plano: animaciones, cámaras, tiempos y música de su guion (quest_DemoOP), en
// datafiles/hist3o.dat (hecho con hist/op3.py). Los textos son nuestros. Todo esto se llama desde obj_historia.

function h3o_ini()
{
	if (variable_global_exists("h3o")) exit
	global.h3o = { ok: false, dat: -1, base: 0, idx: undefined, an: ds_map_create() }
	if (IS_WEB) web_bin_pide("hist3o.dat")
}
function h3o_listo()
{
	h3o_ini()
	var _m = global.h3o
	if (_m.ok) return true
	if (IS_WEB) { if (web_bin_listo("hist3o.dat") == 0) return false }
	_m.dat = buffer_load("hist3o.dat")
	if (_m.dat < 0) return false
	var _n = buffer_peek(_m.dat, 0, buffer_u32), _t = buffer_create(_n + 1, buffer_fixed, 1)
	buffer_copy(_m.dat, 4, _n, _t, 0)
	buffer_poke(_t, _n, buffer_u8, 0)
	buffer_seek(_t, buffer_seek_start, 0)
	_m.idx = json_parse(buffer_read(_t, buffer_string))
	buffer_delete(_t)
	_m.base = 4 + _n
	_m.ok = true
	return true
}
function h3o_anim(_k)
{
	var _m = global.h3o
	if (ds_map_exists(_m.an, _k)) return ds_map_find_value(_m.an, _k)
	var _d = variable_struct_get(_m.idx, _k), _t = buffer_create(_d[1], buffer_fixed, 1)
	buffer_copy(_m.dat, _m.base + _d[0], _d[1], _t, 0)
	var _r = buffer_decompress(_t)
	buffer_delete(_t)
	ds_map_add(_m.an, _k, _r)
	return _r
}
// Coloca un muñeco con una animación de la presentación (ya trae su sitio en el mundo). _mez: fotogramas de mezcla con la anterior
function h3o_pon(_id, _q, _n, _t, _mez)
{
	var _m = global.h3, _k = _q + "." + _n, _d = variable_struct_get(global.h3o.idx, _k), _i = variable_struct_get(_m.idx._i, _q), _c = _i.h * 12, _a
	if (ds_map_exists(_m.act, _id)) _a = ds_map_find_value(_m.act, _id)
	else { _a = { q: _q, n: "", pose: array_create(360, 0), ant: array_create(360, 0), mez: 1, yaw: 0 }; ds_map_add(_m.act, _id, _a) }
	if (_a.n != _n)
	{
		array_copy(_a.ant, 0, _a.pose, 0, 360)
		_a.mez = (_mez > 0 && _a.n != "") ? 0 : 1
		_a.n = _n
	}
	if (_mez > 0) _a.mez = min(1, _a.mez + 1 / _mez)
	else _a.mez = 1
	if (_d[4] == 1) _t = _t mod max(1, _d[3])
	var _b = h3o_anim(_k), _f = clamp(_t / global.h3o.idx._z, 0, _d[2] - 0.001), _e = floor(_f), _w = _f - _e, _o = _e * _c * 4, _o2 = _o + _c * 4, _p = _a.pose, _v
	for (var i = 0; i < _c; i++)
	{
		_v = buffer_peek(_b, _o + i * 4, buffer_f32)
		_v += (buffer_peek(_b, _o2 + i * 4, buffer_f32) - _v) * _w
		if (_a.mez < 1) _v = lerp(_a.ant[i], _v, _a.mez)
		_p[@ i] = _v
	}
	var _ox = 0, _oy = 0
	if (array_length(_d) > 6) { _ox = h3o_curva(_d[6][0], _t / 2); _oy = h3o_curva(_d[6][1], _t / 2) }
	array_push(_m.lista, [_i, _q, _p, 0, 0, 0, 0, 0, h3_ve(_d[5], _t), _ox, _oy, _id])
}
function h3o_curva(_l, _t)
{
	var _n = array_length(_l)
	if (_n == 1) return _l[0]
	var _f = clamp(_t, 0, _n - 1.001), _e = floor(_f)
	return lerp(_l[_e], _l[_e + 1], _f - _e)
}

// cam: [cuándo, cámara]; ev: [cuándo, quién, muñeco, [animaciones seguidas], mezcla]; msg: [cuándo, quién habla, texto]; d: lo que dura (-1: hasta cerrar el texto)
function op_ini()
{
	var _j = "jefa", _t = "toad", _m = "mario"
	op = { f: -1, t: 0, act: {}, orden: [], castillo: true, cam: "C01-01", cam_t: 0, dicho: false, luz: 0, fin: 0, voz: -1 }
	op_voces = [-1, snd_hi_v_1, snd_hi_v_2, snd_hi_v_3, snd_hi_v_4, -1, snd_hi_v_6, snd_hi_v_7, snd_hi_v_8, -1, snd_hi_v_10]   // voces y ruidos oficiales de cada bloque
	op_l = [
		{ d: 550, mus: snd_hi_op_1, cam: [[0, "C01-01"]], ev: [[215, "qc", _t, ["C01-01-Qc"], 0], [220, _m, _m, ["C01-01"], 0], [220, _j, _j, ["C01-01-Bc"], 0], [220, "k3", _t, ["C01-01-Kb3"], 0], [220, "k1", _t, ["C01-01-Kb1"], 0], [220, "k2", _t, ["C01-01-Kb2"], 0], [220, "k5", _t, ["C01-01-Kb5"], 0]] },
		{ d: -1, quita: ["k1", "k2", "k3", "k5"], cam: [[0, "C02-01"]], ev: [[0, _m, _m, ["C02-01", "C02-02"], 0], [0, _j, _j, ["C02-01-Bc", "C02-02-Bc"], 0], [0, "qc", _t, ["C02-01-Qc"], 0]],
			msg: [240, _j, tr("¡Ya casi está, Mario! Solo faltan un par de retoques y el castillo quedará de cuento.", "It's nearly there, Mario! A couple of finishing touches and this castle will be a dream.", "Está quase, Mario! Só faltam uns retoques e o castelo ficará um sonho.", "Ci siamo quasi, Mario! Un paio di ritocchi e il castello sarà da favola.", "马力欧，就快好了！再修饰一下，城堡就完美了。")] },
		{ d: -1, ev: [[0, "qc", _t, ["C02-02-Qc", "C02-03-Qc"], 20], [18, _j, _j, ["C02-03-Bc", "C02-04-Bc"], 20], [62, _m, _m, ["C02-03", "C02-04"], 10]],
			msg: [30, "qc", tr("¡Menuda obra, jefa! Ya verás qué cara pone Peach cuando lo vea.", "What a job, chief! Just wait till Peach sees it.", "Que obra, chefe! Vais ver a cara da Peach quando o vir.", "Che lavoro, capo! Vedrai la faccia di Peach quando lo vedrà.", "主管，真了不起！桃花公主看到一定会很惊喜的。")] },
		{ d: 330, calla: 260, ev: [[0, "qc", _t, ["C02-04-Qc"], 15], [29, _m, _m, ["C02-05"], 15], [70, _j, _j, ["C02-05-Bc"], 15]] },
		{ d: -1, mus: snd_hi_op_2, cam: [[0, "C03-01"], [130, "C03-02"]], ev: [[0, _m, _m, ["C03-01", "C03-02"], 0], [0, _j, _j, ["C03-01-Bc", "C03-02-Bc"], 0], [0, "qc", _t, ["C03-01-Qc", "C03-02-Qc"], 0], [0, "bo", "boton", ["C03-01"], 0], [0, "k3", _t, ["C03-01-Kb3"], 0]],
			msg: [130, _j, tr("Un momento... ¿Qué hace en el suelo el cohete que lo borra todo?", "Hold on... What's the erase-everything rocket doing on the ground?", "Um momento... O que faz no chão o foguetão que apaga tudo?", "Un momento... Che ci fa per terra il razzo che cancella tutto?", "等一下……清除一切的火箭怎么会在地上？")] },
		{ d: -1, ev: [], msg: [0, "qc", tr("No lo sé, pero lo guardo ahora mismo. ¡Como alguien lo pise...!", "No clue, but I'll put it away right now. If someone steps on it...!", "Não sei, mas vou já arrumá-lo. Se alguém o pisa...!", "Non lo so, ma lo metto via subito. Se qualcuno lo pesta...!", "不知道，我马上收好。万一有人踩到的话……！")] },
		{ d: 1360, mus: snd_hi_op_3, quita: ["k3"], cam: [[0, "C04-01"]], ev: [[0, _m, _m, ["C04-01"], 0], [0, _j, _j, ["C04-01-Bc"], 0], [0, "qc", _t, ["C04-01-Qc"], 0], [0, "pe", "perro", ["C04-01"], 0], [0, "bo", "boton", ["C04-01"], 0]] },
		{ d: -2, cam: [[0, "C05-01"]], ev: [[0, _m, _m, ["C05-01"], 0], [0, _j, _j, ["C05-01-Bc"], 0], [0, "qc", _t, ["C05-01-Qc"], 0], [0, "pe", "perro", ["C05-01"], 0], [0, "k3", _t, ["C05-01-Kb3"], 0], [0, "k1", _t, ["C05-01-Kb1"], 0], [0, "bo", "boton", ["C05-01"], 0]],
			msg: [0, _j, tr("¡¡El botón nooo!!", "Not the buttooon!!", "O botão nããão!!", "Il pulsante nooo!!", "别按那个按钮啊——！！")] },
		{ d: 415, cam: [[0, "C06-01"]], ev: [[0, _m, _m, ["C06-01"], 0], [0, _j, _j, ["C06-01-Bc"], 0], [0, "qc", _t, ["C06-01-Qc"], 0], [0, "pe", "perro", ["C06-01", "C06-02"], 0], [0, "k3", _t, ["C06-01-Kb3"], 0], [0, "k1", _t, ["C06-01-Kb1"], 0], [0, "k2", _t, ["C06-01-Kb2"], 0], [0, "k5", _t, ["C06-01-Kb5"], 0]] },
		{ d: 100, ev: [[0, _m, _m, ["C06-02"], 0], [0, _j, _j, ["C06-02-Bc"], 0], [0, "qc", _t, ["C06-02-Qc"], 0], [0, "k3", _t, ["C06-02-Kb3"], 0], [0, "k1", _t, ["C06-02-Kb1"], 0], [0, "k2", _t, ["C06-02-Kb2"], 0]] },
		{ d: 464, borra: true, ev: [[0, _m, _m, ["C06-03"], 5], [0, _j, _j, ["C06-03-Bc"], 5], [0, "qc", _t, ["C06-03-Qc"], 5], [0, "k3", _t, ["C06-03-Kb3"], 5], [0, "k1", _t, ["C06-03-Kb1"], 5], [2, "k2", _t, ["C06-03-Kb2"], 5]] }
	]
	modo = "intro"
	op_sigue()
}
function op_sigue()
{
	op.f++
	op.t = 0
	op.dicho = false
	if (op.f >= array_length(op_l)) { op.fin = 1; exit }
	var _e = op_l[op.f], _v = op_voces[op.f]
	if (_v != -1)
	{
		if (op.voz != -1 && op.f != 10) snd3dw_stop(op.voz)   // el del cohete sigue hasta el final
		snd3dw_play(_v, 5, false)
		op.voz = _v
	}
	if (variable_struct_exists(_e, "mus")) pon_musica(_e.mus)
	if (variable_struct_exists(_e, "quita")) { for (var _i = 0; _i < array_length(_e.quita); _i++) { if (variable_struct_exists(op.act, _e.quita[_i])) variable_struct_remove(op.act, _e.quita[_i]) } }
	if (variable_struct_exists(_e, "borra")) { op.luz = 45; op.castillo = false; h3_foto() }
}
function op_calla()
{
	for (var _i = 0; _i < array_length(op_voces); _i++) { if (op_voces[_i] != -1) snd3dw_stop(op_voces[_i]) }
}
function op_termina()
{
	op_calla()
	charla = undefined
	pon_musica(-1)
	global.hist.visto = 2
	hist_guardar()
	cam = { x: 0, y: 102.2, z: 405.9, p: -0.0646, f: HIST_F }
	entra = 30
	pon_modo("campo")
	if (hist_hechos() == 0) dice("jefa", txt.n_jefa, [hist_frase("hola1"), hist_frase("hola2")], [], undefined)
}
// Un paso. _mx, _my: el ratón en la vista
function op_paso(_mx, _my)
{
	var _i, _q, _clic = mouse_check_button_pressed(mb_left), _ok = _clic || keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)
	hover = ""
	for (_i = 0; _i < array_length(zonas); _i++) { _q = zonas[_i]; if (dentro(_mx, _my, _q[1], _q[2], _q[3], _q[4])) hover = _q[0] }
	if (op.luz > 0) op.luz--
	if (op.fin > 0)
	{
		op.fin++
		if (op.fin > 30) op_termina()
		exit
	}
	if (keyboard_check_pressed(vk_escape) || (_clic && hover == "saltar")) { charla = undefined; op_calla(); snd3dw_play(snd_aceptar, 0, false); op.fin = 1; exit }
	var _e = op_l[op.f]
	if (variable_struct_exists(_e, "cam")) { for (_i = 0; _i < array_length(_e.cam); _i++) { if (_e.cam[_i][0] == op.t) { op.cam = _e.cam[_i][1]; op.cam_t = 0 } } }
	for (_i = 0; _i < array_length(_e.ev); _i++) { _q = _e.ev[_i]; if (_q[0] == op.t) variable_struct_set(op.act, _q[1], { q: _q[2], l: _q[3], m: _q[4], i: 0, t: 0 }) }
	if (variable_struct_exists(_e, "calla")) { if (op.t == _e.calla) pon_musica(-1) }
	if (variable_struct_exists(_e, "msg"))
	{
		if (!op.dicho && op.t >= _e.msg[0]) { op.dicho = true; dice(_e.msg[1], (_e.msg[1] == "jefa") ? txt.n_jefa : txt.n_toad, [_e.msg[2]], [], undefined) }
		else if (!is_undefined(charla)) { charla.e++; charla.n += 1.1; if (_ok) sigue() }
	}
	// Las animaciones, una detrás de otra
	var _n = variable_struct_get_names(op.act), _d
	for (_i = 0; _i < array_length(_n); _i++)
	{
		_q = variable_struct_get(op.act, _n[_i])
		_d = variable_struct_get(global.h3o.idx, _q.q + "." + _q.l[_q.i])
		_q.t++
		if (_q.t > _d[3] && _q.i < array_length(_q.l) - 1) { _q.i++; _q.t = 0; _q.m = 0 }
	}
	op.t++
	op.cam_t++
	if (_e.d >= 0) { if (op.t > _e.d) op_sigue() }
	else if (op.dicho && is_undefined(charla) && (_e.d == -1 || op.t > 195)) op_sigue()
}
// Pone a todos en su sitio y la cámara, antes de dibujar la escena
function op_pon()
{
	var _n = variable_struct_get_names(op.act), _q, _c = variable_struct_get(global.h3o.idx._c, op.cam)
	for (var _i = 0; _i < array_length(_n); _i++)
	{
		_q = variable_struct_get(op.act, _n[_i])
		h3o_pon("op_" + _n[_i], _q.q, _q.l[_q.i], _q.t, _q.m)
	}
	cam = { x: _c.x, y: _c.y, z: _c.z, p: h3o_curva(_c.p, op.cam_t), f: 108 / tan(h3o_curva(_c.f, op.cam_t) / 2), w: h3o_curva(_c.w, op.cam_t) }
}
// Dónde cae en pantalla un punto de la escena: [x, y, tamaño de una unidad]
function op_sitio(_x, _y, _z)
{
	var _q = h3_sitio(cam, _x, _y, _z)
	return [_q[0] + (variable_struct_exists(cam, "w") ? tan(cam.w) * cam.f : 0), _q[1], cam.f / _q[2]];
}
// El cohete que lo borra todo, la cuenta atrás, el fundido del final y el botón de saltar
function op_encima(_cx, _cy, _l, _b)
{
	if (op.luz > 0)
	{
		// Como en el editor de Super Mario Maker 2 (Edit_ResetRocket): sube en 45 fotogramas y por debajo ya no queda nada
		var _m = global.h3, _y = 223.2 + 2 * _b - (45 - op.luz) * (273 + 2 * _b) / 45, _fx = ceil(global.vdx), _fy = ceil(global.vdy)
		if (_m.foto != -1)
		{
			if (surface_exists(_m.foto)) { if (_y + _fy - _b > 0) draw_surface_part_ext(_m.foto, 0, 0, surface_get_width(_m.foto), min(surface_get_height(_m.foto), floor((_y + _fy - _b) * _m.fotoe)), _cx - _fx, _cy - _fy, 1 / _m.fotoe, 1 / _m.fotoe, c_white, 1) }
		}
		draw_sprite_ext(spr_qs_fuego, 0, _cx + 192, _cy - _b + _y + 11, 0.5, 0.5 * (1 + 0.17 * sin(op.luz * 0.8)), 0, c_white, 1)
		draw_sprite_ext(spr_qs_cohete, 0, _cx + 192, _cy - _b + _y, 0.5, 0.5, 0, c_white, 1)
	}
	// Lo que sale en el aire, en su sitio de la escena: las estrellas al pisar el botón, la cuenta atrás encima de Mario y el cohetito
	if (op.f == 6 && op.t >= 1217 && op.t < 1257)   // Que_ResetOn01
	{
		var _te = op.t - 1217, _u = 1 - sqr(1 - _te / 40)
		for (var _i = 0; _i < 12; _i++)
		{
			var _an = _i * 30 + 11, _r = _u * (40 + 14 * (_i mod 3)), _q = op_sitio(dcos(_an) * _r, 18 + abs(dsin(_an)) * _r * 0.9 + 6 * _u, 9.3)
			var _s = (10 + (_i mod 4) * 8) * _q[2] / 64 * min(1, (40 - _te) / 14)
			draw_sprite_ext(spr_qs_estrella, 0, _cx + _q[0], _cy + _q[1], _s, _s, _te * 6 + _i * 40, (_i mod 2 == 0) ? make_colour_rgb(255, 150, 20) : make_colour_rgb(255, 226, 60), 1)
		}
	}
	var _ct = (op.f == 8) ? op.t - 130 : ((op.f == 9) ? op.t + 285 : -1)
	if (_ct >= 0 && _ct < 300)   // Que_ResetCount01: del 5 al 1, un segundo cada número, con su anillo
	{
		var _v = _ct / 285, _q = op_sitio(lerp(-0.3, -5, _v), 96, lerp(-59.8, -44.2, _v)), _s = _q[2] / 3, _tn = _ct mod 60
		if (_ct < 8) _s *= curva(_ct, [0, 0, 5, 1.12, 8, 1])
		if (_ct > 294) _s *= (300 - _ct) / 6
		draw_sprite_ext(spr_qs_reloj, _tn div 3, _cx + _q[0], _cy + _q[1], _s, _s, 0, c_white, 1)
		draw_sprite_ext(spr_qs_reloj_n, _ct div 60, _cx + _q[0], _cy + _q[1] - curva(_tn, [0, 0, 6, 3, 12, 0, 18, 1, 24, 0, 60, 0]) * _q[2], _s, _s, 0, c_white, 1)
	}
	if (op.f == 9 && op.t >= 20)   // Que_Roket02: sale disparado del botón y después cae
	{
		var _te = op.t - 20, _q, _s, _g = 0
		if (_te < 20) _q = op_sitio(0, lerp(-16, 240, _te / 20), 9.3)
		else { _q = op_sitio(lerp(70, 100, clamp((_te - 40) / 30, 0, 1)), curva(_te, [20, 240, 40, 240, 70, -40, 999, -40]), 60 + lerp(0, 30, clamp((_te - 40) / 30, 0, 1))); _g = 180 }
		_s = 25.5 * _q[2] / 49
		if (_te < 20 || (_te > 40 && _te < 70))
		{
			draw_sprite_ext(spr_qs_fuego, 0, _cx + _q[0] + lengthdir_x(22 * _s, _g - 90), _cy + _q[1] + lengthdir_y(22 * _s, _g - 90), _s, _s * (1 + 0.17 * sin(_te * 0.8)), _g, c_white, 1)
			draw_sprite_ext(spr_qs_cohete, 0, _cx + _q[0], _cy + _q[1], _s, _s, _g, c_white, 1)
		}
	}
	if (op.fin > 0) { draw_set_colour(c_black); draw_set_alpha(clamp(op.fin / 28, 0, 1)); draw_rectangle(_cx - _l - 2, _cy - _b - 2, _cx + 386 + _l, _cy + 218 + _b, false) }
	draw_set_alpha(1)
	if (op.fin > 0) exit
	var _t = tr("Saltar", "Skip", "Saltar", "Salta", "跳过"), _w = string_width(_t) + 16
	draw_set_alpha(0.55); draw_set_colour(make_colour_rgb(20, 24, 20)); px_roundrect(_cx + 378 + _l - _w, _cy - _b + 6, _cx + 378 + _l, _cy - _b + 22, 8, 8, false); draw_set_alpha(1)
	draw_set_colour(c_white); draw_set_halign(fa_center); draw_text(_cx + 378 + _l - _w / 2, _cy - _b + 9 + texto_dy(), _t); draw_set_halign(fa_left)
	zona("saltar", 378 + _l - _w, 5 - _b, _w, 18)
	if (hover == "saltar") esquinas(_cx + 378 + _l - _w, _cy - _b + 5, _w, 17)
}

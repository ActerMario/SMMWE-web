/// @description Modo Historia: la obra del castillo de Super Mario Maker 2 (datos en scr_historia, dibujo en scr_hist3d)
hist_pak()   // los 120 encargos
zonas = []
hover = ""
hover_antes = ""
anim_hover = 0
bloqueado_antes = false
global.hist_activo = 0
global.hist_abrir = 0
modo = "campo"        // campo, tareas (la lista), encargo (uno abierto), obra (elegir qué se construye)
modo_t = 0
pagina = 0
fila = 0
sel = -1
obra_sel = -1
espera = 0
musica = -1
entra = 30            // fundido al entrar
nuevas = array_create(HIST_P, 0)   // partes recién terminadas: cuánto llevan apareciendo
feliz = 0
cinta = 0             // la cinta de «todos los encargos completados»
premio = undefined    // la ventana con lo que se ha ganado, al volver de un encargo
if (current_time - global.hist_t > 15000) global.hist_user = ""   // se mira otra vez la partida de la cuenta
m_ver = global.hist.m
// Mario, en el mundo: x a los lados, z hacia la cámara, y hacia arriba
px = 0
pz = 0
py = 0
vx = 0
vz = 0
vy = 0
pyaw = 0
panda = 0
paire = 0
pcae = 0
// La palanca de las pantallas táctiles: qué dedo la lleva (-1: ninguno) y hacia dónde está inclinada
pal = -1
palx = 0
paly = 0
pal_a = 0             // el botón está pulsado
pal_b = -1            // y con qué dedo
movil = false
cerca = -1            // con quién se puede hablar
// La cámara: la del final de la presentación oficial (30 grados, a 102 de altura y 406 de distancia)
#macro HIST_F 403.06
cam = { x: 0, y: 102.2, z: 405.9, p: -0.0646, f: HIST_F }
h3_ini()
h3e_ini()
// Quién hay y dónde (sitios del mapa oficial). r: a qué distancia se le puede hablar
gente = [
	{ id: "jefa", q: "jefa", x: -76, y: 0, z: -110, g: 20, r: 42, alto: 40 },
	{ id: "tareas", q: "toad", x: 76, y: 0, z: -110, g: -20, r: 42, alto: 38 },
	{ id: "t1", q: "toad", x: -311, y: 0, z: -70, g: 0, r: 34, alto: 38 },
	{ id: "t2", q: "toad", x: -368, y: 0, z: -70, g: 45, r: 34, alto: 38 },
	{ id: "t3", q: "toad", x: -254, y: 0, z: -70, g: -45, r: 34, alto: 38 },
	{ id: "duerme", q: "toad", x: 664, y: 3, z: -104, g: 25, r: 40, alto: 30 },
	{ id: "perro", q: "perro", x: -568, y: 3, z: -104, g: 50, r: 46, alto: 46 }
]
// Los tres obreros, según lo que hay construido. Si están esperando, en los sitios de KinopioBuilder1, 2 y 3 del mapa de SMM2.
// Si están de obra (el último número, 1), pegados a un bloque de la parte que construyen y mirándolo, que es donde pega el martillo
gente_coloca = function()
{
	var _p = global.hist.p, _a, _b, _c
	if (_p[0] == 0) { _a = [-311, 0, -70, 0, 0]; _b = [-368, 0, -70, 45, 0]; _c = [-254, 0, -70, -45, 0] }
	else
	{
		if (_p[8] == 1) _a = [5, 332.5, -442, -165, 1]
		else if (_p[5] == 1) _a = [-14, 254.4, -439.4, -120, 1]
		else if (_p[4] == 1) _a = [-78.6, 128, -382, 90, 1]
		else if (_p[11] == 1) _a = [-1.4, 75.7, -151, 150, 1]
		else if (_p[1] == 1) _a = [-17.9, 5, -163, -105, 1]
		else if (_p[0] == 1) _a = [-25, 2.7, -347.7, 150, 1]
		else if (_p[5] == 2) _a = [16, 240, -424, 0, 0]
		else if (_p[4] == 2) _a = [-50, 128, -352, -30, 0]
		else if (_p[1] == 2) _a = [-15, 128, -234, 0, 0]
		else _a = [0, 5, -184, 0, 0]
		if (_p[9] == 1) _b = [-327.2, 225.2, -340, -120, 1]
		else if (_p[6] == 1) _b = [-322.4, 128, -310, -105, 1]
		else if (_p[2] == 1) _b = [-363.3, 7.3, -230, -90, 1]
		else if (_p[0] == 1) _b = [-336.2, 2.9, -336, -90, 1]
		else if (_p[6] == 2) _b = [-332, 128, -310, 30, 0]
		else if (_p[2] == 2 && _p[4] == 2) _b = [-136, 128, -352, 45, 0]
		else _b = [-368, 0, -70, 0, 0]
		if (_p[10] == 1) _c = [398, 223.6, -313, -120, 1]
		else if (_p[7] == 1) _c = [424.4, 128, -328, -90, 1]
		else if (_p[3] == 1) _c = [335.8, 7.3, -254, -90, 1]
		else if (_p[0] == 1) _c = [359.7, 2.4, -321.7, -105, 1]
		else if (_p[7] == 2) _c = [332, 128, -310, -30, 0]
		else if (_p[3] == 2 && _p[4] == 2) _c = [136, 128, -352, -45, 0]
		else _c = [368, 0, -70, 0, 0]
	}
	for (var _i = 0; _i < array_length(gente); _i++)
	{
		var _g = gente[_i], _s = (_g.id == "t1") ? _a : ((_g.id == "t2") ? _b : ((_g.id == "t3") ? _c : undefined))
		if (is_undefined(_s)) continue
		_g.x = _s[0]; _g.y = _s[1]; _g.z = _s[2]; _g.g = _s[3]; _g.obra = _s[4]
		_g.r = (_s[1] > 20) ? 0 : 34   // subidos al castillo no se les alcanza
	}
}
gente_coloca()
txt = {
	tareas: tr("Encargos", "Jobs", "Encomendas", "Incarichi", "委托"),
	recogidas: tr("Recogidas", "Collected", "Recolhidas", "Raccolte", "收集"),
	hablar: tr("Hablar", "Talk", "Falar", "Parla", "对话"),
	aceptar: tr("¡Vamos allá!", "Let's go!", "Vamos lá!", "Andiamo!", "出发！"),
	otra: tr("Repetir", "Replay", "Repetir", "Rigioca", "再玩一次"),
	premio: tr("Recompensa", "Reward", "Recompensa", "Ricompensa", "报酬"),
	mision: tr("Llega a la meta", "Reach the goal", "Chega à meta", "Raggiungi il traguardo", "到达终点"),
	dif: tr("Dificultad", "Difficulty", "Dificuldade", "Difficoltà", "难度"),
	completado: tr("¡Todos los encargos completados!", "Every job complete!", "Todas as encomendas completas!", "Tutti gli incarichi completati!", "所有委托都完成了！"),
	enobras: tr("¡Obra terminada!", "Construction complete!", "Obra terminada!", "Lavori finiti!", "竣工！"),
	elige: tr("¿Qué construimos?", "What shall we build?", "O que construímos?", "Cosa costruiamo?", "要建什么？"),
	si: tr("Sí", "Yes", "Sim", "Sì", "是"),
	no: tr("No", "No", "Não", "No", "否"),
	seguir: tr("Ver encargos", "See jobs", "Ver encomendas", "Vedi incarichi", "查看委托"),
	nada: tr("Ahora no", "Not now", "Agora não", "Non ora", "以后再说"),
	n_jefa: tr("Toadette", "Toadette", "Toadette", "Toadette", "奇诺比珂"),
	n_tareas: tr("Toad", "Toad", "Toad", "Toad", "奇诺比奥"),
	n_toad: tr("Toad", "Toad", "Toad", "Toad", "奇诺比奥"),
	n_perro: tr("Perrazo", "Undodog", "Undodog", "Cancane", "撤销狗")
}
// ---------- Conversaciones ----------
charla = undefined    // { id, nombre, t: [textos], i, lin: [líneas], n: letras a la vista, ops: [respuestas], op, fin: función(respuesta) }
hist_lineas = function(_t, _w)
{
	draw_set_font(global.font_google)
	var _r = [], _p = string_split(_t, " "), _l = "", _i, _u
	if (array_length(_p) < 3 && string_length(_t) > 18)   // chino: sin espacios
	{
		for (_i = 1; _i <= string_length(_t); _i++) { _u = string_char_at(_t, _i); if (string_width(_l + _u) > _w) { array_push(_r, _l); _l = _u } else _l += _u }
		array_push(_r, _l)
		return _r;
	}
	for (_i = 0; _i < array_length(_p); _i++)
	{
		_u = (_l == "") ? _p[_i] : _l + " " + _p[_i]
		if (string_width(_u) > _w && _l != "") { array_push(_r, _l); _l = _p[_i] }
		else _l = _u
	}
	array_push(_r, _l)
	return _r;
}
// Medidas, colores y animación de Qst_RewardWindow_00: entra creciendo de 0,7 a 1,01 y se va encogiendo y bajando
ventana_premio = function(_cx, _cy, _dy)
{
	if (premio.t < 0) exit   // (SMM2 espera 45 fotogramas)
	var _r = premio, _x = _cx + 192, _y = _cy + 108, _dos = (_r.premio > 0), _e, _a = 1, _k, _o = _dos ? 146 : 46, _al = _dos ? 60.6 : 39, _n, _ty, _w, _p
	_e = (_r.t < 10) ? lerp(0.7, 1.01, sin(_r.t / 10 * pi / 2)) : max(1, 1.01 - (_r.t - 10) * 0.002)
	_a = min(1, _r.t / 10)
	if (_r.sal >= 0) { _e = 1 - _r.sal / 60; _a = 1 - _r.sal / 6; _y += _r.sal * 2.5 }
	_k = _r.t mod 35
	_p = (_k < 19) ? 1 : ((_k < 25) ? 1 + 0.2 * sin((_k - 19) / 6 * pi / 2) : max(1, 1.2 - (_k - 25) / 6 * 0.2))   // la moneda y el número, que laten
	draw_set_alpha(_a * 0.25); draw_set_colour(c_black); px_roundrect(_x - 98 * _e, _y - (_al + 1) * _e, _x + 98 * _e, _y + (_al + 3) * _e, 7, 7, false)
	draw_set_alpha(_a); draw_set_colour(make_colour_rgb(255, 204, 0)); px_roundrect(_x - 96 * _e, _y - _al * _e, _x + 96 * _e, _y + _al * _e, 6, 6, false)
	for (_n = 0; _n < (_dos ? 2 : 1); _n++)
	{
		// 0: las monedas recogidas en el nivel; 1: el premio, la primera vez
		_ty = _y - ((_n == 0) ? (_o - 39) : (_o - 156)) * 0.3 * _e
		draw_set_colour((_n == 0) ? make_colour_rgb(193, 165, 0) : make_colour_rgb(247, 109, 50))
		px_roundrect(_x - 76.8 * _e, _ty - 14.1 * _e, _x - 23.4 * _e, _ty - 1 * _e, 3, 3, false)
		draw_set_colour(make_colour_rgb(255, 253, 238)); _w = (_n == 0) ? 17.4 : 39
		px_roundrect(_x - 76.8 * _e, _ty - 3.3 * _e, _x + 76.8 * _e, _ty + (_w - 3.3) * _e, 3, 3, false)
		draw_rectangle(_x - 76.8 * _e, _ty - 3.3 * _e, _x - 72 * _e, _ty + 1 * _e, false)
		draw_set_halign(fa_center)
		draw_set_colour(c_white); draw_text_transformed(_x - 50.1 * _e, _ty - 12.6 * _e + _dy, (_n == 0) ? txt.recogidas : txt.premio, _e * 0.8, _e * 0.8, 0)
		var _my = _ty + (_w / 2 - 3.3) * _e, _tx = string((_n == 0) ? _r.monedas : _r.premio), _an = string_width(_tx) + 15, _es = _e * _p
		draw_sprite_ext(spr_qs_moneda, 0, _x - (_an / 2) * _es, _my - 6 * _es, 0.5 * _es, 0.5 * _es, 0, c_white, _a)
		draw_set_colour(make_colour_rgb(92, 32, 32)); draw_set_halign(fa_left); draw_text_transformed(_x + (15 - _an / 2) * _es, _my - 6 * _es + _dy, _tx, _es, _es, 0)
	}
	if (!teclado_movil() && _r.t > 15 && _r.sal < 0) tecla_intro(_x + 77, _y + _al - 15)   // la que hay que pulsar
	draw_set_alpha(1); draw_set_colour(c_white)
}
dice = function(_id, _n, _t, _ops, _fin)
{
	charla = { id: _id, nombre: _n, t: _t, i: 0, lin: hist_lineas(_t[0], 186), n: 0, ops: _ops, op: 0, fin: _fin, e: 0 }
	snd3dw_play(snd_aceptar, 0, false)
}
largo = function() { var _s = 0; for (var _i = 0; _i < array_length(charla.lin); _i++) _s += string_length(charla.lin[_i]); return _s; }
preguntando = function() { return (charla.i == array_length(charla.t) - 1 && array_length(charla.ops) > 0 && charla.n >= largo()); }
sigue = function()
{
	var _l = largo()
	if (charla.n < _l) { charla.n = _l; exit }
	if (charla.i < array_length(charla.t) - 1)
	{
		charla.i++
		charla.n = 0
		charla.lin = hist_lineas(charla.t[charla.i], 186)
		snd3dw_play(snd_panel_right_move, 0, false)
		exit
	}
	var _f = charla.fin, _o = (array_length(charla.ops) > 0) ? charla.op : -1
	charla = undefined
	snd3dw_play(snd_aceptar, 0, false)
	if (!is_undefined(_f)) _f(_o)
}
pon_modo = function(_m) { modo = _m; modo_t = 0; hover = "" }
abre_tareas = function()
{
	pon_modo("tareas")
	var _i = 0
	while (_i < HIST_N - 1 && (global.hist.h[_i] == 1 || !hist_abierto(_i))) _i++
	pagina = _i div 6
	fila = _i mod 6
}
habla_con = function(_i)
{
	var _g = gente[_i], _d = global.hist, _k
	switch (_g.id)
	{
		case "tareas":
			dice(_g.id, txt.n_tareas, [tr("¡Hola, Mario! Tengo encargos esperándote. Cada uno que termines trae monedas para la obra.", "Hi, Mario! I have jobs waiting for you. Every one you finish brings coins for the castle.", "Olá, Mario! Tenho encomendas à tua espera. Cada uma traz moedas para a obra.", "Ciao, Mario! Ho degli incarichi per te. Ognuno porta monete per il castello.", "你好，马力欧！有委托在等你。每完成一个都能带回建城堡的金币。")], [txt.seguir, txt.nada], function(_o) { if (_o == 0) abre_tareas() })
			break
		case "jefa":
			if (hist_obras(2) == HIST_P) dice(_g.id, txt.n_jefa, [hist_frase("fin")], [], undefined)
			else if (array_length(hist_se_puede()) == 0) dice(_g.id, txt.n_jefa, [tr("El equipo está trabajando. Completa un encargo y, cuando vuelvas, estará terminado.", "The crew is at work. Finish a job and it'll be done when you get back.", "A equipa está a trabalhar. Completa uma encomenda e, quando voltares, estará pronto.", "La squadra è al lavoro. Completa un incarico e al tuo ritorno sarà pronto.", "大家正在施工。完成一个委托，回来时就建好了。")], [], undefined)
			else dice(_g.id, txt.n_jefa, [txt.elige], [tr("Construir", "Build", "Construir", "Costruisci", "建造"), txt.nada], function(_o) { if (_o == 0) abre_obra() })
			break
		case "perro":
			dice(_g.id, txt.n_perro, [tr("¡Guau! Yo... solo quería deshacer una cosita. El botón grande estaba ahí mismo...", "Woof! I... just wanted to undo one tiny thing. The big button was right there...", "Ão! Eu... só queria desfazer uma coisinha. O botão grande estava mesmo ali...", "Bau! Io... volevo solo annullare una cosina. Il pulsantone era proprio lì...", "汪！我……只是想撤销一点点东西。那个大按钮就在那里……")], [tr("Ver la introducción", "Watch the intro", "Ver a introdução", "Guarda l'introduzione", "观看开场动画"), txt.nada], function(_o) { if (_o == 0) { op_ini(); entra = 30 } })
			break
		case "duerme":
			dice(_g.id, txt.n_toad, ["Zzz... " + tr("cinco minutitos más... Zzz...", "five more minutes... Zzz...", "mais cinco minutinhos... Zzz...", "altri cinque minuti... Zzz...", "再睡五分钟……Zzz……")], [], undefined)
			break
		default:
			_k = hist_obras(2)
			if (_k == HIST_P) dice(_g.id, txt.n_toad, [tr("¡Mira qué castillo! Lo hemos levantado entre todos.", "Look at that castle! We all built it together.", "Olha que castelo! Construímo-lo todos juntos.", "Guarda che castello! L'abbiamo costruito tutti insieme.", "看这座城堡！是大家一起建起来的。")], [], undefined)
			else if (_g.id == "t1") dice(_g.id, txt.n_toad, [tr("Con el casco puesto me siento valiente. Casi.", "I feel brave with my helmet on. Almost.", "Com o capacete sinto-me valente. Quase.", "Col casco mi sento coraggioso. Quasi.", "戴上安全帽我就觉得自己很勇敢。差不多吧。")], [], undefined)
			else if (_g.id == "t2") dice(_g.id, txt.n_toad, [tr("Las monedas que recoges en los encargos también cuentan. ¡No dejes ninguna!", "The coins you grab during jobs count too. Don't leave any behind!", "As moedas que apanhas nas encomendas também contam. Não deixes nenhuma!", "Anche le monete raccolte durante gli incarichi contano. Non lasciarne nessuna!", "委托途中捡到的金币也算数。一个都别落下！")], [], undefined)
			else dice(_g.id, txt.n_toad, [tr("Cuanto más castillo haya en pie, más encargos nos llegarán.", "The more of the castle we rebuild, the more jobs will come in.", "Quanto mais castelo houver de pé, mais encomendas chegarão.", "Più castello rimettiamo in piedi, più incarichi arriveranno.", "城堡建得越多，委托也会越多。")], [], undefined)
	}
}
// ---------- Construir ----------
abre_obra = function() { pon_modo("obra"); obra_sel = hist_se_puede()[0] }
paga = function(_i)
{
	var _d = global.hist
	if (_d.p[_i] != 0) exit
	if (_d.m < global.hist_coste[_i])
	{
		dice("jefa", txt.n_jefa, [tr("Para eso no nos llega. Completa algún encargo más y vuelve.", "We can't afford that yet. Finish a few more jobs and come back.", "Para isso não chega. Completa mais encomendas e volta.", "Per quello non bastano. Completa altri incarichi e torna.", "金币还不够。再完成几个委托吧。")], [], undefined)
		exit
	}
	_d.m -= global.hist_coste[_i]
	_d.p[_i] = 1
	hist_guardar()
	pon_modo("campo")
	feliz = 90
	snd3dw_play(snd_hi_fanfare_a_01, 0, false)
	dice("jefa", txt.n_jefa, [tr("¡Manos a la obra! Estará listo cuando completes un encargo.", "Let's get to work! It'll be ready once you finish a job.", "Mãos à obra! Ficará pronto quando completares uma encomenda.", "Al lavoro! Sarà pronto quando completerai un incarico.", "开工！你完成一个委托后就会建好。")], [], undefined)
}
// Con las teclas, pasa a la parte más cercana en esa dirección
obra_mueve = function(_h, _v)
{
	var _l = hist_se_puede(), _a = hist_globo(obra_sel), _m = 1000000, _b, _q, _p
	for (var _i = 0; _i < array_length(_l); _i++)
	{
		if (_l[_i] == obra_sel) continue
		_b = hist_globo(_l[_i])
		_q = (_b[0] - _a[0]) * _h + (_b[1] - _a[1]) * _v
		if (_q < 5) continue
		_p = _q + abs((_b[0] - _a[0]) * _v) * 2 + abs((_b[1] - _a[1]) * _h) * 2
		if (_p < _m) { _m = _p; var _s = _l[_i] }
	}
	if (_m < 1000000) { obra_sel = _s; snd3dw_play(snd_panel_right_move, 0, false) }
}
// ---------- Varios ----------
// La tecla Intro dibujada
tecla_intro = function(_x, _y)
{
	draw_set_colour(make_colour_rgb(176, 160, 130)); px_roundrect(_x, _y + 1, _x + 15, _y + 12, 4, 4, false)
	draw_set_colour(make_colour_rgb(255, 253, 237)); px_roundrect(_x, _y, _x + 15, _y + 10, 4, 4, false)
	draw_set_colour(make_colour_rgb(93, 34, 34))
	px_caja(_x + 11, _y + 2, 1, 4); px_caja(_x + 4, _y + 5, 8, 1)
	px_caja(_x + 5, _y + 4, 1, 3); px_caja(_x + 6, _y + 3, 1, 5)
}
dentro = function(_mx, _my, _x, _y, _w, _h) { return (_mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h); }
zona = function(_n, _x, _y, _w, _h) { array_push(zonas, [_n, _x, _y, _w, _h]) }
esquinas = function(_x, _y, _w, _h)
{
	anim_hover += 0.3
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y, 1, 1, 0, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y, 1, 1, 270, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y + _h, 1, 1, 90, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}
pon_musica = function(_m)
{
	if (_m == musica) exit
	if (musica != -1) snd3dw_stop(musica)
	musica = _m
	if (musica != -1) snd3dw_play(musica, 99, true)
}
juega = function() { if (sel < 0) exit; snd3dw_play(snd_letsgo, 0, false); espera = 40 }
// Se vuelve de un encargo, o es la primera vez
var _r = global.hist_res
global.hist_res = undefined
if (is_struct(_r))
{
	px = 60
	pz = -70
	pyaw = 160
	m_ver = global.hist.m - _r.monedas - _r.premio
	feliz = 90
	premio = { t: -45, sal: -1, premio: _r.premio, monedas: _r.monedas, obras: _r.obras, todos: (_r.premio > 0 && hist_hechos() == HIST_N) }
	snd3dw_play(snd_hi_jingle_03, 0, false)
}
// Al cerrar la ventana: aparece lo construido y lo cuenta quien lleva los encargos
tras_premio = function(_r)
{
	if (_r.todos) cinta = 150
	if (array_length(_r.obras) == 0) exit
	for (var _i = 0; _i < array_length(_r.obras); _i++) nuevas[_r.obras[_i]] = -20 - 40 * _i
	var _t = [tr("Y mira el castillo: ¡la obra está terminada!", "Look at the castle: construction is complete!", "E olha o castelo: a obra está terminada!", "E guarda il castello: i lavori sono finiti!", "再看看城堡：工程完工了！")]
	dice("tareas", txt.n_tareas, _t, [], function(_o) { if (hist_obras(2) == HIST_P && global.hist.fin == 0) { global.hist.fin = 1; hist_guardar(); feliz = 900; dice("jefa", txt.n_jefa, [hist_frase("fin")], [], undefined) } })
}
if (is_undefined(premio) && global.hist.visto < 2) op_ini()   // la presentación (scr_hist_op)

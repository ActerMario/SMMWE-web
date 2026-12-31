/// @description Supermundos, copiados de SMM2 (scr_supermundo tiene los datos y el dibujo del mapa)
// modo: "lista" (planetas de Niveles Mundiales), "robot" (Mundobot), "editor", "titulo", "mapa", "casa" (minijuegos) y "fin"
modo = "lista"
zonas = []          // lo que se puede tocar en este paso (se rellena al dibujar): [nombre, x, y, ancho, alto]
hover = ""
hover_antes = ""
anim_hover = 0
bloqueado_antes = false
t0 = current_time
col_osc = make_colour_rgb(89, 15, 16)
col_ama = make_colour_rgb(255, 203, 0)
req_lista = -1
req_mundo = -1
req_nivel = -1
req_pub = -1
req_mios = -1
req_borra = -1
cargando = false
mensaje = ""
txt = {
	super: tr("Supermundos", "Super Worlds", "Supermundos", "Super mondi", "超级世界"),
	jugar: tr("Jugar", "Play", "Jogar", "Gioca", "游玩"),
	entrar: tr("Entrar", "Enter", "Entrar", "Entra", "进入"),
	salir: tr("Salir", "Quit", "Sair", "Esci", "退出"),
	socorro: tr("¡Socorro!", "Help!", "Socorro!", "Aiuto!", "救命！"),
	mundo: tr("Mundo", "World", "Mundo", "Mondo", "世界"),
	mundos: tr("Mundos", "Worlds", "Mundos", "Mondi", "世界"),
	niveles: tr("Niveles", "Courses", "Níveis", "Livelli", "关卡"),
	nueva: tr("Nueva partida", "New Game", "Novo jogo", "Nuova partita", "新游戏"),
	continuar: tr("Continuar", "Continue", "Continuar", "Continua", "继续"),
	entorno: tr("Entorno", "Theme", "Cenário", "Ambientazione", "场景"),
	vidas: tr("Vidas", "Lives", "Vidas", "Vite", "生命数"),
	aceptar: tr("Aceptar", "OK", "Aceitar", "OK", "确定"),
	guardar: tr("Guardar", "Save", "Salvar", "Salva", "保存"),
	cargar: tr("Cargar", "Load", "Carregar", "Carica", "读取"),
	publicar: tr("Publicar", "Upload", "Publicar", "Pubblica", "上传"),
	borrar: tr("Borrar", "Delete", "Apagar", "Elimina", "删除"),
	cambiar: tr("Cambiar", "Change", "Mudar", "Cambia", "更换"),
	colocar: tr("Elegir nivel", "Pick course", "Escolher nível", "Scegli livello", "选择关卡"),
	quitar: tr("Quitar nivel", "Remove course", "Tirar nível", "Togli livello", "移除关卡"),
	elige: tr("Elige el nivel que quieres colocar.", "Select a course to place.", "Escolhe o nível que queres colocar.", "Scegli il livello da inserire.", "选择要放置的关卡。"),
	sin_niveles: tr("Ningún nivel disponible. Publica primero alguno.", "No courses available. Upload one first.", "Nenhum nível disponível. Publica um primeiro.", "Nessun livello disponibile. Pubblicane uno.", "没有可用的关卡。请先上传。"),
	tus_mundos: tr("Tus mundos", "My Super Worlds", "Os teus mundos", "I tuoi mondi", "我的世界"),
	elige_mundo: tr("Elige un mundo.", "Select a Super World", "Escolhe um mundo.", "Scegli un mondo.", "选择世界"),
	vacia: tr("Esta ranura está vacía.", "This slot is empty.", "Este espaço está vazio.", "Questo spazio è vuoto.", "此存档为空。"),
	sin_pub: tr("No se ha publicado ningún mundo.", "No uploaded Super World.", "Nenhum mundo publicado.", "Nessun mondo pubblicato.", "没有上传的世界。"),
	con_pub: tr("Ya tienes un mundo publicado.", "Super World uploaded.", "Já tens um mundo publicado.", "Mondo pubblicato.", "已上传世界。"),
	publicados: tr("Mundos publicados", "Worlds uploaded", "Mundos publicados", "Mondi pubblicati", "已上传的世界"),
	guardando: tr("Guardando...", "Saving...", "A guardar...", "Salvataggio...", "正在保存…"),
	ranura: tr("Elige una ranura.", "Select a slot.", "Escolhe um espaço.", "Scegli uno spazio.", "选择存档位"),
	gc: tr("Guardar/Cargar", "Save/Load", "Guardar/Carregar", "Salva/Carica", "保存/读取"),
	g_nuevo: tr("Guardar nuevo mundo", "Save New World", "Guardar novo mundo", "Salva nuovo mondo", "保存为新世界"),
	g_cambios: tr("Guardar cambios", "Save Changes", "Guardar alterações", "Salva modifiche", "保存更改"),
	restablece: tr("Restableciendo mundo en...", "Resetting world in...", "A repor o mundo em...", "Ripristino del mondo in...", "正在重置世界…"),
	borrando: tr("Borrando mundo en...", "Deleting world in...", "A apagar o mundo em...", "Eliminazione del mondo in...", "正在删除世界…"),
	piezas: [tr("Nivel", "Course", "Nível", "Livello", "关卡"), tr("Casa de Toad", "Toad House", "Casa do Toad", "Casa di Toad", "蘑菇小屋"), tr("Tubería", "Warp Pipe", "Cano", "Tubo", "水管"), tr("Terreno", "Land", "Terreno", "Terreno", "陆地"), tr("Final de camino", "Dead end", "Fim de caminho", "Fine del sentiero", "尽头"), tr("Camino recto", "Straight path", "Caminho reto", "Sentiero dritto", "直路"), tr("Esquina", "Corner", "Esquina", "Angolo", "转角"), tr("Cruce", "Junction", "Cruzamento", "Incrocio", "岔路"), tr("Curva", "Curve", "Curva", "Curva", "弯道"), tr("Puente", "Bridge", "Ponte", "Ponte", "桥"), tr("Colina", "Hill", "Colina", "Collina", "山丘")],
	guardado: tr("Se han guardado los datos.", "Saved.", "Dados guardados.", "Dati salvati.", "已保存。"),
	publicado: tr("¡Mundo publicado!", "Super World uploaded!", "Mundo publicado!", "Mondo pubblicato!", "世界已上传！"),
	completado: tr("¡Mundo completado!", "World cleared!", "Mundo completado!", "Mondo completato!", "世界通关！"),
	nadie: tr("Todavía nadie ha publicado un supermundo. ¡Haz tú el primero!", "Nobody has uploaded a Super World yet. Be the first!", "Ainda ninguém publicou um supermundo. Sê o primeiro!", "Nessuno ha ancora pubblicato un super mondo. Inizia tu!", "还没有人上传超级世界。来当第一个吧！"),
	reinicia: tr("¿Restablecer este mundo?\nSe quitará todo lo que hay en él.", "Reset this world?\nEverything in it will be removed.", "Repor este mundo?\nTudo será removido.", "Ripristinare questo mondo?\nVerrà rimosso tutto.", "要重置这个世界吗？\n其中的一切都会被移除。"),
	borra_hueco: tr("Se borrarán los datos de este mundo.\n¿Quieres continuar?", "This Super World will be deleted.\nContinue?", "Os dados deste mundo serão apagados.\nContinuar?", "I dati di questo mondo verranno eliminati.\nContinuare?", "将删除此世界的数据。\n要继续吗？"),
	pisa: tr("Se sobrescribirá lo que hay en esta ranura.\n¿Quieres continuar?", "This slot will be overwritten.\nContinue?", "Este espaço será substituído.\nContinuar?", "Questo spazio verrà sovrascritto.\nContinuare?", "将覆盖此存档。\n要继续吗？"),
	reglas: [tr("¡Detén la ruleta y completa la imagen!", "Stop the roulette and complete the picture!", "Para a roleta e completa a imagem!", "Ferma la roulette e completa l'immagine!", "停下轮盘，拼出图案！"),
		tr("¡Revienta el globo y llévate la recompensa!", "Pop the balloon and get the reward!", "Rebenta o balão e leva a recompensa!", "Fai scoppiare il palloncino!", "吹爆气球，获得奖励！"),
		tr("¡Atrapa las bolas y defiende la casa de Toad!", "Catch the balls and protect Toad's house!", "Apanha as bolas e defende a casa do Toad!", "Prendi le palle e difendi la casa di Toad!", "接住球，保护蘑菇小屋！")],
	acciones: [tr("Parar", "Stop", "Parar", "Ferma", "停止"), tr("Inflar", "Pump", "Encher", "Gonfia", "打气"), tr("Saltar", "Jump", "Saltar", "Salta", "跳跃")],
	bolas: [tr("Bola recta", "Fastball", "Bola reta", "Palla dritta", "直球"), tr("Bola lenta", "Slowball", "Bola lenta", "Palla lenta", "慢球"), tr("Bola de nudillos", "Knuckleball", "Knuckleball", "Knuckleball", "蝴蝶球"), tr("Bola curva", "Curveball", "Bola curva", "Palla curva", "曲球"), tr("Bola recta rápida", "Fast fastball", "Bola rápida", "Palla veloce", "快速球")]
}
temas_txt = [tr("Al aire libre", "Ground", "Ao ar livre", "All'aperto", "地面"), tr("Desierto", "Desert", "Deserto", "Deserto", "沙漠"), tr("Nieve", "Snow", "Neve", "Neve", "雪原"), tr("Bosque", "Forest", "Floresta", "Bosco", "森林"),
	tr("Bajo tierra", "Underground", "Subterrâneo", "Sottoterra", "地下"), tr("Volcán", "Volcano", "Vulcão", "Vulcano", "火山"), tr("Noche", "Space", "Noite", "Notte", "夜晚"), tr("Cielo", "Sky", "Céu", "Cielo", "天空")]
dentro = function(_mx, _my, _x, _y, _w, _h) { return (_mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h); }
des_y = 0   // las ventanas de los lados suben con sus botones cuando la pantalla es más alta
zona = function(_n, _x, _y, _w, _h) { array_push(zonas, [_n, _x, _y + des_y, _w, _h]) }
esquinas = function(_x, _y, _w, _h) {
	anim_hover += 0.3
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y, 1, 1, 0, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y, 1, 1, 270, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y + _h, 1, 1, 90, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}
// Caja con sombra y texto (coordenadas de pantalla)
boton = function(_n, _x, _y, _w, _h, _texto, _fondo, _letra) {
	var _cx = vista_x() + global.vdx, _cy = vista_y() + global.vdy + des_y, _enc = (hover == _n)
	draw_set_alpha(0.25); draw_set_colour(c_black); px_roundrect(_cx + _x, _cy + _y + 1, _cx + _x + _w, _cy + _y + _h + 1, 4, 4, false); draw_set_alpha(1)
	draw_set_colour(_enc ? col_osc : _fondo); px_roundrect(_cx + _x, _cy + _y, _cx + _x + _w, _cy + _y + _h, 4, 4, false)
	if (_texto != "")
	{
		draw_set_colour(_enc ? col_ama : _letra); draw_set_halign(fa_center); draw_set_valign(fa_middle)
		draw_text(_cx + _x + _w / 2, _cy + _y + _h / 2 + texto_dy(), _texto)
		draw_set_halign(fa_left); draw_set_valign(fa_top)
	}
	zona(_n, _x, _y, _w, _h)
	if (_enc) esquinas(_cx + _x, _cy + _y, _w, _h)
}
sprite_j = function() { var _l = [spr_mw_j_m, spr_mw_j_l, spr_mw_j_t, spr_mw_j_e]; return _l[clamp(global.jugador, 0, 3)]; }
// "SUPER nombre WORLD" centrado
titulo = function(_x, _y, _nombre, _k) {
	var _s = min(_k * 9.2, _k * 960 / max(1, string_width(_nombre)), (340 - 640 * _k) / max(1, string_width(_nombre))), _an = string_width(_nombre) * _s, _p = 160 * _k, _yt = _y + texto_dy() * _s
	draw_sprite_ext(spr_mw_super, 0, _x - _an / 2 - _p, _y, _k * 0.55, _k * 0.55, 0, c_white, 1)
	draw_sprite_ext(spr_mw_super, 1, _x + _an / 2 + _p, _y, _k * 0.55, _k * 0.55, 0, c_white, 1)
	// El nombre, azul claro con borde azul noche y su sombra, como el rótulo
	var _g = 5 * _k
	draw_set_halign(fa_center); draw_set_valign(fa_middle)
	draw_set_colour(make_colour_rgb(4, 6, 24))
	for (var _i = 0; _i < 360; _i += 45) draw_text_transformed(_x + lengthdir_x(_g, _i), _yt + lengthdir_y(_g, _i) + _g * 1.3, _nombre, _s, _s, 0)
	draw_set_colour(make_colour_rgb(2, 5, 102))
	for (var _i = 0; _i < 360; _i += 45) draw_text_transformed(_x + lengthdir_x(_g, _i), _yt + lengthdir_y(_g, _i), _nombre, _s, _s, 0)
	draw_set_colour(make_colour_rgb(84, 184, 232))
	draw_text_transformed(_x, _yt, _nombre, _s, _s, 0)
	draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
}
ico_agua = function(_t, _x, _y, _a) {
	var _l = [spr_mw_agua_plain, spr_mw_agua_desert, spr_mw_agua_snow, spr_mw_agua_woods, spr_mw_agua_underground, spr_mw_agua_magma, spr_mw_agua_night, spr_mw_agua_athletic]
	var _m = min(40, sprite_get_width(_l[_t]))
	draw_sprite_part_ext(_l[_t], 0, 0, 0, _m, _m, _x, _y, _a / _m, _a / _m, c_white, 1)
}
pj_mg = function(_pj, _pose, _x, _y, _lado) { draw_sprite_ext(spr_mg_pj, _pj * 6 + _pose, _x, _y, 0.3 * _lado, 0.3, 0, c_white, 1) }
// ---- Música ----
musica = -1
pon_musica = function(_m) {
	if (_m == musica) { if (_m == -1 || snd3dw_playing(_m)) exit }
	if (musica != -1) snd3dw_stop(musica)
	musica = _m
	if (_m != -1) snd3dw_play(_m, 99, true)   // (99: obedece al volumen de la música)
}
musica_mapa = function(_t) {
	// Creando el mundo suena la versión de crear, como en SMM2
	var _l = (modo == "editor") ? [snd_mwe_plain, snd_mwe_desert, snd_mwe_snow, snd_mwe_woods, snd_mwe_underground, snd_mwe_magma, snd_mwe_night, snd_mwe_athletic]
		: [snd_mw_plain, snd_mw_desert, snd_mw_snow, snd_mw_woods, snd_mw_underground, snd_mw_magma, snd_mw_night, snd_mw_athletic]
	pon_musica(_l[_t])
}
pregunta = function(_texto, _accion) {
	snd3dw_play(snd_abrir_menu, 0, false)
	var _v = instance_create_depth(0, 0, depth - 100, obj_ventana_verificar)
	_v.texto = _texto
	_v.accion = method(self, _accion)
}
sale_mapa = function() {   // de probar se vuelve a crear directamente; de lo demás, con el fundido
	if (global.sm_origen == "editor") { ed_son(snd_play_start_create); map_jt = current_time }   // golpea la claqueta y se vuelve (Step)
	else { snd3dw_play(snd_back, 0, false); cambia(sal_partida) }
}
cambia = function(_accion) {   // con el fundido de siempre
	global.sm_pend = method(self, _accion)
	with (obj_online_mundo) fundido(function() { var _f = global.sm_pend; _f() })
}
al_menu = function() {
	pon_musica(-1)
	musica_menus()
	global.sm_activo = 0
	if (!online_logged_in()) { room_goto(rm_editor); exit }   // sin cuenta se vuelve al editor, que es de donde venía
	sm_paso(false)   // los planetas se alejan y vuelve el menú, como en SMM2
}

// ================= LISTA (planetas) =================
// Pantalla de los planetas, por partes: así puede llegar y marcharse como en SMM2 (obj_sm_paso)
en_capa = false       // se está dibujando en una superficie aparte
visto = true
sin_ficha = false
primera = true        // la primera lista: la ficha del centro ya está puesta
lista_t = 15          // fotogramas desde que han llegado los planetas
mezcla_t = 0          // desde que se ha pulsado Recargar
lista_pend = undefined
lista_fondo = function() {
	var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, t = current_time / 1000
	draw_sprite_ext(spr_mw_noche, 0, vista_x() + vista_w() / 2, vista_y() + vista_h() / 2, (vista_w() + 2) / 384, (vista_h() + 2) / 216, 0, c_white, 1)
	var _co = [make_colour_rgb(50, 145, 174), make_colour_rgb(219, 196, 122), make_colour_rgb(135, 182, 210)]
	for (var _i = 0; _i < array_length(cielo); _i++)
	{
		var _e = cielo[_i]
		draw_set_alpha(_e[4] * ((_e[3] == 0) ? 1 : 0.7 + 0.3 * sin(t * 1.3 + _i * 2)))
		draw_set_colour(_co[_e[3]])
		px_ovalo(cx + _e[0] - _e[2], cy + _e[1] - _e[2], _e[2] * 2, _e[2] * 2, false)
	}
	// De vez en cuando, una estrella fugaz
	var _ft = (current_time mod 7000) / 1000, _fs = (current_time div 7000) mod 5
	if (_ft < 0.8)
	{
		var _fx = [335, 210, 90, 300, 160], _fy = [12, 60, 8, 78, 40], _fa = min(1, (0.8 - _ft) * 3), _fd = _ft * 190
		for (var _i = 0; _i < 14; _i++)
		{
			draw_set_alpha(0.55 * _fa * (1 - _i / 14)); draw_set_colour(make_colour_rgb(176, 150, 176))
			draw_line_width(cx + _fx[_fs] - (_fd - _i * 2.6), cy + _fy[_fs] + (_fd - _i * 2.6) * 0.44, cx + _fx[_fs] - (_fd - _i * 2.6 - 2.6), cy + _fy[_fs] + (_fd - _i * 2.6 - 2.6) * 0.44, 0.5)
		}
	}
	draw_set_alpha(1); draw_set_colour(c_white)
}
// Un número con las cifras de SMM2, desde _x y centrado en _y; _h, su alto. Devuelve lo que ocupa
mw_numero = function(_x, _y, _n, _h, _pinta = true) {
	var _t = string(_n), _k = _h / 23, _w = 0, _an
	for (var _i = 1; _i <= string_length(_t); _i++)
	{
		var _c = ord(string_char_at(_t, _i)) - 48
		_an = (_c == 1) ? 9 : ((_c == 7) ? 14 : 15)
		if (_pinta) draw_sprite_ext(spr_mw_num, _c, _x + _w, _y - 16.5 * _k, _k, _k, 0, c_white, 1)
		_w += (_an + 3) * _k
	}
	return _w - 3 * _k;
}
// Un planeta; _g: lo que ha girado (0 a 1)
mw_planeta = function(_t, _x, _y, _r, _g) {
	if (_t == 6) { draw_sprite_ext(spr_mw_planetaq, 6, _x, _y, _r / 75, _r / 75, -360 * _g, c_white, 1); exit }
	_g = frac(_g)
	if (_g == 0) draw_sprite_ext(spr_mw_planeta, _t, _x, _y, _r / 75, _r / 75, 0, c_white, 1)
	else
	{
		var _p = 1 / max(1, global.pantalla_ky), _n = ceil(2 * _r / _p), _k = _r / 75, _d = (1 - _g) * 150   // (el dibujo se mueve hacia la derecha)
		for (var _i = 0; _i < _n; _i++)
		{
			var _yy = -_r + (_i + 0.5) * _p, _m = sqrt(max(0, _r * _r - _yy * _yy)) / _k, _ty = min(149.9 - _p / _k, max(0, 75 + (_yy - _p / 2) / _k))
			var _a = 75 - _m, _b = 75 + _m, _cor = 150 - _d   // (lo que se sale por la derecha vuelve a empezar)
			if (_a < _cor) draw_sprite_part_ext(spr_mw_planetaq, _t, _a + _d, _ty, min(_b, _cor) - _a, _p / _k, _x - _m * _k, _y + _yy - _p / 2, _k, _k, c_white, 1)
			if (_b > _cor) { var _a2 = max(_a, _cor); draw_sprite_part_ext(spr_mw_planetaq, _t, _a2 - _cor, _ty, _b - _a2, _p / _k, _x + (_a2 - 75) * _k, _y + _yy - _p / 2, _k, _k, c_white, 1) }
		}
	}
	if (_t == 7) draw_sprite_ext(spr_mw_aro, 0, _x, _y + 1.5 * _r / 22.5, 0.3 * _r / 22.5, 0.3 * _r / 22.5, 0, c_white, 1)
}
mw_tam = function(_w) { return (_w.courses > 20) ? 0 : ((_w.courses > 6) ? 1 : 2); }   // 0 grande, 1 mediano, 2 pequeño
lista_dentro = function() {
	var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, t = current_time / 1000, _f = current_time * 0.06, _n = array_length(lista), _po = planetas[lista_pos]
	var _ra = [22.5, 16.9, 11.25], _ke = [1, 0.78, 0.53], _az = make_colour_rgb(96, 193, 239)
	// La ficha del centro
	if (!sin_ficha)
	{
		draw_sprite_ext(spr_mw_marco, 1, cx + 192, cy + 108, 0.3, 0.3, 0, make_colour_rgb(96, 200, 165), 0.23)
		draw_sprite_ext(spr_mw_marco, 0, cx + 192, cy + 108, 0.3, 0.3, 0, make_colour_rgb(0, 255, 255), 0.36)
	}
	for (var _k = 0; _k < 10; _k++)
	{
		var _px = cx + _po[_k][0], _py = cy + _po[_k][1], _hay = (_k < _n), _t = _hay ? lista[_k].theme : ((_k * 5 + lista_pos * 3) mod 8), _z = _hay ? mw_tam(lista[_k]) : ((_k * 7 + lista_pos) mod 5 == 0 ? 1 : 2), _r = _ra[_z]
		if (!_hay && _n == 0 && cargando) continue
		if (_k == sel)
		{
			// El elegido: anillos que se abren, Peach y su mensajito (curvas de Nwk_MyWBtn)
			lista_gira[_k] = frac(lista_gira[_k] + 1 / ((_t == 6) ? 1280 : 640))
			draw_sprite_ext(spr_mw_anillo, 1, _px, _py, 0.3 * _ke[_z], 0.3 * _ke[_z], 0, _az, lerp(0.42, 0.2, frac(_f / 80)))
			for (var _i = 0; _i < 4; _i++)
			{
				var _q = (_f + _i * 80) mod 320, _e = 0.3 * _ke[_z] * lerp(0.67, 1, min(1, _q / 200)), _al = (_q < 10) ? _q / 10 : ((_q < 120) ? lerp(1, 0.04, 1 - sqr(1 - (_q - 10) / 110)) : 0.04 * max(0, 1 - (_q - 120) / 80))
				draw_sprite_ext(spr_mw_anillo, 0, _px, _py, _e, _e, 0, make_colour_rgb(30, 235, 235), _al)
			}
		}
		else if (_t != 6) draw_sprite_ext(spr_mw_anillo, 2, _px, _py, 0.34 * _r / 22.5, 0.34 * _r / 22.5, 0, make_colour_rgb(70, 110, 180), 0.85)
		mw_planeta(_t, _px, _py, _r, lista_gira[_k])
		zona("p" + string(_k), _po[_k][0] - _r, _po[_k][1] - _r, _r * 2, _r * 2)
	}
	// Flechas L y R
	if (!cargando || _n > 0) for (var _i = -1; _i <= 1; _i += 2)
	{
		var _nm = (_i < 0) ? "ant" : "sig", _e = (hover == _nm), _fx = cx + 192 + _i * 90 + (_e ? _i * (0.6 + 0.6 * sin(t * 8)) : 0)
		draw_sprite_ext(spr_mw_flecha, 1, _fx, cy + 108.6, 0.1875 * _i, 0.1875, 0, c_black, 0.35)
		draw_sprite_ext(spr_mw_flecha, 0, _fx, cy + 108, 0.1875 * _i, 0.1875, 0, _e ? col_osc : make_colour_rgb(69, 80, 181), 1)
		draw_sprite_ext(spr_mw_flecha, (_i < 0) ? 2 : 3, _fx - _i * 0.8, cy + 108, 0.14, 0.14, 0, _e ? col_ama : make_colour_rgb(132, 145, 240), 1)
		draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(_e ? col_osc : make_colour_rgb(69, 80, 181))
		draw_text_transformed(_fx - _i * 0.8, cy + 108 + texto_dy() * 0.5, (_i < 0) ? "L" : "R", 0.5, 0.5, 0)
		draw_set_halign(fa_left); draw_set_valign(fa_top); draw_set_colour(c_white)
		zona(_nm, 192 + _i * 90 - 8, 94, 16, 28)
	}
	draw_set_colour(c_white)
	if (_n > 0 && sel >= _n)   // un planeta sin mundo (hay menos de diez publicados)
	{
		draw_set_halign(fa_center); draw_set_valign(fa_middle)
		draw_text_ext(cx + 192, cy + 108, tr("En este planeta todavía no hay ningún mundo", "There is no world on this planet yet", "Ainda não há nenhum mundo neste planeta", "Su questo pianeta non c'è ancora nessun mondo", "这个星球上还没有世界"), 12, 150)
		draw_set_halign(fa_left); draw_set_valign(fa_top)
		exit
	}
	if (_n == 0)
	{
		if (mensaje != "") { draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_text_ext(cx + 192, cy + 108, mensaje, 12, 150); draw_set_halign(fa_left); draw_set_valign(fa_top) }
		exit
	}
	var _w = lista[sel], _z = mw_tam(_w), _px = cx + _po[sel][0], _py = cy + _po[sel][1] - _ra[_z] * 0.67 - ((_w.theme == 6) ? 0 : 3), _ce = [1, 0.9, 0.8]
	var _s = 0.3 * _ce[_z] * lerp(0.5, 1, min(1, sel_t / 3)), _v = _f mod 30, _sv = _s * 0.78 * (1 + 0.1 * (1 - sqr(1 - min(_v, 30 - _v) / 15)))
	draw_set_alpha(min(1, sel_t / 3))
	draw_sprite_ext(spr_mw_voz, 0, _px, _py - 37 * _s, _sv, _sv, 0, c_white, draw_get_alpha())
	draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
	var _ts = min(_sv * 3.1, _sv * 118 / max(1, string_width(txt.socorro)))
	draw_text_transformed(_px, _py - 37 * _s + texto_dy() * _ts, txt.socorro, _ts, _ts, 0)
	draw_sprite_ext(spr_mw_socorro, floor(_f / 4) mod 4, _px, _py + 2 * _s, _s, _s, 0, c_white, draw_get_alpha())
	draw_set_alpha(1)
	// Quien lo ha hecho, en su tarjeta
	draw_set_alpha(0.25); draw_set_colour(c_black); px_roundrect(cx + 181.5, cy + 62, cx + 201.5, cy + 82.5, 4, 4, false); draw_set_alpha(1)
	draw_set_colour(c_white); px_roundrect(cx + 181.5, cy + 61.5, cx + 201.5, cy + 81.5, 4, 4, false)
	with (obj_online_mundo) { var _dp = pj_de(_w.author, _w.author_character, _w.author_outfit); dibujar_cabeza(_dp[0], cx + 185, cy + 64.5, _dp[1], _dp[2], 1.15) }
	draw_set_colour(make_colour_rgb(30, 90, 240)); px_caja(cx + 182.5, cy + 63, 5.5, 4)
	draw_set_colour(make_colour_rgb(10, 240, 80)); px_caja(cx + 183.25, cy + 63.5, 2.5, 1.75); px_caja(cx + 184.75, cy + 64.75, 2.75, 1.75)
	draw_set_colour(c_white)
	var _an = 8.6 + mw_numero(0, 0, _w.likes, 5.3, false), _x = cx + 192 - _an / 2
	draw_sprite_ext(spr_mw_iconos, 0, _x + 3.3, cy + 88.4, 0.13, 0.13, 0, c_white, 1)
	mw_numero(_x + 8.6, cy + 88.4, _w.likes, 5.3)
	titulo(cx + 192, cy + 100, _w.author, 0.1075)
	// Raya que se borra por las puntas
	draw_set_colour(make_colour_rgb(65, 150, 175))
	for (var _i = 0; _i < 19; _i++) { draw_set_alpha(0.4 * min(1, (_i + 1) / 5, (19 - _i) / 5)); px_caja(cx + 116 + _i * 8, cy + 107.75, 8, 0.5) }
	draw_set_alpha(1); draw_set_colour(c_white)
	var _a1 = mw_numero(0, 0, _w.worlds, 6.5, false), _a2 = mw_numero(0, 0, _w.courses, 6.5, false)
	_x = cx + 192 - (31.2 + _a1 + _a2) / 2
	draw_sprite_ext(spr_mw_iconos, 1, _x + 3.9, cy + 116.5, 0.156, 0.156, 0, c_white, 1); _x += 12
	mw_numero(_x, cy + 116.5, _w.worlds, 6.5); _x += _a1 + 7.2
	draw_sprite_ext(spr_mw_iconos, 2, _x + 3.9, cy + 116.5, 0.156, 0.156, 0, c_white, 1); _x += 12
	mw_numero(_x, cy + 116.5, _w.courses, 6.5)
	// Jugar, con la claqueta (que se abre al ponerse encima)
	var _h = (hover == "jugar")
	draw_set_alpha(0.3); draw_set_colour(c_black); px_roundrect(cx + 154, cy + 127.5, cx + 229, cy + 148.5, 4, 4, false); draw_set_alpha(1)
	draw_set_colour(_h ? col_osc : col_ama); px_roundrect(cx + 154, cy + 126.75, cx + 229, cy + 147.75, 4, 4, false)
	draw_sprite_ext(spr_mw_claqueta, (_h && (current_time div 250) mod 2 == 0) ? 1 : 0, cx + 167, cy + 137.5, 0.125, 0.125, 0, c_white, 1)
	draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(_h ? col_ama : col_osc)
	draw_text(cx + 201, cy + 137.5 + texto_dy(), txt.jugar)
	draw_set_halign(fa_left); draw_set_valign(fa_top)
	zona("jugar", 154, 126, 76, 22)
	if (_h) esquinas(cx + 154, cy + 126, 76, 22)
	draw_set_colour(c_white)
}
lista_marco = function(_f) {   // lo que no se mueve: Recargar (_f: lo que le falta por salir)
	var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, _l = floor(global.vdx), _b = floor(global.vdy)
	var _x = 347 + _l + _f, _h = (hover == "mezcla"), _y = 182.5 + _b
	draw_set_alpha(0.25); draw_set_colour(c_black); px_roundrect(cx + _x - (_h ? 4 : 0), cy + _y + 0.75, cx + _x + 48, cy + _y + 23.75, 4, 4, false); draw_set_alpha(1)
	draw_set_colour(_h ? col_osc : make_colour_rgb(68, 79, 180)); px_roundrect(cx + _x - (_h ? 4 : 0), cy + _y, cx + _x + 48, cy + _y + 23, 4, 4, false)
	draw_sprite_ext(spr_nj_iconos, 0, cx + _x + 19 - (_h ? 4 : 0), cy + _y + 12, 0.17, 0.17, (mezcla_t > 0) ? -720 * (1 - sqr(1 - min(1, mezcla_t / 60))) : 0, _h ? col_ama : make_colour_rgb(132, 145, 240), 1)
	draw_set_colour(c_white)
	if (_f == 0) zona("mezcla", _x, _y, 38, 24)
	// Tu perfil, como en los demás menús
	draw_sprite(spr_nm_profile, 0, cx + 4 - _l, cy - _b + 5)
	with (obj_online_mundo) dibujar_icono(cx + 2 - _l, cy - _b + 3)
	if (_f == 0 && !en_capa) { zona("perfil", 4 - _l, 5 - _b, 20, 20); if (hover == "perfil") esquinas(cx + 4 - _l, cy + 5 - _b, 20, 20) }
	// Al llegar o irse, Volver entra y sale por su lado (cuando está quieto lo dibuja Draw)
	if (_f != 0 || instance_exists(obj_sm_paso)) draw_sprite(spr_nm_volver, 0, cx + 4 - _l - _f, cy + 190 + _b)
}
lista = []
sel = 0
sel_t = 0             // desde que se ha elegido el planeta
lista_gira = array_create(10, 0)
lista_pos = irandom(1)
// Sitios de los planetas, medidos en dos capturas de SMM2 (al recargar cambian). Se recorren hacia la derecha
planetas = [[[182, 33.3], [282.9, 34.5], [329, 81], [338, 147], [277.8, 188.6], [201.6, 188.4], [123.6, 188.4], [56.4, 149.4], [54, 72.3], [110, 32.4]],
	[[209.4, 33], [287.7, 43.2], [355.5, 69.6], [334.5, 143.6], [288.8, 181.8], [212, 191.4], [118.8, 193.2], [64.8, 149], [46.5, 67.5], [107.4, 40.2]]]
estrellas = []
for (var _i = 0; _i < 60; _i++) array_push(estrellas, [((_i * 7919) mod 640) - 128, (_i * 5347) mod 300 - 42, (_i * 31) mod 3, _i])
// Las estrellas de esta pantalla, en los sitios de SMM2: x, y, radio, color y fuerza
cielo = [[88.3, 2.0, 0.65, 0, 1], [345.8, 2.8, 1.25, 0, 1], [248.6, 2.3, 0.65, 0, 0.99], [294.7, 5.7, 0.46, 0, 0.15], [163.8, 9.7, 0.84, 0, 0.9], [53.1, 15.4, 0.65, 0, 0.97], [77.0, 17.9, 1.06, 1, 1], [150.2, 20.9, 0.61, 0, 0.71], [307.2, 23.7, 0.65, 0, 1], [6.5, 25.2, 0.65, 0, 1], [233.2, 26.1, 0.61, 0, 0.6], [359.3, 26.1, 0.65, 0, 1], [41.6, 42.1, 0.88, 0, 0.97], [100.9, 45.3, 1.1, 0, 0.5], [221.6, 47.5, 1.06, 0, 0.21], [328.6, 46.9, 0.65, 0, 0.85], [211.0, 50.6, 0.46, 0, 0.15], [117.5, 53.7, 0.8, 0, 0.27], [293.4, 60.2, 0.57, 0, 0.37], [281.9, 67.1, 0.95, 1, 0.53], [224.6, 72.2, 1.36, 2, 0.9], [89.1, 77.1, 0.5, 0, 0.2], [146.0, 78.3, 1.4, 1, 0.98], [131.9, 77.9, 0.8, 1, 0.32], [29.5, 82.4, 0.99, 1, 1], [139.4, 88.5, 0.99, 1, 0.99], [254.6, 90.1, 0.99, 1, 0.99], [42.3, 97.4, 0.54, 0, 0.47], [357.9, 98.6, 0.8, 0, 0.6], [50.9, 104.6, 1.06, 1, 0.5], [21.3, 107.4, 0.8, 0, 0.61], [24.8, 110.3, 0.76, 1, 1], [153.2, 115.0, 0.99, 2, 0.92], [233.7, 116.6, 1.03, 2, 0.92], [7.6, 118.6, 0.57, 0, 0.72], [42.7, 119.5, 0.5, 0, 0.37], [329.4, 122.0, 0.42, 0, 0.27], [127.7, 123.8, 0.73, 1, 0.26], [368.7, 128.3, 0.54, 0, 0.65], [79.0, 145.2, 0.99, 0, 0.17], [255.1, 156.9, 1.4, 2, 0.9], [45.4, 156.7, 0.73, 0, 0.47], [130.2, 159.4, 1.03, 1, 0.99], [369.9, 162.5, 1.1, 0, 0.57], [211.4, 165.5, 0.8, 1, 0.25], [55.5, 165.9, 0.5, 0, 0.42], [83.9, 167.6, 1.06, 1, 0.92], [299.6, 167.9, 1.03, 1, 0.91], [330.9, 168.7, 0.5, 0, 0.42], [8.0, 175.1, 0.73, 0, 0.49], [320.3, 177.2, 0.84, 1, 1], [319.3, 190.1, 1.03, 0, 0.45], [96.1, 190.4, 1.03, 0, 0.34], [308.7, 193.2, 0.42, 0, 0.42], [60.6, 198.3, 0.99, 0, 0.4], [285.8, 201.5, 0.61, 0, 0.4]]
for (var _i = 0; _i < 60; _i++) if (_i mod 2 == 0) array_push(cielo, [((_i * 379) mod 128) + ((_i mod 4 == 0) ? -130 : 386), (_i * 5347) mod 216, 0.6, (_i mod 6 == 0) ? 1 : 0, 0.8])   // (a los lados, para las pantallas más anchas)
pide_lista = function() {
	cargando = true
	mensaje = ""
	if (mezcla_t == 0) { lista = []; sel = 0 }   // (al recargar, los de antes se quedan hasta que se van)
	req_lista = online_request("GET", "/api/worlds?sort=random&size=10", undefined)
}
gira = function(_n) {   // la elección salta al planeta de al lado; ellos no se mueven
	if (cargando && array_length(lista) == 0) exit
	sel = (sel + _n + 10) mod 10
	sel_t = 0
	snd3dw_play(snd_select_guardabot, 0, false)
}

// ================= EDITOR (como el de SMM2) =================
if (!variable_global_exists("sm_edit")) global.sm_edit = undefined
ed_w = 0              // mundo que se edita
ed_tool = 3           // 0 nivel, 1 casa, 2 tubería | 3 llano, 4 final, 5 recto, 6 esquina, 7 cruce, 8 curva, 9 puente, 10 colina
ed_goma = false
ed_goma_c = false     // si el cursor es ahora la goma
ed_panel = ""         // "", "mundos", "entorno", "vidas", "guardar"
ed_atras = []
ed_traza = -1         // última casilla del trazo (-1 = no se está dibujando)
ed_coge = -1          // pieza que se lleva a otra casilla
ed_elige = -1         // casilla a la que se le busca nivel (-1 = ninguna)
ed_hueco = -1         // ranura del Mundobot de la que viene
ed_arr = -1           // mundo que se está pulsando en la ventana Mundos
ed_arr_x = 0
ed_arr_t = 0
ed_arr_m = false
ed_cohete = 0         // cuenta atrás (0 = parado)
ed_rep = 0
MX = 52; MY = 26.2    // y al jugar, el mismo tamaño un poco más arriba
EX = 51.4; EY = 38.6  // cuadrícula: 7x4 casillas de 40 (medidas en SMM2)
ed_orden = [0, 7, 4, 3, 1, 5, 2, 6]   // los temas, en el orden de SMM2
ed_forma = [0, 2, 10, 9, 11, 9, 10, 14]
ed_mundo = function() { return global.sm_edit.w[ed_w]; }
ed_apunta = function() {   // para deshacer
	array_push(ed_atras, json_stringify(global.sm_edit))
	if (array_length(ed_atras) > 30) array_delete(ed_atras, 0, 1)
}
ed_guarda = function() { global.sm_guardado.edit = global.sm_edit; sm_escribir() }
ed_cuantos = function(_que) {
	var _w = ed_mundo(), _n = 0
	for (var _i = 0; _i < 28; _i++) if (string_pos(_w.c[_i], _que) > 0) _n++
	return _n;
}
ed_quedan = function(_n) {   // de cada cosa caben 4 niveles (y el castillo), 3 casas y 2 tuberías por mundo
	if (_n == 0) return 4 - ed_cuantos("c");
	if (_n == 1) return 3 - ed_cuantos("KLM");
	return 2 - ed_cuantos("P");
}
ed_celda = function(_mx, _my) {
	if (_mx < EX || _my < EY || _mx >= EX + 280 || _my >= EY + 160) return -1;
	return floor((_my - EY) / 40) * 7 + floor((_mx - EX) / 40);
}
ed_fijo = function(_i) { var _c = ed_mundo().c[_i]; return (_c == "S" || _c == "G"); }
ed_pelar = function(_i) {   // deja la casilla en mar (o quita la colina entera)
	var _w = ed_mundo()
	if (ed_fijo(_i)) return false;
	if (_w.h[_i] != 0)
	{
		var _a = (_w.h[_i] == 1 || _w.h[_i] == 3) ? _i : _i - 7, _b = _a + 7
		_w.h[_a] = 0; _w.h[_b] = 0
		_w.m[_a] = 0; _w.m[_b] = 0
		_w.c[_a] = "."; _w.c[_b] = "."
		_w.n[_a] = 0
		if (_w.g[_a] == "H") _w.g[_a] = "~"
		return true;
	}
	if (_w.g[_i] == "~") return false;
	_w.g[_i] = "~"; _w.c[_i] = "."; _w.m[_i] = 0; _w.n[_i] = 0
	return true;
}
ed_vacia = function(_i) {   // la goma: primero lo que hay encima y luego la pieza
	var _w = ed_mundo(), _c = _w.c[_i], _r
	if (_c == "S" || _c == "G") return false;
	if (sm_parada(_c)) { _w.c[_i] = "-"; _w.n[_i] = 0; return true; }
	_r = ed_pelar(_i)
	sm_orienta(_w)
	return _r;
}
ed_pon = function(_i) {   // coloca lo elegido. Devuelve si ha cambiado algo
	var _w = ed_mundo(), _c = _w.c[_i]
	if (ed_tool < 3)
	{
		if (!sm_sitio(_w, _i) || ed_quedan(ed_tool) <= 0) return false;
		_w.c[_i] = (ed_tool == 0) ? "c" : ((ed_tool == 1) ? "K" : "P")
		_w.n[_i] = 0
		return true;
	}
	if (_w.h[_i] != 0 || (_c != "." && ed_tool != 10)) return false;
	if (ed_tool == 10)   // colina: la casilla tocada es la de abajo
	{
		// (si ahí no cabe, la de arriba; y si hay caminos en medio, se los lleva por delante)
		var _b = -1, _a
		for (var _v = 0; _v < 4 && _b < 0; _v++)
		{
			var _x = ((_v mod 2) == 0) ? _i : _i + 7
			if (_x < 7 || _x > 27) continue
			if (_w.h[_x] != 0 || _w.h[_x - 7] != 0) continue
			var _ok = (_w.c[_x] == "." && _w.c[_x - 7] == ".")
			if (_v > 1) _ok = (string_pos(_w.c[_x], ".-") > 0 && string_pos(_w.c[_x - 7], ".-") > 0)
			if (_ok) _b = _x
		}
		if (_b < 0) return false;
		_a = _b - 7
		if (_w.g[_a] == "H") _w.g[_a] = "~"
		else if (_w.g[_a] == "u") _w.g[_a] = "_"
		if (_w.g[_b] == "H") _w.g[_b] = "~"
		else if (_w.g[_b] == "u") _w.g[_b] = "_"
		_w.h[_a] = 1; _w.h[_b] = 2
		_w.m[_a] = 14; _w.m[_b] = 5
		_w.c[_a] = "-"; _w.c[_b] = "-"
		sm_orienta(_w)
		return true;
	}
	if (ed_tool == 3)
	{
		if (!sm_mar(_w.g[_i])) return false;
		_w.g[_i] = "_"
		return true;
	}
	_w.g[_i] = (ed_tool == 9) ? "H" : ((ed_tool == 8) ? "u" : "_")
	_w.c[_i] = "-"
	var _fo = [0, 0, 0, 0, 2, 10, 9, 11, 9, 10]
	_w.m[_i] = _fo[ed_tool]
	sm_orienta(_w)
	return true;
}
ed_girar = function(_i) {   // un toque en una pieza la gira
	var _w = ed_mundo(), _h = _w.h[_i]
	if (_h != 0)   // la colina se cambia por la nube, y al revés
	{
		var _a = (_h == 1 || _h == 3) ? _i : _i - 7, _nu = (_w.h[_a] == 1)
		_w.h[_a] = _nu ? 3 : 1
		_w.h[_a + 7] = _nu ? 4 : 2
	}
	else if (_w.c[_i] == ".")
	{
		var _l = "_ABC"
		_w.g[_i] = string_char_at(_l, (string_pos(_w.g[_i], _l) mod 4) + 1)
	}
	else _w.m[_i] = ((_w.m[_i] << 1) | (_w.m[_i] >> 3)) & 15
	sm_orienta(_w)
	ed_son(snd_cambio_objecto)
}
ed_mover = function(_a, _b) {   // lleva una pieza (o lo que tiene encima) a otra casilla
	var _w = ed_mundo(), _ca = _w.c[_a], _cb = _w.c[_b]
	if (string_pos(_ca, "cKLMP") > 0)
	{
		if (!sm_sitio(_w, _b)) return false;
		_w.c[_b] = _ca; _w.n[_b] = _w.n[_a]
		_w.c[_a] = "-"; _w.n[_a] = 0
		return true;
	}
	if (_w.h[_a] != 0)
	{
		var _h0 = (_w.h[_a] == 1 || _w.h[_a] == 3) ? _a : _a - 7, _t0 = _h0 + _b - _a, _nu = _w.h[_h0]
		if (_t0 < 0 || _t0 > 20 || (_t0 mod 7) - (_h0 mod 7) != (_b mod 7) - (_a mod 7)) return false;
		var _cop = json_stringify(_w), _cc = _w.c[_h0], _nn = _w.n[_h0]
		ed_pelar(_h0)
		if (_w.c[_t0] != "." || _w.h[_t0] != 0 || _w.c[_t0 + 7] != "." || _w.h[_t0 + 7] != 0) { global.sm_edit.w[ed_w] = json_parse(_cop); return false; }
		_w.h[_t0] = _nu; _w.h[_t0 + 7] = _nu + 1
		_w.m[_t0] = 14; _w.m[_t0 + 7] = 5
		_w.c[_t0] = _cc; _w.c[_t0 + 7] = "-"
		_w.n[_t0] = _nn
		sm_orienta(_w)
		return true;
	}
	if (_w.h[_b] != 0 || sm_parada(_cb)) return false;
	// se cambian de sitio
	var _g = _w.g[_a], _m = _w.m[_a], _n = _w.n[_a]
	_w.g[_a] = _w.g[_b]; _w.m[_a] = _w.m[_b]; _w.c[_a] = _cb; _w.n[_a] = _w.n[_b]
	_w.g[_b] = _g; _w.m[_b] = _m; _w.c[_b] = _ca; _w.n[_b] = _n
	sm_orienta(_w)
	return true;
}
ed_son = function(_s) { snd3dw_stop(_s); snd3dw_play(_s, 0, false) }
ed_toca = function(_i) {   // un toque en algo que ya está: cada cosa abre su globo, como en SMM2
	var _w = ed_mundo(), _c = _w.c[_i]
	if (_c == "c" && !is_struct(_w.n[_i])) elg_abre(_i)   // sin nivel: directo a elegirlo
	else if (_c != "S" && _c != "P" && _c != "." && _c != "-") { ed_globo = _i; ed_globo_t = current_time; ed_son(snd_panel_open) }
	else if (_c != "S" && _c != "P" && !(_w.g[_i] == "~" && _w.h[_i] == 0)) ed_girar(_i)
}
ed_deshace = function() {
	if (array_length(ed_atras) == 0) { snd3dw_play(snd_back, 0, false); exit }
	var _t = ed_mundo().t
	global.sm_edit = json_parse(array_pop(ed_atras))
	ed_w = min(ed_w, array_length(global.sm_edit.w) - 1)
	if (ed_mundo().t != _t) musica_mapa(ed_mundo().t)
	ed_guarda()
	perro_ladra()   // (scr_deshacer)
}
ed_te = -1            // último entorno elegido, y cuándo
ed_te_t = -9999
ed_tl = array_create(8, undefined)
ed_tn = ["01", "04", "05", "07", "02", "10", "11", "06"]
// ---- De crear a probar y al revés: el mapa se desliza hasta su sitio y las barras se apartan; la claqueta se esconde y sale la otra ----
pase_t = -99999       // cuándo ha empezado
map_jt = 0            // la claqueta de Editar golpeando (en el mapa)
pase_u = function() {   // 0 = como en el editor, 1 = como al jugar
	var _k = clamp((current_time - pase_t) / 400, 0, 1)
	_k = 1 - power(1 - _k, 3)
	return (modo == "mapa") ? _k : 1 - _k;
}
// La claqueta, con los tiempos de la de Crear: se va, espera y vuelve con el otro cartel. _golpe: ms desde que se ha pulsado
claqueta = function(_x, _y, _golpe) {
	var _ms = current_time - pase_t, _r1 = 0, _r2 = 0, _ed = (modo == "editor")
	if (_ms < 417) { _x -= min(84, _ms * 0.72); _ed = !_ed }
	else _x -= max(0, 84 - (_ms - 417) * 0.72)
	if (global.hd && _golpe < 700)
	{
		_r1 = curva(_golpe, [0, 0, 33, 15, 67, 21, 110, 22, 140, 18, 175, 9, 205, 0, 240, 4, 275, 8, 320, 11])
		_r2 = curva(_golpe, [0, 0, 33, -5, 67, -7, 110, -7, 140, -5, 175, -2, 205, 0, 240, -1, 275, -2.5, 320, -4])
	}
	draw_sprite_ext(spr_creator_part, 0, _x, _y, 1, 1, _r1, c_white, 1)
	draw_sprite_ext(_ed ? spr_creator_play : spr_creator_create, clamp(global.idioma, 0, 4), _x, _y, 1, 1, _r2, c_white, 1)
}
ed_abre = function() {
	modo = "editor"
	ed_w = 0
	ed_atras = []
	ed_panel = ""
	ed_elige = -1
	ed_globo = -1
	ed_saca = -1
	ed_saca_va = false
	ed_coge = -1
	ed_traza = -1
	ed_der = false
	ed_jt = 0
	ed_pnl = ""
	ed_pan_ant = ""
	ed_barra = [0, 0, 0]
	ed_barra_v = [0, 0, 0]
	ed_cohete = 0
	ed_arr = -1
	if (is_struct(global.sm_edit)) { if (!sm_vale(global.sm_edit)) global.sm_edit = undefined }
	if (!is_struct(global.sm_edit)) global.sm_edit = (is_struct(global.sm_guardado.edit) && sm_vale(global.sm_guardado.edit)) ? global.sm_guardado.edit : sm_nuevo()
	musica_mapa(global.sm_edit.w[0].t)
}
// ---- Lo que hacen los botones de Crear ----
ed_sub = array_create(11, 0)     // lo que sube cada carta al pasar el ratón
ed_gsub = array_create(18, 0)    // y cada botón de los globos
ed_barra = [0, 0, 0]             // barras escondidas con su pestaña amarilla: izquierda, derecha y arriba
ed_barra_v = [0, 0, 0]
ed_pnl = ""                      // ventana que se ve, aunque se esté cerrando
ed_pan_ant = ""
ed_pnl_abre = true
ed_pnl_t = -9999
ed_goma_f = 0
ed_goma_n = 0
ed_goma_a = 0
ed_humo_t = -9999
ed_jt = 0                        // cuándo se le dio a la claqueta (0 = no)
ed_saca = -1                     // carta de arriba que se está cogiendo
ed_saca_va = false
ed_saca_x = 0
ed_saca_y = 0
ed_der = false                   // se borra con el botón derecho
ed_globo = -1                    // casilla con el globo abierto
ed_globo_t = 0
ed_sua = function(_v, _a) { return global.hd ? _v + (_a - _v) * (1 - power(0.0000001, min(delta_time, 100000) / 1000000)) : _a; }
velo = function(_x1, _y1, _x2, _y2, _r, _som) {   // _som: hacia dónde cae la sombra, como en Crear (1 derecha y abajo, -1 izquierda, 0 solo abajo)
	draw_set_alpha(0.42); draw_set_colour(c_white); px_roundrect(_x1, _y1, _x2, _y2, _r, _r, false)
	draw_set_alpha(35 / 255); draw_set_colour(c_black)
	if (_som == 0) px_caja(_x1, _y2 + 1, _x2 - _x1 + 1, 2)
	else
	{
		var _n = _r / 2, _h = _y2 - _y1 + 1, _c = _n * 2, _bx = (_som > 0) ? _x2 + 1 : _x1   // _bx: el borde de fuera
		var _in = function(_n, _d) { return (_d >= _n) ? 0 : _n - floor(sqrt(max(0, _n * _n - sqr(_n - _d - 0.25))) * 2) / 2; }
		for (var _i = 0; _i < _c + 4; _i++)   // la esquina de arriba, en filas de medio píxel
		{
			var _d = _i / 2, _a = _in(_n, _d), _b = (_d >= 2) ? _in(_n, _d - 2) : 99
			if (_b == 99) continue
			if (_som > 0) px_caja(_bx - _a, _y1 + _d, 2 + _a - _b, 0.5)
			else px_caja(_bx - 2 + _b, _y1 + _d, 2 + _a - _b, 0.5)
		}
		px_caja((_som > 0) ? _bx : _bx - 2, _y1 + _n + 2, 2, _h - _n * 2 - 2)
		for (var _i = 0; _i < _c; _i++)   // la de abajo
		{
			var _d = _i / 2, _a = _in(_n, _d), _b = (_d >= 2) ? _in(_n, _d - 2) : 0
			_d = _h - 0.5 - _d
			_b = _in(_n, _h + 1.5 - _d)
			if (_som > 0) px_caja(_bx - _a, _y1 + _d, 2 + _a - _b, 0.5)
			else px_caja(_bx - 2 + _b, _y1 + _d, 2 + _a - _b, 0.5)
		}
		if (_som > 0) for (var _i = 0; _i < 4; _i++)
		{
			var _b = _in(_n, 1.5 - _i / 2)
			px_caja(_x1 + 2, _y1 + _h + _i / 2, _x2 - _x1 + 1 - _b, 0.5)
		}
	}
	draw_set_alpha(1); draw_set_colour(c_white)
}
ventana = function(_x, _y, _w, _h, _tit, _dcha) {   // ventana de las barras de Crear (_dcha: sale de la barra derecha)
	var _cx = vista_x() + global.vdx, _cy = vista_y() + global.vdy + des_y, _x1 = _cx + _x, _y1 = _cy + _y, _x2 = _x1 + _w, _y2 = _y1 + _h, _yp = _y1 + _h * 0.445
	zona("nada", _x, _y, _w, _h)
	draw_set_alpha(0.22); draw_set_colour(c_black); draw_rectangle(_x1 + (_dcha ? -2 : 1), _y1 + 2, _x2 + (_dcha ? -1 : 2), _y2 + 2, false)
	draw_set_alpha(200 / 255); draw_set_colour(c_white); draw_rectangle(_x1, _y1, _x2 - 1, _y2 - 1, false)
	draw_set_alpha(242 / 255); draw_set_colour(make_colour_rgb(144, 124, 123)); draw_rectangle(_x1, _y1 + 1, _x2 - 1, _y1 + 17, false)
	draw_set_alpha(1); draw_set_colour(c_white); draw_rectangle(_x1, _y1, _x2 - 1, _y1, false); draw_rectangle(_x1, _y1 + 18, _x2 - 1, _y1 + 18, false)
	draw_set_colour(col_osc)
	if (_dcha) draw_rectangle(_x2 - 1, _y1, _x2 - 1, _y2 - 1, false)
	else draw_rectangle(_x1, _y1, _x1, _y2 - 1, false)
	draw_set_colour(make_colour_rgb(253, 207, 0))
	if (_dcha) draw_rectangle(_x1 - 2, _yp, _x1 - 1, _yp + 19, false)
	else draw_rectangle(_x2, _yp, _x2 + 1, _yp + 19, false)
	draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_text(_x1 + _w / 2, _y1 + 8, _tit)
	draw_set_halign(fa_left); draw_set_valign(fa_top)
	draw_sprite(spr_button_close, 0, _x2 - 17, _y1 + 2); zona("panel_x", _x + _w - 18, _y + 1, 18, 17)
	if (hover == "panel_x") esquinas(_x2 - 17, _y1 + 2, 15, 15)
}
cuenta = function(_v, _texto) {   // la cuenta atrás del cohete del editor de niveles
	var _cx = vista_x() + global.vdx, _cy = vista_y() + global.vdy, _a = string_width(_texto) / 2 + 8
	draw_set_colour(col_osc); px_roundrect(_cx + 192 - _a, _cy + 83, _cx + 192 + _a, _cy + 95, 5, 5, false)
	draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_text(_cx + 192, _cy + 88, _texto); draw_set_halign(fa_left); draw_set_valign(fa_top)
	draw_sprite_part(spr_rocket_counter, min(11, floor(_v)), 0, 12, 67, 37, _cx + 192 - 33.5, _cy + 97)
}
pieza_ico = function(_i, _x, _y) {   // icono oficial de 18x20 de cada pieza (spr_mw_pz: 6 por tema, puentes, niveles, casas, tubería, colinas y metas)
	var _t = ed_mundo().t, _f = 56
	if (_i == 1) _f = 75
	else if (_i == 2) _f = 78
	else if (_i == 9) _f = 48 + _t
	else if (_i == 10) _f = 79 + _t
	else if (_i > 2) _f = _t * 6 + _i - 3
	draw_sprite(spr_mw_pz, _f, _x, _y)
}
// Lo que se lleva en la mano (de una casilla o de la barra de arriba)
mano_dibuja = function(_x, _y) {
	var _w = ed_mundo(), _hk = 40 / 48
	if (ed_saca >= 0) { pieza_ico(ed_saca, _x - 9, _y - 10); exit }
	var _hx = _x - 20, _hy = _y - 20, _hc = _w.c[ed_coge]
	if (_hc == "c") sm_nivel_dibuja(_w.n[ed_coge], _w.t, _x, _y, _hk, false)
	else if (_hc != "." && string_pos(_hc, "KLM") > 0) draw_sprite_ext(spr_mw_casa, ord(_hc) - ord("K"), _x, _y, _hk, _hk, 0, c_white, 1)
	else if (_hc == "P") draw_sprite_ext(spr_mw_lugar, 20, _x, _y, _hk, _hk, 0, c_white, 1)
	else if (_hc == "S") draw_sprite_ext(spr_mw_lugar, 22, _x, _y, _hk, _hk, 0, c_white, 1)
	else if (_hc == "G") sm_meta_dibuja(_w, _w.n[ed_coge], _x, _y, _hk)
	else if (_w.h[ed_coge] != 0) draw_sprite_ext(spr_mw_colina, _w.t * 24 + ((_w.h[ed_coge] > 2) ? 12 : 0), _hx, _hy, _hk, _hk, 0, c_white, 1)
	else if (_w.g[ed_coge] == "H") draw_sprite_ext(spr_mw_puente, _w.t * 4 + (((_w.m[ed_coge] & 5) != 0) ? 3 : 1), _hx, _hy, _hk, _hk, 0, c_white, 1)
	else
	{
		draw_sprite_ext(spr_mw_campo, _w.t * 48 + 47, _hx, _hy, _hk, _hk, 0, c_white, 1)
		if (_hc == "-") sm_ruta(_w.t, _w.m[ed_coge], true, _w.g[ed_coge] != "u", _hx, _hy, _hk)
	}
}
ed_pk = function() {   // cuánto está abierta la ventana (medido en la 5.0.0: sale de su botón)
	if (!global.hd) return (ed_panel != "") ? 1 : 0;
	var _t = current_time - ed_pnl_t
	if (ed_pnl_abre) return curva(_t, [0, 0.15, 40, 0.5, 90, 0.85, 140, 0.97, 180, 1]);
	return curva(_t, [0, 0.9, 33, 0.67, 67, 0.3, 100, 0.13, 133, 0.05, 160, 0]);
}
panel_pinta = function() {   // la ventana de la barra: vidas, entorno, mundos o guardar
	des_y = -floor(global.vdy)
	var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy + des_y, _l = floor(global.vdx)
	var _w = ed_mundo(), _nw = array_length(global.sm_edit.w), _x0 = 38 - _l
	if (ed_pnl == "vidas")
	{
		ventana(_x0, 32, 109, 146, txt.vidas, false)
		var _vx = cx + _x0 + 54, _e1 = (hover == "v+"), _e2 = (hover == "v-")
		draw_set_colour(col_osc); draw_triangle(_vx, cy + 56 - _e1 * 1.5, _vx - 9, cy + 67 - _e1 * 1.5, _vx + 9, cy + 67 - _e1 * 1.5, false)
		draw_triangle(_vx, cy + 148 + _e2 * 1.5, _vx - 9, cy + 137 + _e2 * 1.5, _vx + 9, cy + 137 + _e2 * 1.5, false)
		zona("v+", _x0 + 38, 53, 32, 18); zona("v-", _x0 + 38, 133, 32, 18)
		draw_sprite_ext(sprite_j(), 0, _vx, cy + 98, 1, 1, 0, c_white, 1)
		draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_text_transformed(_vx, cy + 121, string(global.sm_edit.vidas), 1.5, 1.5, 0); draw_set_halign(fa_left); draw_set_valign(fa_top)
		boton("panel_ok", _x0 + 23, 157, 62, 15, txt.aceptar, c_white, col_osc)
	}
	else if (ed_pnl == "entorno")
	{
		ventana(_x0, 32, 109, 146, txt.entorno, false)
		for (var _i = 0; _i < 8; _i++)
		{
			// (misma orden que en SMM2: dos columnas de cuatro)
			var _t = ed_orden[_i], _px = _x0 + 10 + (_i mod 2) * 48.8, _py = 63 + (_i div 2) * 26.2, _ns = "e_" + string(_t), _ac = (_w.t == _t)
			if (_ac) { draw_set_colour(col_osc); px_roundrect(cx + _px - 2, cy + _py - 2, cx + _px + 41, cy + _py + 22, 4, 4, false) }
			else { draw_set_alpha(0.25); draw_set_colour(c_black); px_roundrect(cx + _px, cy + _py + 1, cx + _px + 40, cy + _py + 21.5, 3, 3, false); draw_set_alpha(1) }
			// Los dibujos se mueven como en SMM2 (Edit_SceneListBtn): el del mundo y el que se señala; al elegirlo da un botecito
			var _et = (hover == _ns) ? 1.1 : 1, _dt = current_time - ed_te_t
			if (_t == ed_te && _dt < 170) _et *= curva(_dt, [0, 1.1, 50, 0.9, 110, 1.03, 167, 1])
			draw_sprite_ext(spr_mw_tema, _t, cx + _px + 20 - 20 * _et, cy + _py + 10.5 - 10.5 * _et, _et, _et, 0, c_white, 1)
			if (_ac || hover == _ns)
			{
				if (!is_struct(ed_tl[_t])) { ed_tl[_t] = lym_nuevo("Edit_SceneListBtn_" + ed_tn[_t]); if (is_struct(ed_tl[_t])) { lym_pon(ed_tl[_t], "Loop", 0, 1); lym_cambia(ed_tl[_t], "N_LoopIcon_00", 7, 1) } }
				if (is_struct(ed_tl[_t]))
				{
					lym_pon(ed_tl[_t], "Loop", (current_time * 0.06) mod 540, 0)
					lym_dibuja(ed_tl[_t], cx + _px + 20, cy + _py + 10.5, 0.3 * _et, 1, "N_LoopIcon_00")
				}
			}
			zona(_ns, _px - 2, _py - 2, 44, 25)
			if (hover == _ns) esquinas(cx + _px, cy + _py, 40, 21)
		}
	}
	else if (ed_pnl == "mundos")
	{
		ventana(_x0, 32, 307, 95, txt.mundos, false)
		for (var _i = 0; _i < SM_MAX_MUNDOS; _i++)
		{
			var _px = _x0 + 23.2 + 33.6 * _i, _ns = "m_" + string(_i)
			if (_i == ed_arr && ed_arr_m) continue
			if (_i < _nw) mundo_ficha(_i, cx + _px, cy + 75.6)
			else
			{
				draw_set_alpha((_i == _nw) ? 1 : 0.28); draw_set_colour((_i == _nw) ? c_white : make_colour_rgb(94, 62, 46)); px_roundrect(cx + _px, cy + 75.6, cx + _px + 25.4, cy + 98, 4, 4, false); draw_set_alpha(1)
				if (_i == _nw) { draw_set_colour(col_osc); draw_rectangle(cx + _px + 8, cy + 86, cx + _px + 17.5, cy + 87.5, false); draw_rectangle(cx + _px + 12, cy + 82, cx + _px + 13.5, cy + 91.5, false) }
			}
			if (_i <= _nw) zona(_ns, _px, 75.6, 26.4, 23.4)
			if (hover == _ns) esquinas(cx + _px, cy + 75.6, 26.4, 23.4)
		}
		if (ed_arr >= 0 && ed_arr_m) mundo_ficha(ed_arr, mouse_x - 13, mouse_y - 12)
	}
	else if (ed_pnl == "guardar")
	{
		var _ca = (ed_hueco >= 0), _y0 = _ca ? 44 : 60, _x1 = 204 + _l, _azul = make_colour_rgb(40, 110, 210)
		ventana(_x1, _y0, 146, _ca ? 106 : 83.4, txt.gc, true)
		var _bt = _ca ? [["g_cambios", 25, txt.g_cambios, col_osc], ["g_nuevo", 25, txt.g_nuevo, col_osc], ["g_cargar", 17.4, txt.cargar, _azul]] : [["g_nuevo", 28.2, txt.g_nuevo, col_osc], ["g_cargar", 17.4, txt.cargar, _azul]]
		_y0 += 24
		for (var _i = 0; _i < array_length(_bt); _i++)
		{
			var _q = _bt[_i], _bx = cx + _x1 + 7, _h = _q[1], _en = (hover == _q[0])
			draw_set_alpha(0.25); draw_set_colour(c_black); px_roundrect(_bx, cy + _y0 + 1, _bx + 131, cy + _y0 + _h, 4, 4, false); draw_set_alpha(1)
			draw_set_colour(c_white); px_roundrect(_bx, cy + _y0, _bx + 131, cy + _y0 + _h - 1, 4, 4, false)
			draw_set_colour(_q[3]); draw_rectangle(_bx + 2, cy + _y0 + 2, _bx + 5, cy + _y0 + _h - 3, false)
			if (_h > 20) sm_dibuja(global.sm_edit.w[0], _bx + 131 - 2 - (_h - 4) * 1.75, cy + _y0 + 2, (_h - 4) / 192, [0, 0], undefined)
			draw_set_colour(col_osc); draw_set_valign(fa_middle)
			var _es = min(1, ((_h > 20) ? 76 : 118) / string_width(_q[2]))
			draw_text_transformed(_bx + 10, cy + _y0 + _h / 2 - 1.5, _q[2], _es, _es, 0); draw_set_valign(fa_top)
			zona(_q[0], _x1 + 7, _y0, 132, _h)
			if (_en) esquinas(_bx, cy + _y0, 132, _h)
			_y0 += _h + 4.2
		}
	}
	des_y = 0
	draw_set_colour(c_white)
}
// ---- Globos: cada cosa del mapa abre el suyo (BalloonCourseChange, BalloonGoalChange y BalloonPartsChange de SMM2) ----
globo_boton = function(_n, _k, _x, _y, _f, _ac) {   // botón de 21 con su dibujo; el elegido, en marrón. _x,_y: su centro
	ed_gsub[_k] = ed_sua(ed_gsub[_k], (hover == _n) ? 2 : 0)
	var _cx = vista_x() + global.vdx + _x, _cy = vista_y() + global.vdy + _y, _s = ed_gsub[_k]
	draw_set_alpha(0.35); draw_set_colour(c_black); px_roundrect(_cx - 10.5, _cy - 9.5, _cx + 10.5, _cy + 12, 4, 4, false); draw_set_alpha(1)
	draw_set_colour(_ac ? col_osc : c_white); px_roundrect(_cx - 10.5, _cy - 10.5 - _s, _cx + 10, _cy + 10 - _s, 4, 4, false)
	draw_sprite(spr_mw_pz, _f, _cx - 9, _cy - 9.5 - _s - (_ac ? salto_carta() : 0))
	zona(_n, _x - 11, _y - 12, 22.5, 24)
}
globo_mini = function(_n, _x, _y) {   // miniatura del nivel de 43x24
	var _cx = vista_x() + global.vdx + _x, _cy = vista_y() + global.vdy + _y
	if (is_struct(_n)) draw_sprite_part_ext(spr_nm_card_image, online_theme_imagen(_n.t), 3, 0, 68, 38, _cx, _cy, 43.2 / 68, 24.3 / 38, c_white, 1)
	else { draw_set_colour(make_colour_rgb(16, 16, 25)); draw_rectangle(_cx, _cy, _cx + 42.7, _cy + 23.8, false) }
	draw_set_colour(c_white)
}
globo_marco = function(_x, _y, _w, _h, _cab) {
	var _x1 = vista_x() + global.vdx + _x, _y1 = vista_y() + global.vdy + _y
	zona("globo", _x, _y, _w, _h)
	draw_set_alpha(100 / 255); draw_set_colour(c_black); px_roundrect(_x1 + 2, _y1 + 2, _x1 + _w + 3, _y1 + _h + 3, 5, 5, false)
	draw_set_alpha(1); draw_set_colour(c_white); px_roundrect(_x1 - 1, _y1 - 1, _x1 + _w, _y1 + _h, 5, 5, false)
	draw_set_colour(make_colour_rgb(38, 32, 36)); px_roundrect(_x1, _y1, _x1 + _w - 1, _y1 + _h - 1, 4, 4, false)
	if (_cab > 0)
	{
		draw_set_colour(make_colour_rgb(68, 43, 43)); px_roundrect(_x1, _y1, _x1 + _w - 1, _y1 + _cab, 4, 4, false)
		draw_rectangle(_x1, _y1 + _cab - 5, _x1 + _w - 1, _y1 + _cab, false)
	}
	draw_set_colour(c_white)
}
globo_pos = function() { return [EX + (ed_globo mod 7) * 40 + 20, EY + (ed_globo div 7) * 40 + 20]; }
globo_pinta = function() {
	var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, _l = floor(global.vdx), _w = ed_mundo(), _c = _w.c[ed_globo], _n = _w.n[ed_globo]
	var _p = globo_pos(), _an = 200, _al = 85
	if (_c == "G") { _an = 176; _al = 59 }
	else if (_c != "c") { _an = 79; _al = 29 }
	// A la derecha y hacia arriba del punto; si no cabe, por el otro lado
	var _sx = 1, _sy = -1, _x = _p[0] + 12, _y = _p[1] - 11 - _al
	if (_x + _an > 380 + _l) { _sx = -1; _x = _p[0] - 12 - _an }
	if (_y < 3 - floor(global.vdy)) { _sy = 1; _y = _p[1] + 11 }
	_x = clamp(_x, 3 - _l, 380 + _l - _an)
	// El punto y la raya que lo une al globo
	draw_set_colour(c_white)
	px_linea(cx + _p[0], cy + _p[1], cx + _p[0] + 13 * _sx, cy + _p[1] + 14 * _sy)
	globo_marco(_x, _y, _an, _al, (_an > 100) ? 31 : 0)
	px_circulo(cx + _p[0], cy + _p[1], 2.7, false)
	if (_c == "c" || _c == "G")
	{
		globo_mini(_n, _x + 4, _y + 3.6)
		draw_set_halign(fa_center); draw_set_valign(fa_middle)
		draw_set_colour(is_struct(_n) ? c_white : make_colour_rgb(170, 160, 160))
		texto_cabe(cx + _x + 50 + (_an - 54) / 2, cy + _y + 8.4, is_struct(_n) ? _n.n : tr("Sin nivel", "No course", "Sem nível", "Nessun livello", "没有关卡"), _an - 58)
		draw_set_halign(fa_left); draw_set_valign(fa_top)
	}
	if (_c == "c")
	{
		boton("gb_cambia", _x + 130, _y + 16, 62, 12, txt.cambiar, c_white, col_osc)
		var _ac = sm_icono(_n)
		for (var _i = 0; _i < 16; _i++) globo_boton("g_" + string(_i), _i, _x + 14.3 + 24.4 * (_i mod 8), _y + 46 + 24 * (_i div 8), sm_ico_f(_i, _w.t), _ac == _i)
	}
	else if (_c == "G")
	{
		if (is_struct(_n)) boton("gb_quita", _x + 52, _y + 16, 54, 12, txt.borrar, c_white, col_osc)
		boton("gb_cambia", _x + 110, _y + 16, 62, 12, is_struct(_n) ? txt.cambiar : txt.colocar, c_white, col_osc)
		for (var _i = 0; _i < 2; _i++) globo_boton("g_" + string(_i), _i, _x + 137 + 24 * _i, _y + 45, 87 + _i, sm_go(_w) == _i)
	}
	else
		for (var _i = 0; _i < 3; _i++) globo_boton("g_" + string(_i), _i, _x + 15 + 24.5 * _i, _y + 14.5, 75 + _i, ord(_c) - ord("K") == _i)
	draw_set_colour(c_white)
}
// El personaje en el mapa: 0,85 de los dibujos y los pies 3 por debajo del centro del camino, como en su modelo de SMM2
// En los tubos llega al pie, da un saltito al borde y se mete por la boca (alturas y tiempo a ojo)
jug_alza = function() {
	if (salto_t < 0) return 9 * sube
	var _q = salto_t / 16
	return 9 * (salto_a == 1 ? _q : 1 - _q) + 24 * _q * (1 - _q)
}
jug_pinta = function(_bx, _by, _fr, _lado) { draw_sprite_ext(sprite_j(), _fr, _bx + (jx + 0.5) * 40, _by + (jy + 0.5) * 40 + 2.15 * 40 / 48 - jug_alza(), _lado * 0.85 * 40 / 48, 0.85 * 40 / 48, 0, c_white, 1) }
// El bocadillo marrón con el botón A, encima del punto (medidas de SMM2)
bocadillo = function(_x, _y, _txt, _n) {
	draw_set_halign(fa_left); draw_set_valign(fa_middle)
	var _w = 22.5 + string_width(_txt), _x1 = clamp(_x - _w / 2, vista_x() + 2, vista_x() + vista_w() - _w - 2), _y1 = _y - 37.2
	draw_set_colour(make_colour_rgb(86, 33, 31)); px_roundrect(_x1, _y1, _x1 + _w, _y1 + 13.4, 13.4, 13.4, false)
	draw_triangle(_x - 2.3, _y1 + 13, _x + 2.3, _y1 + 13, _x, _y1 + 17.4, false)
	draw_set_colour(make_colour_rgb(255, 214, 72)); draw_circle(_x1 + 6.8, _y1 + 6.7, 5.4, false)
	draw_set_colour(make_colour_rgb(254, 253, 239)); draw_circle(_x1 + 6.8, _y1 + 6.7, 4.6, false)
	draw_set_colour(make_colour_rgb(86, 33, 31)); draw_set_halign(fa_center); draw_text_transformed(_x1 + 6.8 + (global.hd ? 0.85 : 0.5), _y1 + 6.7 + (global.hd ? -0.5 : 0.5), "A", 0.8, 0.8, 0)
	draw_set_colour(c_white); draw_set_halign(fa_left); draw_text(_x1 + 16.5, _y1 + 6.7 + (global.hd ? -0.5 : 0.5), _txt)
	draw_set_valign(fa_top)
	var _zx = _x1 - vista_x() - global.vdx, _zy = _y1 - vista_y() - global.vdy
	zona(_n, _zx, _zy, _w, 17)
	if (hover == _n) esquinas(_x1, _y1, _w, 13.4)
}
editor_dibuja = function() {
	var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, _l = floor(global.vdx), _b = floor(global.vdy)
	var _w = ed_mundo()
	for (var _i = 0; _i < 3; _i++) ed_barra_v[_i] += clamp(ed_barra[_i] - ed_barra_v[_i], -1 / 6, 1 / 6)
	var _u = pase_u(), _ex = lerp(EX, MX, _u), _ey = lerp(EY, MY, _u), _es = 40
	sm_dibuja(_w, cx + _ex, cy + _ey, _es / 48, [2 + ceil(_l / 40), 2 + ceil(_b / 40)], (modo == "mapa") ? est : undefined)
	if (modo == "mapa") jug_pinta(cx + _ex, cy + _ey, 0, 1)
	// Cuadrícula
	draw_set_alpha(0.13 * (1 - _u)); draw_set_colour(c_black)
	for (var _i = -1 - ceil(_l / 40); _i <= 9 + ceil(_l / 40); _i++) draw_rectangle(cx + _ex + _i * _es, cy - _b, cx + _ex + _i * _es + 0.4, cy + 216 + _b, false)
	for (var _i = -1 - ceil(_b / 40); _i <= 5 + ceil(_b / 40); _i++) draw_rectangle(cx - _l, cy + _ey + _i * _es, cx + 384 + _l, cy + _ey + _i * _es + 0.4, false)
	draw_set_alpha(1)
	zona("campo", EX, EY, 280, 160)
	var _mx = mouse_x - cx, _my = mouse_y - cy, _cel = ed_celda(_mx, _my), _mano = (ed_coge >= 0 && _cel != ed_coge) || (ed_saca >= 0 && ed_saca_va)
	if (_cel >= 0 && (hover == "campo" || ed_coge >= 0 || _mano) && ed_elige < 0 && ed_panel == "" && ed_globo < 0)
	{
		draw_set_alpha(0.3); draw_set_colour((ed_goma || ed_der) ? make_colour_rgb(255, 90, 90) : c_white)
		draw_rectangle(cx + EX + (_cel mod 7) * 40, cy + EY + (_cel div 7) * 40, cx + EX + (_cel mod 7) * 40 + 39.5, cy + EY + (_cel div 7) * 40 + 39.5, false)
		draw_set_alpha(1)
	}
	// Con la goma, el borde de alrededor de la pantalla, como en Crear
	if (ed_goma_c)
	{
		ed_goma_a += 0.1
		draw_sprite_stretched_ext(spr_bg_goma_de_borrar, ed_goma_a, vista_x(), vista_y(), vista_w(), vista_h(), make_colour_rgb(150, 150, 150), 1 - _u)   // (más oscuro: el azul de Crear es el del mar)
	}
	else ed_goma_a = 0
	// Las tres barras, como en Crear nivel, con sus pestañas amarillas
	var _dl = _l + max(ed_barra_v[0] * 50, _u * 62), _dr = _l + max(ed_barra_v[1] * 50, _u * 62), _dt = _b + max(ed_barra_v[2] * 33, _u * 48)
	velo(cx - _dl - 6, cy - _dt - 6, cx + 390 + _l, cy + 30.4 - _dt, 1, 0)
	velo(cx - _dl - 8, cy + 32 - _b, cx + 37.8 - _dl, cy + 178.6 + _b, 6, 1)
	velo(cx + 346.4 + _dr, cy + 32 - _b, cx + 392 + _dr, cy + 224 + _b, 6, -1)
	if (ed_goma_c && _u <= 0)
	{
		draw_sprite_ext(spr_minitabs_en, 3, cx + 60 - _dl, cy + 34 - _dt, 1, 1, 0, make_colour_rgb(150, 150, 150), 1)
		draw_set_font(global.font_google); draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_top)
		draw_text(cx + 113 - _dl, cy + 33 - _dt, scr_language(156))
		draw_set_halign(fa_left)
	}
	if (ed_panel == "")
	{
		draw_sprite(spr_expand_panels_left, 0, cx + 38 - _dl, cy + 100); zona("bar_0", 36 - _dl, 98, 10, 27)
		draw_sprite(spr_expand_panels, 0, cx + 341 + _dr, cy + 100); zona("bar_1", 338 + _dr, 98, 10, 27)
		draw_sprite(spr_expand_panels_top, 0, cx + 181, cy + 30 - _dt); zona("bar_2", 178, 28 - _dt, 29, 10)
	}
	// Arriba: lo que se pone en los caminos, con lo que queda, y las piezas. Al pasar el ratón suben, como las cartas
	for (var _i = 0; _i < 11; _i++)
	{
		var _bx = (_i < 3) ? 45.4 + _i * 26.2 : 136.4 + (_i - 3) * 26.2, _ns = "t_" + string(_i), _sel = (ed_tool == _i && !ed_goma)
		ed_sub[_i] = ed_sua(ed_sub[_i], (hover == _ns) ? 2 : 0)
		var _by = 5.5 - _dt - ed_sub[_i], _q = (_i < 3) ? ed_quedan(_i) : 1
		draw_set_alpha(0.3); draw_set_colour(c_black); px_roundrect(cx + _bx, cy + _by + 1, cx + _bx + 20, cy + _by + 21.5, 4, 4, false); draw_set_alpha(1)
		draw_set_colour(_sel ? col_osc : c_white); px_roundrect(cx + _bx, cy + _by, cx + _bx + 20, cy + _by + 20, 4, 4, false)
		pieza_ico(_i, cx + _bx + 1.5, cy + _by + 0.5 - ((_sel && _i < 3) ? salto_carta() : 0))   // solo botan las de fondo blanco
		if (_i < 3)   // cuántos quedan
		{
			draw_set_colour(_sel ? c_white : ((_q > 0) ? col_osc : make_colour_rgb(170, 160, 160))); draw_set_halign(fa_right); draw_set_valign(fa_bottom)
			draw_text(cx + _bx + 20, cy + _by + 22, string(_q)); draw_set_halign(fa_left); draw_set_valign(fa_top)
			if (_q <= 0) { draw_set_alpha(0.35); draw_set_colour(c_black); px_roundrect(cx + _bx, cy + _by, cx + _bx + 20, cy + _by + 20, 4, 4, false); draw_set_alpha(1) }
		}
		zona(_ns, _bx - 2, 2 - _dt, 25, 27)
	}
	// Izquierda: mundo, entorno y vidas. El abierto se vuelve marrón y se une a su ventana
	var _iz = [["mundos", 9.6, 41.2 - _b, 18.6, 18.6], ["entorno", 9.6, 67 - _b, 18.6, 18.6], ["vidas", 6, 92.4 - _b, 27, 14.4]]
	for (var _i = 0; _i < 3; _i++)
	{
		var _q = _iz[_i], _ns = _q[0], _ac = (ed_panel == _ns), _x0 = _q[1] - _dl
		draw_set_alpha(0.3); draw_set_colour(c_black); px_roundrect(cx + _x0, cy + _q[2] + 1, cx + _x0 + _q[3], cy + _q[2] + _q[4] + 1, 4, 4, false); draw_set_alpha(1)
		draw_set_colour(_ac ? col_osc : c_white); px_roundrect(cx + _x0, cy + _q[2], cx + _x0 + _q[3], cy + _q[2] + _q[4], 4, 4, false)
		if (_ac) draw_rectangle(cx + _x0 + _q[3] - 4, cy + _q[2], cx + 38 - _dl, cy + _q[2] + _q[4], false)
		draw_set_colour(_ac ? c_white : col_osc); draw_set_halign(fa_center); draw_set_valign(fa_middle)
		if (_i == 0) draw_text(cx + _x0 + 9.5, cy + _q[2] + 8.2, "M" + string(ed_w + 1))
		else if (_i == 1) draw_sprite(spr_mw_temam, _w.t, cx + _x0 + 1, cy + _q[2] + 1)
		else   // la cabeza y las vidas, dentro de su caja
		{
			draw_sprite_part_ext(sprite_j(), 0, 9, 4, 14, 14, cx + _x0 + 2, cy + _q[2] + 1.6, 0.8, 0.8, c_white, 1)
			draw_set_colour(_ac ? c_white : col_osc); draw_text(cx + _x0 + 20, cy + _q[2] + 6, string(global.sm_edit.vidas))
		}
		draw_set_halign(fa_left); draw_set_valign(fa_top)
		zona(_ns, _x0 - 1, _q[2] - 1, _q[3] + 2, _q[4] + 2)
		if (hover == _ns) esquinas(cx + _x0, cy + _q[2], _q[3], _q[4])
	}
	// La claqueta golpea al darle, igual que la de Crear
	var _gt = (ed_jt > 0) ? current_time - ed_jt : 99999, _jx = cx + 4 - _l - ed_barra_v[0] * 50, _jy = cy + 186 + _b
	claqueta(_jx, _jy, _gt)
	zona("jugar", 4 - _dl, 181 + _b, 42, 34)
	if (hover == "jugar") esquinas(_jx, _jy, 41, 28)
	// Derecha: menú, Mundobot, goma, perrito y cohete, en el sitio que tienen en Crear
	var _x0 = cx + 358 + _dr, _hv = "", _ya = cy - _b, _yb = cy + _b   // en pantallas altas, unos arriba del todo y otros abajo
	draw_sprite(spr_menu, 0, _x0, _ya + 43); zona("menu", 358 + _dr, 43 - _b, 21, 22)
	var _rac = (ed_panel == "guardar")
	draw_set_alpha(0.3); draw_set_colour(c_black); px_roundrect(_x0, _ya + 71, _x0 + 20, _ya + 90, 4, 4, false); draw_set_alpha(1)
	draw_set_colour(_rac ? col_osc : c_white); px_roundrect(_x0, _ya + 70, _x0 + 20, _ya + 89, 4, 4, false)
	if (_rac) draw_rectangle(cx + 349 + _dr, _ya + 70, _x0 + 4, _ya + 89, false)
	draw_sprite(spr_mw_robot, (hover == "robot") ? 1 : 0, _x0 + 0.5, _ya + 73.5); zona("robot", 358 + _dr, 70 - _b, 21, 20)
	if (ed_goma_c)   // la goma elegida (o con el botón derecho apretado) bota
	{
		if (current_time >= ed_goma_n)
		{
			ed_goma_f = 1 - ed_goma_f
			ed_goma_n = current_time + 417
			snd3dw_stop(ed_goma_f ? snd_jump_erase : snd_jump_erase_reverse)
			snd3dw_play(ed_goma_f ? snd_jump_erase_reverse : snd_jump_erase, 0, false)
		}
		draw_sprite(spr_clean_selected, ed_goma_f, _x0, _yb + 129)
	}
	else draw_sprite(spr_clean, 0, _x0, _yb + 129)
	zona("goma", 358 + _dr, 129 + _b, 21, 26)
	draw_sprite(spr_dog, (hover == "deshacer") ? 1 : 0, _x0, _yb + 159); zona("deshacer", 358 + _dr, 159 + _b, 20, 22)
	draw_sprite(spr_rocket_draw, 0, _x0, cy + 184 + _b)
	if (ed_cohete > 0) draw_sprite(spr_rocket_go, floor(ed_cohete) mod 13, _x0, cy + 184 + _b)
	else draw_sprite(spr_rocket, (hover == "cohete") ? 1 : 0, _x0, cy + 184 + _b)
	zona("cohete", 358 + _dr, 184 + _b, 20, 32)
	if (hover == "menu") esquinas(_x0, _ya + 43, 21, 22)
	else if (hover == "robot") esquinas(_x0, _ya + 70, 21, 20)
	else if (hover == "goma") esquinas(_x0, _yb + 129, 21, 26)
	else if (hover == "deshacer") esquinas(_x0, _yb + 159, 20, 22)
	var _ht = (current_time - ed_humo_t) / 60
	if (_ht < 4) draw_sprite(spr_smoke, floor(_ht), _x0 + 2, cy + 192 + _b)
	// La ventana sale de su botón y vuelve a él
	var _k = ed_pk()
	if (ed_pnl != "" && _k > 0)
	{
		if (_k >= 1) panel_pinta()
		else
		{
			var _s = sm_capa(3, function() { panel_pinta() }), _ax = (ed_pnl == "guardar") ? cx + 350 + _l : cx + 38 - _l
			gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
			draw_surface_ext(_s, _ax - (_ax - vista_x()) * _k, vista_y(), vista_w() * _k / surface_get_width(_s), vista_h() / surface_get_height(_s), 0, c_white, 1)
			gpu_set_blendmode(bm_normal)
		}
	}
	if (ed_globo >= 0)   // el globo crece desde el punto en 5 fotogramas
	{
		var _g = clamp((current_time - ed_globo_t) / 83, 0, 1)
		zona("fuera", -500, -500, 2000, 2000)
		if (_g >= 1 || !global.hd) globo_pinta()
		else
		{
			var _s = sm_capa(3, function() { globo_pinta() }), _p = globo_pos(), _e = 0.6 + 0.4 * _g, _a = round(255 * _g), _ax = cx + _p[0], _ay = cy + _p[1]
			gpu_set_blendmode_ext(bm_one, bm_inv_src_alpha)
			draw_surface_ext(_s, _ax - (_ax - vista_x()) * _e, _ay - (_ay - vista_y()) * _e, vista_w() * _e / surface_get_width(_s), vista_h() * _e / surface_get_height(_s), 0, make_colour_rgb(_a, _a, _a), _g)
			gpu_set_blendmode(bm_normal)
		}
	}
	if (_mano && ed_elige < 0) mano_dibuja(mouse_x, mouse_y)
	if (ed_cohete > 0) cuenta(ed_cohete, txt.restablece)
	if (ed_arr >= 0 && !ed_arr_m && ed_arr_t > 20) cuenta((ed_arr_t - 20) * 0.15, txt.borrando)
	if (ed_elige >= 0) elg_dibuja()
	draw_set_colour(c_white)
}
mundo_ficha = function(_i, _x, _y) {
	draw_set_colour((_i == ed_w) ? col_osc : c_white); px_roundrect(_x, _y, _x + 25.4, _y + 22.4, 4, 4, false)
	draw_sprite_part(spr_mw_tema, global.sm_edit.w[_i].t, 8, 5, 23, 11, _x + 1.2, _y + 10)
	draw_set_colour((_i == ed_w) ? c_white : col_osc); draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_text(_x + 13, _y + 4, "M" + string(_i + 1)); draw_set_halign(fa_left); draw_set_valign(fa_top)
}
// El Mundobot, en modo guardar o cargar: se elige la ranura y se vuelve al editor
ed_robot = function(_m) { global.sm_pend_m = _m; ed_guarda(); cambia(function() { ro_abre(); ro_modo = global.sm_pend_m }) }
ed_en_hueco = function(_h) {
	global.sm_guardado.huecos[_h] = sm_copia(global.sm_edit)
	ed_hueco = _h
	ed_guarda()
	ro_boca = 40
	snd3dw_play(snd_aceptar, 0, false)
	scr_toast(0, txt.guardado)
}
// ---- Elegir nivel: Guardabot (los guardados aquí) y Niveles mundiales. La rejilla es la de SMM2 (CourseSelectWindow): 4 por fila ----
elg_loc = []          // archivos del Guardabot
elg_inf = {}          // lo leído de cada uno: { n, a, s, t, ok, sup }
elg_mun = []          // tus niveles publicados (los de los demás no se pueden poner)
elg_pag = 0
elg_pags = 1
elg_sc = 0
elg_sc_v = 0
elg_ini_y = -1        // arrastrando la lista con el dedo
elg_ini_sc = 0
elg_mueve = false
elg_t = 0
elg_abre = function(_i) {
	ed_elige = _i
	elg_t = current_time
	elg_sc = 0
	elg_sc_v = 0
	mensaje = ""
	ed_son(snd_abrir_menu)
	elg_loc = []
	carpeta_niveles()
	var _l = ds_list_create()
	if (IS_WEB) web_index_list(global.directorio, _l)
	else
	{
		for (var _f = file_find_first(global.directorio + "*.swe", 0); _f != ""; _f = file_find_next()) ds_list_add(_l, _f)
		file_find_close()
	}
	for (var _k = 0; _k < ds_list_size(_l); _k++) if (_l[| _k] != ONLINE_TMP_LEVEL) array_push(elg_loc, _l[| _k])
	ds_list_destroy(_l)
	if (online_logged_in()) elg_pide(0)
	else elg_mun = []
}
elg_cierra = function() { ed_elige = -1; cargando = false; mensaje = ""; ed_son(snd_panel_close) }
elg_pide = function(_p) {   // solo los tuyos
	if (_p == 0) { elg_mun = []; elg_pags = 1 }
	elg_pag = _p
	cargando = true
	req_mios = online_request("GET", "/api/levels?sort=recent&size=20&page=" + string(_p) + "&author=" + string(global.online_user), undefined)
}
elg_nombre = function(_f) { return (string_pos(".swe", _f) == string_length(_f) - 3) ? string_copy(_f, 1, string_length(_f) - 4) : _f; }
// Todo en la misma cuadrícula, como en SMM2: primero los del Guardabot y detrás los que tienes publicados
elg_total = function() { return array_length(elg_loc) + array_length(elg_mun); }
elg_lee = function(_f) {   // estilo, tema y autor de un nivel guardado
	var _r = { n: elg_nombre(_f), a: global.online_user, s: 0, t: 0, ok: false, sup: nivel_completado(_f) }
	try
	{
		var _m = file_exists(global.directorio + _f) ? LoadJSONFromFile(global.directorio + _f) : 0
		if (swe_351_es_mapa(_m))
		{
			if (ds_map_exists(_m, "MAIN"))
			{
				var _a = ds_list_find_value(ds_map_find_value(ds_map_find_value(_m, "MAIN"), "AJUSTES"), 0)
				_r.s = real(ds_map_find_value(_a, "apariencia"))
				if (_r.s == 3) _r.s += estilo_3dw_de(_a)
				_r.t = online_theme_index(ds_map_find_value(_a, "entorno"), ds_map_find_value(_a, "modo_noche"))
				if (ds_map_exists(_a, "user")) _r.a = string(ds_map_find_value(_a, "user"))
				_r.ok = true
			}
			ds_map_destroy(_m)
		}
	}
	catch (_e) { show_debug_message("elegir nivel: " + _f) }
	elg_inf[$ _f] = _r
}
elg_filas = function() { return max(30, ceil(elg_total() / 4)); }
elg_tope = function() { return max(0, elg_filas() * 48.6 + 12 - 159); }
elg_cartas = function() {   // las fichas grises del Guardabot, también las vacías
	var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, _n0 = ed_mundo().n[ed_elige], _nl = array_length(elg_loc), _to = elg_total()
	for (var _f = max(0, floor((elg_sc_v - 48) / 48.6)); _f < elg_filas(); _f++) for (var _k = 0; _k < 4; _k++)
	{
		var _i = _f * 4 + _k, _x = 82.4 + _k * 57, _y = 50.4 + _f * 48.6 - elg_sc_v
		if (_y > 202) { _f = 99999; break }
		var _d, _s, _nom = "", _tema = -1, _est = 0, _ac = false, _sup = false, _sub = (_i >= _nl), _hay = (_i < _to)
		if (_hay && !_sub)
		{
			_s = elg_loc[_i]
			_nom = elg_nombre(_s)
			_d = elg_inf[$ _s]
			if (is_struct(_d)) { _tema = _d.ok ? _d.t : -1; _est = _d.s; _sup = _d.sup }
			if (is_struct(_n0)) if (_n0.c == "") _ac = (_n0.f == _s)
		}
		else if (_hay) { _s = elg_mun[_i - _nl]; _nom = _s.name; _tema = _s.theme; _est = _s.style; _sup = true; if (is_struct(_n0)) _ac = (_n0.c == _s.code) }
		var _ns = "l_" + string(_i), _px = cx + _x, _py = cy + _y
		draw_set_colour(_ac ? make_colour_rgb(255, 205, 0) : make_colour_rgb(173, 173, 190)); px_roundrect(_px - 2.6, _py - 2.6, _px + 50.7, _py + 42.6, 1, 1, false)
		draw_set_colour(make_colour_rgb(46, 46, 66)); draw_rectangle(_px, _py, _px + 48, _py + 27, false)
		draw_set_colour(make_colour_rgb(58, 58, 78)); for (var _r = 0; _r < 27; _r += 2) draw_line(_px, _py + _r, _px + 48, _py + _r)
		if (_tema >= 0)
		{
			draw_sprite_part_ext(spr_nm_card_image, online_theme_imagen(_tema), 3, 0, 68, 38, _px, _py, 48 / 68, 27 / 38, c_white, 1)
			draw_sprite_ext(spr_carteles_small, clamp(_est, 0, 5), _px + 1, _py + 1, 0.7, 0.7, 0, c_white, 1)
		}
		if (_sup) draw_sprite_ext(spr_mw_marcas, 0, _px + 4, _py + 23, 0.14, 0.14, 0, c_white, 1)
		if (_hay && _sub) draw_sprite_ext(spr_mw_marcas, 1, _px + 43, _py + 23, 0.14, 0.14, 0, c_white, 1)
		draw_set_colour(c_white); px_roundrect(_px, _py + 29.4, _px + 48, _py + 39.6, 1, 1, false)
		if (!_hay) continue
		draw_set_colour(col_osc); draw_set_halign(fa_center); draw_set_valign(fa_middle)
		texto_cabe(_px + 24, _py + 34 + texto_dy(), elg_corta(_nom, 66), 46)
		draw_set_halign(fa_left); draw_set_valign(fa_top)
		if (_y > 14 && _y < 194) zona(_ns, _x - 2, max(40, _y - 2), 52, min(44, 198 - _y))
		if (hover == _ns) esquinas(_px - 2.6, _py - 2.6, 53, 45)
	}
}
elg_corta = function(_t, _an) {
	if (string_width(_t) <= _an) return _t;
	while (string_length(_t) > 1 && string_width(_t + "...") > _an) _t = string_copy(_t, 1, string_length(_t) - 1)
	return _t + "...";
}
elg_dibuja = function() {
	var cx = vista_x() + global.vdx, cy = vista_y() + global.vdy, _l = floor(global.vdx), _b = floor(global.vdy)
	draw_set_alpha(0.6 * clamp((current_time - elg_t) / 100, 0, 1)); draw_set_colour(c_black); draw_rectangle(cx - _l - 1, cy - _b - 1, cx + 385 + _l, cy + 217 + _b, false); draw_set_alpha(1)
	zona("nada", -500, -500, 2000, 2000)
	elg_sc_v += (elg_sc - elg_sc_v) * 0.35
	// Como en SMM2 (MyWEdit_CourseSelectWindow_00): franja rosada transparente con el título, marco crema y la pantalla azul a rayas
	draw_set_alpha(0.82); draw_set_colour(make_colour_rgb(131, 111, 112)); draw_rectangle(cx + 42, cy + 14, cx + 341.6, cy + 34.8, false); draw_set_alpha(1)
	draw_set_colour(make_colour_rgb(208, 207, 198)); draw_rectangle(cx + 42, cy + 34.8, cx + 341.6, cy + 202, false)
	draw_set_colour(c_white); draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_text(cx + 192, cy + 24 + texto_dy(), txt.elige)
	draw_sprite(spr_button_close, 0, cx + 323, cy + 16); zona("cerrar", 321, 14, 20, 20)
	draw_set_valign(fa_top)
	draw_set_colour(make_colour_rgb(4, 66, 125)); draw_rectangle(cx + 51.6, cy + 39.6, cx + 332.4, cy + 198.4, false)
	draw_set_colour(make_colour_rgb(25, 86, 147)); for (var _r = 40; _r < 198; _r += 2) draw_line(cx + 51.6, cy + _r, cx + 332.4, cy + _r)
	recorte(3, cx + 51.6, cy + 40, 268, 158, function() { elg_cartas() })
	if (hover == "cerrar") esquinas(cx + 323, cy + 16, 16, 16)
	var _to = elg_tope(), _al = max(14, 145 * 159 / (_to + 159)), _yb = cy + 46.6 + (145 - _al) * clamp(elg_sc_v / _to, 0, 1)
	draw_set_colour(make_colour_rgb(78, 98, 151)); px_roundrect(cx + 324, cy + 46.6, cx + 325.8, cy + 191.6, 1, 1, false)
	draw_set_colour(make_colour_rgb(173, 178, 217)); px_roundrect(cx + 324, _yb, cx + 325.8, _yb + _al, 1, 1, false)
	if (elg_total() == 0)
	{
		// Todavía no hay ninguno: todo apagado y el Guardabot lo dice
		draw_set_alpha(0.55); draw_set_colour(c_black); draw_rectangle(cx + 51.6, cy + 39.6, cx + 332.4, cy + 198.4, false); draw_set_alpha(1)
		if (cargando) draw_sprite_ext(spr_load_image, 1, cx + 192, cy + 119, 1, 1, -current_time * 0.36, c_white, 1)
		else
		{
			draw_set_colour(make_colour_rgb(56, 55, 72)); px_roundrect(cx + 98, cy + 103, cx + 286, cy + 135, 4, 4, false)
			draw_set_colour(make_colour_rgb(255, 255, 0)); draw_set_halign(fa_left); draw_set_valign(fa_middle)
			texto_cabe(cx + 106, cy + 114 + texto_dy(), tr("No hay ningún nivel disponible.", "There are no courses available.", "Não há níveis disponíveis.", "Non ci sono livelli disponibili.", "没有可用的关卡。"), 146)
			texto_cabe(cx + 106, cy + 125 + texto_dy(), tr("Crea uno y guárdalo.", "Please make and save a course.", "Cria um e guarda-o.", "Creane uno e salvalo.", "请先制作并保存一个关卡。"), 146)
			draw_sprite_ext(spr_robot, (current_time div 1500) mod 2, cx + 259, cy + 105, 1.1, 1.1, 0, c_white, 1)
			draw_set_valign(fa_top)
		}
	}
	draw_set_halign(fa_left)
	draw_set_colour(c_white)
}
elg_pon = function(_i) {   // el nivel tocado va a su casilla
	var _nl = array_length(elg_loc), _w = ed_mundo(), _n0 = _w.n[ed_elige], _dib = -1, _s = (_i < _nl) ? elg_loc[_i] : elg_mun[_i - _nl]
	if (is_struct(_n0)) if (variable_struct_exists(_n0, "i")) _dib = _n0.i   // el dibujo que tuviera se queda
	ed_apunta()
	if (_i < _nl)
	{
		if (!is_struct(elg_inf[$ _s])) elg_lee(_s)
		var _d = elg_inf[$ _s]
		if (!_d.ok) { array_pop(ed_atras); ed_son(snd_wrong); exit }
		_w.n[ed_elige] = { c: "", f: _s, n: _d.n, a: _d.a, s: _d.s, t: _d.t, i: _dib }
	}
	else _w.n[ed_elige] = { c: _s.code, n: _s.name, a: _s.author, s: _s.style, t: _s.theme, i: _dib }
	ed_guarda()
	ed_elige = -1
	mensaje = ""
	ed_son(snd_colocar_objectos)
}
elg_paso = function(mx, my, clic) {
	// Se va leyendo un nivel guardado por paso, solo de los que se ven
	var _l = elg_loc, _p = max(0, floor(elg_sc_v / 48.6) * 4)
	for (var _i = _p; _i < min(array_length(_l), _p + 20); _i++) if (!is_struct(elg_inf[$ _l[_i]])) { elg_lee(_l[_i]); break }
	if (online_logged_in() && !cargando && elg_pag < elg_pags - 1 && elg_sc > elg_tope() - 60) elg_pide(elg_pag + 1)
	var _to = elg_tope()
	elg_sc = lista_rueda("elg", elg_sc, (mouse_wheel_down() - mouse_wheel_up()) * 48.6, _to)
	if (elg_ini_y >= 0)
	{
		if (abs(my - elg_ini_y) > 5) elg_mueve = true
		if (elg_mueve) elg_sc = elg_ini_sc - (my - elg_ini_y)
	}
	elg_sc = clamp(elg_sc, 0, _to)
	if (keyboard_check_pressed(vk_escape)) { elg_cierra(); exit }
	if (clic)
	{
		if (hover == "cerrar") { elg_cierra(); exit }
		if (dentro(mx, my, 51, 40, 282, 158)) { elg_ini_y = my; elg_ini_sc = elg_sc; elg_mueve = false }
	}
	// Se elige al soltar, para poder arrastrar la lista con el dedo
	if (elg_ini_y >= 0 && !mouse_check_button(mb_left))
	{
		elg_ini_y = -1
		if (!elg_mueve && string_copy(hover, 1, 2) == "l_")
		{
			var _q = real(string_delete(hover, 1, 2))
			if (_q < elg_total()) elg_pon(_q)
		}
	}
}

// ================= MUNDOBOT =================
ro_hueco = -1         // hueco abierto (-1 = ninguno)
ro_boca = 0
ro_sel = 0
ro_t = current_time
ro_modo = ""          // "" gestionar, "guardar" o "cargar" (desde el editor)
ro_abre = function() { modo = "robot"; ro_modo = ""; ro_hueco = -1; ro_t = current_time; pon_musica(snd_guardabot) }

// ================= PARTIDA =================
est = undefined       // { abre, hecho } del mundo en el que se está
jx = 0; jy = 0        // el jugador, en casillas de 48
jd = 2                // hacia dónde mira
jpaso = 0
jquieto = 0           // lo que lleva parado, y el bailecito que hace mientras espera
jbaile = -1
jbaile_t = 0
tubo_t = -1    // en un tubo del mapa: fotograma por el que va (0-29 entra, 30-59 sale)
tubo_i = 0
sube = 0       // 1: encima del borde de un tubo
salto_t = -1   // fotograma del saltito, y si es para subir (1) o para bajar (0)
salto_a = 0
hud = undefined       // el marcador de arriba (MyWEdit_PlayScene de SMM2)
lym_ini()
cola = []             // casillas que le quedan por andar
espera_jugar = -1
nivel_va = undefined
muestra = 0           // cartel "Mundo n" al empezar
sm_gusta = false
sm_likes = 0
jsuelta = false   // al llegar a una casilla hay que soltar la flecha para seguir
jugar_mundo = function(_dat, _cod, _origen, _autor) {
	global.sm_dat = _dat
	global.sm_cod = _cod
	global.sm_origen = _origen
	global.sm_autor = _autor
	modo = "titulo"
	musica_mapa(_dat.w[0].t)
}
mapa_calcula = function() {
	var _p = global.sm_prog, _w = global.sm_dat.w[_p.w]
	est = { abre: sm_alcance(_w, _p.hecho[_p.w]), hecho: _p.hecho[_p.w] }
	if (_p.pos < 0)
		for (var _i = 0; _i < 28; _i++) if (_w.c[_i] == "S") _p.pos = _i
	jx = _p.pos mod 7
	jy = _p.pos div 7
	cola = []
	salto_t = -1
	sube = (_p.pos >= 0 && _w.c[_p.pos] == "P") ? 1 : 0
}
al_mapa = function() {
	modo = "mapa"
	mapa_calcula()
	muestra = (global.sm_origen == "editor") ? 0 : 110   // probando desde Crear mundos se entra directo, como en Crear
	cargando = false
	mensaje = ""
	espera_jugar = -1
	musica_mapa(global.sm_dat.w[global.sm_prog.w].t)
}
empieza = function(_nueva) {
	var _p = _nueva ? undefined : sm_leer_partida(global.sm_cod, global.sm_dat)
	if (!is_struct(_p)) _p = sm_prog_nuevo(global.sm_dat)
	global.sm_prog = _p
	global.lives = _p.vidas
	sm_guardar_partida()
	cambia(al_mapa)
}
anda = function(_d) {   // echa a andar hacia un lado hasta la siguiente parada o cruce
	var _w = global.sm_dat.w[global.sm_prog.w], _a = global.sm_prog.pos
	cola = []
	jd = _d
	for (var _n = 0; _n < 28; _n++)
	{
		if (!sm_pasa(_w, _a, _d)) break
		var _b = sm_lado(_a, _d)
		if (!est.abre[_b]) break
		array_push(cola, _b)
		if (sm_para(_w, _b)) break
		var _o = (_d + 2) mod 4, _sal = 0, _sig = -1
		for (var _k = 0; _k < 4; _k++) if (_k != _o && sm_pasa(_w, _b, _k)) { _sal++; _sig = _k }
		if (_sal != 1) break
		_a = _b
		_d = _sig
	}
}
va_a = function(_z) {   // al tocar una casilla: el camino más corto por lo abierto
	var _w = global.sm_dat.w[global.sm_prog.w], _s = global.sm_prog.pos
	if (_z == _s || !est.abre[_z]) exit
	var _de = array_create(28, -1), _q = [_s]
	_de[_s] = _s
	for (var _h = 0; _h < array_length(_q); _h++)
	{
		var _a = _q[_h]
		if (_a != _s && sm_nivel(_w.c[_a]) && is_struct(_w.n[_a]) && !est.hecho[_a]) continue
		if (_a != _s && sm_casa(_w.c[_a]) && !est.hecho[_a]) continue
		for (var _d = 0; _d < 4; _d++)
		{
			if (!sm_pasa(_w, _a, _d)) continue
			var _b = sm_lado(_a, _d)
			if (_de[_b] >= 0 || !est.abre[_b]) continue
			_de[_b] = _a
			array_push(_q, _b)
		}
	}
	if (_de[_z] < 0) exit
	var _r = []
	while (_z != _s) { array_insert(_r, 0, _z); _z = _de[_z] }
	for (var _i = 0; _i < array_length(_r); _i++) if (sm_parada(_w.c[_r[_i]]) && _w.c[_r[_i]] != "S") { array_resize(_r, _i + 1); break }   // las casillas vacías se las salta; donde hay algo se para y hay que volver a darle
	cola = _r
}
usa = function() {   // Jugar / Entrar en la casilla en la que se está
	var _p = global.sm_prog, _w = global.sm_dat.w[_p.w], _c = _w.c[_p.pos]
	if (sm_nivel(_c))
	{
		nivel_va = _w.n[_p.pos]
		if (!is_struct(nivel_va)) exit
		if (nivel_va.c == "")   // un nivel del Guardabot: se copia y a jugar
		{
			carpeta_niveles()
			var _a = global.directorio + nivel_va.f, _ok = false
			if (file_exists(_a)) if (nivel_incluido(_a)) _ok = nivel_se_lee(global.directorio + ONLINE_TMP_LEVEL)
			if (!_ok) { ed_son(snd_wrong); scr_toast(1, tr("Ese nivel ya no está en el Guardabot", "That course is no longer in Coursebot", "Esse nível já não está no Guardabot", "Quel livello non è più nel Coursebot", "该关卡已不在关卡机器人中")); exit }
			snd3dw_play(snd_mwc_entra, 0, false)
			cargando = false
			espera_jugar = 60
			exit
		}
		cargando = true
		mensaje = ""
		req_nivel = online_request("GET", "/api/levels/" + nivel_va.c + "/data?play=1", undefined)
	}
	else if (_c == "P")
	{
		for (var _i = 0; _i < 28; _i++)
			if (_w.c[_i] == "P" && _i != _p.pos)
			{
				snd3dw_play(snd_mwc_tubo, 0, false)
				tubo_t = 0
				tubo_i = _i
				jd = 2
				jbaile = -1
				jquieto = 0
				break
			}
	}
	else if (string_pos(_c, "KLM") > 0 && !est.hecho[_p.pos])
	{
		snd3dw_play(snd_mwc_casa, 0, false)
		mg_n = ord(_c) - ord("K")
		mg_empieza()   // sale encima del mapa, sin cambiar de pantalla
	}
}
al_nivel = function() {
	var _s = nivel_va
	global.levelguardabot = ONLINE_TMP_LEVEL
	global.level_g = 1
	global.online_return = 1
	global.nm_play = 1
	global.dsm = 1
	global.sm_activo = 1
	global.sf_activo = 0
	global.sf_resultado = ""
	global.lives = global.sm_prog.vidas
	global.level_name = _s.n
	global.author = _s.a
	global.level_id = _s.c
	global.number_like = 0
	global.intentos = "0"
	global.tag1_pub = "---"
	global.tag2_pub = "---"
	global.record = "0"
	global.ms = 0
	global.ms_check = 0
	global.style_course = _s.s
	global.nm_voto = 0
	pon_musica(-1)
	room_goto(rm_guardabot_play)
}
sal_partida = function() {
	sm_guardar_partida()
	global.sm_activo = 0
	if (global.sm_origen == "editor") { var _wa = global.sm_prog.w; ed_abre(); ed_w = min(_wa, array_length(global.sm_edit.w) - 1); musica_mapa(ed_mundo().t) }
	else if (global.sm_origen == "robot") ro_abre()
	else { modo = "lista"; pon_musica(-1); musica_menus(); if (array_length(lista) == 0) pide_lista() }
}

// ================= MINIJUEGOS DE LAS CASAS DE TOAD =================
mg_n = 0
mg = undefined
mg_empieza = function() {
	modo = "casa"
	pon_musica(-1)
	mg = { s: undefined, t: 0, fase: 0, premio: 0, x: [0, 384, 768], v: [7, -9, 11], meta: [-1, -1, -1], para: 0, inf: 0, golpe: 0, bola: 0, fallos: 0, bx: 0, by: 0, bt: 0, tipo: 0, salto: -1, cogidas: 0, sale: false, t2: 0, son: [] }
	for (var _i = 0; _i < 3; _i++) mg.x[_i] = irandom(1151)
}
// Los menús de las casas son los de SMM2 (MyWEdit_Minigame_00, 01 y 02), con sus animaciones
mg_monta = function() {
	var _n = ["MyWEdit_Minigame_00", "MyWEdit_Minigame_01", "MyWEdit_Minigame_02"], _s = lym_nuevo(_n[mg_n])
	if (!is_struct(_s)) exit
	mg.s = _s
	_s.tx = { T_Rule_00: txt.reglas[mg_n], T_Guide_00: txt.acciones[mg_n], T_BallNum_00: "3", T_Pitch_00: "", T_PitchSpeed_00: "", T_PitchSpeedUnit_00: "km/h" }
	lym_pon(_s, "TypeCharacter", global.jugador, 0)
	if (mg_n == 1) lym_pon(_s, "Loop", 0, 1)
	if (mg_n == 2) lym_pon(_s, "RotationBall", 0, 1)
	lym_pon(_s, "In", 0, 1)
	var _m = [snd_mwc_mus0, snd_mwc_mus1, snd_mwc_mus2]
	pon_musica(_m[mg_n])
	if (mg_n == 0) snd3dw_play(snd_mwc_giro, 0, true)   // el ruidito en bucle de las tiras girando
	if (mg_n == 2) mg.son = [[179, snd_mwc_turno]]
}
// Lo que tiene que sonar más tarde: [cuándo, sonido]
mg_suena = function() {
	for (var _i = 0; _i < array_length(mg.son); _i++) if (mg.son[_i][0] == mg.t) { snd3dw_stop(mg.son[_i][1]); snd3dw_play(mg.son[_i][1], 0, false) }
}
mg_acaba = function(_premio) {
	mg.fase = 9
	mg.t = 0
	mg.premio = _premio
	if (_premio > 0)
	{
		lym_pon(mg.s, "TypeSuccess", (_premio == 1) ? 0 : ((_premio == 3) ? 1 : 2), 0)
		if (mg_n == 1 && _premio == 5) lym_pon(mg.s, "TypeExtra", irandom(3), 0)
		lym_pon(mg.s, "Success", 0, 1)
		if (mg_n == 0) { snd3dw_play(snd_mwc_bien, 0, false); mg.son = [[80, snd_mwc_para]] }
		else if (mg_n == 1) { snd3dw_play(snd_mwc_globo, 0, false); snd3dw_play(snd_mwc_fuegos, 0, false); mg.son = [] }
		else { snd3dw_play(snd_mwc_aplauso, 0, false); mg.son = [[40, snd_mwc_para]] }
	}
	else
	{
		lym_pon(mg.s, "Fail", 0, 1)
		// al perder: en la ruleta se abre la puerta y suena el fallo; en la otra se abre, la voz y el portazo
		mg.son = (mg_n == 2) ? [[60, snd_mwc_para], [120, snd_mwc_fallo], [200, snd_mwc_puerta]] : [[45, snd_mwc_para], [180, snd_mwc_mal]]
	}
	lym_pon(mg.s, "OutGuide", 0, 1)
	var _p = global.sm_prog
	_p.hecho[_p.w][_p.pos] = true
	sm_guardar_partida()
}
mg_boton = function() {
	if (mg.fase != 1) exit
	if (mg_n == 0)
	{
		// se para la tira y encaja en el dibujo que le viene (cada uno mide 384)
		if (mg.para >= 3) exit
		var _i = mg.para
		mg.meta[_i] = ((mg.v[_i] > 0) ? ceil(mg.x[_i] / 384) : floor(mg.x[_i] / 384)) * 384
		mg.para++
		snd3dw_play(snd_mwc_tira, 0, false)
	}
	else if (mg_n == 1)
	{
		var _q = ["MarioPump", "LuigiPump", "KinopioPump", "KinopicoPump"], _a = mg.inf div 8
		mg.inf++
		mg.golpe = 6
		lym_pon(mg.s, _q[global.jugador], 0, 1)
		var _b = mg.inf div 8, _so = [snd_mwc_bomba0, snd_mwc_bomba1, snd_mwc_bomba2, snd_mwc_bomba3]
		snd3dw_stop(snd_mwc_hincha)
		snd3dw_play(snd_mwc_hincha, 0, false)
		if (_b != _a) { snd3dw_play(_so[min(3, _a)], 0, false); lym_pon(mg.s, "PumpKH_0" + string(min(_b, 5) - 1), 0, 1) }
		if (mg.inf >= 40) { mg.fase = 2; mg.t2 = 0 }
	}
	else if (mg.salto < 0)
	{
		var _q = ["MarioJump", "LuigiJump", "KinopioJump", "KinopicoJump"]
		mg.salto = 0
		lym_pon(mg.s, _q[global.jugador], 0, 1)
		snd3dw_play(snd_mwc_salto, 0, false)
	}
}
mg_paso = function(_pulsa) {
	if (!is_struct(mg.s)) { mg_monta(); exit }
	var _s = mg.s
	mg.t++
	lym_paso(_s)
	mg_suena()
	if (mg.golpe > 0) mg.golpe--
	if (mg.fase == 9)
	{
		if (mg.sale) { if (lym_acaba(_s, "Out")) { modo = "mapa"; musica_mapa(global.sm_dat.w[global.sm_prog.w].t); mapa_calcula() } exit }
		// las vidas suenan una a una cuando el jugador las coge
		if (mg.premio > 0) { var _ini = [90, 50, 40], _k = mg.t - _ini[mg_n]; if (_k >= 0 && _k < mg.premio * 30 && _k mod 30 == 0) { snd3dw_stop(snd_mwc_vida); snd3dw_play(snd_mwc_vida, 0, false); sm_vida_extra(1) } }
		if (lym_acaba(_s, (mg.premio > 0) ? "Success" : "Fail")) { mg.sale = true; lym_pon(_s, "Out", 0, 1) }
		exit
	}
	if (mg.fase == 0)
	{
		if (mg_n == 0) mg_tiras()
		if (lym_acaba(_s, "In")) { mg.fase = 1; mg.t = 0; mg.bt = -1; lym_pon(_s, "InGuide", 0, 1) }
		exit
	}
	if (_pulsa) mg_boton()
	if (mg_n == 0)
	{
		mg_tiras()
		if (mg.para >= 3 && mg.x[0] == mg.meta[0] && mg.x[1] == mg.meta[1] && mg.x[2] == mg.meta[2])
		{
			// 0 estrella, 1 champiñón, 2 flor
			var _q = [0, 0, 0], _pr = [5, 1, 3], _tp = [2, 0, 1]
			for (var _i = 0; _i < 3; _i++) _q[_i] = (((round(mg.meta[_i] / 384)) mod 3) + 3) mod 3
			if (_q[0] == _q[1] && _q[1] == _q[2]) mg_acaba(_pr[_q[0]])
			else
			{
				lym_pon(_s, "FailT", _tp[_q[0]], 0); lym_pon(_s, "FailC", _tp[_q[1]], 0); lym_pon(_s, "FailB", _tp[_q[2]], 0)
				mg_acaba(0)
			}
		}
	}
	else if (mg_n == 1)
	{
		if (mg.fase == 2)   // el último hinchón: crece, revienta y sale el premio
		{
			mg.t2++
			if (mg.t2 >= 12) { mg_acaba((mg.t < 360) ? 5 : ((mg.t < 480) ? 3 : 1)) }
		}
	}
	else mg_bolas()
}
mg_tiras = function() {   // las tres tiras de la ruleta
	var _l = [["P_StarT_00", "P_FlowerT_00", "P_KinokoT_00"], ["P_StarC_00", "P_FlowerC_00", "P_KinokoC_00"], ["P_StarB_00", "P_FlowerB_00", "P_KinokoB_00"]]
	for (var _i = 0; _i < 3; _i++)
	{
		if (mg.meta[_i] != -1)
		{
			if (mg.x[_i] != mg.meta[_i])
			{
				mg.x[_i] += clamp(mg.meta[_i] - mg.x[_i], -40, 40)
				if (mg.x[_i] == mg.meta[_i]) { snd3dw_stop(snd_mwc_encaja); snd3dw_play(snd_mwc_encaja, 0, false); if (_i == 2) snd3dw_stop(snd_mwc_giro) }
			}
		}
		else mg.x[_i] = (mg.x[_i] + mg.v[_i] + 1152) mod 1152
		for (var _j = 0; _j < 3; _j++) lym_cambia(mg.s, _l[_i][_j], 0, (((_j * 384 + mg.x[_i] + 576) mod 1152) + 1152) mod 1152 - 576)
	}
}
mg_bolas = function() {   // el cañón dispara tres bolas a la casa: saltando se cogen
	var _s = mg.s, _ang = (mg.tipo == 3) ? 30 : 0
	if (mg.salto >= 0) { mg.salto++; if (mg.salto > 20) mg.salto = -1 }
	if (mg.bt == -1)   // siguiente bola
	{
		if (mg.bola >= 3) { var _pr = [0, 1, 3, 5]; mg_acaba(_pr[mg.cogidas]); exit }
		var _kmh = [140, 96, 110, 120, 160]
		mg.tipo = irandom(4)
		_ang = (mg.tipo == 3) ? 30 : 0
		lym_quita(_s, "OutBallMiss"); lym_quita(_s, "OutBallCatch"); lym_quita(_s, "Pitching_00"); lym_quita(_s, "Pitching_01"); lym_quita(_s, "OutPitch"); lym_quita(_s, "PitchingStart_00"); lym_quita(_s, "PitchingStart_01")
		_s.tx.T_Pitch_00 = txt.bolas[mg.tipo]
		_s.tx.T_PitchSpeed_00 = string(_kmh[mg.tipo])
		_s.tx.T_BallNum_00 = string(3 - mg.bola)
		lym_cambia(_s, "N_ProgramBall_00", 0, 0)
		lym_cambia(_s, "N_ProgramBall_00", 1, 0)
		lym_pon(_s, "PitchingAngle", _ang, 0)
		lym_pon(_s, "InPitch", 0, 1)
		snd3dw_play(snd_mwc_falta, 0, false)
		mg.bt = -120 - irandom(50)
	}
	mg.bt++
	if (mg.bt == -30) lym_pon(_s, (mg.tipo == 4) ? "PitchingStart_01" : "PitchingStart_00", 0, 1)
	if (mg.bt < 0) { if (mg.bt == -1) mg.bt = 0; else exit }
	if (mg.bt == 0)
	{
		var _so = [snd_mwc_bola_media, snd_mwc_bola_lenta, snd_mwc_bola_lenta_c, snd_mwc_bola_media_c, snd_mwc_bola_rapida]
		lym_pon(_s, (mg.tipo == 4) ? "Pitching_01" : "Pitching_00", 0, 1)
		snd3dw_play(_so[mg.tipo], 0, false)
		mg.bt = 1
	}
	if (mg.bt >= 1000)   // ya se ha cogido o ha dado en la casa
	{
		if (mg.bt > 1100) mg.bt = -1
		exit
	}
	var _vel = [11.7, 8, 9.2, 10, 13.3], _dx = -mg.bt * _vel[mg.tipo], _dy = 0
	if (mg.tipo == 2) _dy = 16 * sin(mg.bt / 4)
	if (mg.tipo == 3) _dy = 140 * sin(pi * clamp(-_dx / 760, 0, 1))
	lym_cambia(_s, "N_ProgramBall_00", 0, _dx * dcos(_ang) - _dy * dsin(_ang))
	lym_cambia(_s, "N_ProgramBall_00", 1, _dx * dsin(_ang) + _dy * dcos(_ang))
	var _jug = [-250, -180, -110, -40], _bx = 440 + _dx, _al = 0
	if (mg.salto >= 0) _al = (mg.salto <= 12) ? 143 * sin(pi / 2 * mg.salto / 12) : 143 * (1 - sqr((mg.salto - 12) / 8))
	if (abs(_bx - _jug[global.jugador]) < 38 && _al > 62)
	{
		mg.cogidas++
		mg.bola++
		mg.bt = 1000
		lym_pon(_s, "OutBallCatch", 0, 1)
		lym_pon(_s, "OutPitch", 0, 1)
		snd3dw_play(snd_mwc_coge2, 0, false)
	}
	else if (_bx < -350)
	{
		mg.fallos++
		mg.bola++
		mg.bt = 1000
		lym_pon(_s, string(mg.fallos) + "Miss", 0, 1)
		lym_pon(_s, "OutBallMiss", 0, 1)
		lym_pon(_s, "OutPitch", 0, 1)
		snd3dw_play(snd_mwc_golpe, 0, false)
	}
}
// Mapa con el jugador y el marcador, para el mapa y para detrás de las casas
mapa_pinta = function(_cx, _cy, _l, _b) {
	var _p = global.sm_prog, _w = global.sm_dat.w[_p.w]
	sm_dibuja(_w, _cx + MX, _cy + MY, 40 / 48, [2 + ceil(_l / 40), 2 + ceil(_b / 40)], est)
	var _an = (array_length(cola) > 0 && salto_t < 0 && sube == 0), _t = floor(jpaso), _fr = 0
	if (_an && (jd == 0 || jd == 2) && (_w.h[_p.pos] == 2 || _w.h[_p.pos] == 4 || _w.h[cola[0]] == 2 || _w.h[cola[0]] == 4)) _fr = 42 + ((_t div 8) mod 2)   // trepando
	else if (_an)
	{
		// los tiempos de sus animaciones: de lado 9 fotogramas; de frente y de espaldas, 19
		var _q = _t mod 19, _pi = (_q < 6) ? 0 : ((_q < 10) ? 1 : ((_q < 16) ? 2 : 1))
		if (jd == 0) _fr = 8 + _pi
		else if (jd == 2) _fr = 5 + _pi
		else _fr = ((_t mod 9) < 6) ? 3 : 4
	}
	else if (tubo_t >= 0)   // dokan_in y dokan_out: el primer dibujo 10 fotogramas y los demás 2 cada uno
	{
		var _q = tubo_t mod 30, _n = (_q < 10) ? 0 : (_q - 10) div 2 + 1
		if (tubo_t >= 30) _n = 10 - _n
		_fr = (_n < 10) ? 32 + _n : -1   // (el último está vacío)
	}
	else if (espera_jugar > 0) _fr = (espera_jugar > 50) ? 0 : 31   // entra en el nivel con el puño en alto
	else if (jbaile == 0) { var _q = jbaile_t mod 120; _fr = (_q < 55) ? 44 + ((_q div 5) mod 4) : 29 }
	else if (jbaile == 1) _fr = 48 + (jbaile_t div 10) mod 6
	else if (jbaile == 2) { var _q = jbaile_t mod 60; _fr = (_q < 10) ? 50 : ((_q < 12) ? 51 : ((_q < 30) ? 52 : ((_q < 40) ? 51 : ((_q < 42) ? 50 : 49)))) }
	if (_fr >= 0) jug_pinta(_cx + MX, _cy + MY, _fr, (jd == 3 && _an) ? -1 : 1)
	if (!is_struct(hud))
	{
		hud = lym_nuevo("MyWEdit_PlayScene_00")
		if (!is_struct(hud)) { hud = undefined; exit }
		hud.izq = true
		lym_pon(hud, "TypeMember", 0, 0)
		lym_pon(hud, "Type", 0, 0)
		lym_pon(hud, "TypeCharacter", global.jugador, 0)
		lym_pon(hud, "In", 10, 0)
	}
	var _m = txt.mundo + " " + string(_p.w + 1), _z = string(_p.vidas), _o = string_add_zeros(global.coins mod 100, 2)
	hud.tx = { T_WorldNum_00: _m, T_WorldNumSh_00: _m, T_MW_ZX_00: "x", T_MW_ZXSh_00: "x", T_MW_CX_00: "x", T_MW_CXSh_00: "x", T_MW_Zanki_00: _z, T_MW_ZankiSh_00: _z, T_MW_Coin_00: _o, T_MW_CoinSh_00: _o }
	lym_dibuja(hud, _cx + 192 - _l, _cy + 108 - _b, 0.3, 1, "")
}

// ================= AL ENTRAR =================
// (la canción de los menús sigue sonando si se va a la lista: es la misma)
if (is_struct(global.sm_dat) && global.sm_activo)
{
	snd3dw_stop(snd_super_experto)
	// Vuelta de un nivel
	global.sm_activo = 0
	var _res = global.sf_resultado, _p = global.sm_prog
	global.sf_resultado = ""
	if (_res == "superado")
	{
		_p.vidas = global.lives
		_p.hecho[_p.w][_p.pos] = true
		if (global.sm_dat.w[_p.w].c[_p.pos] == "G")
		{
			if (_p.w < array_length(global.sm_dat.w) - 1) { _p.w++; _p.pos = -1 }
			else
			{
				_p.fin = true
				if (global.sm_origen == "net") req_pub = online_request("POST", "/api/worlds/" + global.sm_cod + "/clear", {})
			}
		}
	}
	sm_guardar_partida()
	if (_p.fin) { modo = "fin"; t0 = current_time; pon_musica(snd_mw_night) }
	else { al_mapa(); if (_res == "superado") snd3dw_play(snd_mwc_camino, 0, false) }
}
else
{
	var _ab = global.sm_abrir
	global.sm_abrir = ""
	if (_ab == "editor") { snd3dw_stop(snd_super_experto); ed_abre() }
	else if (_ab == "robot") { snd3dw_stop(snd_super_experto); ro_abre() }
	else
	{
		musica_menus()
		pide_lista()
		if (string_pos("juega:", _ab) == 1) req_mundo = online_request("GET", "/api/worlds/" + string_delete(_ab, 1, 6) + "?play=1", undefined)   // desde la ficha de su creador
	}
}

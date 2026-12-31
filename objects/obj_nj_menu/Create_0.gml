/// @description Contrarrelojes Ninji: el nivel de la semana, los anteriores y la clasificación
zonas = []
hover = ""
hover_antes = ""
anim_hover = 0
bloqueado_antes = false
cargando = true
mensaje = ""
eventos = []
quedan = 0
t_quedan = current_time
sel = -1             // la ficha abierta (se abre en el sitio, como en SMM2)
ab_t = 0             // lo que lleva abriéndose (0-10)
ab_ant = -1          // la que se está cerrando, y lo que le queda
ab_u = 0
scroll = 0
scroll_meta = -1
arrastra = undefined
flecha = 0           // la de subir arriba del todo
ver_top = false      // "Tiempos de otros"
sellos = false       // la tarjeta de sellos
entra = 0            // al llegar, todo sube desde abajo
top = []
pos = 0
req_ev = online_request("GET", "/api/ninji", undefined)
req_top = -1
req_nivel = -1
req_fan = -1
datos = undefined
fan = undefined
espera = -1
txt = {
	titulo: tr("Contrarrelojes Ninji", "Ninji Speedruns", "Contrarrelógios Ninji", "Gare a tempo Ninji", "忍者竞速"),
	semana: tr("Nivel de la semana", "Course of the week", "Nível da semana", "Livello della settimana", "本周关卡"),
	antes: tr("Anteriores", "Past events", "Anteriores", "Precedenti", "往期"),
	jugar: tr("Jugar", "Play", "Jogar", "Gioca", "游玩"),
	tuyo: tr("Tu récord", "Your best", "O teu recorde", "Il tuo record", "你的纪录"),
	mejor: tr("Mejor tiempo", "Best time", "Melhor tempo", "Miglior tempo", "最佳时间"),
	corren: tr("Ninjis", "Ninjis", "Ninjis", "Ninji", "忍者数"),
	queda: tr("Termina en ", "Ends in ", "Termina em ", "Finisce tra ", "剩余 "),
	por: tr("Por ", "By ", "Por ", "Di ", "作者："),
	nadie: tr("Todavía no ha corrido nadie. ¡Sé el primer ninji!", "Nobody has run yet. Be the first Ninji!", "Ainda ninguém correu. Sê o primeiro!", "Nessuno ha ancora corso. Inizia tu!", "还没有人参加，来当第一个忍者吧！"),
	vacio: tr("Todavía no hay niveles superados para una contrarreloj.", "There are no cleared courses for a speedrun yet.", "Ainda não há níveis superados.", "Non ci sono ancora livelli completati.", "还没有可用于竞速的已通关关卡。"),
	marcha: tr("¡Contrarreloj en marcha!", "Speedrun in progress!", "Contrarrelógio em curso!", "Gara in corso!", "竞速进行中！"),
	ninguno: tr("Ningún evento disponible actualmente.", "No events currently available.", "Nenhum evento disponível no momento.", "Nessun evento disponibile.", "目前没有活动。"),
	dias: tr("Días restantes: ", "Days left: ", "Dias restantes: ", "Giorni rimasti: ", "剩余天数："),
	horas: tr("Horas restantes: ", "Hours left: ", "Horas restantes: ", "Ore rimaste: ", "剩余小时："),
	minutos: tr("Minutos restantes: ", "Minutes left: ", "Minutos restantes: ", "Minuti rimasti: ", "剩余分钟："),
	fin: tr("Fin del evento", "Event over", "Fim do evento", "Evento finito", "活动结束"),
	personal: tr("Récord personal", "Personal best", "Recorde pessoal", "Record personale", "个人纪录"),
	otros: tr("Tiempos de otros", "Other times", "Tempos de outros", "Tempi degli altri", "他人成绩"),
	descr: tr("Descripción", "Description", "Descrição", "Descrizione", "说明"),
	sin_desc: tr("Sin descripción", "No description", "Sem descrição", "Nessuna descrizione", "无说明"),
	tarjeta: tr("Tarjeta de sellos", "Stamp Card", "Cartão de carimbos", "Tessera timbri", "集章卡"),
	record: tr("¡Nuevo récord! ", "New record! ", "Novo recorde! ", "Nuovo record! ", "新纪录！")
}
musica_menus()   // (si ya suena, sigue)
global.nj_activo = 0
if (is_struct(global.nj_res))
{
	if (global.nj_res.record) scr_toast(0, txt.record + online_tiempo(global.nj_res.ms))
	global.nj_res = undefined
}
dentro = function(_mx, _my, _x, _y, _w, _h) { return (_mx >= _x && _my >= _y && _mx < _x + _w && _my < _y + _h); }
zona = function(_n, _x, _y, _w, _h) { array_push(zonas, [_n, _x, _y, _w, _h]) }
esquinas = function(_x, _y, _w, _h) {
	anim_hover += 0.3
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y, 1, 1, 0, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y, 1, 1, 270, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x, _y + _h, 1, 1, 90, c_white, 1)
	esquina_hover(spr_nm_buttons_hover, anim_hover, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}
lis_k = function(_i) {
	if (_i == sel) return min(1, ab_t / 5)
	if (_i == ab_ant) return ab_u / 5
	return 0
}
lis_y = function(_i) { return 54 + _i * 54 + ((sel >= 0 && _i > sel) ? 108 * lis_k(sel) : 0) + ((ab_ant >= 0 && _i > ab_ant) ? 108 * lis_k(ab_ant) : 0) }
lis_max = function() { return max(0, lis_y(array_length(eventos)) - 214 - floor(global.vdy)) }
elige = function(_i) {
	ab_ant = sel
	ab_u = min(ab_t, 5)
	ab_t = 0
	ver_top = false
	if (_i == sel) { sel = -1; exit }   // (la abierta se cierra)
	sel = _i
	var _y = _i * 54
	scroll_meta = max(0, min(_y, max(scroll, _y + 164 - 162 - floor(global.vdy))))
	top = []
	pos = 0
	req_top = online_request("GET", "/api/ninji/" + string(eventos[_i].week), undefined)
}
al_nivel = function() {
	var _e = eventos[sel]
	global.nj_fantasmas = fan
	global.nj_rec = []
	global.nj_res = undefined
	global.nj_semana = _e.week
	global.nj_mejor = _e.mine
	global.nj_activo = 1
	global.levelguardabot = ONLINE_TMP_LEVEL
	global.level_g = 1
	global.online_return = 1
	global.nm_play = 1
	global.dsm = 0
	global.level_name = _e.name
	global.author = _e.author
	global.level_id = _e.code
	global.number_like = 0
	global.intentos = "0"
	global.tag1_pub = "---"
	global.tag2_pub = "---"
	global.record = "0"
	global.ms = 0
	global.ms_check = 0
	global.style_course = _e.style
	global.nm_voto = 0
	snd3dw_stop(snd_super_experto)
	instance_create_depth(0, 0, 5, obj_ninji_corre)
	room_goto(rm_guardabot_play)
}
cambia = function(_accion) {
	global.sm_pend = method(self, _accion)
	with (obj_online_mundo) fundido(function() { var _f = global.sm_pend; _f() })
}
cargado = false       // ya se han pedido una vez

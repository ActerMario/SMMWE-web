// Super Anniversary World 2026 (SMM:WE 3.6.0): seis niveles seguidos con las mismas vidas.
// Leído del original: se empieza con 25 vidas, cada muerte cuesta una y los 1-up suman al momento;
// las vidas y el nivel por el que vas se guardan. Los niveles van en datafiles (aniv_1.swe ... aniv_6.swe).
#macro ANIV_ARCHIVO "aniversario.dat"
#macro ANIV_VIDAS 25
function aniv_iniciar() {
	global.aniv_activo = 0   // se está jugando un nivel del aniversario
	global.aniv_vidas = ANIV_VIDAS
	global.aniv_nivel = 0    // por el que vas (0-5); 6 = terminado
	global.aniv_nombres = ["Mangrove Swamp", "Desert Temple of Snow balls", "Autumn Of Jump", "Rascacielos Pura Vida", "La caverna del Big Buzzy", "Bowser's Door Castle"]
	global.aniv_autores = ["OMRstudios", "Morroneitor3000", "Denity", "Sanwi3", "Oliveraton123", "Luicundo"]
	if (!file_exists(working_directory + ANIV_ARCHIVO)) exit
	var _f = file_text_open_read(working_directory + ANIV_ARCHIVO)
	var _t = file_text_read_string(_f)
	file_text_close(_f)
	try
	{
		var _d = json_parse(_t)
		global.aniv_vidas = clamp(real(_d.vidas), 1, 99)
		global.aniv_nivel = clamp(real(_d.nivel), 0, 6)
	}
	catch (_e) { show_debug_message("aniversario: partida guardada ilegible") }
}
function aniv_guardar() {
	var _f = file_text_open_write(working_directory + ANIV_ARCHIVO)
	file_text_write_string(_f, json_stringify({ vidas: global.aniv_vidas, nivel: global.aniv_nivel }))
	file_text_close(_f)
}
// ¿Hay una partida a medias?
function aniv_empezado() { return global.aniv_nivel > 0 && global.aniv_nivel < 6; }
function aniv_nueva() {
	global.aniv_nivel = 0
	global.aniv_vidas = ANIV_VIDAS
	aniv_guardar()
}
// Entra en el nivel por el que vas
function aniv_jugar() {
	var _n = clamp(global.aniv_nivel, 0, 5)
	if (!nivel_incluido("aniv_" + string(_n + 1) + ".swe")) return false;
	global.levelguardabot = ONLINE_TMP_LEVEL
	global.level_g = 1
	global.online_return = 0
	global.nm_play = 0
	global.dsm = 1
	global.aniv_activo = 1
	global.lives = global.aniv_vidas
	global.liveleves = 0
	global.postnivel = 0
	global.verpub = 0
	global.checkpoint = -4
	global.checkpointroom = -4
	room_goto(rm_guardabot_play)
	return true;
}
// Al morir (o volver a empezar): una vida menos. Devuelve si quedan
function aniv_perder_vida() {
	global.lives = max(0, global.lives - 1)
	if (global.lives > 0)
	{
		global.aniv_vidas = global.lives
		aniv_guardar()
		return true;
	}
	aniv_nueva()   // Game Over: se vuelve al primer nivel
	return false;
}
function aniv_vida_extra() {
	global.lives = min(99, global.lives + 1)
	global.aniv_vidas = global.lives
	aniv_guardar()
}
function aniv_superado() {
	global.aniv_vidas = max(1, global.lives)
	global.aniv_nivel = min(6, global.aniv_nivel + 1)
	aniv_guardar()
}
// Créditos de los autores de los niveles
function aniv_creditos() {
	var _r = [["SUPER ANNIVERSARY WORLD - 2026", 1, 1.5, 22], [tr("Creadores (Autor - Nivel):", "Creators (Author - Level):", "Criadores (Autor - Nível):", "Creatori (Autore - Livello):", "创作者（作者 - 关卡）："), 1, 1, 36]]
	for (var i = 0; i < 6; i++) array_push(_r, [global.aniv_autores[i] + " | " + global.aniv_nombres[i], 0, 1, 24])
	array_push(_r, [tr("¡Gracias por jugar!", "Thanks for playing!", "Obrigado por jogar!", "Grazie per aver giocato!", "感谢游玩！"), 1, 1, 24])
	return _r;
}

// Deja listo para jugar un nivel de los que vienen con el juego
function nivel_incluido(_archivo) {
	var _t = IS_WEB ? web_precarga_lee(_archivo) : ""   // si ya se bajó (web_precarga), sin esperar
	if (_t == "")
	{
		var _b = buffer_load(_archivo)
		if (_b < 0) return false;
		_t = buffer_read(_b, buffer_text)
		buffer_delete(_b)
	}
	carpeta_niveles()
	online_write_level(global.directorio + ONLINE_TMP_LEVEL, _t)
	return true;
}
function titulo_nivel(_n) { return nivel_incluido("titulo_" + string(_n) + ".swe"); }
// Nivel que saldrá en el título (1-10; 11 y 12, un paisaje al azar): se elige antes para irlo bajando
function titulo_elegir() {
	global.titulo_n = irandom_range(1, 12)
	if (IS_WEB && global.titulo_n <= 10) web_precarga("titulo_" + string(global.titulo_n) + ".swe")
}

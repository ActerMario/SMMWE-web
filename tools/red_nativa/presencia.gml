
// "Jugando a SMM:WE Web" en el perfil de Discord (solo PC: lo añade tools/nativo_mario.py, lo manda RedNativa.dll)
#macro PRES_APP "1587126376576720970"
#macro PRES_IMG "https://actermario.github.io/SMMWE-web/presencia/"
global.pres_t = 0
function presencia_paso() {
	global.pres_t++
	if (global.pres_t mod 60 != 30) exit
	var _web = "SMM:WE Web", _d = tr("Menú principal", "Main menu", "Menu principal", "Menu principale", "主菜单")
	var _s = "V" + string_replace(string(global.ver), "V", ""), _g = "logo"
	var _nm = tr("Niveles Mundiales", "Course World", "Níveis Mundiais", "Livelli mondiali", "世界关卡")
	var _niv = tr("Nivel: ", "Course: ", "Nível: ", "Livello: ", "关卡：")
	var _est = "smb"
	if (global.apariencia == 1) _est = "smb3"
	else if (global.apariencia == 2) _est = "smw"
	else if (global.apariencia == 3)
	{
		_est = "nsmbu"
		if (global.estilo_3dw == 1) _est = "3dw"
		else if (global.estilo_3dw == 2) _est = "nsmbw"
	}
	if (global.sf_activo && (room == rm_course_world || room == rm_guardabot_play || room == rm_gameover))
	{
		var _dif = [tr("Fácil", "Easy", "Fácil", "Facile", "简单"), "Normal", tr("Difícil", "Hard", "Difícil", "Difficile", "困难"), tr("Experto", "Expert", "Especialista", "Esperto", "专家")]
		if (global.idioma == 3) _dif[1] = "Normale"
		if (global.idioma == 4) _dif[1] = "普通"
		var _n = clamp(global.sf_estrellas, 0, 3)
		_d = tr("Dificultad: ", "Difficulty: ", "Dificuldade: ", "Difficoltà: ", "难度：") + _dif[_n]
		if (room == rm_guardabot_play && global.level_name != "") _d += " - " + _niv + string(global.level_name)
		_s = tr("Desafío de Mario Sin Fin", "Endless Mario Challenge", "Desafio Mario Sem Fim", "Sfida infinita di Mario", "无尽马力欧挑战")
		_g = "sinfin" + string(_n)
	}
	else if (room == rm_editor)
	{
		_d = tr("Editor de niveles", "Course editor", "Editor de níveis", "Editor di livelli", "关卡编辑器")
		_s = tr("Construyendo un nivel", "Building a course", "Construindo um nível", "Costruendo un livello", "正在制作关卡")
		if (instance_exists(obj_levelmanager) && obj_levelmanager.editor == 0) _s = tr("Probando su nivel", "Testing their course", "Testando o nível", "Provando il livello", "正在测试关卡")
		_g = _est
	}
	else if (room == rm_guardabot)
	{
		_d = "Guardabot"
		_s = tr("Eligiendo nivel", "Choosing a course", "Escolhendo um nível", "Scegliendo un livello", "正在选择关卡")
		_g = "guardabot"
	}
	else if (room == rm_course_world)
	{
		_d = _nm
		_s = tr("Buscando niveles", "Browsing courses", "Procurando níveis", "Cercando livelli", "正在浏览关卡")
		_g = "mundo"
	}
	else if (room == rm_guardabot_play)
	{
		_g = _est
		if (global.nm_play != 0)
		{
			_d = _niv + string(global.level_name)
			_s = global.mp_red ? tr("Multijugador en red", "Online multiplayer", "Multijogador online", "Multigiocatore online", "在线多人") : _nm
		}
		else
		{
			_d = tr("Jugando un nivel guardado", "Playing a saved course", "Jogando um nível salvo", "Giocando un livello salvato", "正在游玩已保存的关卡")
			_s = "Guardabot"
		}
	}
	// (Discord admite entre 2 y 128 letras)
	if (string_length(_d) > 100) _d = string_copy(_d, 1, 97) + "..."
	nat_pres_poner(PRES_APP, json_stringify({ name: _web, type: 0, details: _d, state: _s, instance: false,
		assets: { large_image: PRES_IMG + _g + ".png", large_text: _web, small_image: PRES_IMG + "logo.png", small_text: _web + " " + global.ver } }))
}

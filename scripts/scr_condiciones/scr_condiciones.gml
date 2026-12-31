// Condiciones especiales como las de Super Mario Maker 2: Acciones (las de siempre), Elementos y Estado.
// Se guarda con los campos que ya había en el nivel: condiciones_type 0 Acciones, 1 Elementos, 2 Estado;
// condiciones_object = número de la tabla (no cambiarlos nunca: están en los niveles guardados) y
// condiciones_count = cuántos hacen falta, + 1000 si son todos los que hay.
// (La tabla sale de D:/Temp/wmap/gcond.py)

global.cond_activa = false

// [tipo, clase, estilos, icono, fem. español, fem. portugués, fem. italiano, textos, piezas]
function cond_tabla()
{
	if (variable_global_exists("cond_t")) return global.cond_t
	var _t = []
	_t[1] = [1, 0, "13WUD", 69, 0, 0, 0, ["Goomba", "Goombas", "Goomba", "Goombas", "Goomba", "Goombas", "Goomba", "Goomba", "栗宝宝"], ["obj_goomba_res", "obj_goomba_b_res"]]
	_t[2] = [1, 0, "13WU", 70, 0, 0, 0, ["Goombrat", "Goombrats", "Goombrat", "Goombrats", "Goombrat", "Goombrats", "Goombarello", "Goombarelli", "柿宝宝"], ["obj_goombrat_res", "obj_goombrat_b_res"]]
	_t[3] = [1, 0, "13WUD", 94, 0, 0, 0, ["Koopa", "Koopas", "Koopa Troopa", "Koopa Troopas", "Koopa Troopa", "Koopa Troopas", "Koopa", "Koopa", "慢慢龟"], ["obj_koopa_res", "obj_koopa_b_res", "obj_koopa_red_res", "obj_koopa_red_b_res"]]
	_t[4] = [1, 0, "13WU", 35, 0, 0, 1, ["Buzzy Beetle", "Buzzy Beetles", "Buzzy Beetle", "Buzzy Beetles", "Buzzy Beetle", "Buzzy Beetles", "Nella", "Nelle", "钢盔龟"], ["obj_buzzybeetle_res", "obj_buzzybeetle_b_res"]]
	_t[5] = [1, 0, "13WU", 127, 0, 0, 1, ["Pinchón", "Pinchones", "Spiny", "Spinies", "Spiny", "Spinies", "Koopistrice", "Koopistrici", "刺刺龟"], ["obj_spiny_res"]]
	_t[6] = [1, 0, "13WUD", 116, 1, 1, 1, ["Planta Piraña", "Plantas Piraña", "Piranha Plant", "Piranha Plants", "Planta Piranha", "Plantas Piranha", "Pianta Piranha", "Piante Piranha", "吞食花"], ["obj_pplant_res", "obj_big_pplant_res", "obj_big_pplant_b_res"]]
	_t[7] = [1, 0, "W", 110, 1, 1, 1, ["Piraña Pirómana", "Pirañas Pirómanas", "Fire Piranha Plant", "Fire Piranha Plants", "Planta Piranha de fogo", "Plantas Piranha de fogo", "Pianta Piranha falò", "Piante Piranha falò", "火焰吞食花"], ["obj_plant_fire_res"]]
	_t[8] = [1, 0, "13WU", 100, 0, 0, 0, ["Mordiscador", "Mordiscadores", "Muncher", "Munchers", "Muncher", "Munchers", "Sgranocchio", "Sgranocchi", "黑吞食花"], ["obj_muncher_res", "obj_muncher_b_res"]]
	_t[9] = [1, 0, "13WUD", 56, 0, 0, 0, ["Huesitos", "Huesitos", "Dry Bones", "Dry Bones", "Dry Bones", "Dry Bones", "Tartosso", "Tartossi", "碎碎龟"], ["obj_drybones_res"]]
	_t[10] = [1, 0, "13WUD", 58, 0, 0, 0, ["Pezueso", "Pezuesos", "Fish Bone", "Fish Bones", "Fish Bone", "Fish Bones", "Pesce Lisca", "Pesci Lisca", "鱼骨头"], ["obj_pezhueso_res", "obj_fishbone_res"]]
	_t[11] = [1, 0, "13WU", 98, 0, 0, 1, ["Tortopo", "Tortopos", "Rocky Wrench", "Rocky Wrenches", "Rocky Wrench", "Rocky Wrenches", "Tartatalpa", "Tartatalpe", "扳手仔"], ["obj_rocky_res"]]
	_t[12] = [1, 0, "13WU", 97, 0, 0, 1, ["Topo Monty", "Topos Monty", "Monty Mole", "Monty Moles", "Monty Mole", "Monty Moles", "Tantatalpa", "Tantatalpe", "黄鼹鼠"], ["obj_monty_res"]]
	_t[13] = [1, 0, "13WUD", 86, 0, 0, 0, ["Hermano Martillo", "Hermanos Martillo", "Hammer Bro", "Hammer Bros.", "Hammer Bro", "Hammer Bros", "Martelkoopa", "Martelkoopa", "铁锤兄弟"], ["obj_hammerbro_res"]]
	_t[14] = [1, 0, "13WUD", 124, 0, 0, 0, ["Hermano Maza", "Hermanos Maza", "Sledge Bro", "Sledge Bros.", "Sledge Bro", "Sledge Bros", "Martellone Bros", "Martellone Bros", "重量级兄弟"], ["obj_sledgebro_res"]]
	_t[15] = [1, 0, "13WU", 161, 0, 0, 0, ["Lakitu", "Lakitus", "Lakitu", "Lakitus", "Lakitu", "Lakitus", "Lakitu", "Lakitu", "球盖姆"], ["obj_lakitu_res"]]
	_t[16] = [1, 0, "13WUD", 23, 0, 0, 0, ["Blooper", "Bloopers", "Blooper", "Bloopers", "Blooper", "Bloopers", "Calamako", "Calamaki", "鱿鱿"], ["obj_blooper_res"]]
	_t[17] = [1, 0, "13WUD", 38, 0, 0, 0, ["Cheep Cheep", "Cheep Cheeps", "Cheep Cheep", "Cheep Cheeps", "Cheep Cheep", "Cheep Cheeps", "Pesce Smack", "Pesci Smack", "泡泡鱼"], ["obj_cheepcheep_res", "obj_cheepcheep2_res"]]
	_t[18] = [1, 0, "13WU", 125, 0, 0, 1, ["Punzón", "Punzones", "Spike Top", "Spike Tops", "Spike Top", "Spike Tops", "Punginella", "Punginelle", "尖刺钢盔龟"], ["obj_spiketop_res"]]
	_t[19] = [1, 0, "13WUD", 114, 1, 1, 0, ["Gota de Lava", "Gotas de Lava", "Lava Bubble", "Lava Bubbles", "Bolha de lava", "Bolhas de lava", "Fiammetto", "Fiammetti", "火焰泡泡"], ["obj_podoboo_res", "obj_podoboo_b_res"]]
	_t[20] = [1, 0, "13WU", 141, 0, 0, 0, ["Chomp Cadenas", "Chomps Cadenas", "Chain Chomp", "Chain Chomps", "Chomp", "Chomps", "Categnaccio", "Categnacci", "汪汪"], ["obj_chomp_res", "obj_chomp_b_res"]]
	_t[21] = [1, 0, "13WUD", 151, 0, 0, 0, ["Spike", "Spikes", "Spike", "Spikes", "Spike", "Spikes", "Spunzo", "Spunzi", "加邦"], ["obj_spike_res"]]
	_t[22] = [1, 0, "13WU", 158, 1, 0, 0, ["Floruga", "Florugas", "Wiggler", "Wigglers", "Wiggler", "Wigglers", "Torcibruco", "Torcibruchi", "花毛毛"], ["obj_floruga_res", "obj_floruga_angry_res"]]
	_t[23] = [1, 0, "13WUD", 25, 0, 0, 0, ["Bob-omb", "Bob-ombs", "Bob-omb", "Bob-ombs", "Bob-omb", "Bob-ombs", "Bob-omba", "Bob-omba", "炸弹兵"], ["obj_bobomb_res", "obj_bobomb_ready_res"]]
	_t[24] = [1, 0, "13WUD", 132, 1, 0, 0, ["Roca Picuda", "Rocas Picudas", "Thwomp", "Thwomps", "Thwomp", "Thwomps", "Twomp", "Twomp", "咚咚"], ["obj_thwomp_res", "obj_thwomp_b_res", "obj_thwomp_rojo_res", "obj_thwomp_morado_res", "obj_thwomp_hielo_res"]]
	_t[25] = [1, 0, "13WUD", 28, 0, 0, 0, ["Boo", "Boos", "Boo", "Boos", "Boo", "Boos", "Boo", "Boo", "害羞幽灵"], ["obj_boo_res"]]
	_t[26] = [1, 0, "13WUD", 2, 0, 0, 0, ["Bill Banzai", "Bill Banzais", "Banzai Bill", "Banzai Bills", "Banzai Bill", "Banzai Bills", "Banzai Bill", "Banzai Bill", "大炮弹刺客"], ["obj_billbanzai_res", "obj_billbanzai_red_res"]]
	_t[27] = [1, 0, "13WUD", 145, 0, 0, 0, ["Kamek", "Kameks", "Kamek", "Kameks", "Magikoopa", "Magikoopas", "Kamek", "Kamek", "卡美克"], ["obj_magikoopa_res"]]
	_t[28] = [1, 0, "13WUD", 152, 0, 0, 0, ["Pokey", "Pokeys", "Pokey", "Pokeys", "Pokey", "Pokeys", "Marghibruco", "Marghibruchi", "刺球丸子"], ["obj_pokey_res"]]
	_t[29] = [1, 0, "D", 262, 0, 0, 0, ["Ratipoing", "Ratipoings", "Skipsqueak", "Skipsqueaks", "Skipsqueak", "Skipsqueaks", "Saltopo", "Saltopi", "跳跳鼠"], ["obj_pyonchu_res"]]
	_t[30] = [1, 0, "13WU", 131, 0, 0, 0, ["Sol", "Soles", "Angry Sun", "Angry Suns", "Sol furioso", "Sóis furiosos", "Sole malvagio", "Soli malvagi", "太阳"], ["obj_angrysun_res"]]
	_t[31] = [1, 0, "13WUD", 32, 0, 0, 0, ["Bowser", "Bowsers", "Bowser", "Bowsers", "Bowser", "Bowsers", "Bowser", "Bowser", "酷霸王"], ["obj_bowser_res"]]
	_t[32] = [1, 0, "13WU", 33, 0, 0, 0, ["Bowsy", "Bowsys", "Bowser Jr.", "Bowser Jrs.", "Bowser Jr.", "Bowser Jrs.", "Bowser Junior", "Bowser Junior", "酷霸王Jr."], ["obj_bowserjr_res"]]
	_t[33] = [1, 0, "13WUD", 30, 0, 0, 0, ["Bum Bum", "Bum Bums", "Boom Boom", "Boom Booms", "Boom Boom", "Boom Booms", "Boom Boom", "Boom Boom", "奔奔"], ["obj_boomboom_res", "obj_boomboom_b_res"]]
	_t[34] = [1, 0, "13WUD", 5, 0, 0, 0, ["Bill Bala", "Bill Balas", "Bullet Bill", "Bullet Bills", "Bullet Bill", "Bullet Bills", "Pallottolo Bill", "Pallottoli Bill", "炮弹刺客"], ["obj_bullebill_base_res", "obj_bullebill_base_red_res"]]
	_t[35] = [1, 0, "13WU", 185, 0, 0, 0, ["Mechakoopa", "Mechakoopas", "Mechakoopa", "Mechakoopas", "Mechakoopa", "Mechakoopas", "Koopasapiens", "Koopasapiens", "机器酷霸王"], ["obj_mechakoopa_res"]]
	_t[36] = [1, 0, "13WU", 188, 0, 0, 0, ["Larry", "Larrys", "Larry", "Larrys", "Larry", "Larrys", "Larry", "Larry", "拉里"], ["obj_larry_res"]]
	_t[37] = [1, 0, "13WU", 189, 0, 0, 0, ["Iggy", "Iggys", "Iggy", "Iggys", "Iggy", "Iggys", "Iggy", "Iggy", "伊吉"], ["obj_iggy_res"]]
	_t[38] = [1, 0, "13WU", 194, 0, 0, 1, ["Wendy", "Wendys", "Wendy", "Wendys", "Wendy", "Wendys", "Wendy", "Wendy", "温缇"], ["obj_wendy_res"]]
	_t[39] = [1, 0, "13WU", 190, 0, 0, 0, ["Lemmy", "Lemmys", "Lemmy", "Lemmys", "Lemmy", "Lemmys", "Lemmy", "Lemmy", "雷米"], ["obj_lemmy_res"]]
	_t[40] = [1, 0, "13WU", 193, 0, 0, 0, ["Roy", "Roys", "Roy", "Roys", "Roy", "Roys", "Roy", "Roy", "洛伊"], ["obj_roy_res"]]
	_t[41] = [1, 0, "13WU", 192, 0, 0, 0, ["Morton", "Mortons", "Morton", "Mortons", "Morton", "Mortons", "Morton", "Morton", "莫顿"], ["obj_morton_res"]]
	_t[42] = [1, 0, "13WU", 191, 0, 0, 0, ["Ludwig", "Ludwigs", "Ludwig", "Ludwigs", "Ludwig", "Ludwigs", "Ludwig", "Ludwig", "洛德威格"], ["obj_ludwig_res"]]
	_t[43] = [1, 1, "13WUD", 0, 0, 0, 0, ["Champiñón vida extra", "Champiñones vida extra", "1-Up Mushroom", "1-Up Mushrooms", "cogumelo 1-Up", "cogumelos 1-Up", "Fungo 1-UP", "Funghi 1-UP", "1UP蘑菇"], ["obj_1up_res"]]
	_t[44] = [1, 2, "13WUD", 115, 0, 0, 0, ["Bloque POW", "Bloques POW", "POW Block", "POW Blocks", "bloco POW", "blocos POW", "Blocco POW", "Blocchi POW", "POW砖块"], ["obj_pow_res"]]
	_t[45] = [1, 3, "13WUD", 117, 0, 0, 0, ["Interruptor P", "Interruptores P", "P Switch", "P Switches", "interruptor P", "interruptores P", "Interruttore P", "Interruttori P", "P开关"], ["obj_pswitch_res"]]
	_t[46] = [1, 4, "13WUD", 46, 1, 1, 1, ["Moneda", "Monedas", "Coin", "Coins", "moeda", "moedas", "Moneta", "Monete", "金币"], ["obj_coin_res"]]
	_t[47] = [1, 5, "13WUD", 47, 1, 1, 1, ["Moneda 10", "Monedas 10", "10-Coin", "10-Coins", "moeda de 10", "moedas de 10", "Moneta da 10", "Monete da 10", "10金币"], ["obj_coin10_res"]]
	_t[48] = [1, 6, "13WUD", 48, 1, 1, 1, ["Moneda 30", "Monedas 30", "30-Coin", "30-Coins", "moeda de 30", "moedas de 30", "Moneta da 30", "Monete da 30", "30金币"], ["obj_coin30_res"]]
	_t[49] = [1, 7, "13WUD", 49, 1, 1, 1, ["Moneda 50", "Monedas 50", "50-Coin", "50-Coins", "moeda de 50", "moedas de 50", "Moneta da 50", "Monete da 50", "50金币"], ["obj_coin50_res"]]
	_t[101] = [2, 10, "13WUD", 96, 0, 0, 0, ["como Súper Mario", "as Super Mario", "como Super Mario", "come Super Mario", "以超级马力欧的样子"], []]
	_t[102] = [2, 11, "1", 184, 0, 0, 0, ["como Link", "as Link", "como Link", "come Link", "以林克的样子"], []]
	_t[103] = [2, 12, "13WUD", 61, 0, 0, 0, ["como Mario de Fuego", "as Fire Mario", "como Mario de Fogo", "come Mario fuoco", "以火焰马力欧的样子"], []]
	_t[104] = [2, 13, "13WUD", 130, 0, 0, 0, ["siendo invencible con una superestrella", "while you have Super Star invincibility", "com a invencibilidade da Superestrela", "con la Super stella dell'invincibilità attiva", "使用无敌星以无敌的样子"], []]
	_t[105] = [2, 14, "1", 113, 0, 0, 0, ["como Gran Mario", "as Big Mario", "como Mario Gigante", "come Mario gigante", "以大马力欧的样子"], []]
	_t[106] = [2, 15, "1", 62, 0, 0, 0, ["como Mario Superbola", "as Superball Mario", "como Mario Superbola", "come Mario Superball", "以弹力球马力欧的样子"], []]
	_t[107] = [2, 16, "1", 225, 0, 0, 0, ["como Mario (SMB2)", "as SMB2 Mario", "como Mario de SMB2", "come Mario SMB2", "以马力欧USA的马力欧的样子"], []]
	_t[108] = [2, 17, "3", 113, 0, 0, 0, ["como Mario Mapache", "as Raccoon Mario", "como Mario Guaxinim", "come Mario procione", "以尾巴马力欧的样子"], []]
	_t[109] = [2, 18, "3", 184, 0, 0, 0, ["como Mario Rana", "as Frog Mario", "como Mario Sapo", "come Mario rana", "以青蛙马力欧的样子"], []]
	_t[110] = [2, 19, "W", 113, 0, 0, 0, ["como Mario con Capa", "as Cape Mario", "como Mario de Capa", "come Mario con la cappa", "以斗篷马力欧的样子"], []]
	_t[111] = [2, 20, "W", 184, 0, 0, 0, ["como Mario Globo", "as Balloon Mario", "como Mario Balão", "come Mario palloncino", "以气球马力欧的样子"], []]
	_t[112] = [2, 21, "U", 113, 0, 0, 0, ["como Mario Helicóptero", "as Propeller Mario", "como Mario Hélice", "come Mario elica", "以螺旋桨马力欧的样子"], []]
	_t[113] = [2, 22, "U", 184, 0, 0, 0, ["como Mario Ardilla Voladora", "as Flying Squirrel Mario", "como Mario Esquilo Voador", "come Mario scoiattolo volante", "以飞鼠马力欧的样子"], []]
	_t[114] = [2, 23, "D", 184, 0, 0, 0, ["como Mario Felino", "as Cat Mario", "como Mario Gato", "come Mario gatto", "以猫咪马力欧的样子"], []]
	_t[115] = [2, 24, "D", 31, 0, 0, 0, ["como Mario Constructor", "as Builder Mario", "como Mario Construtor", "come Mario costruttore", "以建筑工马力欧的样子"], []]
	_t[116] = [2, 25, "3WUD", 115, 0, 0, 0, ["portando un bloque POW", "while holding a POW Block", "carregando um bloco POW", "trasportando un blocco POW", "拿着POW砖块"], []]
	_t[117] = [2, 26, "3WUD", 117, 0, 0, 0, ["portando un interruptor P", "while holding a P Switch", "carregando um interruptor P", "trasportando un interruttore P", "拿着P开关"], []]
	_t[118] = [2, 27, "3WUD", 128, 0, 0, 0, ["portando un trampolín", "while holding a Trampoline", "carregando um trampolim", "trasportando un trampolino", "拿着跳台"], []]
	_t[119] = [2, 28, "13", 59, 0, 0, 0, ["en un zapato", "while wearing a Shoe", "dentro de uma bota", "in una scarpa", "穿着鞋子"], []]
	_t[120] = [2, 29, "WU", 59, 0, 0, 0, ["a lomos de Yoshi", "while riding Yoshi", "montado no Yoshi", "a cavallo di Yoshi", "乘着耀西"], []]
	_t[121] = [2, 30, "13WU", 87, 0, 0, 0, ["como Mario Buzzy", "while wearing a Buzzy Shell", "como Mario Buzzy", "come Mario Nella", "以钢盔龟马力欧的样子"], []]
	_t[122] = [2, 31, "13WU", 89, 0, 0, 0, ["como Mario Pinchón", "while wearing a Spiny Shell", "como Mario Spiny", "come Mario Koopistrice", "以刺刺龟马力欧的样子"], []]
	_t[123] = [2, 32, "13WU", 44, 0, 0, 0, ["a bordo de un helikoopa", "in a Koopa Clown Car", "a bordo de um Koopa Clown Car", "a bordo di un Clown Koopa", "乘着酷霸王小丑飞船"], []]
	_t[124] = [2, 33, "13WU", 162, 0, 0, 0, ["sobre la nube de Lakitu", "on a Lakitu's Cloud", "na nuvem do Lakitu", "sulla nuvola di Lakitu", "乘着球盖姆的云"], []]
	_t[125] = [2, 34, "13WU", 57, 0, 0, 0, ["a bordo de un caparazón de Huesitos", "in a Dry Bones Shell", "a bordo de um casco de Dry Bones", "a bordo di un guscio di Tartosso", "乘着碎碎龟的龟壳"], []]
	_t[126] = [2, 35, "3WUD", 94, 0, 0, 0, ["portando un caparazón de Koopa", "while holding a Koopa Shell", "carregando um casco de Koopa", "trasportando un guscio di Koopa", "拿着慢慢龟的龟壳"], []]
	global.cond_t = _t
	// Pieza del editor -> número
	global.cond_piezas = {}
	for (var i = 1; i <= 49; i++)
	{
		var _o = _t[i][8]
		for (var j = 0; j < array_length(_o); j++) variable_struct_set(global.cond_piezas, _o[j], i)
	}
	// Objetos del juego -> número (el principio del nombre)
	global.cond_enem = ["obj_galoomba2", 2, "obj_galoomba_hold2", 2, "obj_galoomba", 1, "obj_goomba_swim", 1,
		"obj_koopaling", -1, "obj_koopa", 3, "obj_beachkoopa", 3, "obj_buzzy", 4, "obj_spiny", 5,
		"obj_piranhaplant", 6, "obj_jumppiranha", 6, "obj_big_pplant", 6, "obj_plant_fire", 7, "obj_muncher", 8,
		"obj_drybones", 9, "obj_crumblebones", 9, "obj_pezhueso", 10, "obj_fishbone", 10, "obj_rocky", 11, "obj_monty", 12,
		"obj_hammerbro", 13, "obj_sledgebro", 14, "obj_lakitu", 15, "obj_blooper", 16, "obj_cheepcheep", 17,
		"obj_spiketop", 18, "obj_podoboo", 19, "obj_chain_chomp", 20, "obj_floruga", 22, "obj_bobomb", 23, "obj_thwomp", 24,
		"obj_banzaibill", 26, "obj_billbanzai", 26, "obj_magikoopa", 27, "obj_pokey", 28, "obj_pyonchu", 29, "obj_angrysun", 30,
		"obj_SMB_bowser", 31, "obj_SMB3_bowser", 31, "obj_SMW_bowser", 31, "obj_NSMBU_bowserjr", 32, "obj_NSMBU_bowser", 31,
		"obj_bowserjr", 32, "obj_boomboom", 33, "obj_NSMBU_boomboom", 33, "obj_bulletbill", 34, "obj_bulletbull", 34, "obj_mechakoopa", 35]
	global.cond_nombres = {}
	return _t
}
function cond_vale(_id)
{
	if (!is_real(_id)) return false
	return (_id >= 1 && _id <= 49) || (_id >= 101 && _id <= 126)
}
function cond_estilo()
{
	switch (global.apariencia)
	{
		case 1: return "3"
		case 2: return "W"
		case 3: return arbol_3dw() ? "D" : "U"
	}
	return "1"
}

// ---------- Cuántos hay puestos (editor) ----------

// Lo que va dentro de los bloques (scr_sprite_get_constant_res) -> número
function cond_dentro(_v)
{
	switch (_v)
	{
		case -18: return 43
		case -1: return 46
		case -25: return 45
		case -31: return 3
		case -32: return 3
		case -90: return 3
		case -91: return 3
		case -33: return 5
		case -34: return 4
		case -54: return 17
		case -79: return 17
		case -55: return 1
		case -56: return 2
		case -57: return 23
		case -58: return 23
		case -59: return 13
		case -60: return 25
		case -61: return 8
		case -62: return 12
		case -63: return 6
		case -64: return 9
		case -65: return 44
		case -71: return 7
		case -72: return 14
		case -73: return 19
		case -83: return 20
	}
	return 0
}
// Llena global.cond_hay (cuántos) y global.cond_inf (1 = salen sin parar: tuberías, cañones)
function cond_cuenta()
{
	var _t = cond_tabla(), _p = global.cond_piezas, _hay = array_create(49 + 1, 0), _inf = array_create(49 + 1, 0), k, i, j
	instance_activate_object(obj_parent_resource)
	with (obj_parent_resource)
	{
		k = variable_struct_get(_p, object_get_name(object_index))
		if (!is_undefined(k)) _hay[k] += 1
		if (variable_instance_exists(id, "sprout") && is_real(sprout) && sprout < 0)
		{
			k = cond_dentro(sprout)
			if (k > 0) _hay[k] += 1
		}
		if (object_index == obj_tuberia_res && is_string(enemigo) && enemigo != "")
		{
			k = variable_struct_get(_p, enemigo)
			if (!is_undefined(k)) _inf[k] = 1
		}
	}
	// La otra zona está guardada como texto
	if (is_string(global.zona_otra) && global.zona_otra != "")
	{
		var _z = string_replace_all(global.zona_otra, " ", "")
		for (i = 1; i <= 49; i++)
		{
			var _o = _t[i][8]
			for (j = 0; j < array_length(_o); j++)
			{
				var _d = string_count("\"enemigo\":\"" + _o[j] + "\"", _z)
				if (_d > 0) _inf[i] = 1
				_hay[i] += max(0, string_count("\"" + _o[j] + "\"", _z) - _d)
			}
		}
	}
	if (_hay[34] > 0) _inf[34] = 1
	// Monedas: se cuenta lo que valen
	_hay[46] += 10 * _hay[47] + 30 * _hay[48] + 50 * _hay[49]
	global.cond_hay = _hay
	global.cond_inf = _inf
}
function cond_tope(_id) { return (global.cond_inf[_id] == 1) ? 99 : min(99, global.cond_hay[_id]) }

// Lo que se puede elegir en cada pestaña con este estilo
function cond_lista(_tipo)
{
	var _t = cond_tabla(), _l = [], _e = cond_estilo(), i
	if (_tipo == 1)
	{
		for (i = 1; i <= 49; i++)
			if (string_pos(_e, _t[i][2]) > 0 || cond_tope(i) > 0) array_push(_l, i)
	}
	else
	{
		for (i = 101; i <= 126; i++)
			if (string_pos(_e, _t[i][2]) > 0) array_push(_l, i)
	}
	return _l
}
// Al darle a jugar o a guardar: si se han quitado piezas, la condición se adapta (o se quita si ya no se puede)
function cond_ajusta()
{
	if (global.condiciones != 1 || global.condiciones_type == 0) exit
	var _tb, _fuera = !cond_vale(global.condiciones_object) || instance_exists(obj_checkpoint_res)
	if (!_fuera && global.condiciones_type == 2) { _tb = cond_tabla(); _fuera = (string_pos(cond_estilo(), _tb[global.condiciones_object][2]) == 0) }
	if (!_fuera && global.condiciones_type == 1)
	{
		cond_cuenta()
		var _max = cond_tope(global.condiciones_object)
		if (_max == 0) _fuera = true
		else if (global.condiciones_count >= 1000 || global.condiciones_count > _max)
			global.condiciones_count = _max + ((global.cond_inf[global.condiciones_object] == 0 && global.condiciones_object != 46) ? 1000 : 0)
	}
	if (_fuera)
	{
		cond_quita()
		scr_toast(1, tr("La condición especial se ha quitado: ya no se podía cumplir", "The clear condition was removed: it could no longer be met", "A condição especial foi removida: já não podia ser cumprida", "La condizione speciale è stata tolta: non era più possibile soddisfarla", "终点条件已删除：已经无法达成"))
	}
}
function cond_quita()
{
	global.condiciones = 0
	global.condiciones_clear = 0
	global.condiciones_type = 0
	global.condiciones_object = 0
	global.condiciones_count = 0
}
// Al cargar un nivel: que lo que venga sea válido
function cond_revisa()
{
	if (global.condiciones != 1) global.condiciones = 0
	if (!is_real(global.condiciones_type)) global.condiciones_type = 0
	if (!is_real(global.condiciones_object)) global.condiciones_object = 0
	if (!is_real(global.condiciones_count)) global.condiciones_count = 0
	var _ty = global.condiciones_type, _ob = global.condiciones_object
	if ((_ty == 1 && _ob >= 1 && _ob <= 49) || (_ty == 2 && _ob >= 101 && _ob <= 126))
	{
		var _n = global.condiciones_count
		if (_ty == 2) global.condiciones_count = 0
		else if (_n < 1 || _n > 1099 || (_n > 99 && _n < 1001)) global.condiciones_count = 1
	}
	else
	{
		// (una condición de otra versión que aquí no existe: el nivel se juega sin ella)
		if (_ty != 0) global.condiciones = 0
		global.condiciones_type = 0
		global.condiciones_object = 0
		if (global.condiciones_count > 3 || global.condiciones_count < 0) global.condiciones_count = 0
	}
}

// ---------- Textos e icono ----------

function cond_texto(_ty = global.condiciones_type, _ob = global.condiciones_object, _c = global.condiciones_count)
{
	if (_ty == 0) return scr_language(46 + clamp(_c, 0, 3))
	if (!cond_vale(_ob)) return ""
	var _tb = cond_tabla(), _f = _tb[_ob], _x = _f[7]
	if (_ty == 2)
	{
		if (global.idioma == 4) return _x[4] + "通过终点"
		return tr("Llega a la meta ", "Reach the goal ", "Chegue à meta ", "Raggiungi il traguardo ", "") + tr(_x[0], _x[1], _x[2], _x[3], "")
	}
	var _todos = (_c >= 1000), _n = _todos ? _c - 1000 : _c, _cl = _f[1], _uno = (_n == 1)
	if (_uno) _todos = false
	var _nom = tr(_uno ? _x[0] : _x[1], _uno ? _x[2] : _x[3], _uno ? _x[4] : _x[5], _uno ? _x[6] : _x[7], _x[8])
	var _s = string(_n), _r = ""
	switch (global.idioma)
	{
		case 0:
			_r = "Llega a la meta tras " + ((_cl == 0) ? "eliminar" : ((_cl == 2) ? "golpear" : ((_cl == 3) ? "activar" : "recoger")))
			if (_todos) return _r + ((_cl == 0) ? " a" : "") + ((_f[4] == 1) ? " todas las " : " todos los ") + _nom + " (hay " + _s + ")"
			return _r + " al menos " + _s + " " + _nom
		case 2:
			_r = "Chegue à meta após " + ((_cl == 0) ? "derrotar" : ((_cl == 2) ? "acertar" : ((_cl == 3) ? "ativar" : "coletar")))
			if (_todos) return _r + ((_f[5] == 1) ? " todas as " : " todos os ") + _nom + " (" + _s + ")"
			return _r + " pelo menos " + _s + " " + _nom
		case 3:
			_r = "Raggiungi il traguardo dopo aver " + ((_cl == 0) ? "eliminato" : ((_cl == 2) ? "colpito" : ((_cl == 3) ? "attivato" : "raccolto")))
			if (_todos) return _r + ((_f[6] == 1) ? " tutte le " : ((_x[7] == "Spunzi" || _x[7] == "Sgranocchi") ? " tutti gli " : " tutti i ")) + _nom + " (" + _s + ")"
			return _r + " almeno " + _s + " " + _nom
		case 4:
			_r = (_cl == 0) ? "打倒" : ((_cl == 2) ? "发动" : ((_cl == 3) ? "按压" : "取得"))
			if (_todos) return _r + "全部（" + _s + "）" + _nom + "后通过终点"
			return _r + _s + "以上的" + _nom + "后通过终点"
	}
	_r = "Reach the goal after " + ((_cl == 0) ? "defeating" : ((_cl == 2) ? "activating" : ((_cl == 3) ? "hitting" : "picking up")))
	if (_todos) return _r + " all (" + _s + ") " + _nom
	return _r + " at least " + _s + " " + _nom
}
function cond_cartas()
{
	switch (global.apariencia)
	{
		case 1: return spr_cards_SMB3
		case 2: return spr_cards_SMW
		case 3: return spr_cards_NSMBU
	}
	return spr_cards_SMB
}
// Dibujo de la pieza centrado en un cuadrado azul de _k píxeles (como los de las Acciones)
function cond_pinta(_ob, _x, _y, _k, _a = 1, _fondo = true)
{
	var _tb = cond_tabla(), _f = _tb[_ob], _e = min(1, _k / 21), _ca = draw_get_alpha(), _cc = draw_get_colour()
	if (_fondo)
	{
		draw_set_alpha(_ca * _a)
		draw_set_colour(make_colour_rgb(107, 173, 255))
		px_caja(_x, _y, _k, _k)
	}
	draw_sprite_ext(cond_cartas(), _f[3], _x + _k / 2 - 11 * _e, _y + _k / 2 - 17 * _e, _e, _e, 0, c_white, _ca * _a)
	draw_set_alpha(_ca)
	draw_set_colour(_cc)
}
// El icono pequeño del marcador y de la ficha del Guardabot (15 x 14)
function cond_marca(_x, _y)
{
	if (global.condiciones_type == 0) draw_sprite(spr_cond_hud, clamp(global.condiciones_count, 0, 3), _x, _y)
	else if (cond_vale(global.condiciones_object)) cond_pinta(global.condiciones_object, _x + 1, _y, 13)
}
// Marcador al jugar: el icono y, en Elementos, cuántos van
function cond_marcador(_x, _y)
{
	cond_marca(_x, _y)
	if (global.condiciones_type != 1) exit
	var _fu = draw_get_font(), _co = draw_get_colour(), _ha = draw_get_halign(), _va = draw_get_valign()
	var _n = global.condiciones_count mod 1000, _s = string(min(global.cond_n, _n)) + "/" + string(_n)
	draw_set_font(global.font_google)
	draw_set_halign(fa_left)
	draw_set_valign(fa_middle)
	draw_set_colour(c_black)
	draw_text(_x + 18, _y + 8 + texto_dy(), _s)
	draw_set_colour((global.condiciones_clear == 1) ? make_colour_rgb(255, 230, 80) : c_white)
	draw_text(_x + 17, _y + 7 + texto_dy(), _s)
	draw_set_font(_fu)
	draw_set_colour(_co)
	draw_set_halign(_ha)
	draw_set_valign(_va)
}

// ---------- La ventana (obj_condiciones) ----------

function cond_abre()   // (Create)
{
	cel = []
	pes = global.condiciones_type
	acepta = 0
	encima = -1
	han = 0
	prev = [global.condiciones, global.condiciones_type, global.condiciones_object, global.condiciones_count]
	cond_cuenta()
	if (pes != 0 && !cond_vale(global.condiciones_object)) pes = 0
	if (pes != 0) cel = cond_lista(pes)
}
// Los botones de cada pestaña
function cond_botones()
{
	var _x = camera_get_view_x(view_get_camera(0)) - global.vdx, _y = camera_get_view_y(view_get_camera(0)) - global.vdy
	with (obj_condiciones_button) instance_destroy()
	if (pes == 0)
	{
		with (instance_create(_x + 100, _y + 107, obj_condiciones_button))
		{
			sprite_index = spr_condiciones_button_up
			if (global.condiciones_count == 3) image_index = 1
		}
		with (instance_create(_x + 100, _y + 151, obj_condiciones_button))
		{
			sprite_index = spr_condiciones_button_down
			if (global.condiciones_count == 0) image_index = 1
		}
	}
	with (obj_tabs_condiciones) if (index < 3) selected = (index == other.pes)
}
function cond_pestana(_p)
{
	if (_p == pes) exit
	if (_p != 0 && instance_exists(obj_checkpoint_res))
	{
		snd3dw_play(snd_wrong, 0, false)
		scr_toast(1, tr("Ya hay un banderín de etapa: no se puede poner esta condición especial", "There's a Checkpoint Flag, so this clear condition can't be set", "Já há uma bandeira de meio de caminho: não dá para pôr esta condição", "C'è già un punto intermedio: non è possibile impostare questa condizione", "由于放置了中间点，因此无法设置终点条件。"))
		exit
	}
	snd3dw_stop(snd_panel_right_move)
	snd3dw_play(snd_select_tile, 0, false)
	pes = _p
	global.condiciones_type = _p
	global.condiciones_object = 0
	global.condiciones_count = 0
	cel = []
	if (_p != 0)
	{
		cond_cuenta()
		cel = cond_lista(_p)
		// La primera que ya está puesta en el nivel
		var _s = -1
		for (var i = 0; i < array_length(cel) && _s < 0; i++) if (_p == 2 || cond_tope(cel[i]) > 0) _s = i
		if (_s >= 0) cond_elige(cel[_s])
	}
	cond_botones()
}
function cond_elige(_ob)
{
	global.condiciones_object = _ob
	global.condiciones_count = 0
	if (pes == 1) cond_cantidad(min(cond_tope(_ob), (_ob == 46) ? 10 : 99))
}
function cond_cantidad(_n)
{
	var _ob = global.condiciones_object
	global.condiciones_count = _n + ((_n == global.cond_hay[_ob] && global.cond_inf[_ob] == 0 && _ob != 46) ? 1000 : 0)
}
function cond_celda(_i)   // [x, y] en la vista
{
	return [camera_get_view_x(view_get_camera(0)) - global.vdx + 67 + (_i mod 16) * 16.6, camera_get_view_y(view_get_camera(0)) - global.vdy + 103 + (_i div 16) * 15.5]
}
function cond_raton()   // encima de qué está: 0.. celda, 100 menos, 101 más, -1 nada
{
	if (pes == 0 || menu_tapa(depth)) return -1
	for (var i = 0; i < array_length(cel); i++)
	{
		var _c = cond_celda(i)
		if (point_in_rectangle(mouse_x, mouse_y, _c[0], _c[1], _c[0] + 15, _c[1] + 14)) return i
	}
	if (pes == 1 && global.condiciones_object > 0)
	{
		var _x = camera_get_view_x(view_get_camera(0)) - global.vdx, _y = camera_get_view_y(view_get_camera(0)) - global.vdy
		if (point_in_rectangle(mouse_x, mouse_y, _x + 68, _y + 151, _x + 84, _y + 169)) return 100
		if (point_in_rectangle(mouse_x, mouse_y, _x + 112, _y + 151, _x + 128, _y + 169)) return 101
	}
	return -1
}
function cond_clic()
{
	var _e = cond_raton()
	if (_e < 0) exit
	if (_e < 100)
	{
		if (pes == 1 && cond_tope(cel[_e]) == 0)
		{
			snd3dw_play(snd_wrong, 0, false)
			scr_toast(1, tr("Primero ponlo en el nivel", "Place it in the level first", "Primeiro coloque-o no nível", "Prima inseriscilo nel livello", "请先放置到关卡中"))
			exit
		}
		snd3dw_play(snd_select_tile, 0, false)
		cond_elige(cel[_e])
		exit
	}
	var _n = global.condiciones_count mod 1000, _m = clamp(_n + ((_e == 101) ? 1 : -1), 1, cond_tope(global.condiciones_object))
	if (_m == _n) exit
	snd3dw_play(snd_add_wings, 0, false)
	cond_cantidad(_m)
}
// Con el botón de cantidad apretado, sigue sola
function cond_mantiene()
{
	if (pes != 1 || !mouse_check_button(mb_left)) { han = 0; exit }
	var _e = cond_raton()
	if (_e < 100) { han = 0; exit }
	han += 1
	if (han > 30 && han mod 4 == 0) cond_clic()
}
function cond_dibuja()
{
	if (pes == 0 || can_draw == 0) exit
	var _x = camera_get_view_x(view_get_camera(0)) - global.vdx, _y = camera_get_view_y(view_get_camera(0)) - global.vdy
	var _mar = make_colour_rgb(89, 15, 16), i, _c
	encima = cond_raton()
	draw_set_font(global.font_google)
	draw_set_halign(fa_left)
	draw_set_valign(fa_top)
	for (i = 0; i < array_length(cel); i++)
	{
		_c = cond_celda(i)
		if (cel[i] == global.condiciones_object)
		{
			draw_set_colour(c_white)
			px_caja(_c[0] - 1, _c[1] - 1, 16, 15.5)
		}
		cond_pinta(cel[i], _c[0], _c[1], 14, (pes == 2 || cond_tope(cel[i]) > 0) ? 1 : 0.3)
	}
	// La elegida, arriba, con su texto
	if (global.condiciones_object > 0)
	{
		cond_pinta(global.condiciones_object, _x + 67, _y + 60, 22)
		draw_set_colour(_mar)
		draw_set_valign(fa_middle)
		draw_text_ext(_x + 94, _y + 71 + texto_dy(), cond_texto(), 10, 214)
		draw_set_valign(fa_top)
		if (pes == 1)
		{
			var _n = global.condiciones_count mod 1000, _t = cond_tope(global.condiciones_object)
			draw_sprite_ext(spr_condiciones_button_up, (_n <= 1), _x + 68, _y + 168, 1, 1, 90, c_white, 1)
			draw_sprite_ext(spr_condiciones_button_up, (_n >= _t), _x + 128, _y + 152, 1, 1, 270, c_white, 1)
			draw_set_colour(c_white)
			draw_set_halign(fa_center)
			draw_set_valign(fa_middle)
			draw_text(_x + 98, _y + 160 + texto_dy(), string(_n))
			draw_set_halign(fa_left)
			if (global.condiciones_count >= 1000) draw_text(_x + 133, _y + 160 + texto_dy(), tr("Todos", "All", "Todos", "Tutti", "全部"))
			draw_set_valign(fa_top)
		}
	}
	else
	{
		draw_set_colour(_mar)
		draw_text_ext(_x + 67, _y + 64 + texto_dy(), tr("En el nivel todavía no hay nada que se pueda elegir", "There's nothing to choose in the level yet", "Ainda não há nada no nível para escolher", "Nel livello non c'è ancora niente da scegliere", "关卡中还没有可以选择的零件"), 10, 230)
	}
	// Flechitas naranjas
	if (encima >= 0)
	{
		var _x1, _y1, _w = 14, _h = 14
		if (encima < 100) { _c = cond_celda(encima); _x1 = _c[0]; _y1 = _c[1] }
		else { _x1 = _x + ((encima == 100) ? 68 : 112); _y1 = _y + 152; _w = 16; _h = 16 }
		var _an = current_time / 55
		esquina_hover(spr_nm_buttons_hover, _an, _x1, _y1, 1, 1, 0, c_white, 1)
		esquina_hover(spr_nm_buttons_hover, _an, _x1 + _w, _y1, 1, 1, 270, c_white, 1)
		esquina_hover(spr_nm_buttons_hover, _an, _x1, _y1 + _h, 1, 1, 90, c_white, 1)
		esquina_hover(spr_nm_buttons_hover, _an, _x1 + _w, _y1 + _h, 1, 1, 180, c_white, 1)
	}
	draw_set_colour(c_white)
}
// Aceptar: ¿se puede?
function cond_acepta()
{
	with (obj_condiciones)
	{
		if (pes != 0 && global.condiciones_object == 0)
		{
			snd3dw_play(snd_wrong, 0, false)
			scr_toast(1, tr("Elige una condición", "Choose a condition", "Escolha uma condição", "Scegli una condizione", "请选择条件"))
			return false
		}
		acepta = 1
	}
	global.condiciones = 1
	return true
}
// Al cerrar sin aceptar se queda la que había
function cond_cierra()
{
	if (acepta == 0 && global.condiciones == 1)
	{
		global.condiciones_type = prev[1]
		global.condiciones_object = prev[2]
		global.condiciones_count = prev[3]
	}
}

// ---------- Jugando ----------

// (al pasar por una tubería a la otra zona se vuelve a cargar el nivel, pero la cuenta sigue)
function cond_empieza()
{
	global.cond_activa = (global.condiciones == 1 && global.condiciones_type == 1)
	if (global.condiciones_type != 0 && !is_undefined(global.zona_viaje)) exit
	global.cond_n = 0
	global.cond_coins = global.coins
	global.condiciones_clear = (global.condiciones == 1 && global.condiciones_type == 0) ? 1 : 0
}
function cond_aviso(_bien)
{
	with (obj_alert_condicion) instance_destroy()
	with (instance_create(camera_get_view_x(view_get_camera(0)) + 54, camera_get_view_y(view_get_camera(0)) + 98, obj_alert_condicion))
	{
		if (_bien == 1) gana = 1
		else lose = 1
	}
}
function cond_suma(_id, _n = 1)
{
	if (!global.cond_activa || global.condiciones_object != _id) exit
	if (obj_levelmanager.editor == 1 || instance_exists(obj_player_goal_parent)) exit
	global.cond_n += _n
	if (global.condiciones_clear == 0 && global.cond_n >= global.condiciones_count mod 1000)
	{
		global.condiciones_clear = 1
		cond_aviso(1)
	}
}
// Qué enemigo es (0 = ninguno). Los caparazones, por su dibujo
function cond_enemigo(_i)
{
	var _o = object_get_name(_i.object_index)
	if (string_copy(_o, 1, 9) == "obj_shell")
	{
		if (string_pos("drybones", _o) > 0) return 0
		var _s = sprite_get_name(_i.sprite_index)
		if (string_pos("buzzy", _s) > 0) return 4
		if (string_pos("spiny", _s) > 0) return 5
		if (string_pos("drybones", _s) > 0) return 0
		// En Super Mario World el Koopa sale del caparazón: cuenta él, no su caparazón vacío
		return (global.apariencia == 2) ? 0 : 3
	}
	var _k = variable_struct_get(global.cond_nombres, _o)
	if (is_undefined(_k))
	{
		_k = 0
		var _l = global.cond_enem
		for (var i = 0; i < array_length(_l) && _k == 0; i += 2)
			if (string_copy(_o, 1, string_length(_l[i])) == _l[i]) _k = _l[i + 1]
		if (_k == 0 && _o == "obj_spike") _k = 21
		if (_k == 0 && _o == "obj_boo") _k = 25
		variable_struct_set(global.cond_nombres, _o, _k)
	}
	if (_k == -1) return 36 + kp_oficial(_i.quien)
	return _k
}
// quien (0 Larry 1 Iggy 2 Wendy 3 Lemmy 4 Morton 5 Roy 6 Ludwig) -> orden de la tabla
function kp_oficial(_q)
{
	switch (_q)
	{
		case 4: return 5
		case 5: return 4
	}
	return _q
}
// Ha muerto (o se lo ha tragado Yoshi). Cada enemigo cuenta una sola vez
function cond_cae(_i)
{
	if (!global.cond_activa || !instance_exists(_i)) exit
	if (cond_enemigo(_i) != global.condiciones_object) exit
	if (global.condiciones_object == 28 && _i.image_index != 0) exit   // el Pokey son varios trozos: cuenta la cabeza
	if (variable_instance_exists(_i, "cond_ya")) exit
	_i.cond_ya = 1
	cond_suma(global.condiciones_object)
}
// (instance_create) Lo que se crea cuando algo muere, se golpea un POW o se pisa un interruptor P
function cond_nace(_de, _o)
{
	switch (_o)
	{
		case obj_enemy_dead: case obj_enemy_dead_castle: case obj_big_plant_dead: case obj_big_plant_b_dead:
		case obj_bowser_dead: case obj_bowser_dead_castle: case obj_bowserjr_dead_castle: case obj_enemy_multidead:
		case obj_stomped: case obj_enemyparent_lava: case obj_spinsmoke:
			cond_cae(_de)
			break
		case obj_explosion:   // un Bob-omb que explota
			if (global.condiciones_object == 23) cond_cae(_de)
			break
		case obj_block_pow_active: cond_suma(44); break
		case obj_pswitch_press:   // (los botones N también lo crean: esos no son de P)
			if (_de.object_index == obj_pswitch && _de.elem mod 10 != 0) break
			cond_suma(45)
			break
	}
}
function cond_lleva(_o)   // ¿alguien lleva en las manos uno de estos?
{
	var _r = false
	with (_o) if (held == 1) _r = true
	return _r
}
// ¿Está el jugador así ahora mismo?
function cond_estado(_cl)
{
	var _p = global.powerup, _r = false
	switch (_cl)
	{
		case 10: return _p == 1
		case 11: return _p == -85
		case 12: return _p == 2
		case 13: return instance_exists(obj_invincibility)
		case 14: return _p == -77
		case 15: return _p == -50
		case 16: return _p == -80
		case 17: return _p == 3 || _p == -39
		case 18: return _p == -29
		case 19: return _p == 3
		case 20: return _p == -82
		case 21: return _p == -30
		case 22: return _p == -43
		case 23: return _p == -43
		case 24: return _p == -38
		case 25: return cond_lleva(obj_block_pow_hold)
		case 26: return cond_lleva(obj_pswitch)
		case 27: return cond_lleva(obj_spring)
		case 28: return global.yoshi == 2 && !instance_exists(obj_kuribo_drybones)
		case 29: return global.yoshi == 1
		case 30: return instance_exists(obj_helmet)
		case 31: return instance_exists(obj_helmet_spiny)
		case 32:
			with (obj_clown) if (inmario == 1) _r = true
			return _r
		case 33:
			with (obj_cloud_lakitu) if (inmario == 1) _r = true
			return _r
		case 34: return global.yoshi == 2 && instance_exists(obj_kuribo_drybones)
		case 35:
			with (obj_shell) if (held == 1)
			{
				var _s = sprite_get_name(sprite_index)
				if (object_index != obj_shell_drybones && string_pos("buzzy", _s) == 0 && string_pos("spiny", _s) == 0) _r = true
			}
			return _r
	}
	return false
}
function cond_paso()   // (obj_levelmanager, cada paso jugando con condición de Elementos o Estado)
{
	if (global.condiciones_type == 1)
	{
		var _d = global.coins - global.cond_coins
		if (_d < 0) _d += 100   // (a las 100 dan una vida y vuelve a empezar)
		global.cond_coins = global.coins
		if (_d > 0 && _d < 60) cond_suma(46, _d)
		exit
	}
	if (instance_exists(obj_player_goal_parent) || !instance_exists(obj_mario)) exit
	if (instance_exists(obj_mario_transform2)) exit
	var _si = false, _tb = cond_tabla(), _cl = _tb[global.condiciones_object][1]
	if (global.mj_activo)
	{
		with (obj_mario) if (mj_es_mario(object_index)) { mj_cargar(); if (cond_estado(_cl)) _si = true }
	}
	else _si = cond_estado(_cl)
	if (_si == (global.condiciones_clear == 1)) exit
	global.condiciones_clear = _si ? 1 : 0
	// (se puede dejar de estar así y volver: solo el sonido y la marca de Mario)
	snd3dw_play(_si ? snd_goal_enabled : snd_goal_disabled, 0, false)
}

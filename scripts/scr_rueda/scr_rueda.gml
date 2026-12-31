// Ruedas del editor (objetos y sonidos): los circulitos de los lados con lo que hay en la página a la que llevan,
// y las animaciones de pasar de una página a otra y de una sección a otra.

// Botones de arriba: x de la sección _i estando elegida _sel (la elegida es la barra ancha, en 133)
function cab_x(_i, _sel)
{
	if (_i < _sel) return 133 - 28 * (_sel - _i)
	if (_i > _sel) return 260 + 28 * (_i - _sel - 1)
	return 133
}
function rueda_suave(_t)
{
	_t = clamp(_t, 0, 1)
	return _t * _t * (3 - 2 * _t)
}
// Sección (0-3) de una página (0-13) de la rueda de objetos
function rueda_seccion(_p)
{
	if (_p < 2) return 0
	if (_p < 3) return 1
	if (_p < 9) return 2
	return 3
}
// Se está animando el cambio de página de la rueda de objetos
global.rueda_g = 0   // el nombre de lo del medio mientras se abre o se mueve: [texto, x, y, tamaño] (lo pinta obj_cursor)
function rueda_moviendo()
{
	if (!instance_exists(obj_panel_expand)) return false
	return obj_panel_expand.rt < 1
}
// Apunta qué cartas tiene cada página de la rueda de objetos (obj_panel_circle, al abrirla)
function rueda_apuntar()
{
	var _todas = [], _tipo = type, _spr = sprite_index, _img = image_index, _sel = image_selected
	var _cab = obj_panel_expand.header, _pag = obj_header.page
	for (var _p = 0; _p < 14; _p++)
	{
		event_user(_p)
		var _l = []
		with (obj_card_circle)
		{
			if (apuntada == 0)
			{
				apuntada = 1
				array_push(_l, [x - other.x, y - other.y, sprite_index, floor(image_index), disabled, obj])
			}
		}
		with (obj_card_circle) instance_destroy()
		array_push(_todas, [_l, (sprite_index == spr_panel_circle_7) ? 7 : 8, floor(image_index), image_selected])
	}
	type = _tipo
	sprite_index = _spr
	image_index = _img
	image_selected = _sel
	obj_panel_expand.header = _cab
	obj_header.page = _pag
	posicion = obj_panel_expand.value - 1
	image_selected = _todas[posicion][3]   // lo del medio, desde que empieza a abrirse
	obj_panel_expand.paginas = _todas
}
// Página que hay al lado (-1 = ninguna). _n = cuántas hay si da la vuelta, 0 si no
function rueda_vecina(_son, _p, _d)
{
	var _q = _p + _d
	if (_son) return (_q + 8) mod 8
	if (_q < 0 || _q > 13) return -1
	return _q
}
// Dibuja la página _p con el centro en _cx, _cy. _e = tamaño (1 = la grande, 0.5 = el circulito).
// _f = 0 circulito transparente, 1 rueda normal. _c = tamaño de lo del medio
function rueda_pinta(_son, _p, _cx, _cy, _e, _f, _c, _a)
{
	if (_p < 0 || _e <= 0.01) exit
	var _ca = lerp(0.85, 1, _f) * _a, _cen = 0, _cs = -1, _ci = 0
	if (_son)
	{
		if (_f < 1) draw_sprite_ext(spr_rueda_sonidos_mini, obj_rueda_sonidos.dib[_p], _cx, _cy, _e, _e, 0, c_white, (1 - _f) * _a)
		if (_f > 0) draw_sprite_ext(spr_rueda_sonidos_sin, obj_rueda_sonidos.dib[_p], _cx, _cy, _e, _e, 0, c_white, _f * _a)
		var _l = obj_rueda_sonidos.cartas[_p], _s = obj_rueda_sonidos.sitios[_p]
		for (var _i = 0; _i < array_length(_l); _i++)
		{
			var _o = _s[_i]
			draw_sprite_ext(spr_cards_sounds, _l[_i], _cx + (_o[0] - 192) * _e, _cy + (_o[1] - 131) * _e, _e, _e, 0, c_white, _ca)
		}
		_cen = spr_rueda_sonidos_centro
		_ci = _p
		_cs = spr_cards_sounds
	}
	else
	{
		var _g = obj_panel_expand.paginas[_p]
		if (_f < 1) draw_sprite_ext(spr_rueda_mini, _p, _cx, _cy, _e, _e, 0, c_white, (1 - _f) * _a)
		if (_f > 0) draw_sprite_ext((_g[1] == 7) ? spr_panel_circle_7_sin : spr_panel_circle_sin, _g[2], _cx, _cy, _e, _e, 0, c_white, _f * _a)
		var _l = _g[0]
		for (var _i = 0; _i < array_length(_l); _i++)
		{
			var _o = _l[_i], _ox = _cx + _o[0] * _e, _oy = _cy + _o[1] * _e
			draw_sprite_ext(_o[2], _o[3], _ox, _oy, _e, _e, 0, c_white, _ca)
			if (_o[4] == 1) draw_sprite_ext(spr_card_circle_disabled, 0, _ox, _oy + 6 * _e, _e, _e, 0, c_white, _ca)
		}
		_cen = spr_panel_circle_centro
		_ci = _g[2]
		_cs = spr_cards_SMB
		if (instance_exists(obj_panel_circle)) _cs = obj_panel_circle.sprite_selected
	}
	if (_c <= 0.01) exit
	draw_sprite_ext(_cen, _ci, _cx, _cy, _c * _e, _c * _e, 0, c_white, 1)
	var _im = 0, _baja = 0
	if (_son) _im = obj_rueda_sonidos.elegida
	else
	{
		if (instance_exists(obj_panel_circle)) _im = obj_panel_circle.image_selected
		var _lc = obj_panel_expand.paginas[_p][0]
		for (var _i = 0; _i < array_length(_lc); _i++)
			if (_lc[_i][3] == floor(_im)) { var _nm = rueda_nombre(_lc[_i][5]); if (_nm != "") { _baja = 5; rueda_caja(_cen, _ci, _cx, _cy, _c * _e); global.rueda_g = [_nm, _cx, _cy, _c * _e] } break }
	}
	draw_sprite_ext(_cs, _im, _cx - 11 * _c * _e, _cy + (_baja - 18) * _c * _e, _c * _e, _c * _e, 0, c_white, 1)
}
// La cajita blanca del medio 5 px más abajo, para que encima quepa el nombre: se tapa la de siempre con el color del círculo y se pinta la otra
function rueda_caja(_cen, _ci, _cx, _cy, _k)
{
	draw_sprite_part_ext(_cen, _ci, 52, 47, 32, 6, _cx - 16 * _k, _cy - 15.5 * _k, _k, _k, c_white, 1)
	draw_sprite_part_ext(_cen, _ci, 54, 54, 28, 28, _cx - 14 * _k, _cy - 10 * _k, _k, _k, c_white, 1)
}
// La rueda pasando de la página _de a la _a: el circulito viene al medio y crece, la que estaba se va al otro lado
function rueda_anima(_son, _t, _de, _a, _dir, _x, _y)
{
	// si no es la página de al lado (se ha pulsado una sección lejana) sale puesta, sin animación
	if (rueda_vecina(_son, _de, 1) != _a && rueda_vecina(_son, _de, -1) != _a)
	{
		rueda_pinta(_son, rueda_vecina(_son, _a, -1), _x + 65, _y + 126, 0.5, 0, 0, 1)
		rueda_pinta(_son, rueda_vecina(_son, _a, 1), _x + 319, _y + 126, 0.5, 0, 0, 1)
		rueda_pinta(_son, _a, _x + 192, _y + 125, 1, 1, 1, 1)
		if (_son || _a > 0) draw_sprite(spr_next_before, 0, _x + 51, _y + 111)
		if (_son || _a < 13) draw_sprite(spr_next_before, 1, _x + 304, _y + 111)
		exit
	}
	_dir = (rueda_vecina(_son, _de, 1) == _a) ? 1 : -1   // viene del lado en el que estaba
	var _u = rueda_suave(_t / 0.72), _c = clamp((_t - 0.66) / 0.34, 0, 1)
	_c = _c * (1 + 0.6 * (1 - _c))   // lo del medio sale un pelín más grande y se asienta
	var _ini = _x + 192 + 127 * _dir, _fin = _x + 192 - 127 * _dir
	// los circulitos nuevo y viejo
	rueda_pinta(_son, rueda_vecina(_son, _de, -_dir), _fin, _y + 126, 0.5 * (1 - _u), 0, 0, 1 - _u)
	rueda_pinta(_son, rueda_vecina(_son, _a, _dir), _ini, _y + 126, 0.5 * _u, 0, 0, _u)
	// la que se va: si no va a quedarse de circulito, se encoge del todo
	var _queda = (rueda_vecina(_son, _a, -_dir) == _de)
	if (!_queda) rueda_pinta(_son, rueda_vecina(_son, _a, -_dir), _fin, _y + 126, 0.5 * _u, 0, 0, _u)
	rueda_pinta(_son, _de, lerp(_x + 192, _fin, _u), _y + 125 + _u, lerp(1, _queda ? 0.5 : 0, _u), 1 - _u, 0, 1)
	// la que viene
	rueda_pinta(_son, _a, lerp(_ini, _x + 192, _u), _y + 126 - _u, lerp(0.5, 1, _u), _u, _c, 1)
	// las flechitas no se mueven
	if (_son || _a > 0) draw_sprite(spr_next_before, 0, _x + 51, _y + 111)
	if (_son || _a < 13) draw_sprite(spr_next_before, 1, _x + 304, _y + 111)
}
// Un botón de arriba con ancho _w (22 = redondo, 121 = la barra elegida)
function cab_pinta(_barra, _boton, _i, _x, _y, _w)
{
	_x = round(_x)
	_w = round(_w)
	if (_w <= 22)
	{
		if (global.hd) draw_sprite_ext(_boton, _i, _x, _y + 2, 1, 1, 0, c_black, 0.22)
		draw_sprite(_boton, _i, _x, _y)
		exit
	}
	if (global.hd)
	{
		draw_sprite_part_ext(_barra, _i, 60, 0, 1, 22, _x + 10, _y + 2, _w - 20, 1, c_black, 0.22)
		draw_sprite_part_ext(_barra, _i, 0, 0, 10, 22, _x, _y + 2, 1, 1, c_black, 0.22)
		draw_sprite_part_ext(_barra, _i, 111, 0, 10, 22, _x + _w - 10, _y + 2, 1, 1, c_black, 0.22)
	}
	draw_sprite_part_ext(_barra, _i, 60, 0, 1, 22, _x + 10, _y, _w - 20, 1, c_white, 1)
	draw_sprite_part(_barra, _i, 0, 0, 10, 22, _x, _y)
	draw_sprite_part(_barra, _i, 111, 0, 10, 22, _x + _w - 10, _y)
	draw_sprite_part(_boton, _i, 4, 4, 14, 14, _x + round(lerp(4, 10, (_w - 22) / 99)), _y + 4)
}
// Los botones de arriba al cambiar de sección: la barra se hace redonda y luego crece la nueva
function cab_anima(_barra, _boton, _n, _t, _de, _a, _x, _y, _nde, _na)
{
	var _u1 = rueda_suave(_t / 0.45), _u2 = rueda_suave((_t - 0.4) / 0.6)
	var _bx = _x + lerp(cab_x(0, _de), cab_x(0, _a), rueda_suave(_t))
	draw_set_font(global.font_google)
	draw_set_color(tex_col("PanelCircleColor", make_colour_rgb(89, 15, 16)))
	draw_set_halign(fa_center)
	draw_set_valign(fa_top)
	for (var _i = 0; _i < _n; _i++)
	{
		var _w = 22
		if (_i == _de) _w = lerp(121, 22, _u1)
		if (_i == _a) _w = lerp(22, 121, _u2)
		cab_pinta(_barra, _boton, _i, _bx, _y, _w)
		if (_i == _de && _t < 0.2)
		{
			draw_set_alpha(1 - _t / 0.2)
			draw_text(round(_bx + _w / 2), _y + 4, _nde)
		}
		if (_i == _a && _t > 0.75)
		{
			draw_set_alpha((_t - 0.75) / 0.25)
			draw_text(round(_bx + _w / 2), _y + 4, _na)
		}
		draw_set_alpha(1)
		_bx += _w + 6
	}
	draw_set_halign(fa_left)
	draw_set_color(c_white)
}

// Apunta los sonidos que hay en la barra (al elegir uno y al salir del modo Sonidos)
function barra_sonidos_guarda()
{
	var _b = array_create(12, 0)
	with (obj_card_item) if (value >= 0 && value < 12) _b[value] = [obj, obj_draw, bg_color]
	global.barra_sonidos = _b
}

// El nombre de la pieza elegida en la rueda, con los nombres oficiales de Super Mario Maker 2 ("" si no tiene)
function rueda_nombre(_obj)
{
	static _t = {
		o_ground: ["Suelo", "Ground"],
		o_slopes: ["Pendiente abrupta", "Steep Slope"],
		o_slope2: ["Pendiente suave", "Gentle Slope"],
		o_pipebase_res: ["Bloque sólido", "Hard Block"],
		o_tuberia_res: ["Tubería", "Pipe"],
		o_pinchos_res: ["Pinchos", "Spike Trap"],
		o_mushroom_platform_res: ["Plataforma champiñón", "Mushroom Platform"],
		o_semisolid_platform1: ["Plataforma flotante", "Semisolid Platform"],
		o_puente_res: ["Puente", "Bridge"],
		o_tubot_res: ["Tubería transparente", "Clear Pipe"],
		o_block_res: ["Bloque", "Block"],
		o_qblock_res: ["Bloque ?", "? Block"],
		o_block_hidden_res: ["Bloque oculto", "Hidden Block"],
		o_donut_res: ["Bloque rosquilla", "Donut Block"],
		o_noteblock_res: ["Bloque nota", "Note Block"],
		o_musicblock_res: ["Bloque musical", "Music Block"],
		o_pow_res: ["Bloque POW", "POW Block"],
		o_nube_res: ["Bloque nube", "Cloud Block"],
		o_ice_res: ["Bloque de hielo", "Ice Block"],
		o_vine_res: ["Parra", "Vine"],
		o_spikeblock_res: ["Bloque de pinchos", "Spike Block"],
		o_rock_res: ["Adoquín", "Stone"],
		o_pblock_res: ["Bloque P", "P Block"],
		o_pblock2_res: ["Bloque P", "P Block"],
		o_onoffblock_res: ["Bloque de puntos", "Dotted-Line Block"],
		o_coin_res: ["Moneda", "Coin"],
		o_coin10_res: ["Moneda 10", "10-Coin"],
		o_coin30_res: ["Moneda 30", "30-Coin"],
		o_coin50_res: ["Moneda 50", "50-Coin"],
		o_pink_coin_res: ["Moneda rosa", "Pink Coin"],
		o_icecoin_res: ["Moneda congelada", "Frozen Coin"],
		o_mushroom_res: ["Superchampiñón", "Super Mushroom"],
		o_fireflower_res: ["Flor de fuego", "Fire Flower"],
		o_star_res: ["Superestrella", "Super Star"],
		o_1up_res: ["Champiñón vida extra", "1-Up Mushroom"],
		o_egg_res: ["Huevo de Yoshi", "Yoshi's Egg"],
		o_egg_red_res: ["Huevo de Yoshi", "Yoshi's Egg"],
		o_goomba_res: ["Goomba", "Goomba"],
		o_goombrat_res: ["Goombrat", "Goombrat"],
		o_koopa_res: ["Koopa", "Koopa Troopa"],
		o_koopa_red_res: ["Koopa", "Koopa Troopa"],
		o_buzzybeetle_res: ["Buzzy Beetle", "Buzzy Beetle"],
		o_buzzybeetle_b_res: ["Caparazón de Buzzy Beetle", "Buzzy Shell"],
		o_spiketop_res: ["Punzón", "Spike Top"],
		o_pplant_res: ["Planta Piraña", "Piranha Plant"],
		o_plant_fire_res: ["Piraña Pirómana", "Fire Piranha Plant"],
		o_spiny_res: ["Pinchón", "Spiny"],
		o_spiny_shell_res: ["Caparazón de Pinchón", "Spiny Shell"],
		o_bullebill_base_res: ["Cañón Bill", "Bill Blaster"],
		o_bullebill_base_red_res: ["Cañón Bill", "Bill Blaster"],
		o_billbanzai_res: ["Bill Banzai", "Banzai Bill"],
		o_billbanzai_red_res: ["Bill Banzai Buscador", "Bull's-Eye Banzai"],
		o_blooper_res: ["Blooper", "Blooper"],
		o_cheepcheep_res: ["Cheep Cheep", "Cheep Cheep"],
		o_cheepcheep2_res: ["Cheep Cheep", "Cheep Cheep"],
		o_thwomp_res: ["Roca Picuda", "Thwomp"],
		o_boo_res: ["Boo", "Boo"],
		o_drybones_res: ["Huesitos", "Dry Bones"],
		o_pezhueso_res: ["Pezueso", "Fish Bone"],
		o_lakitu_res: ["Lakitu", "Lakitu"],
		o_podoboo_res: ["Gota de Lava", "Lava Bubble"],
		o_magikoopa_res: ["Kamek", "Kamek"],
		o_rocky_res: ["Tortopo", "Rocky Wrench"],
		o_monty_res: ["Topo Monty", "Monty Mole"],
		o_bobomb_res: ["Bob-omb", "Bob-omb"],
		o_bobomb_ready_res: ["Bob-omb encendido", "Lit Bob-omb"],
		o_hammerbro_res: ["Hermano Martillo", "Hammer Bro"],
		o_firebro_res: ["Hermano Fuego", "Fire Bro"],
		o_sledgebro_res: ["Hermano Maza", "Sledge Bro"],
		o_chomp_res: ["Chomp Cadenas", "Chain Chomp"],
		o_muncher_res: ["Mordiscador", "Muncher"],
		o_floruga_res: ["Floruga", "Wiggler"],
		o_floruga_angry_res: ["Floruga furiosa", "Angry Wiggler"],
		o_clown_res: ["Helikoopa", "Koopa Clown Car"],
		o_clown_fire_res: ["Helikoopa de Fuego", "Fire Koopa Clown Car"],
		o_bowser_res: ["Bowser", "Bowser"],
		o_bowserjr_res: ["Bowsy", "Bowser Jr."],
		o_boomboom_res: ["Bum Bum", "Boom Boom"],
		o_spike_res: ["Spike", "Spike"],
		o_pokey_res: ["Pokey", "Pokey"],
		o_mechakoopa_res: ["Mechakoopa", "Mechakoopa"],
		o_pyonchu_res: ["Ratipoing", "Skipsqueak"],
		o_charginchuck_res: ["Bronco", "Bully"],
		o_angrysun_res: ["Sol", "Angry Sun"],
		o_lemmy_res: ["Lemmy", "Lemmy"],
		o_morton_res: ["Morton", "Morton"],
		o_larry_res: ["Larry", "Larry"],
		o_wendy_res: ["Wendy", "Wendy"],
		o_iggy_res: ["Iggy", "Iggy"],
		o_roy_res: ["Roy", "Roy"],
		o_ludwig_res: ["Ludwig", "Ludwig"],
		o_platform_res: ["Plataforma móvil", "Lift"],
		o_platform_blue_res: ["Plataforma inestable", "Flimsy Lift"],
		o_pswitch_res: ["Interruptor P", "P Switch"],
		o_door_res: ["Puerta de teletransporte", "Warp Door"],
		o_door_switch_res: ["Puerta de teletransporte P", "P Warp Door"],
		o_door_lock_res: ["Puerta cerrada con llave", "Key Door"],
		o_firebar_res: ["Barrera de fuego", "Fire Bar"],
		o_cannon_res: ["Cañón", "Cannon"],
		o_cannon_red_res: ["Cañón", "Cannon"],
		o_soplete_res: ["Soplete", "Burner"],
		o_spring_res: ["Trampolín", "Trampoline"],
		o_spring_land_res: ["Trampolín", "Trampoline"],
		o_lava_lift_res: ["Plataforma lava", "Lava Lift"],
		o_fast_lava_lift_res: ["Plataforma lava rápida", "Fast Lava Lift"],
		o_cinta_res: ["Cinta transportadora", "Conveyor Belt"],
		o_arrow_res: ["Flecha", "Arrow Sign"],
		o_key_res: ["Llave", "Key"],
		o_keyflip_res: ["Keyflip", "Keyflip"],
		o_dashpanel_res: ["Bloque turbo", "Dash Block"],
		o_rocangrejo_res: ["Rocangrejo", "Huckit Crab"],
		o_mini_icicle_res: ["Carámbano pequeño", "Small Icicle"],
		o_mini_icicle2_res: ["Carámbano pequeño", "Small Icicle"],
		o_hen_mushroom_res0: ["Champiñón flacucho", "Weird Mushroom"],
		o_hen_mushroom_res1: ["Traje de martillo", "Hammer Suit"],
		o_checkpoint_res: ["Banderín de etapa", "Checkpoint Flag"],
		o_grinder_res: ["Sierra", "Grinder"],
		o_bumper_res: ["Rosca", "Bumper"],
		o_oneway_res: ["Muro unidireccional", "One-Way Wall"],
		o_rails_res: ["Raíl", "Track"],
		o_balancin_res: ["Balancín", "Seesaw"],
		o_serpiente_res: ["Bloque serpiente", "Snake Block"],
		o_claw_res: ["Garra oscilante", "Swinging Claw"],
		o_torbellino_res: ["Torbellino", "Twister"],
		o_skewer_res: ["Pilar espinoso", "Spike Pillar"],
		o_icicle_res: ["Carámbano", "Icicle"],
		o_icicle2_res: ["Carámbano", "Icicle"],
		o_warpbox_res: ["Caja teletransporte", "Warp Box"],
		o_boomerangbro_res: ["Hermano Bumerán", "Boomerang Bro"],
		o_cooligan_res: ["Patinagüino", "Cooligan"],
		o_waddlewing_res: ["Ardilla Voladora", "Waddlewing"],
		o_ninji_res: ["Ninji", "Ninji"],
		o_grrrol_new_res: ["Pedruscón", "Grrrol"],
		o_icebro_res: ["Hermano Hielo", "Ice Bro"],
		o_bonybeetle_res: ["Huesito Bicho", "Bony Beetle"],
		o_foo_res: ["Neblino", "Foo"],
		o_torpedolauncher_res: ["Lanzatorpedos", "Torpedo Launcher"],
		o_noteblock_s_res: ["Bloque nota", "Note Block"],
		o_bouncycloud_res: ["Nube elástica", "Bouncy Cloud"],
		o_hen_mushroom_res2: ["Globo de poder", "Power Balloon"],
		o_hen_mushroom_res4: ["Supermartillo", "Super Hammer"],
		o_frogsuit_res0: ["Espada Maestra", "Master Sword"],
		o_frogsuit_res1: ["Traje de rana", "Frog Suit"],
		o_frogsuit_res2: ["Globo de poder", "Power Balloon"],
		o_frogsuit_res3: ["Superbellota", "Super Acorn"],
		o_frogsuit_res5: ["Superbellota", "Super Acorn"],
		o_frogsuit_res4: ["Supercampana", "Super Bell"],
		o_cap_res0: ["Gran champiñón", "Big Mushroom"],
		o_cap_res1: ["Superhoja", "Super Leaf"],
		o_cap_res2: ["Pluma de capa", "Cape Feather"],
		o_cap_res3: ["Champicóptero", "Propeller Mushroom"],
		o_cap_res5: ["Champicóptero", "Propeller Mushroom"],
		o_cap_res4: ["Caja helicóptero", "Propeller Box"],
		o_goomba_res2: ["Goombaya", "Galoomba"],
		o_goombrat_res2: ["Goombratín", "Goombud"],
		o_vine_res4: ["Árbol", "Tree"],
		o_bowser_res4: ["Bowser Felino", "Meowser"],
		o_clown_res3: ["Minihelikoopa", "Junior Clown Car"],
		o_clown_fire_res3: ["Minihelikoopa de Fuego", "Fire Junior Clown Car"],
		o_clown_res5: ["Minihelikoopa", "Junior Clown Car"],
		o_clown_fire_res5: ["Minihelikoopa de Fuego", "Fire Junior Clown Car"],
		o_egg_res0: ["Goomba en zapato", "Shoe Goomba"],
		o_egg_res1: ["Goomba en zapato", "Shoe Goomba"],
		o_egg_red_res0: ["Goomba en zapato de tacón", "Stiletto Goomba"],
		o_egg_red_res1: ["Goomba en zapato de tacón", "Stiletto Goomba"],
		o_hen_mushroom_res3: ["Traje de pingüino", "Penguin Suit"],
		o_hen_mushroom_res5: ["Traje de pingüino", "Penguin Suit"]
	}
	var _n = object_get_name(_obj)
	if (string_copy(_n, 1, 4) != "obj_") return ""
	_n = "o_" + string_delete(_n, 1, 4)
	if (_n == "o_slopes" && global.rampa_tipo == 2) _n = "o_slope2"
	var _e = global.apariencia
	if (_e == 3 && global.estilo_3dw == 1) _e = 4
	else if (_e == 3 && global.estilo_3dw == 2) _e = 5
	var _v = variable_struct_get(_t, _n + string(_e))
	if (is_undefined(_v)) _v = variable_struct_get(_t, _n)
	if (is_undefined(_v)) return ""
	return (global.idioma == 0) ? _v[0] : _v[1]
}
// El globo marrón con el nombre, encima de la carta del medio (_x, _y: la punta del pico)
function rueda_globo(_txt, _x, _y, _k = 1)
{
	if (_txt == "" || _k <= 0.02) exit
	if (_k != 1)   // creciendo con la cajita
	{
		matrix_set(matrix_world, matrix_build(_x, _y, 0, 0, 0, 0, _k, _k, 1))
		rueda_globo(_txt, 0, 0)
		matrix_set(matrix_world, matrix_build_identity())
		exit
	}
	var _fa = draw_get_halign(), _fv = draw_get_valign(), _fo = draw_get_font(), _co = draw_get_colour()
	draw_set_font(global.font_google)
	var _w = max(20, string_width(_txt) * 0.8 + 12), _x1 = round(_x - _w / 2), _x2 = round(_x + _w / 2)
	draw_set_colour(make_colour_rgb(97, 29, 30))
	px_roundrect(_x1, _y - 17, _x2, _y - 4, 13, 13, false)
	if (global.hd) for (var _i = 0; _i < 16; _i++) px_caja(_x - 4 + _i * 0.25, _y - 4 + _i * 0.25, 8 - _i * 0.5, 0.25)   // el pico, a cuarto de píxel
	else for (var _i = 0; _i < 4; _i++) draw_rectangle(_x - 4 + _i, _y - 4 + _i, _x + 3 - _i, _y - 4 + _i, false)
	draw_set_colour(c_white)
	draw_set_halign(fa_center)
	draw_set_valign(fa_middle)
	draw_text_transformed(_x, _y - 10.5 + texto_dy(), _txt, 0.8, 0.8, 0)
	draw_set_halign(_fa)
	draw_set_valign(_fv)
	draw_set_font(_fo)
	draw_set_colour(_co)
}

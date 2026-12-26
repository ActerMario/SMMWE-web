// Pasos según lo que se pisa (3.6.0): 0 tierra, 1 piedra, 2 madera, 3 arena, 4 nieve, 5 hojas, 6 nube
function scr_step_sounds(argument0, argument1) {
	switch argument0
	{
	    case 0: snd3dw_play((argument1 == 0) ? snd_NSMBU_step_dirtright : snd_NSMBU_step_dirtleft, 0, false); break
	    case 1: snd3dw_play((argument1 == 0) ? snd_NSMBU_step_rockright : snd_NSMBU_step_rockleft, 0, false); break
	    case 2: snd3dw_play((argument1 == 0) ? snd_NSMBU_step_woodright : snd_NSMBU_step_woodleft, 0, false); break
	    case 3: snd3dw_play((argument1 == 0) ? snd_NSMBU_step_sandright : snd_NSMBU_step_sandleft, 0, false); break
	    case 4: snd3dw_play((argument1 == 0) ? snd_NSMBU_step_snowright : snd_NSMBU_step_snowleft, 0, false); break
	    case 5: snd3dw_play((argument1 == 0) ? snd_NSMBU_step_leafright : snd_NSMBU_step_leafleft, 0, false); break
	    case 6: snd3dw_play((argument1 == 0) ? snd_NSMBU_step_cloudright : snd_NSMBU_step_cloudleft, 0, false); break
	}
}

// Qué se pisa en (_x1.._x2, _y), como en la 3.6.0
function paso_material(_x1, _y, _x2) {
	var _solido = collision_rectangle(_x1, _y, _x2, _y + 1, obj_modelsolid, 0, 0)
	var _suelo = collision_rectangle(_x1, _y, _x2, _y + 1, obj_groundparent, 0, 0)
	if (collision_rectangle(_x1, _y, _x2, _y + 1, obj_nube, 0, 0)) return 6;
	if (collision_rectangle(_x1, _y, _x2, _y + 1, obj_plataforma, 0, 0) || collision_rectangle(_x1, _y, _x2, _y + 1, obj_plataforma_blue, 0, 0)) return 2;
	var _t = global.bg_level
	var _p = collision_rectangle(_x1, _y, _x2, _y + 1, obj_modelsizable, 0, 0)
	if (_p != noone && instance_exists(_p))
	{
		if (_p.type == 1) return (_t == "airship") ? 1 : 0;   // seta
		if (_p.type == 2) return (_t == "airship") ? 1 : 2;   // puente
		// plataforma semisólida: cada una de las tres de cada tema es de una cosa
		var _s = _p.sprite
		var _s1 = (_s == scr_semisolid_platform1_sprites()), _s2 = (_s == scr_semisolid_platform2_sprites()), _s3 = (_s == scr_semisolid_platform3_sprites())
		switch (_t)
		{
			case "ground":
				if (_s1) return 0;
				return (_s2 || _s3) ? 5 : 1;
			case "underground": return _s3 ? 2 : 1;
			case "desert": return 3;
			case "snow": return 4;
			case "forest":
			case "fall": return _s1 ? 2 : 5;
			case "ghost": return _s2 ? 1 : 2;
			case "airship": return 2;
			case "castle": return _s3 ? 2 : 1;
			case "beach": return _s3 ? 5 : 2;
			case "mountain":
				if (global.modo_noche == 1) return _s3 ? 2 : 1;
				return _s2 ? 1 : 2;
		}
		return 1;
	}
	if (_solido || _suelo)
	{
		switch (_t)
		{
			case "ground":
			case "sky": return 0;
			case "airship":
				if (_solido) return 2;
				return _suelo ? 0 : 1;
			case "desert": return 3;
			case "ghost": return 2;
			case "snow": return 4;
			case "forest":
			case "fall":
			case "beach": return 5;
		}
	}
	return 1;
}

// Sonido de poner el elemento de fuego en un enemigo (3.6.0)
function scr_snd_fire_element() {
	if (global.apariencia == 3) return snd_nsmbu_fireelement;
	if (global.apariencia == 2) return snd_flames;
	return snd_SMB3_bowser_fire;
}

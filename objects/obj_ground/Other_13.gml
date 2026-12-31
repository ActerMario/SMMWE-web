var vobj,depht;
// Rampas (ver scr_auto_tile_slope): la pieza se dibuja sin hacer de bloque y la rampa pone su
// colisión en diagonal. La rampa de techo es bloque solo en su mitad de arriba
rampa_reajustar()
var _sv = (suave_i >= 0 || suave_o >= 0) ? suave_spr(sprite_index) : -1
if (_sv >= 0 && suave_i >= 0 && suave_i < 4)   // rampa suave
{
	with (instance_create_depth(x, y, 5, obj_modelbgo_dec))
	{
		rel_suelo = true
		image_speed = 0
		sprite_index = _sv
		image_index = other.suave_i
	}
	with (instance_create_depth(x, y, 5, (suave_i < 2) ? obj_sloperight : obj_slopeleft))
	{
		suave = other.suave_i
		mask_index = asset_get_index("spr_suave_masc" + string(suave))
	}
	exit
}
if (rampa_es(sprite_index, image_index))
{
	var _rk = round(image_index - rampa_base(sprite_index))
	with (instance_create_depth(x, y, 5, obj_modelbgo_dec))
	{
		rel_suelo = true   // pieza de suelo (rampa): con relieve en 3D World
		image_speed = 0
		sprite_index = other.sprite_index
		image_index = other.image_index
		if (_sv >= 0 && other.suave_i >= 8)   // de techo, bajo una rampa de suelo
		{
			sprite_index = _sv
			image_index = other.suave_i
		}
	}
	if (_rk == 0 || _rk == 4)
		instance_create_depth(x, y, 5, obj_sloperight)
	else if (_rk == 1 || _rk == 5)
		instance_create_depth(x, y, 5, obj_slopeleft)
	else
	{
		// obj_modelsolid para que se borre al volver al editor
		with (instance_create_depth(x, y, 5, obj_modelsolid))
		{
			sprite_index = spr_square
			mask_index = spr_square
			image_yscale = 0.5
			visible = false
		}
	}
	exit
}
// Esquinas de rampa encima de la pieza normal
if (!variable_instance_exists(id, "rampa_ov1")) rampa_calc_ov(image_index)
var _ov = rampa_ov1
if (_sv >= 0 && suave_o >= 0)
{
	with (instance_create_depth(x, y, 4, obj_modelbgo_dec))
	{
		rel_suelo = true
		image_speed = 0
		sprite_index = _sv
		image_index = other.suave_o
	}
}
repeat (2)
{
	if (_ov >= 0)
	{
		with (instance_create_depth(x, y, 4, obj_modelbgo_dec))
		{
			rel_suelo = true
			image_speed = 0
			sprite_index = other.sprite_index
			image_index = _ov
		}
	}
	_ov = rampa_ov2
}
if image_index = 50
	image_index = 9
else if image_index = 51
	image_index = 10
else if image_index = 52
	image_index = 39
else if image_index = 53
	image_index = 42
else if image_index = 56
	image_index = 8
else if image_index = 57
	image_index = 11
else if image_index = 70
	image_index = 33
if (image_index == 28 || image_index == 29 || image_index == 30 || image_index == 31 || image_index == 32 || image_index == 33 || image_index == 34 || image_index == 35 || image_index == 36 || image_index == 37 || image_index == 38 || image_index == 39 || image_index == 40 || image_index == 41 || image_index == 42 || image_index == 43 || image_index == 47 || image_index == 48 || image_index == 49){
    vobj = obj_modelbgo
	depht = 280
}
else{
    vobj = obj_modelsolid
	depht = 5
}
with (instance_create_depth(x, y, depht, vobj))
{
    image_speed = 0
    sprite_index = other.sprite_index
    image_index = other.image_index
    if (object_index == obj_modelbgo)
        depth = 5
}


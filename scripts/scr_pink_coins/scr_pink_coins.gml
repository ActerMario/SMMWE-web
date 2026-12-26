function scr_pink_coins()
{
	if global.apariencia = 0{
    switch global.pink_coins_total
    {
        case 1:
            return spr_SMB_pinkcoin_hub1;
        case 2:
            return spr_SMB_pinkcoin_hub2;
        case 3:
            return spr_SMB_pinkcoin_hub3;
        case 4:
            return spr_SMB_pinkcoin_hub4;
        case 5:
            return spr_SMB_pinkcoin_hub5;
        case 6:
            return spr_SMB_pinkcoin_hub6;
        case 7:
            return spr_SMB_pinkcoin_hub7;
        case 8:
            return spr_SMB_pinkcoin_hub8;
        case 9:
            return spr_SMB_pinkcoin_hub9;
        case 10:
            return spr_SMB_pinkcoin_hub10;
        default:
            return spr_SMB_pinkcoin_hub5;
    }
	}
	else if global.apariencia = 1{
    switch global.pink_coins_total
    {
        case 1:
            return spr_SMB3_pinkcoin_hub1;
        case 2:
            return spr_SMB3_pinkcoin_hub2;
        case 3:
            return spr_SMB3_pinkcoin_hub3;
        case 4:
            return spr_SMB3_pinkcoin_hub4;
        case 5:
            return spr_SMB3_pinkcoin_hub5;
        case 6:
            return spr_SMB3_pinkcoin_hub6;
        case 7:
            return spr_SMB3_pinkcoin_hub7;
        case 8:
            return spr_SMB3_pinkcoin_hub8;
        case 9:
            return spr_SMB3_pinkcoin_hub9;
        case 10:
            return spr_SMB3_pinkcoin_hub10;
        default:
            return spr_SMB3_pinkcoin_hub5;
    }
	}
	else if global.apariencia = 3{
    switch global.pink_coins_total
    {
        case 1:
            return spr_NSMBU_pinkcoin_hub1;
        case 2:
            return spr_NSMBU_pinkcoin_hub2;
        case 3:
            return spr_NSMBU_pinkcoin_hub3;
        case 4:
            return spr_NSMBU_pinkcoin_hub4;
        case 5:
            return spr_NSMBU_pinkcoin_hub5;
        case 6:
            return spr_NSMBU_pinkcoin_hub6;
        case 7:
            return spr_NSMBU_pinkcoin_hub7;
        case 8:
            return spr_NSMBU_pinkcoin_hub8;
        case 9:
            return spr_NSMBU_pinkcoin_hub9;
        case 10:
            return spr_NSMBU_pinkcoin_hub10;
        default:
            return spr_NSMBU_pinkcoin_hub5;
    }
	}
	else{
    switch global.pink_coins_total
    {
        case 1:
            return spr_pinkcoin_hub1;
        case 2:
            return spr_pinkcoin_hub2;
        case 3:
            return spr_pinkcoin_hub3;
        case 4:
            return spr_pinkcoin_hub4;
        case 5:
            return spr_pinkcoin_hub5;
        case 6:
            return spr_pinkcoin_hub6;
        case 7:
            return spr_pinkcoin_hub7;
        case 8:
            return spr_pinkcoin_hub8;
        case 9:
            return spr_pinkcoin_hub9;
        case 10:
            return spr_pinkcoin_hub10;
        default:
            return spr_pinkcoin_hub5;
    }
	}
}



// Apunta las monedas rojas del nivel (posición inicial), de izquierda a derecha: cada una tiene su hueco en el HUD
function scr_pink_lista()
{
	global.pink_lista = []
	with (obj_pink_coin)
		array_push(global.pink_lista, [xstart, ystart, false])
	array_sort(global.pink_lista, function(a, b) { return (a[0] != b[0]) ? (a[0] - b[0]) : (a[1] - b[1]); })
}

// Marca una moneda como cogida o no. Se apunta aquí porque las que están lejos se desactivan
function scr_pink_marca(_x, _y, _si)
{
	if (!variable_global_exists("pink_lista")) return;
	for (var i = 0; i < array_length(global.pink_lista); i++)
	{
		var _p = global.pink_lista[i]
		if (_p[0] == _x && _p[1] == _y) _p[@ 2] = _si
	}
}

// HUD de monedas rojas como en 3.5.1: "[. . .]" con la moneda en el hueco de cada una que ya has cogido
// (no se rellenan por orden). _x/_y: donde iría el sprite del contador; _e: escala
function scr_pink_hud(_x, _y, _e)
{
	var _s = scr_pink_coins()
	var _n = global.pink_coins_total
	draw_sprite_ext(_s, 0, _x, _y, _e, _e, 0, c_white, 1)
	if (array_length(global.pink_lista) != _n)
	{
		// Sin lista (no debería pasar): como antes, por número
		draw_sprite_ext(_s, global.pink_coins, _x, _y, _e, _e, 0, c_white, 1)
		return;
	}
	var _k = sprite_get_width(_s) / 144   // NSMBU va a doble tamaño
	var _h = sprite_get_height(_s)
	for (var i = 0; i < _n; i++)
	{
		var _p = global.pink_lista[i]
		if (!_p[2])
			continue
		var _x0 = (120 - 12 * (_n - 1 - i)) * _k + ((_k > 1) ? 3 : 0)
		draw_sprite_part_ext(_s, _n, _x0, 0, 12 * _k, _h, _x + _x0 * _e, _y, _e, _e, c_white, 1)
	}
}

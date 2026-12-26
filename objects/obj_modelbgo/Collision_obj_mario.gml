mj_ctx_otro()
// En una rampa el pie de cuesta arriba se mete un poco en la pieza de relleno de debajo (los pies van
// por el centro): eso no es estar atrapado dentro del suelo (se quedaba agachado y sin poder subir)
var _rampa = false
with (other)
	if (rampa_debajo() || collision_rectangle(bbox_left - 2, bbox_bottom - 14, bbox_right + 2, bbox_bottom + 10, obj_slopeparent, false, true) != noone)
		_rampa = true
if (!_rampa && object_index != obj_modelbgo_dec && place_meeting(x, y, other) && image_index != 39 && image_index != 42)
{
    with (other.id)
    {
        gravity = 0
        hspeed = 0
        vspeed = 0
        isduck = 1
    }
}


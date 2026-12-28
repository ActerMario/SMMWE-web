switch global.apariencia
{
    case 0:
        jumping = 1
        hspeed = 1
        if (swimming == 0)
            vspeed = -4.4
        else
            vspeed = -2.2
        break
    case 1:
        jumping = 1
        hspeed = 1
        if (swimming == 0)
            vspeed = -4.4
        else
            vspeed = -2.2
        break
    case 2:
        for (i = 0; i < 4; i++)
        {
            with (instance_create((x + 8), (y + 8), obj_shard))
            {
                sprite_index = spr_egg_bits
                motion_set(other.motion[other.i], 4)
                image_speed = 0
                image_index = other.i
                alarm[0] = 25
            }
        }
        visible = false
        alarm[2] = 2
        break
    case 3:
        // El dibujo de NSMBU es la animación entera de la cáscara rompiéndose: se ve una vez, en su sitio
        var _xb = x, _yb = y, _sb = spr_NSMBU_egg_bits
        if (object_index == obj_egg_red)
        {
            _xb = x - 8
            _sb = spr_NSMBU_egg_bits_red
        }
        else if (object_index == obj_egg_blue)
            _sb = spr_NSMBU_egg_bits_blue
        with (instance_create(_xb, _yb, obj_smoke))
        {
            sprite_index = _sb
            image_index = 0
            image_speed = 0.5
        }
        visible = false
        alarm[2] = 2
        break
}


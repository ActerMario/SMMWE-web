var pow, ground_block, spd;
if (global.bg_level == "underwater" || (global.modo_noche == 1 && global.bg_level == "sky") || (global.modo_noche == 1 && global.bg_level == "airship") || (instance_exists(obj_lava_water) && y > (obj_lava_water.y + 16) && ((global.bg_level == "forest" && global.modo_noche == 0) || global.bg_level == "beach")))
    swimming = 1
else
    swimming = 0
if (collision_rectangle(bbox_left, (bbox_top + 2), bbox_right, (bbox_bottom - 1), obj_lava_water, 0, 0) && global.apariencia != 0)
{
    if (salpi == 0)
    {
        salpicadura = 1
        salpi = 1
        alarm[1] = 1
    }
}
else
{
    salpi = 0
    salpicadura = 0
}
// Thwomp rojo con «todas las direcciones» (direct_t 0): ataca hacia donde esté Mario
var _d = direct_t
var _ya = false, _cerca = true   // _ya: sale ya; _cerca: sale al acercarse Mario
if (aire == 1)
{
    // De aire: sale cuando el jugador se mueve hacia allí, esté donde esté
    _cerca = false
    _ya = thwomp_aire_mover()
    if (direct_t == 0)
        _d = dir_act
}
else if (direct_t == 0)
{
    if (ready == 0)
        dir_act = thwomp_dir_mario()
    _d = dir_act
    // En diagonal: al llegar a la altura de Mario se para y va hacia él de lado (thwomp_alinear)
    var _al = thwomp_alinear(_d)
    if (_al >= 0)
    {
        dir_act = _al
        _d = _al
    }
}
if (aire == 0)
    _ya = (direct_t == 0 && _d != 0)
switch _d
{
    case 0:
        event_user(4)
        break
    case 1:
        if (ready < 2)
            event_user(4)
        if (ready == 0 && (_ya || (_cerca && instance_exists(obj_mario) && obj_mario.x > (bbox_left - 32) && obj_mario.x < (bbox_right + 32) && y < (obj_mario.y + 17))))
        {
            if (collision_rectangle(bbox_left, (bbox_bottom + 2), bbox_right, (bbox_bottom + 2), obj_solidtop, 0, 0) || collision_rectangle(bbox_left, (bbox_bottom + 2), bbox_right, (bbox_bottom + 2), obj_physicssolid, 0, 0) || collision_rectangle(bbox_left, (bbox_bottom + 2), bbox_right, (bbox_bottom + 2), obj_spring, 0, 0))
            {
                vspeed = -1.5
                ready = 1
            }
            else
                ready = 1
        }
        else if (ready == 1)
        {
            if (gravity == 0)
            {
                snd3dw_stop(scr_snd_thwomp())
                snd3dw_play(scr_snd_thwomp(), 0, false)
                init_shake(1)
                groundpount_cont = 4
                ready = 2
				vspeed = 0
                if (global.apariencia == 3)
                {
                    with (instance_create(x, bbox_bottom, obj_smoke))
                    {
                        sprite_index = spr_NSMBU_smoke_thwomp
                        depth = -3
                    }
                }
                else
                {
                    instance_create((bbox_left - 8), (bbox_bottom - 8), obj_smoke)
                    instance_create((bbox_right - 8), (bbox_bottom - 8), obj_smoke)
                }
                alarm[0] = 60
            }
        }
        else if (ready == 3)
        {
            if (collision_rectangle(bbox_left, (bbox_top - 2), bbox_right, bbox_top, obj_solid, 0, 0) || collision_rectangle(bbox_left, (bbox_top - 2), bbox_right, bbox_top, obj_physicssolid, 0, 0) || collision_rectangle(bbox_left, (bbox_top - 2), bbox_right, bbox_top, obj_bullebill_base, 0, 0) || collision_rectangle(bbox_left, (bbox_top - 2), bbox_right, bbox_top, obj_onewaygate_bottom, 0, 0) || collision_rectangle((bbox_left + 2), (bbox_top - 2), (bbox_right - 2), bbox_top, obj_thwomp, 0, 1))
            {
                ready = 0
                groundpount_cont = 0
                vspeed = 0
                ystart = y
                y = ystart
            }
            else if (y < (ystart + 1))
            {
                ready = 0
                groundpount_cont = 0
                vspeed = 0
                y = ystart
            }
        }
        if (groundpount_cont > 0)
        {
            groundpount_cont--
            pow = collision_rectangle(bbox_left, (bbox_bottom + 2), bbox_right, ((bbox_bottom + vspeed) + 2), obj_block_pow_hold, 0, 0)
            if pow
            {
                with (pow)
                {
                    explode = 1
                    event_user(6)
                }
            }
            ground_block = collision_rectangle(bbox_left, (bbox_bottom + 2), bbox_right, ((bbox_bottom + vspeed) + 2), obj_blockparent, 0, 0)
            if (ground_block && ground_block.object_index != obj_noteblock && ground_block.object_index != obj_musicblock && ground_block.object_index != obj_noteblock_s && ground_block.ready == 0)
            {
                if (ground_block.object_index == obj_flipblock)
                {
                    with (ground_block)
                        alarm[2] = 1
                }
                else
                {
                    with (ground_block)
                        event_user(3)
                }
            }
        }
        break
    case 2:
        event_user(3)
        if (ready == 0 && (_ya || (_cerca && instance_exists(obj_mario) && obj_mario.x < (bbox_left + 4) && obj_mario.x > (bbox_left - 112) && obj_mario.y > (bbox_top - 40) && obj_mario.y < (bbox_bottom - 7))))
            ready = 1
        else if (ready == 1)
        {
            if (collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 2), obj_solid, 0, 0) || collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 2), obj_physicssolid, 0, 0) || collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 2), obj_bullebill_base, 0, 0) || collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 2), obj_onewaygate_right, 0, 0) || collision_rectangle((bbox_left - 1), (bbox_top + 2), bbox_left, (bbox_bottom - 2), obj_thwomp, 0, 1) || bbox_left <= 0)
            {
                snd3dw_stop(scr_snd_thwomp())
                snd3dw_play(scr_snd_thwomp(), 0, false)
                init_shake(1)
                groundpount_cont = 4
                ready = 2
                hspeed = 0
                instance_create((bbox_left - 8), (bbox_bottom - 8), obj_smoke)
                instance_create((bbox_right - 8), (bbox_bottom - 8), obj_smoke)
                alarm[0] = 60
            }
            else
            {
                hspeed -= (0.05 * thw_v())
                spd = ((3 - (1.5 * swimming)) * thw_v())
                if (hspeed < (-spd))
                    hspeed = (-spd)
            }
        }
        else if (ready == 3)
        {
            if (collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 2), obj_solid, 0, 0) || collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 2), obj_physicssolid, 0, 0) || collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 2), obj_bullebill_base, 0, 0) || collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 2), obj_onewaygate_left, 0, 0) || collision_rectangle(bbox_right, (bbox_top + 2), (bbox_right + 1), (bbox_bottom - 2), obj_thwomp, 0, 1) || bbox_right >= (room_width - 1))
            {
                ready = 0
                hspeed = 0
                xstart = x
                x = xstart
            }
            else if (x > (xstart + 1))
            {
                ready = 0
                hspeed = 0
                x = xstart
            }
        }
        if (groundpount_cont > 0)
        {
            groundpount_cont--
            ground_block = collision_rectangle(((bbox_left + hspeed) - 2), bbox_top, bbox_left, bbox_bottom, obj_blockparent, 0, 0)
            if (ground_block && ground_block.ready == 0)
            {
                if (ground_block.object_index == obj_flipblock)
                {
                    with (ground_block)
                        alarm[2] = 1
                }
                else
                {
                    with (ground_block)
                        event_user(2)
                }
            }
        }
        break
    case 3:
        event_user(3)
        if (ready == 0 && (_ya || (_cerca && instance_exists(obj_mario) && obj_mario.x > (bbox_right - 4) && obj_mario.x < (bbox_right + 112) && obj_mario.y > (bbox_top - 40) && obj_mario.y < (bbox_bottom - 7))))
            ready = 1
        else if (ready == 1)
        {
            if (collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 2), obj_solid, 0, 0) || collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 2), obj_physicssolid, 0, 0) || collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 2), obj_bullebill_base, 0, 0) || collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 2), obj_onewaygate_left, 0, 0) || collision_rectangle(bbox_right, (bbox_top + 2), (bbox_right + 1), (bbox_bottom - 2), obj_thwomp, 0, 1) || bbox_right >= (room_width - 1))
            {
                snd3dw_stop(scr_snd_thwomp())
                snd3dw_play(scr_snd_thwomp(), 0, false)
                init_shake(1)
                groundpount_cont = 4
                ready = 2
                hspeed = 0
                instance_create((bbox_left - 8), (bbox_bottom - 8), obj_smoke)
                instance_create((bbox_right - 8), (bbox_bottom - 8), obj_smoke)
                alarm[0] = 60
            }
            else
            {
                hspeed += (0.05 * thw_v())
                spd = ((3 - (1.5 * swimming)) * thw_v())
                if (hspeed > spd)
                    hspeed = spd
            }
        }
        else if (ready == 3)
        {
            if (collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 2), obj_solid, 0, 0) || collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 2), obj_physicssolid, 0, 0) || collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 2), obj_bullebill_base, 0, 0) || collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 2), obj_onewaygate_right, 0, 0) || collision_rectangle((bbox_left - 1), (bbox_top + 2), bbox_left, (bbox_bottom - 2), obj_thwomp, 0, 1) || bbox_left <= 0)
            {
                ready = 0
                hspeed = 0
                xstart = x
                x = xstart
            }
            else if (x < (xstart - 1))
            {
                ready = 0
                hspeed = 0
                x = xstart
            }
        }
        if (groundpount_cont > 0)
        {
            groundpount_cont--
            ground_block = collision_rectangle(bbox_right, bbox_top, ((bbox_right + hspeed) + 2), bbox_bottom, obj_blockparent, 0, 0)
            if (ground_block && ground_block.ready == 0)
            {
                if (ground_block.object_index == obj_flipblock)
                {
                    with (ground_block)
                        alarm[2] = 1
                }
                else
                {
                    with (ground_block)
                        event_user(2)
                }
            }
        }
        break
    case 4:
        // Hacia arriba: sube hasta chocar con el techo (o con otro Thwomp) y luego baja a su sitio
        if (ready == 0)
            event_user(3)
        else
            gravity = 0
        if (ready == 0 && (_ya || (_cerca && instance_exists(obj_mario) && obj_mario.x > (bbox_left - 32) && obj_mario.x < (bbox_right + 32) && obj_mario.y < (bbox_top + 2))))
        {
            ready = 1
            vspeed = 0
        }
        else if (ready == 1)
        {
            spd = ((4 - (2 * swimming)) * thw_v())
            vspeed -= (0.2 * thw_v())
            if (vspeed < (-spd))
                vspeed = (-spd)
            if (thwomp_choca((bbox_left + 1), ((bbox_top + vspeed) - 1), (bbox_right - 1), (bbox_top - 1), obj_onewaygate_bottom) || (bbox_top + vspeed) < 0)
            {
                vspeed = 0
                var _i = 0
                while (_i < 8 && bbox_top > 0 && (!thwomp_choca((bbox_left + 1), (bbox_top - 1), (bbox_right - 1), (bbox_top - 1), obj_onewaygate_bottom)))
                {
                    y--
                    _i++
                }
                snd3dw_stop(scr_snd_thwomp())
                snd3dw_play(scr_snd_thwomp(), 0, false)
                init_shake(1)
                groundpount_cont = 4
                ready = 2
                instance_create((bbox_left - 8), (bbox_top - 8), obj_smoke)
                instance_create((bbox_right - 8), (bbox_top - 8), obj_smoke)
                alarm[0] = 60
            }
        }
        else if (ready == 3)
        {
            if (thwomp_choca((bbox_left + 1), (bbox_bottom + 1), (bbox_right - 1), (bbox_bottom + vspeed + 1), obj_onewaygate_top) || collision_rectangle(bbox_left, (bbox_bottom + 1), bbox_right, (bbox_bottom + vspeed + 1), obj_solidtop, 0, 0))
            {
                ready = 0
                vspeed = 0
                ystart = y
            }
            else if (y > (ystart - 1))
            {
                ready = 0
                vspeed = 0
                y = ystart
            }
        }
        if (groundpount_cont > 0)
        {
            groundpount_cont--
            ground_block = collision_rectangle(bbox_left, (bbox_top - 3), bbox_right, (bbox_top - 1), obj_blockparent, 0, 0)
            if (ground_block && ground_block.ready == 0)
            {
                if (ground_block.object_index == obj_flipblock)
                {
                    with (ground_block)
                        alarm[2] = 1
                }
                else
                {
                    with (ground_block)
                        event_user(2)
                }
            }
        }
        break
}



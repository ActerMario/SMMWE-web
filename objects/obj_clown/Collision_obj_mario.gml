mj_ctx_otro()
if (inenemy == 1)
{
    snd3dw_stop(snd_stomp)
    snd3dw_play(snd_stomp, 0, false)
    enablecontrol = 0
    if (sprite_index != s_clown_damage)
        alarm[2] = 30
    other.hspeed = lengthdir_x(1, point_direction(x, y, other.x, other.y))
}
else if ((inmario == 0 && (!instance_exists(obj_kuribo_drybones))) || (inmario == 0 && instance_exists(obj_kuribo_drybones) && obj_kuribo_drybones.gran_golpe == 0))
{
    if (other.bbox_bottom < ((bbox_top - vspeed) + 5) && other.vspeed > 0 && other.state == 2 && global.powerup != -82)
    {
        other.inclown = 1
        inmario = 1
        if (global.apariencia == 3)
        {
            snd3dw_play(snd_add_wings, 0, false)
            snd3dw_play(snd_NSMBU_clown_fly, 1, true)
        }
        else
            snd3dw_play(snd_clown_in, 0, false)
        alarm[0] = 30
        with (other.id)
        {
            gravity = 0
            stompstyle = 0
            isduck = 0
            isduckhold = 0
            isup = 0
            isuphold = 0
            groundpount = 0
            dash_atack = 0
            dash_cont = 0
            arrow = 0
            arrow_ready = 0
            event_user(15)
        }
    }
}

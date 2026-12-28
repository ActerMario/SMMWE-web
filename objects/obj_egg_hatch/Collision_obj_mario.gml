if (variable_instance_exists(id, "montado")) exit   // ya se ha subido otro jugador en este mismo paso
mj_ctx_otro()
var _jin = other.id
if (other.state == 2 && other.holding == 0 && other.vspeed > 0 && other.visible == true && global.powerup != -82 && other.bbox_bottom < ((bbox_top - vspeed) + 5))
{
    with (mj_cual(true)) repeat (mj_cargar())
    {
        x = (other.x - 1)
        y = other.y
        direct = other.direct
        holding = 3
    }
    if (color == 0)
        var yosh = obj_yoshi2
    else if (color == 1)
        yosh = obj_yoshi_red
    else if (color == 2)
        yosh = obj_yoshi_blue
    with (instance_create((x - 1), (y + 16), yosh)) mj_fijo = _jin
    snd3dw_stop(snd_yoshi)
    snd3dw_play(snd_yoshi, 0, false)
    montado = 1
    instance_destroy()
}

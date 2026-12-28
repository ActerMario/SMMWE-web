if (yo_naciendo()) exit
if (variable_instance_exists(id, "montado")) exit   // ya se ha subido otro jugador en este mismo paso
mj_ctx_otro()
var _jin = other.id
var yosh;
if (other.state == 2 && other.holding == 0 && other.vspeed > 0 && other.visible == true && global.powerup != -82 && other.bbox_bottom < ((bbox_top - vspeed) + 5))
{
    with (mj_cual(true)) repeat (mj_cargar())
    {
        x = other.x
        y = (other.y - 16)
        direct = other.direct
        holding = 3
    }
    if (color == 0)
        yosh = obj_yoshi2
    else if (color == 1)
        yosh = obj_yoshi_red
	else if (color == 2)
        yosh = obj_yoshi_blue
    with (instance_create(x, y, yosh))
    {
        mj_fijo = _jin
        mouthholder = other.mouthholder
        mouthsprite = other.mouthsprite
    }
    snd3dw_stop(snd_yoshi)
    snd3dw_play(snd_yoshi, 0, false)
    montado = 1
    instance_destroy()
}

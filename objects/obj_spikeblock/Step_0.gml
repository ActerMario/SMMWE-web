var _q = pincho_fuera(color) ? 0 : 2
if (paso == -1)
    paso = _q
else if (pincho_avisa(color))
{
    medio = 0
    if (paso == 2 && instance_exists(obj_mario))
        paso = 1
}
else if (medio > 0)
{
    medio--
    if (medio == 0)
        paso = _q
}
else if (paso != _q && instance_exists(obj_mario))
{
    if (paso == 1)
        paso = _q      // ya estaba a medias (avisando)
    else
    {
        paso = 1
        medio = 4
    }
    if (color == 4 && _q == 0 && scr_insideview())
    {
        snd3dw_stop(snd_pinchos_salen)
        snd3dw_play(snd_pinchos_salen, 0, false)
    }
}
image_index = paso * 5 + color
if (paso == 0)
    pincho_danar()

mj_yoshi_suelta(0)   // multijugador: el que llevaba en la boca
snd3dw_stop(snd_yoshi_lick)
with (obj_tongue)
    if (yo == other.id || yo == obj_yoshi2) instance_destroy()
if (yo_sin_jinete(false)) exit
if (global.mj_activo) mj_cual()   // carga las variables de su jugador
global.yoshi = 0
if instance_exists(obj_mario)
{
    obj_mario.holding = 0
    obj_mario.visible = true
}

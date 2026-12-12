mj_cargar()
/// @description Stop these sounds from playing
if (skidnow == 1)
    snd3dw_stop(scr_snd_skid())
if (noisy == 1)
    snd3dw_stop(scr_swim())
snd3dw_stop(snd_NSMBU_desllizarse_walljump);
snd3dw_stop(snd_NSMBU_helice_planear)
snd3dw_stop(snd_NSMBU_squirrel_plan)
snd3dw_stop(snd_NSMBU_vine_up)



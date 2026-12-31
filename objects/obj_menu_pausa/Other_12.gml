if (global.lives > 0 || global.dsm == 0){
global.keys = 0
global.ms_check = 0
scr_init_globals()
snd3dw_stop(scr_snd_clown_damage())
snd3dw_stop(music)
snd3dw_stop(scr_snd_starman())
snd3dw_stop(scr_snd_switchsong())
snd3dw_stop(scr_snd_dead())
snd3dw_stop(scr_snd_hurryup())
snd3dw_stop(bgm_sm1clear)
snd3dw_stop(snd_SMB_clear_superball)
snd3dw_stop(snd_SMB3_course_clear)
snd3dw_stop(bgm_smwclear)
snd3dw_stop(snd_SMB_course_clear_castle)
snd3dw_stop(snd_SMB3_course_clear_castle)
snd3dw_stop(bgm_smwclear_castle)
snd3dw_stop(scr_snd_skid())
snd3dw_stop(snd_pmeter)
snd3dw_stop(snd_boomboom_ruleta)
if (global.aniv_activo) room_goto(rm_aniversario)   // las vidas y el nivel ya están guardados
else if (global.dsm == 1)
{
    // Desafío de Mario Sin Fin: salir termina la partida (se guarda el récord en el mapa)
    if (global.sf_resultado != "skip")
        global.sf_resultado = "salir"
    global.online_return = 0
    room_goto(rm_course_world)
}
else if (global.nm_play != 0) and (global.dsm == 0)
{
    // Volver a los niveles mundiales (online propio)
    global.online_return = 0
    room_goto(rm_course_world)
}
else if (global.hist_activo) room_goto(rm_course_world)   // Modo Historia
else
    room_goto(rm_guardabot)
}
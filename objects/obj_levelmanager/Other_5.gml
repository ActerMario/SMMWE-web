if (switchon == 1)
    global.pswitch = alarm[10]
snd3dw_stop(snd_pmeter)
snd3dw_stop(scr_snd_soplete())
with (obj_rainmaker)
    instance_destroy()
with (obj_leafmaker)
    instance_destroy()
snd3dw_stop(bgm_sm1clear)
snd3dw_stop(snd_SMB_course_clear_castle)
snd3dw_stop(snd_SMB3_course_clear)
snd3dw_stop(snd_SMB3_course_clear_castle)
snd3dw_stop(bgm_smwclear)
snd3dw_stop(bgm_smwclear_castle)
snd3dw_stop(snd_NSMBU_clear)
snd3dw_stop(snd_NSMBU_clear_castle)
snd3dw_stop(scr_snd_switchsong())
snd3dw_stop(scr_snd_starman())
snd3dw_stop(snd_n64)
snd3dw_stop(scr_music_link())
global.timer = 0
if (room == rm_editor)
    global.powerup = 0
global.condiciones = 0
global.condiciones_type = 0
global.condiciones_object = 0
global.condiciones_count = 0
if (obj_persistent.modo_android == 1 && global.controles_tactiles == 1 && room == rm_title)
{
    with (obj_persistent)
    {
        event_user(4)
        event_user(5)
    }
}


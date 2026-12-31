golpe_t = current_time
golpe_jugar = obj_levelmanager.editor
obj_erase.active = 0
obj_cursor.image_index = 0
if (obj_levelmanager.editor == 1 && obj_editormanager.expand_open == 0)
{
    if (global.hd) duerme = 1
    else
    {
        global.instance_deactivate = 0
        instance_activate_object(obj_parent_save)
    }
    // en HD el juego empieza cuando acaba el golpe; mientras, no se puede tocar el editor (en pixelado, como siempre)
    alarm[6] = global.hd ? 18 : 2
    if (global.hd && global.editor_activity == 1)
    {
        global.editor_activity = 0
        golpe_act = 1
    }
    snd3dw_play(snd_play_start_create, 0, false)
}
else if (obj_levelmanager.editor == 0)
{
    if (global.hd) duerme = 1
    else global.instance_deactivate = 0
    if instance_exists(obj_goalgate)
    {
        with (obj_goalgate)
            alarm[1] = -1
    }
    snd3dw_stop(bgm_smwclear)
    alarm[7] = global.hd ? 18 : 2
    snd3dw_play(snd_play_start_create, 0, false)
}
alarm[0] = 1

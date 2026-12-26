snd3dw_play(snd_play_start_create, 0, false)
snd3dw_stop(snd_titlemusic)
snd3dw_stop(snd_titlemusic_modern)
snd3dw_stop(snd_titlemusic_night)
snd3dw_stop(snd_titlemusic_night_normal)
snd3dw_stop(snd_titlemusic_smw)
snd3dw_stop(snd_music_mario_land)
snd3dw_stop(snd_SMB_master_sword)
snd3dw_stop(snd_SMB_master_sword_underground)
snd3dw_stop(snd_SMB_master_sword_castle)
scr_stop_effect_sounds()
snd3dw_play(snd_caidas_letras, 0, false)
if instance_exists(obj_title_controller)
{
    with (obj_title_controller)
        ready = 1
}
if instance_exists(obj_editor_screen)
{
    with (obj_editor_screen)
        instance_destroy()
}
if instance_exists(obj_play_screen)
{
    with (obj_play_screen)
        instance_destroy()
}
if instance_exists(obj_title_oprime)
{
    with (obj_title_oprime)
        instance_destroy()
}
    
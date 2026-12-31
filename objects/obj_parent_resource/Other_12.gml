if (global.cursor == 2 and !place_meeting(x,y,obj_erase))
{
    snd3dw_stop(snd_erase_clean)
    snd3dw_play(snd_erase_clean, 0, false)
}
if !place_meeting(x,y,obj_erase)
{
	borra_anima()
	instance_destroy()
}
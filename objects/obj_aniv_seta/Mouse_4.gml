if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (instance_exists(obj_settings_panel) || instance_exists(obj_gb_level) || instance_exists(obj_edit_menu) || (instance_exists(obj_guardabot) && obj_guardabot.active != 1)) exit
snd3dw_stop(snd_guardabot)
snd3dw_play(snd_smanniversary_enter, 0, false)
room_goto(rm_aniversario)

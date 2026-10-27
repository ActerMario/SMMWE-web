if (menu_tapa(depth)) exit   // hay un menú abierto delante
audio_play_sound(snd_miniwindow_seleccionar, 0, false)
global.water_speed = v_speed
with (obj_ventana_water)
    can_anim2 = 1


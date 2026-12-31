if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (obj_levelmanager.editor == 1)
{
    // El que ya está puesto: solo se cierra el panel (ni cuadritos, ni sonido, ni música desde el principio)
    if (bg_s == global.bg_level && (es_glitch_card == 1) == es_glitch())
    {
        with (obj_bg_selection) event_user(0)
        exit
    }
    trans5_empieza(250)
    global.glitch = es_glitch_card
    snd3dw_play(snd_seleccion_entorno1, 0, false)
    if instance_exists(obj_player_trail)
    {
        with (obj_player_trail)
            instance_destroy()
    }
    global.bg_level = bg_s
    event_user(0)
    snd3dw_stop(obj_creator_jugar_editar.music_editor)
    snd3dw_play(s_music_editor, 99, true)
    obj_creator_jugar_editar.music_editor = s_music_editor
    if (bg_s == "castle")
    {
        if instance_exists(obj_lava_water)
        {
            with (obj_lava_water)
                instance_destroy()
        }
        with (instance_create(camera_get_view_x(view_get_camera(0)), (room_height - 4), obj_lava_water))
        {
            switch global.apariencia
            {
                case 0:
                    sprite_index = spr_SMB_lava
                    break
                case 1:
                    sprite_index = spr_SMB3_lava
                    break
                case 2:
                    sprite_index = spr_lava
                    break
                case 3:
                    sprite_index = spr_NSMBU_lava
                    break
            }

        }
    }
    else if (bg_s == "forest" && global.modo_noche == 1)
    {
        if instance_exists(obj_lava_water)
        {
            with (obj_lava_water)
                instance_destroy()
        }
        with (instance_create(camera_get_view_x(view_get_camera(0)), (room_height - 4), obj_lava_water))
        {
            switch global.apariencia
            {
                case 0:
                    sprite_index = spr_SMB_lava_purple
                    break
                case 1:
                    sprite_index = spr_SMB3_lava_purple
                    break
                case 2:
                    sprite_index = spr_lava_purple
                    break
                case 3:
                    sprite_index = spr_NSMBU_lava
                    break
            }

        }
    }
    else if ((bg_s == "forest" && global.modo_noche == 0) || bg_s == "beach")
    {
        if instance_exists(obj_lava_water)
        {
            with (obj_lava_water)
                instance_destroy()
        }
        with (instance_create(camera_get_view_x(view_get_camera(0)), (room_height - 4), obj_lava_water))
        {
            switch global.apariencia
            {
                case 0:
                    sprite_index = spr_SMB_water
                    break
                case 1:
                    if (other.bg_s == "beach")
                        sprite_index = spr_SMB3_water_b
                    else
                        sprite_index = spr_SMB3_water
                    break
                case 2:
                    sprite_index = spr_water
                    break
                case 3:
                    sprite_index = spr_NSMBU_water
                    break
            }

        }
    }
    else if (bg_s == "mountain" && global.modo_noche == 1)
    {
        if instance_exists(obj_lava_water)
        {
            with (obj_lava_water)
                instance_destroy()
        }
        with (instance_create(camera_get_view_x(view_get_camera(0)), (room_height - 4), obj_lava_water))
        {
            switch global.apariencia
            {
                case 0:
                    sprite_index = spr_SMB_lava
                    break
                case 1:
                    sprite_index = spr_SMB3_lava
                    break
                case 2:
                    sprite_index = spr_lava
                    break
                case 3:
                    sprite_index = spr_NSMBU_lava
                    break
            }

        }
    }
    else if instance_exists(obj_lava_water)
    {
        with (obj_lava_water)
            instance_destroy()
    }
    event_user(1)
    with (obj_editormanager)
        alarm[0] = 15
    with (obj_bg_selection)
        event_user(0)
}


if (menu_tapa(depth)) exit   // hay un menú abierto delante
if ((!instance_exists(obj_settings_panel)) && !(instance_exists(obj_nm_reportar) || instance_exists(obj_comentarios)) && canpress == 1 && image_index == 0)
{
    switch (type)
    {
        case 0:
            image_index = 1;
            snd3dw_play(scr_snd_pausa(), 0, false);
            c_button = 16777215;
            break;
        case 1:
            if (!bloqueado)
            {
                image_index = 1;
                snd3dw_play(snd_volver_a_empezar, 0, false);
                c_button = 16777215;
            }
            break;
        case 2:
            if (global.lives > 0 || global.dsm == 0)
            {
                image_index = 1;
                snd3dw_play(snd_salir_del_nivel, 0, false);
                if (global.postnivel != 0)
                    global.postnivel = 0;
                c_button = 16777215;
            }
            break;
    }
    alarm[1] = 6;
}
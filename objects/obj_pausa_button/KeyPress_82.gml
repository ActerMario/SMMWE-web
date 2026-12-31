// R: volver a empezar (no en el Desafío de Mario Sin Fin, donde el botón está bloqueado)
if (!bloqueado && !instance_exists(obj_comentarios) && !instance_exists(obj_nm_reportar) && !instance_exists(obj_ventana_verificar) && (global.dsm != 1 || global.aniv_activo))
{
if ((!instance_exists(obj_settings_panel)) && canpress == 1 && type == 1 && image_index == 0)
{
    image_index = 1
    c_button = 16777215
    snd3dw_play(snd_volver_a_empezar, 0, false)
    alarm[2] = 6
}
}

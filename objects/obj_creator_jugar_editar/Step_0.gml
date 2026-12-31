if instance_exists(obj_cursor)
{
    x = ((camera_get_view_x(view_get_camera(0)) + 4) - obj_cursor.anim_creator - global.vdx)
    y = (camera_get_view_y(view_get_camera(0)) + 186 + global.vdy)
}
// Enter: lo mismo que pulsar este botón (jugar si estás editando, editar si estás jugando)
if (keyboard_check_pressed(vk_enter) && enter_puede())
    event_perform(ev_mouse, ev_left_press)
// Editando siempre suena la música del editor: si por lo que sea se ha quedado parada, vuelve sola
if (room == rm_editor && moment == 0 && golpe_act == 0 && global.keymod == 0 && !instance_exists(obj_edit_menu) && !instance_exists(obj_settings_panel) && !instance_exists(obj_window_alert) && (!snd3dw_playing(music_editor) || snd3dw_pausado(music_editor)))
{
    muda++
    if (muda > 45)
    {
        muda = 0
        snd3dw_stop(music_editor)
        snd3dw_play(music_editor, 99, true)
    }
}
else muda = 0

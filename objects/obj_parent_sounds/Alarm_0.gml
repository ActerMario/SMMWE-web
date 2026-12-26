if (drag == 1)
{
    if ((place_meeting(obj_creation_preview.x, obj_creation_preview.y, obj_parent_sounds) && (!(place_meeting(obj_creation_preview.x, obj_creation_preview.y, id)))) || place_meeting(x, y, obj_arrow_lock) || collision_rectangle(x + 2, y + 2, x + 13, y + 13, obj_groundparent, 0, 1) || collision_rectangle(x + 2, y + 2, x + 13, y + 13, obj_ground, 0, 1) || collision_rectangle(x + 2, y + 2, x + 13, y + 13, obj_slopes, 0, 1) || pegado_tapado(x, y))
        drop_lock = 1
    else
        drop_lock = 0
    depth = -19
    x_draw = (raton_x() + xx)
    y_draw = (raton_y() + yy)
    x = (mouse_x + xx)
    y = (mouse_y + yy)
    move_snap(16, 16)
    if (play_sound == 0 && (x != x_start || y != y_start))
    {
        snd3dw_play(snd_drag, 0, false)
        play_sound = 1
    }
    if (obj_persistent.modo_android == 1 && obj_cursor.move_view == 0)
    {
        obj_cursor.move_view = 1
        obj_editormanager.expand_open = 2
    }
    if (x != prev_x || y != prev_y)
    {
        snd3dw_stop(snd_move_object)
        snd3dw_play(snd_move_object, 0, false)
        prev_x = x
        prev_y = y
        if instance_exists(obj_ventana)
        {
            with (obj_ventana)
                can_anim2 = 1
        }
    }
    if (ventana > 0 && x == x_start && y == y_start)
    {
        ventana += 0.5
        if (ventana >= 14)
        {
            event_user(0)
            ventana = 0
        }
    }
    else
        ventana = 0
    global.editor_lock = 1
    alarm[0] = 1
}
else
{
    if (drop_lock == 1)
    {
        snd3dw_play(snd_ground_bomb, 0, false)
        x = x_start
        y = y_start
    }
    else if (x != x_start || y != y_start)
        snd3dw_play(snd_mario_add, 0, false)
    move_snap(16, 16)
    drop_lock = 0
    ventana = 0
    if (obj_persistent.modo_android == 1)
    {
        obj_cursor.move_view = 0
        obj_editormanager.speed = 0
        obj_editormanager.expand_open = 0
    }
    depth = laller
    play_sound = 0
    x_draw = x
    y_draw = y
    expand3 = 1
    x_start = x
    y_start = y
    pegado_poner(id)   // sobre un enemigo, un objeto o el jugador se queda pegado
    global.editor_lock = 0
    global.resource_block = 0
}

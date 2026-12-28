if (active == 0)
    x = (camera_get_view_x(view_get_camera(0)) + 356 + global.vdx)
else
    x = camera_get_view_x(view_get_camera(0))
y = (camera_get_view_y(view_get_camera(0)) - obj_cursor.anim_top - global.vdy)
// Al apretar crece y se queda grande; al soltar vuelve a su tamaño y se abre la ruedita
if (salto_e == 1)
{
    salto_g = min(1, salto_g + delta_time / 140000)
    if (salto_g >= 1 && !mouse_check_button(mb_left)) salto_e = 3
}
else if (salto_e == 3)
{
    salto_g = max(0, salto_g - delta_time / 170000)
    if (salto_g <= 0)
    {
        salto_e = 2
        event_perform(ev_mouse, ev_left_press)
        salto_e = 0
    }
}

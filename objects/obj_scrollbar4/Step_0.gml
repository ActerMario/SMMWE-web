if (!variable_instance_exists(id, "sb_p")) sb_p = 0
global.scroll_perc = (button_y / bar_height)
if (instance_number(obj_lb_card) > 2 && obj_leaderboards.active == 1)
{
    if (active == 0)
    {
        if mouse_wheel_up()
        {
            if (mouse_x < x)
                sb_p -= scroll_amount * 1.4
        }
        else if mouse_wheel_down()
        {
            if (mouse_x < x)
                sb_p += scroll_amount * 1.4
        }
    }
    else if (active == 1)
        button_y = (mouse_y - y)
}
else if instance_exists(obj_nm_search_btn) and obj_leaderboards.active = 1{
    if (active == 0)
    {
        if mouse_wheel_up()
        {
            if (mouse_x < x)
                sb_p -= scroll_amount * 1.4
        }
        else if mouse_wheel_down()
        {
            if (mouse_x < x)
                sb_p += scroll_amount * 1.4
        }
    }
    else if (active == 1)
        button_y = (mouse_y - y)
}
button_y = clamp(button_y, 0, bar_height)
// (la rueda la mueve poco a poco)
if (active == 1) sb_p = 0
if (sb_p != 0)
{
    var _m = (abs(sb_p) < 0.4) ? sb_p : sb_p * 0.22
    sb_p -= _m
    button_y = clamp(button_y + _m, 0, bar_height)
    if (button_y <= 0 || button_y >= bar_height) sb_p = 0
}

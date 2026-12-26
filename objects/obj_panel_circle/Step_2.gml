// Cambio de página: el circulito viene al medio y crece (scr_rueda)
with (obj_panel_expand)
{
    if (value - 1 != ra)
    {
        rde = ra
        ra = value - 1
        rdir = (ra > rde) ? 1 : -1
        rt = 0
    }
    else if (rt < 1)
    {
        rt = min(1, rt + 1 / 24)
        if (rt >= 1)
        {
            // la carta que ha quedado debajo del ratón
            with (obj_card_circle)
            {
                if (active == 0 && disabled == 0 && position_meeting(mouse_x, mouse_y, id))
                {
                    event_user(0)
                    active = 1
                    obj_panel_circle.image_selected = image_index
                }
            }
        }
    }
}
if (can_anim == 1)
{
    if (anim < 1)
        anim += 0.07
    else
    {
        event_user(obj_editormanager.panel_circle)
        ready = 1
        anim = 1
        can_anim = 0
    }
    image_xscale = anim
    image_yscale = anim
}
if (left == 1)
{
    image_xscale = scale_down
    image_yscale = scale_down
    if (scale_down > 0.6)
        scale_down -= 0.05
}
if (right == 1)
{
    image_xscale = scale_up
    image_yscale = scale_up
    if (scale_down < 1)
        scale_down += 0.05
}


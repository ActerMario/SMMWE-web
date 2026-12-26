if (rueda_moviendo()) exit   // las dibuja la animación
if (active == 1 && disabled == 0 && instance_exists(obj_panel_circle))
    draw_sprite(draw_hover, value, obj_panel_circle.x, obj_panel_circle.y)
draw_self()
if (disabled == 1)
    draw_sprite(spr_card_circle_disabled, 0, x, (y + 6))


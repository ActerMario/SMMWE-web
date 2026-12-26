if (!surface_exists(surf))
    surf = surface_create(vista_w(), vista_h())
else if (view_current == 0)
    draw_surface(surf, vista_x(), vista_y())


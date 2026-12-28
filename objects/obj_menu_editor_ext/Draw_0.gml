draw_self()
if (effect_hover == 1 && !menu_tapa(depth))   // con el menú abierto ya no está seleccionado
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 2)
}


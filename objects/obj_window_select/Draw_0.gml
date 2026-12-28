// FULL: pantalla completa de verdad, como F11 (en gris si el navegador no deja)
if (value == 4 && IS_WEB)
{
    active = 2
    if (web_full_puede() == 1) active = web_full_activo()
}
draw_sprite(sprite_index, active, x, y)
draw_sprite((IS_WEB || os_type == os_android) ? spr_pantalla_web : spr_settings_display, image_draw, x, y)
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 2)
}



/// @description Esquinas del efecto al pasar el cursor por los botones
// Van en Dibujado final para quedar por delante de todos los botones (como en 3.5.1)
with (obj_bt_gb_play)
    if (effect_hover == 1) { anim += 0.3; scr_anim_hover(x, y, anim, 1) }
with (obj_bt_gb_publicar)
    if (hover) { anim += 0.3; scr_anim_hover(x, y, anim, 1) }
with (obj_bt_gb_delete)
    if (effect_hover == 1) { anim += 0.3; scr_anim_hover(x, y, anim, 1) }

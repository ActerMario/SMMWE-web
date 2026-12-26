if (rueda_moviendo() && rueda_seccion(obj_panel_expand.rde) != rueda_seccion(obj_panel_expand.ra)) exit   // los dibuja obj_header
draw_self();
if (effect_hover == 1){
    anim += 0.3
    scr_anim_hover(x, y, anim, 2)
}














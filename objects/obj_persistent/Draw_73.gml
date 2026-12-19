// Android TV: el botón elegido con el mando se ve con su propio efecto de ratón encima (Step);
// los que no tienen ese efecto llevan las esquinas animadas del juego
var _tvr = (tv_activo() && tv_usado && tv_juego_antes == 0 && ((instance_exists(tv_sel) && !tv_tiene_hover(tv_sel.object_index))
    || (!instance_exists(tv_sel) && instance_exists(obj_iname_control2)))) ? tv_rect_sel() : undefined   // (zonas a mano del login: también esquinas)
if (!is_undefined(_tvr))
{
    // las esquinas animadas del juego (spr_nm_buttons_hover, como scr_anim_hover)
    var _fr = (current_time div 55) mod sprite_get_number(spr_nm_buttons_hover)
    var _l = _tvr[0], _t = _tvr[1], _r = _tvr[2] + 1, _b = _tvr[3] + 1
    draw_sprite_ext(spr_nm_buttons_hover, _fr, _l, _t, 1, 1, 0, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, _fr, _r, _t, 1, 1, 270, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, _fr, _l, _b, 1, 1, 90, c_white, 1)
    draw_sprite_ext(spr_nm_buttons_hover, _fr, _r, _b, 1, 1, 180, c_white, 1)
}
// Android TV, editor: el cursor del juego donde lo lleva el mando
if (tv_usado && tv_juego_antes == 3 && instance_exists(obj_cursor) && tv_rx >= 0)
{
    var _v = tv_vista()
    var _c = obj_cursor.cursor
    draw_sprite(_c, (tv_ed_toque && sprite_get_number(_c) > 1) ? 1 : 0, _v[0] + tv_rx - 1, _v[1] + tv_ry - 1)
}

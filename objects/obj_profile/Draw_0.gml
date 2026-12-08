draw_self()
// Avatar del personaje elegido dentro del círculo amarillo (como en SMM:WE 3.5.1)
draw_sprite_ext(spr_nm_player, clamp(global.jugador, 0, 3), x, y, 1.5, 1.5, 0, c_white, 1)
draw_set_font(global.font_google)
draw_set_color(c_color)
draw_text(x+30, y+4, string_hash_to_newline((global.my1 == 0) ? "---" : global.my1))
draw_set_color(c_gray)
draw_text(x+30, y+12, online_logged_in() ? "Online" : "Offline")
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 2)
}

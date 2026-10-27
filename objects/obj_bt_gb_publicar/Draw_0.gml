// Mismo aspecto que Editar y Jugar (spr_bt_play + icono de spr_gb_btn_icons)
var texto = (modo == 0) ? (es ? "Publicar" : "Upload") : (es ? "Exportar" : "Export")
draw_sprite(spr_bt_play, (req != -1) ? 1 : 0, x, y)
draw_set_font(global.font_google)
draw_set_halign(fa_center)
draw_set_color((req != -1) ? make_colour_rgb(253, 203, 0) : c_button)
draw_text(x + 54, y + 2, texto)
draw_set_halign(fa_left)
draw_sprite(spr_gb_btn_icons, (modo == 0) ? 3 : 2, x, y)
if (hover)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 1)
}
draw_set_color(c_white)

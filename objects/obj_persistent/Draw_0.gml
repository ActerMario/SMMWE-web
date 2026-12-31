/// @description Draws the screenshot shown when fading to black
if sprite_exists(back)
{
    gpu_set_blendenable(0)
    var sx = 0.5
    foto_dibujar(back)
    gpu_set_blendenable(1)
}
draw_set_font(global.font_google)
var _aj_red = (global.mp_red && instance_exists(obj_settings_panel))   // (en red el juego sigue: los botones táctiles no se pintan encima de Ajustes)
if (vk_movimientos == 1 && !_aj_red) tactil_dibuja(1, false)   // (scr_ajustes2)
if (vk_saltos == 1)
{
    if (!_aj_red) tactil_dibuja(2, vk_pausa == 1)
    if (global.sm4j_style == 1) global.jump = keyboard_check(global.saltar) ? 1 : 0
}

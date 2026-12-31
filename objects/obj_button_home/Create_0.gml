direct = 0
press = 1
alarm[0] = 15
image_speed = 0
image_index = 0
effect_hover = 0
anim = 0
disabled = 0
// Qué botón es: 0 crear un nivel, 1 Desafío, 2 Niveles Mundiales, 3 Guardabot, 4 crear un mundo, 5 Mundobot
// (-1 = el de image_index, en la pantalla de título)
cual = -1
pulsado = false
bh_cual = function() { return (cual >= 0) ? cual : image_index; }
bh_pulsa = function() {
    if (pulsado) exit
    pulsado = true
    if (sprite_index == spr_buttons_plays) sprite_index = spr_buttons_plays_press
    else image_index += 2
}

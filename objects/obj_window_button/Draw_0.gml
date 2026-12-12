draw_self()
// En la ventana de barreras de un raíl, el circulito de la barrera en vez de una carta
if (riel_es_boton(id))
    riel_dibujar_compuerta(transform, x + 12, y + 12, true, [], 2)   // al doble, que se vea bien en la ventana
else
    draw_sprite(sprite_object, index_object, (x + 1), (y - 5))
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 0)
}



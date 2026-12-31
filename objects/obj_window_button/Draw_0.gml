draw_self()
// En la ventana de barreras de un raíl, el circulito de la barrera en vez de una carta
if (riel_es_boton(id))
    riel_dibujar_compuerta(transform, x + 12, y + 12, true, [], 2)   // al doble, que se vea bien en la ventana
else if (icono == -2)
    rampa_icono(x, y, transform)
else if (icono != -1)
{
    // centrado en el botón
    var _ix = x + 12 + (sprite_get_xoffset(icono) - sprite_get_width(icono) / 2) * icono_e
    var _iy = y + 12 + (sprite_get_yoffset(icono) - sprite_get_height(icono) / 2) * icono_e
    draw_sprite_ext(icono, icono_f, _ix, _iy, icono_e, icono_e, 0, c_white, 1)
}
else
    draw_sprite(sprite_object, index_object, (x + 1), (y - 5))
if (effect_hover == 1)
{
    anim += 0.3
    scr_anim_hover(x, y, anim, 0)
}



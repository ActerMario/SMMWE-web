rueda5_dibuja()
panel5_despues()   // paneles abriéndose y cerrándose (scr_anim_hover)
riel_dibujar_guia()   // botones para seguir el raíl (scr_rieles)
// Editor en red: los cursores de los demás, por debajo del tuyo (scr_editor_red)
ed_dibujar_cursores()
burbujas_bajo_cursor()   // las de las bases (Coinbase / Keybase), por debajo de la mano
draw_sprite(cursor, i_index, (raton_x() - 1), (raton_y() - 1))   // (scr_suave)


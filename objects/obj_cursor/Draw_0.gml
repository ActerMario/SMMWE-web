borrados_dibuja()   // lo que se acaba de borrar (scr_artilugios)
if (instance_exists(obj_panel_circle))   // el nombre de lo del medio de la rueda
{
    with (obj_panel_circle)
        if (ready == 1 && visible && nombre_medio != "" && !rueda_moviendo())
            rueda_globo(nombre_medio, camera_get_view_x(view_get_camera(0)) + 192, camera_get_view_y(view_get_camera(0)) + 113)
}
if (is_array(global.rueda_g))   // y mientras se abre o cambia de página, creciendo con su cajita
{
    if (instance_exists(obj_panel_circle)) rueda_globo(global.rueda_g[0], global.rueda_g[1], global.rueda_g[2] - 12 * global.rueda_g[3], global.rueda_g[3])
    global.rueda_g = 0
}
rueda5_dibuja()
panel5_despues()   // paneles abriéndose y cerrándose (scr_anim_hover)
riel_dibujar_guia()   // botones para seguir el raíl (scr_rieles)
// Editor en red: los cursores de los demás, por debajo del tuyo (scr_editor_red)
ed_dibujar_cursores()
carta_saca_dibuja()
burbujas_bajo_cursor()   // las de las bases (Coinbase / Keybase), por debajo de la mano
if (!cubeta_dibuja()) draw_sprite(cursor, i_index, (raton_x() - 1), (raton_y() - 1))   // (scr_suave)


c_title = make_colour_rgb(229, 23, 42)
c_letter = 16777215
x_pos = x
switch (os_get_language())
{
    case "es": global.idioma = 0; break;
    case "pt": global.idioma = 2; break;
    case "it": global.idioma = 3; break;
    case "zh": global.idioma = 4; break;
    default: global.idioma = 1; break;
}
// En la web cada página de texturas se sube a la tarjeta gráfica la primera vez que se dibuja algo
// de ella (~60 ms cada una). La pantalla de inicio usa 8 a la vez y al saltar la intro con Enter el
// juego se quedaba medio segundo congelado en amarillo. Aquí, que la pantalla está quieta, se dibuja
// un sprite de cada una en una superficie que no se ve, para que ya estén cargadas.
precarga = [bg_lg, spr_letters, spr_letters_super, spr_letters_white, spr_we, spr_btn_invite, spr_btn_online,
            spr_social, spr_social_hover, spr_cursor_inv, spr_settings_button_about, spr_settings_minibutton,
            spr_nm_buttons_hover, spr_calendar, spr_mario_intro2, spr_SMB_shell_b, spr_mario_intro_navidad, spr_gorro_navidad,
            // (y lo del nivel que sale detrás del título: se paraba al pulsar Jugar)
            spr_title_oprime, spr_cursor_square, spr_marker_event, spr_square_c, spr_SMB3_pplant, spr_icicle2,
            spr_NSMBU_mario_small_idle]
precarga_sup = -1
titulo_elegir()   // baja ya el nivel del título (scr_aniversario)
skin_cargar()     // lee ya la ropa: si no está guardada, el motor la pide al servidor parando el juego

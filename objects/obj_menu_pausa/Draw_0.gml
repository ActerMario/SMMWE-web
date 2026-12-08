var title,author,likes,intentos,tag1,tag2,record;
var cond_cont = global.condiciones_count
if sprite_exists(back)
{
    gpu_set_blendenable(0)
    var sx = 0.5
    draw_sprite_ext(back, 0, camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), sx, sx, 0, c_white, 1)
    gpu_set_blendenable(1)
}
draw_sprite_stretched(spr_expand_bg, 1, camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), 239, 216)
draw_sprite_stretched(sprite_index, 0, x, y, 145, 216)
draw_sprite(spr_pausa_text, global.idioma, (camera_get_view_x(view_get_camera(0)) + 260), (camera_get_view_y(view_get_camera(0)) + 9))
if (global.nm_play != 0)
    var icon_pausa = 1
else
    icon_pausa = 0
if (global.dsm == 1) icon_pausa = 3   // castillo (Desafío de Mario Sin Fin)
// Multijugador local: icono y título del modo
if (global.mj_activo) mp_icono_mj(camera_get_view_x(view_get_camera(0)) + 6, camera_get_view_y(view_get_camera(0)) + 10)
else draw_sprite(spr_pausa_icons, icon_pausa, (camera_get_view_x(view_get_camera(0)) + 5), (camera_get_view_y(view_get_camera(0)) + 10))
draw_sprite(spr_pausa_icons, 2, (camera_get_view_x(view_get_camera(0)) + 14), (camera_get_view_y(view_get_camera(0)) + 65))
draw_sprite(spr_pausaicons, 0, (camera_get_view_x(view_get_camera(0)) + 14), (camera_get_view_y(view_get_camera(0)) + 88))
draw_sprite(spr_pausaicons, 1, (camera_get_view_x(view_get_camera(0)) + 14), (camera_get_view_y(view_get_camera(0)) + 103))
draw_sprite(spr_pausaicons, 3, (camera_get_view_x(view_get_camera(0)) + 14), (camera_get_view_y(view_get_camera(0)) + 118))
draw_sprite(spr_pausaicons, 3, (camera_get_view_x(view_get_camera(0)) + 14), (camera_get_view_y(view_get_camera(0)) + 133))
draw_sprite(spr_pausaicons, 5, (camera_get_view_x(view_get_camera(0)) + 12), (camera_get_view_y(view_get_camera(0)) + 148))
draw_sprite(spr_user_icon, 0, (camera_get_view_x(view_get_camera(0)) + 14), (camera_get_view_y(view_get_camera(0)) + 46))
draw_sprite_stretched(spr_pausa_line, 0, (camera_get_view_x(view_get_camera(0)) + 7), (camera_get_view_y(view_get_camera(0)) + 22), 224, 1)
draw_sprite_stretched(spr_pausa_line, 0, (camera_get_view_x(view_get_camera(0)) + 7), (camera_get_view_y(view_get_camera(0)) + 60), 224, 1)
draw_sprite_stretched(spr_pausa_line, 0, (camera_get_view_x(view_get_camera(0)) + 7), (camera_get_view_y(view_get_camera(0)) + 80), 224, 1)
draw_set_font(global.font_google)
draw_set_color(c_white)
if (global.nm_play != 0)
{
	title = (global.dsm == 1) ? scr_language(111) : scr_language(14)   // "Desafío de Mario Sin Fin"
    var texto = global.level_name
    if (string_width(string_hash_to_newline(texto)) > 205)
    {
        var copy = string_copy(texto, 0, 40)
        var level = (copy + "...")
    }
    else
        level = texto
	author = global.author
	likes = global.number_like
	intentos = global.intentos
    tag1 = global.tag1_pub
    tag2 = global.tag2_pub
	record = global.record
}
else
{
	title = scr_language(15)
    texto = global.levelguardabot
    level = scr_add3points(texto, 205, 40)  
	author = global.user_gb
	likes = "--"
	intentos = "--"
    tag1 = global.tag1_pub
    tag2 = global.tag2_pub
	record = "--"
}
if (global.mj_activo) title = mp_titulo_pausa()
draw_text((camera_get_view_x(view_get_camera(0)) + 22), (camera_get_view_y(view_get_camera(0)) + 8), string_hash_to_newline(title))
draw_text((camera_get_view_x(view_get_camera(0)) + 16), (camera_get_view_y(view_get_camera(0)) + 26), string_hash_to_newline(level))
draw_text((camera_get_view_x(view_get_camera(0)) + 26), (camera_get_view_y(view_get_camera(0)) + 45), string_hash_to_newline(author))
draw_text((camera_get_view_x(view_get_camera(0)) + 26), (camera_get_view_y(view_get_camera(0)) + 85), string_hash_to_newline(likes))
draw_text((camera_get_view_x(view_get_camera(0)) + 26), (camera_get_view_y(view_get_camera(0)) + 100), string_hash_to_newline(intentos))
draw_text((camera_get_view_x(view_get_camera(0)) + 26), (camera_get_view_y(view_get_camera(0)) + 114), string_hash_to_newline(tag1))
draw_text((camera_get_view_x(view_get_camera(0)) + 26), (camera_get_view_y(view_get_camera(0)) + 129), string_hash_to_newline(tag2))
if record == "0"
	draw_text((camera_get_view_x(view_get_camera(0)) + 26), (camera_get_view_y(view_get_camera(0)) + 145), string_hash_to_newline("--"))
else
    draw_text(((x - 195) - round((string_width(string_hash_to_newline((record))) / 2))), (y + 145), string_hash_to_newline((record)))
if cond_cont != 0
	draw_text((camera_get_view_x(view_get_camera(0)) + 26), (camera_get_view_y(view_get_camera(0)) + 63), string_hash_to_newline(textcnd[cond_cont]))
else
	draw_text((camera_get_view_x(view_get_camera(0)) + 26), (camera_get_view_y(view_get_camera(0)) + 63), string_hash_to_newline("--"))	
// Abajo a la izquierda (como en 3.5.1): triángulo y el nombre de quien está jugando
var _px = camera_get_view_x(view_get_camera(0)), _py = camera_get_view_y(view_get_camera(0))
draw_set_color(c_white)
draw_sprite(spr_pausaicons, 7, _px + 12, _py + 194)
draw_text(_px + 26, _py + 192, string_hash_to_newline((is_string(global.my1) && global.my1 != "") ? global.my1 : "--"))

// --- Pausa de Niveles Mundiales: votos y botón de reportar ---
if (pausa_nm)
{
    var vx = camera_get_view_x(view_get_camera(0)), vy = camera_get_view_y(view_get_camera(0))
    // Sin sesión o en tus propios niveles los votos salen bloqueados (en gris)
    var _sesion = online_logged_in() && string_lower(string(global.author)) != string_lower(global.online_user)
    var _txt = [scr_language(78), scr_language(79)]
    for (var v = 0; v < 2; v++)
    {
        var _voto = (v == 0) ? 1 : -1
        var _bx = vx + 281 + v * 60, _by = vy + 71
        var _elegido = (global.nm_voto == _voto)
        var _sc = (voto_hover == _voto) ? 1.06 : 1
        // Fondo: blanco, o rojo/azul si es tu voto; gris sin sesión
        var _fondo = !_sesion ? 3 : (_elegido ? ((v == 0) ? 1 : 2) : 0)
        draw_sprite_ext(spr_nm_likes_bg, _fondo, _bx, _by, _sc, _sc, 0, c_white, 1)
        // Corazón: de color, blanco si es tu voto, gris sin sesión
        var _cor = !_sesion ? 2 : (_elegido ? 1 : 0)
        draw_sprite_ext((v == 0) ? spr_nm_likes_heart : spr_nm_likes_brokenheart, _cor, _bx, _by - 7, _sc, _sc, 0, c_white, 1)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_color(_elegido ? c_white : make_colour_rgb(89, 15, 16))
        draw_text(_bx, _by + 10, _txt[v])
        draw_set_halign(fa_left); draw_set_valign(fa_top)
    }
    draw_sprite(spr_nm_button_report, 0, vx + 329, vy + 183)
    if (global.dsm == 1)
    {
        draw_sprite(spr_skip, 0, vx + 255, vy + 183)
        if (skip_hover)
        {
            voto_anim += 0.3
            draw_sprite_ext(spr_nm_buttons_hover, voto_anim, vx + 255, vy + 183, 1, 1, 0, c_white, 1)
            draw_sprite_ext(spr_nm_buttons_hover, voto_anim, vx + 321, vy + 183, 1, 1, 270, c_white, 1)
            draw_sprite_ext(spr_nm_buttons_hover, voto_anim, vx + 255, vy + 203, 1, 1, 90, c_white, 1)
            draw_sprite_ext(spr_nm_buttons_hover, voto_anim, vx + 321, vy + 203, 1, 1, 180, c_white, 1)
        }
    }
    if (reporte_hover)
    {
        voto_anim += 0.3
        // Esquinas animadas (scr_anim_hover usa el tamaño del sprite propio, que aquí no sirve)
        var _hx = vx + 329, _hy = vy + 183
        draw_sprite_ext(spr_nm_buttons_hover, voto_anim, _hx, _hy, 1, 1, 0, c_white, 1)
        draw_sprite_ext(spr_nm_buttons_hover, voto_anim, _hx + 21, _hy, 1, 1, 270, c_white, 1)
        draw_sprite_ext(spr_nm_buttons_hover, voto_anim, _hx, _hy + 20, 1, 1, 90, c_white, 1)
        draw_sprite_ext(spr_nm_buttons_hover, voto_anim, _hx + 21, _hy + 20, 1, 1, 180, c_white, 1)
    }
}

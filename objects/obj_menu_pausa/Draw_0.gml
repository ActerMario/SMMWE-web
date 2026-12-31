var title,author,likes,intentos,tag1,tag2,record;
var cond_cont = global.condiciones_count
if sprite_exists(back)
{
    gpu_set_blendenable(0)
    var sx = 0.5
    foto_dibujar(back)
    gpu_set_blendenable(1)
}
draw_sprite_stretched(spr_expand_bg, 1, vista_x(), vista_y(), 239 + global.vdx, vista_h())
draw_sprite_stretched(sprite_index, 0, x, y - global.vdy, 145 + global.vdx, vista_h())
// En ventanas anchas o altas: los datos pegados a la izquierda y arriba; el título y los botones, en el centro de
// su lado (los botones se colocan en pausa_colocar)
var _lx = vista_x(), _ly = vista_y(), _rx = camera_get_view_x(view_get_camera(0)) + global.vdx / 2
draw_sprite(spr_pausa_text, global.idioma, (_rx + 260), (_ly + 9))
if (global.nm_play != 0)
    var icon_pausa = 1
else
    icon_pausa = 0
if (global.dsm == 1 && !global.sm_activo) icon_pausa = 3   // castillo (Desafío de Mario Sin Fin)
if (global.aniv_activo) icon_pausa = 4   // Super Anniversary World
// Multijugador local: icono y título del modo
if (global.mj_activo) mp_icono_mj(_lx + 6, _ly + 10)
else draw_sprite(spr_pausa_icons, icon_pausa, (_lx + 5), (_ly + 10))
draw_sprite(spr_pausa_icons, 2, (_lx + 14), (_ly + 65))
if (!global.aniv_activo)
{
draw_sprite(spr_pausaicons, 0, (_lx + 14), (_ly + 88))
draw_sprite(spr_pausaicons, 1, (_lx + 14), (_ly + 103))
draw_sprite(spr_pausaicons, 3, (_lx + 14), (_ly + 118))
draw_sprite(spr_pausaicons, 3, (_lx + 14), (_ly + 133))
draw_sprite(spr_pausaicons, 5, (_lx + 12), (_ly + 148))
}
draw_sprite(spr_user_icon, 0, (_lx + 14), (_ly + 46))
draw_sprite_stretched(spr_pausa_line, 0, (_lx + 7), (_ly + 22), 224 + global.vdx, 1)
draw_sprite_stretched(spr_pausa_line, 0, (_lx + 7), (_ly + 60), 224 + global.vdx, 1)
draw_sprite_stretched(spr_pausa_line, 0, (_lx + 7), (_ly + 80), 224 + global.vdx, 1)
draw_set_font(global.font_google)
draw_set_color(c_white)
if (global.nm_play != 0)
{
	title = global.sm_activo ? tr("Supermundos", "Super Worlds", "Supermundos", "Super mondi", "超级世界") : ((global.dsm == 1) ? scr_language(111) : scr_language(14))   // "Desafío de Mario Sin Fin"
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
	title = global.hist_activo ? scr_language(13) : scr_language(15)
    texto = global.hist_activo ? global.level_name : global.levelguardabot
    level = scr_add3points(texto, 205, 40)  
	author = global.hist_activo ? "SMM:WE" : global.user_gb
	likes = "--"
	intentos = "--"
    tag1 = global.tag1_pub
    tag2 = global.tag2_pub
	record = "--"
}
if (global.aniv_activo)
{
    title = "Super Anniversary World"
    level = global.aniv_nombres[clamp(global.aniv_nivel, 0, 5)]
    author = global.aniv_autores[clamp(global.aniv_nivel, 0, 5)]
}
if (global.mj_activo) title = mp_titulo_pausa()
draw_text((_lx + 22), (_ly + 8), string_hash_to_newline(title))
draw_text((_lx + 16), (_ly + 26), string_hash_to_newline(level))
draw_text((_lx + 26), (_ly + 45), string_hash_to_newline(author))
if (!global.aniv_activo)
{
draw_text((_lx + 26), (_ly + 85), string_hash_to_newline(likes))
draw_text((_lx + 26), (_ly + 100), string_hash_to_newline(intentos))
draw_text((_lx + 26), (_ly + 114), string_hash_to_newline(tag1))
draw_text((_lx + 26), (_ly + 129), string_hash_to_newline(tag2))
if record == "0"
	draw_text((_lx + 26), (_ly + 145), string_hash_to_newline("--"))
else
    draw_text(((_lx + 44) - round((string_width(string_hash_to_newline((record))) / 2))), (_ly + 145), string_hash_to_newline((record)))
}
if (global.condiciones == 1 && global.condiciones_type != 0)
	texto_cabe((_lx + 26), (_ly + 63), cond_texto(), 170)   // (scr_condiciones)
else if cond_cont != 0
	draw_text((_lx + 26), (_ly + 63), string_hash_to_newline(textcnd[clamp(cond_cont, 0, 3)]))
else
	draw_text((_lx + 26), (_ly + 63), string_hash_to_newline("--"))	
// Abajo a la izquierda (como en 3.5.1): triángulo y el nombre de quien está jugando
var _px = _lx, _py = camera_get_view_y(view_get_camera(0)) + global.vdy
draw_set_color(c_white)
draw_sprite(spr_pausaicons, 7, _px + 12, _py + 194)
draw_text(_px + 26, _py + 192, string_hash_to_newline((is_string(global.my1) && global.my1 != "") ? global.my1 : "--"))

// --- Pausa de Niveles Mundiales: votos y botón de reportar ---
if (pausa_nm)
{
    var vx = _rx, vy = camera_get_view_y(view_get_camera(0))
    // Sin sesión o en tus propios niveles los votos salen bloqueados (en gris)
    var _sesion = online_logged_in() && string_lower(string(global.author)) != string_lower(global.online_user)
    var _txt = [scr_language(78), scr_language(79)]
    for (var v = 0; v < 2; v++)
    {
        var _voto = (v == 0) ? 1 : -1
        var _bx = vx + 281 + v * 60, _by = vy + voto_y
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
    draw_sprite(spr_nm_button_report, 0, vx + 329 + global.vdx / 2, vy + 183 + global.vdy)
    if (global.dsm == 1 && !global.sm_activo)
    {
        draw_sprite(spr_skip, 0, vx + 255, vy + 183 + global.vdy)
        if (skip_hover)
        {
            voto_anim += 0.3
            esquina_hover(spr_nm_buttons_hover, voto_anim, vx + 255, vy + 183 + global.vdy, 1, 1, 0, c_white, 1)
            esquina_hover(spr_nm_buttons_hover, voto_anim, vx + 321, vy + 183 + global.vdy, 1, 1, 270, c_white, 1)
            esquina_hover(spr_nm_buttons_hover, voto_anim, vx + 255, vy + 203 + global.vdy, 1, 1, 90, c_white, 1)
            esquina_hover(spr_nm_buttons_hover, voto_anim, vx + 321, vy + 203 + global.vdy, 1, 1, 180, c_white, 1)
        }
    }
    if (com_boton)
    {
        var _oc = make_colour_rgb(89, 15, 16)
        draw_sprite(spr_bt_parent, 0, vx + 255, vy + 88)
        draw_sprite_ext(spr_com_iconos, 1, vx + 271, vy + 98.5, 0.24, 0.24, 0, _oc, 1)
        draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_color(_oc)
        draw_text(vx + 318, vy + 98.5 + texto_dy(), tr("Comentar", "Comment", "Comentar", "Commenta", "评论"))
        draw_set_halign(fa_left)
        var _tx = vx + 255 + global.vdx / 2, _ty = vy + 183 + global.vdy
        if (global.dsm == 0)
        {
            draw_set_color(c_white); px_roundrect(_tx, _ty, _tx + 70, _ty + 19, 5, 5, false)
            draw_set_color((global.com_ver == 1) ? make_colour_rgb(80, 190, 130) : make_colour_rgb(200, 195, 190)); px_roundrect(_tx + 3, _ty + 3, _tx + 16, _ty + 16, 4, 4, false)
            if (global.com_ver == 1) draw_sprite_ext(spr_com_iconos, 9, _tx + 10, _ty + 10, 0.18, 0.18, 0, c_white, 1)
            draw_set_color(_oc)
            texto_cabe(_tx + 19, _ty + 9.5 + texto_dy() * min(1, 49 / string_width(tr("Comentarios", "Comments", "Comentários", "Commenti", "评论"))), tr("Comentarios", "Comments", "Comentários", "Commenti", "评论"), 49)
        }
        draw_set_valign(fa_top)
        if (com_hover != 0)
        {
            voto_anim += 0.3
            var _qx = (com_hover == 1) ? vx + 255 : _tx, _qy = (com_hover == 1) ? vy + 88 : _ty, _qw = (com_hover == 1) ? 112 : 71, _qh = (com_hover == 1) ? 21 : 20
            esquina_hover(spr_nm_buttons_hover, voto_anim, _qx, _qy, 1, 1, 0, c_white, 1)
            esquina_hover(spr_nm_buttons_hover, voto_anim, _qx + _qw, _qy, 1, 1, 270, c_white, 1)
            esquina_hover(spr_nm_buttons_hover, voto_anim, _qx, _qy + _qh, 1, 1, 90, c_white, 1)
            esquina_hover(spr_nm_buttons_hover, voto_anim, _qx + _qw, _qy + _qh, 1, 1, 180, c_white, 1)
        }
    }
    if (reporte_hover)
    {
        voto_anim += 0.3
        // Esquinas animadas (scr_anim_hover usa el tamaño del sprite propio, que aquí no sirve)
        var _hx = vx + 329 + global.vdx / 2, _hy = vy + 183 + global.vdy
        esquina_hover(spr_nm_buttons_hover, voto_anim, _hx, _hy, 1, 1, 0, c_white, 1)
        esquina_hover(spr_nm_buttons_hover, voto_anim, _hx + 21, _hy, 1, 1, 270, c_white, 1)
        esquina_hover(spr_nm_buttons_hover, voto_anim, _hx, _hy + 20, 1, 1, 90, c_white, 1)
        esquina_hover(spr_nm_buttons_hover, voto_anim, _hx + 21, _hy + 20, 1, 1, 180, c_white, 1)
    }
}

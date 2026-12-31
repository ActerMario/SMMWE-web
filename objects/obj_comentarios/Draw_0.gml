var cx = camera_get_view_x(view_get_camera(0)), cy = camera_get_view_y(view_get_camera(0))
zonas = []
if (sub == "dibujo") lienzo_paso()
var _verde = make_colour_rgb(109, 200, 169), _claro = make_colour_rgb(232, 248, 232)
draw_set_alpha(1)
draw_set_colour((modo == "ver") ? _claro : _verde); px_caja(vista_x(), vista_y(), vista_w(), vista_h())
draw_set_font(global.font_google)
if (modo == "ver")
{
    for (var i = 0; i < array_length(lista); i++)
    {
        var _c = lista[i], _y = 32 + i * 100 - scroll, _der = (i mod 2 == 1)
        if (_y > 216 + global.vdy || _y < -100) continue
        var _bx = cx + (_der ? 158 : 128), _by = cy + round(_y), _fx = cx + (_der ? 266 : 95)
        var _mio = _c.mine
        cara(_c.pj, _c.ropa, _c.piel, _fx, _by + 20)
        // Globo: nombre, lo que dice y hace cuánto
        draw_set_colour(make_colour_rgb(190, 214, 196)); px_roundrect(_bx - 3, _by + 1, _bx + 98, _by + 91, 8, 8, false)
        draw_set_colour(_mio ? make_colour_rgb(255, 246, 200) : c_white); px_roundrect(_bx - 3, _by, _bx + 98, _by + 90, 8, 8, false)
        for (var k = 0; k < 5; k++) px_caja(_der ? _bx + 99 + k : _bx - 4 - k, _by + 26 + k, 1, 10 - 2 * k)
        com_cara(_c.emotion, _bx + 6, _by + 10, 0.9)
        draw_set_colour(col_oscuro)
        draw_text(_bx + 17, _by + 3, string_hash_to_newline(string(_c.author)))
        com_contenido(_c, _bx, _by + 19, 1)
        draw_set_colour(make_colour_rgb(130, 120, 120))
        draw_text(_bx + 1, _by + 76, com_hace(_c.created_at, ahora))
        if (_y > 20 && _y < 150) boton("otro:" + string(i), _der ? 104 : 238, _y + 70, 46, 16, _c.del ? txt_borrar : txt_denunciar)
    }
    var _msj = ""
    if (req != -1) _msj = tr("Espera unos instantes...", "Please wait...", "Aguarde um momento...", "Attendi un attimo...", "请稍候...")
    else if (error_txt != "") _msj = error_txt
    else if (bloqueado) _msj = tr("Los comentarios solo pueden leerse\ncuando superes el nivel.", "You can read the comments\nafter you clear the course.", "Os comentários só podem ser lidos\ndepois de superar o nível.", "Potrai leggere i commenti\ndopo aver superato il livello.", "通关后才能查看评论。")
    else if (array_length(lista) == 0) _msj = tr("No hay comentarios.", "There are no comments.", "Não há comentários.", "Non ci sono commenti.", "没有评论。")
    if (_msj != "")
    {
        if (bloqueado && req == -1) draw_sprite_ext(spr_com_iconos, 10, cx + 192, cy + 78, 0.4, 0.4, 0, _verde, 1)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_colour(col_oscuro)
        draw_text(cx + 192, cy + 112, _msj)
        draw_set_halign(fa_left); draw_set_valign(fa_top)
    }
    if (com_max() > 0)
    {
        var _al = 176 * 176 / (com_max() + 176)
        draw_set_colour(make_colour_rgb(190, 220, 200)); px_caja(cx + 369 + global.vdx, cy + 30, 3, 176)
        draw_set_colour(_verde); px_caja(cx + 369 + global.vdx, cy + round(30 + (176 - _al) * scroll / com_max()), 3, round(_al))
    }
}
// Cabecera (al poner uno no hay: solo el título, en el medio)
if (modo == "ver")
{
    draw_set_alpha(0.12); draw_set_colour(c_black); px_caja(vista_x(), cy + 23, vista_w(), 2); draw_set_alpha(1)
    draw_set_colour(_verde); px_caja(vista_x(), vista_y(), vista_w(), 23 + global.vdy)
    draw_sprite_ext(spr_com_iconos, 1, cx + 38.5, cy + 12.5, 0.26, 0.26, 0, c_white, 1)
}
draw_set_valign(fa_middle)
draw_set_colour(c_white)
var _tit = (modo == "ver") ? txt_titulo + ((total > 0) ? "  (" + string(total) + ")" : "") : tr("Publicar un comentario", "Post a Comment", "Publicar um comentário", "Pubblica un commento", "发表评论")
if (modo == "ver") draw_text(cx + 50, cy + 12.5 + texto_dy(), _tit)
else if (sub == "") { draw_set_halign(fa_center); draw_text(cx + 192, cy + 25 + texto_dy(), _tit); draw_set_halign(fa_left) }
draw_set_valign(fa_top)
if (modo == "ver")
{
    boton("sellos", 208, 4, 34, 15, "", 4, con_sellos ? 1 : 0)
    paginas()
    boton("salir", 8, 190, 62, 18, txt_salir)
    exit
}
if (sub == "dibujo")
{
    draw_set_colour(make_colour_rgb(160, 190, 170)); px_caja(cx + 94, cy + 38, 196, 112)
    draw_surface_ext(lienzo, cx + 96, cy + 40, 0.6, 0.6, 0, c_white, 1)
    zona("lienzo", 96, 40, 192, 108)
    boton("vaciar", 74, 156, 24, 18, "", 7)
    for (var i = 0; i < 4; i++) boton("lapiz:" + string(i), 108 + i * 23, 156, 21, 18, "", 5, (goma < 0 && grosor == i) ? 1 : 0, 0.1 + i * 0.045)
    for (var i = 0; i < 3; i++) boton("goma:" + string(i), 206 + i * 23, 156, 21, 18, "", 6, (goma == i) ? 1 : 0, 0.12 + i * 0.06)
    boton("deshacer", 285, 156, 24, 18, "", 8, (array_length(trazos) > 0) ? 0 : 2)
    var _col = com_colores()
    for (var i = 0; i < 17; i++)
    {
        var _x = 95 + i * 12.1, _y = (i mod 2 == 0) ? 185 : 199, _s = (goma < 0 && color == i), _h = zona("color:" + string(i), _x - 7, _y - 7, 14, 14)
        draw_set_colour(_s ? make_colour_rgb(255, 206, 0) : make_colour_rgb(150, 170, 155)); px_circulo(cx + _x, cy + _y, (_s || _h) ? 8 : 7, false)
        draw_set_colour(_col[i]); px_circulo(cx + _x, cy + _y, 6, false)
    }
    boton("salir", 8, 190, 62, 18, txt_cancelar)
    boton("listo", 314, 190, 62, 18, txt_aceptar)
    exit
}
if (sub == "sello")
{
    for (var i = 0; i < 12; i++)
    {
        var _x = 40 + (i mod 4) * 78, _y = 34 + (i div 4) * 49, _h = zona("sello:" + string(i), _x, _y, 72, 41)
        draw_set_colour((sello == i && tipo == 2) ? make_colour_rgb(255, 206, 0) : c_white); px_caja(cx + _x - 2, cy + _y - 2, 76, 44)
        draw_sprite_ext(spr_com_sellos, com_sello(i), cx + _x, cy + _y, 0.225, 0.225, 0, c_white, 1)
        if (_h) esquinas4(cx + _x - 2, cy + _y - 2, 76, 44)
    }
    boton("salir", 8, 190, 62, 18, txt_cancelar)
    exit
}
// Quién lo escribe y con qué cara
draw_set_alpha(0.22); draw_set_colour(c_black); px_roundrect(cx + 44, cy + 61, cx + 81, cy + 98, 5, 5, false); draw_set_alpha(1)
dibujar_cabeza(global.jugador, cx + 47, cy + 66, global.nm_ropa, global.nm_piel, 2)
com_cara(emo, cx + 82, cy + 63, 1)
for (var i = 0; i < 6; i++)
{
    var _x = 23 + (i mod 3) * 27, _y = 104 + (i div 3) * 27
    boton("emo:" + string(i), _x, _y, 25, 24, "", -1, (emo == i) ? 1 : 0)
    com_cara(i, cx + _x + 12.5, cy + _y + 12, 1.1)
}
// Qué es: texto, dibujo o sello, y cómo queda
draw_set_colour(c_white); px_roundrect(cx + 117, cy + 48, cx + 266, cy + 167, 10, 10, false)
for (var i = 0; i < 3; i++) boton("tipo:" + string(i), 124 + i * 47, 55, 42, 18, "", 2 + i, (tipo == i) ? 1 : 0, 0.21)
draw_set_colour(make_colour_rgb(200, 220, 205)); px_caja(cx + 142, cy + 82, 100, 58)
if (tipo == 1)
{
    lienzo_paso()
    draw_surface_ext(lienzo, cx + 144, cy + 84, 0.3, 0.3, 0, c_white, 1)
}
else com_contenido({ id: 0, type: tipo, body: (tipo == 2) ? string(sello) : texto + ((escribe && (current_time div 400) mod 2 == 0) ? "|" : "") }, cx + 144, cy + 84, 1)
if (tipo == 0)
{
    if (zona("texto", 142, 82, 100, 58)) esquinas4(cx + 142, cy + 82, 100, 58)
    draw_set_halign(fa_center)
    draw_set_colour(make_colour_rgb(130, 120, 120))
    if (texto == "" && !escribe) draw_text(cx + 192, cy + 105, tr("Pulsa para escribir", "Click to write", "Toque para escrever", "Premi per scrivere", "点击输入"))
    draw_text(cx + 192, cy + 145, string(string_length(texto)) + " / 100")
    draw_set_halign(fa_left)
}
else if (zona("tipo:" + string(tipo), 142, 82, 100, 58)) esquinas4(cx + 142, cy + 82, 100, 58)
// Dónde saldrá: la pantalla tal como estaba, con el punto rojo
if (sprite_exists(foto))
{
    var _k = 77 / sprite_get_width(foto), _alto = sprite_get_height(foto) * _k
    draw_set_colour(c_white); px_caja(cx + 280, cy + 84, 81, _alto + 4)
    draw_sprite_ext(foto, 0, cx + 282, cy + 86, _k, _k, 0, c_white, 1)
    if ((current_time div 300) mod 2 == 0)
    {
        var _ux = cx + 282 + 77 * clamp((px - vista_x()) / vista_w(), 0, 1), _uy = cy + 86 + _alto * clamp((py - vista_y()) / vista_h(), 0, 1)
        draw_set_colour(c_white); px_circulo(_ux, _uy, 3, false)
        draw_set_colour(c_red); px_circulo(_ux, _uy, 2, false)
    }
    draw_set_halign(fa_center); draw_set_colour(c_white)
    draw_text_ext(cx + 321.5, cy + 132, tr("Posición del comentario", "Comment position", "Posição do comentário", "Posizione del commento", "评论位置"), 10, 90)
    draw_set_halign(fa_left)
}
boton("salir", 8, 190, 62, 18, txt_salir)
boton("publicar", 127, 178, 130, 26, txt_publicar, 1, hay_algo() ? 1 : 2)
if (sub == "aviso")
{
    zonas = []
    draw_set_alpha(0.5); draw_set_colour(c_black); px_caja(vista_x(), vista_y(), vista_w(), vista_h()); draw_set_alpha(1)
    draw_set_colour(c_white); px_roundrect(cx + 72, cy + 58, cx + 311, cy + 158, 10, 10, false)
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(col_oscuro)
    if (req_env != -1) draw_text(cx + 192, cy + 100, tr("Publicando...", "Posting...", "Publicando...", "Pubblicazione...", "发布中..."))
    else draw_text_ext(cx + 192, cy + 94, tr("Lo podrá ver todo el mundo que juegue este nivel. No pongas datos personales ni insultos.", "Everyone who plays this course can see it. Don't share personal information or insults.", "Todos os que jogarem este nível poderão ver. Não coloque dados pessoais nem insultos.", "Lo vedrà chiunque giochi questo livello. Niente dati personali o insulti.", "所有游玩此关卡的人都能看到。请勿发布个人信息或辱骂内容。"), 13, 220)
    draw_set_halign(fa_left); draw_set_valign(fa_top)
    if (req_env == -1)
    {
        boton("salir", 92, 130, 90, 20, tr("Atrás", "Back", "Voltar", "Indietro", "返回"))
        boton("enviar", 202, 130, 90, 20, txt_aceptar, -1, 1)
    }
}

/// @description Comentarios de un nivel: verlos (modo "ver") o poner uno (modo "poner"), como en SMM2 (scr_comentarios)
modo = "ver"
sub = ""             // poniendo uno: "" lo principal, "dibujo", "sello", "aviso"
codigo = ""
t = 0
anim = 0
zonas = []           // lo que se puede pulsar, según se va dibujando: [nombre, x, y, ancho, alto]
hov = ""
hov_antes = ""
// Verlos
lista = []
total = 0
pag = 0
pags = 1
bloqueado = false    // solo tras superar el nivel
con_sellos = 1
ahora = 0
error_txt = ""
scroll = 0
arrastra = undefined
req = -1
req_otro = -1        // borrar o denunciar
otro = 0
// Poner uno
foto = -1
px = 0; py = 0; pz = 0
tipo = 0
texto = ""
escribe = false
peticion = -1
trazos = []
trazo = undefined
lienzo = -1
color = 0
grosor = 1
goma = -1            // -1 lápiz; 0-2 gomas
sello = 0
emo = 1
req_env = -1
col_oscuro = tex_col("OnlineLevelsColor", make_colour_rgb(89, 15, 16))
pj_funciones()       // para dibujar a quien lo ha escrito (scr_web)
txt_titulo = tr("Comentarios", "Comments", "Comentários", "Commenti", "评论")
txt_salir = tr("Salir", "Exit", "Sair", "Esci", "退出")
txt_cancelar = tr("Cancelar", "Cancel", "Cancelar", "Annulla", "取消")
txt_aceptar = tr("Aceptar", "OK", "Aceitar", "OK", "确定")
txt_publicar = tr("Publicar", "Post", "Publicar", "Pubblica", "发布")
txt_borrar = tr("Borrar", "Delete", "Apagar", "Elimina", "删除")
txt_denunciar = tr("Denunciar", "Report", "Denunciar", "Segnala", "举报")

com_pide = function(_p) {
    pag = _p
    error_txt = ""
    req = online_request("GET", "/api/levels/" + string(codigo) + "/comments?page=" + string(_p) + "&stamps=" + string(con_sellos), undefined)
}
com_max = function() { return max(0, array_length(lista) * 100 - 176) }
zona = function(_n, _x, _y, _w, _h) {
    array_push(zonas, [_n, _x, _y, _w, _h])
    return (hov == _n)
}
// Botón redondeado: _est 0 normal, 1 elegido, 2 apagado
boton = function(_n, _x, _y, _w, _h, _txt, _icono = -1, _est = 0, _ek = 0.2) {
    var _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
    var _hv = (_est == 2) ? false : zona(_n, _x, _y, _w, _h), _bx = _cx + _x, _by = _cy + _y
    draw_set_colour(make_colour_rgb(190, 205, 190)); px_roundrect(_bx, _by + 1, _bx + _w - 1, _by + _h, 6, 6, false)
    draw_set_colour((_est == 1) ? make_colour_rgb(255, 206, 0) : ((_est == 2) ? make_colour_rgb(214, 214, 214) : c_white))
    px_roundrect(_bx, _by, _bx + _w - 1, _by + _h - 1, 6, 6, false)
    var _co = (_est == 2) ? make_colour_rgb(140, 140, 140) : col_oscuro
    if (_icono >= 0) draw_sprite_ext(spr_com_iconos, _icono, (_txt == "") ? _bx + _w / 2 : _bx + 12, _by + _h / 2, _ek, _ek, 0, _co, 1)
    if (_txt != "")
    {
        draw_set_font(global.font_google)
        draw_set_halign(fa_center); draw_set_valign(fa_middle)
        draw_set_colour(_co)
        draw_text(_bx + _w / 2 + ((_icono >= 0) ? 7 : 0), _by + _h / 2 - 0.5 + texto_dy(), _txt)
        draw_set_halign(fa_left); draw_set_valign(fa_top)
    }
    if (_hv) esquinas4(_bx, _by, _w, _h)
    return _hv
}
esquinas4 = function(_x, _y, _w, _h) {
    esquina_hover(spr_nm_buttons_hover, anim, _x, _y, 1, 1, 0, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim, _x + _w, _y, 1, 1, 270, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim, _x, _y + _h, 1, 1, 90, c_white, 1)
    esquina_hover(spr_nm_buttons_hover, anim, _x + _w, _y + _h, 1, 1, 180, c_white, 1)
}
// Los botones de página de SMM2 (primera, anterior, siguiente y última): salen siempre
paginas = function() {
    var _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
    var _b = [[260, 0, true], [283, pag - 1, true], [327, pag + 1, false], [350, pags - 1, false]]
    for (var i = 0; i < 4; i++)
    {
        var _x = _b[i][0], _p = _b[i][1], _s = _b[i][2], _on = (_s ? (pag > 0) : (pag < pags - 1)), _h = _on ? zona("pagina:" + string(_p) + ":" + string(i), _x, 4, 26, 17) : false
        draw_set_colour(_h ? col_oscuro : (_on ? c_white : make_colour_rgb(160, 218, 195))); px_roundrect(_cx + _x + 1, _cy + 6, _cx + _x + 24, _cy + 18, 4, 4, false)
        var _c = _h ? make_colour_rgb(255, 206, 0) : (_on ? col_oscuro : make_colour_rgb(109, 200, 169)), _k = _s ? -0.15 : 0.15
        if (i == 0 || i == 3) draw_sprite_ext(spr_com_iconos, 11, _cx + _x + 12.5, _cy + 12.5, _k, 0.15, 0, _c, 1)
        else draw_sprite_part_ext(spr_com_iconos, 11, 0, 0, 43, 64, _cx + _x + 12.5 - 21 * _k, _cy + 12.5 - 32 * 0.15, _k, 0.15, _c, 1)
        if (_h) esquinas4(_cx + _x + 1, _cy + 6, 24, 13)
    }
    draw_set_halign(fa_center); draw_set_valign(fa_middle); draw_set_colour(c_white)
    draw_text(_cx + 318, _cy + 12.5 + texto_dy(), string(pag + 1))
    draw_set_halign(fa_left); draw_set_valign(fa_top)
}
// Recuadro con la cara de un jugador
cara = function(_pj, _ropa, _piel, _x, _y) {
    draw_set_colour(c_white); px_roundrect(_x, _y, _x + 21, _y + 21, 4, 4, false)
    draw_set_colour(make_colour_rgb(200, 220, 200)); px_roundrect(_x, _y, _x + 21, _y + 21, 4, 4, true)
    dibujar_cabeza(_pj, _x + 3, _y + 6, _ropa, _piel)
}
// Quién ha escrito cada uno, ya leído
arregla = function() {
    for (var i = 0; i < array_length(lista); i++)
    {
        var _c = lista[i], _r = undefined
        if (is_string(_c.author_outfit) && _c.author_outfit != "") _r = ropa_leer(_c.author_outfit)
        if (is_undefined(_r)) _r = [nm_ropa_def(), 0]
        _c.pj = clamp(is_real(_c.author_character) ? _c.author_character : 0, 0, 3)
        _c.ropa = _r[0]
        _c.piel = _r[1]
    }
}
hay_algo = function() { return (tipo == 2) || (tipo == 1 && array_length(trazos) > 0) || (tipo == 0 && string_trim(texto) != "") }
sale = function() {
    snd3dw_play(snd_back, 0, false)
    if (modo == "poner" && sub != "") { sub = ""; trazo = undefined; exit }
    instance_destroy()
}
envia = function() {
    var _b = (tipo == 0) ? string_trim(texto) : ((tipo == 1) ? com_dibujo_texto(trazos) : string(sello))
    if (tipo == 1 && string_length(_b) > 9000)
    {
        sub = ""
        snd3dw_play(snd_wrong, 0, false)
        scr_toast(1, tr("El dibujo tiene demasiados trazos", "The drawing has too many strokes", "O desenho tem traços demais", "Il disegno ha troppi tratti", "笔画太多了"))
        exit
    }
    req_env = online_request("POST", "/api/levels/" + string(codigo) + "/comments", { type: tipo, body: _b, emotion: emo, x: round(px), y: round(py), zone: pz })
}
// Sitio del ratón en el lienzo
lz_x = function() { return clamp(round((mouse_x - camera_get_view_x(view_get_camera(0)) - 96) / 0.6), 0, 319) }
lz_y = function() { return clamp(round((mouse_y - camera_get_view_y(view_get_camera(0)) - 40) / 0.6), 0, 179) }
// El lienzo: una superficie de 320 x 180 a la que se le va añadiendo cada trozo de trazo
lz_hechos = -1       // cuántos trazos lleva ya
lz_punto = 0         // y hasta dónde del que se está haciendo
lienzo_sucio = function() { lz_hechos = -1 }
lienzo_paso = function() {
    if (!surface_exists(lienzo)) { lienzo = surface_create(320, 180); lz_hechos = -1 }
    var _n = array_length(trazos)
    if (lz_hechos == _n && !is_array(trazo)) exit
    surface_set_target(lienzo)
    if (lz_hechos < 0 || lz_hechos > _n) { com_dibujo_pinta(com_dibujo_texto(trazos)); lz_hechos = _n; lz_punto = 0 }
    if (lz_hechos < _n) { pinta_trazo(trazos[_n - 1], lz_punto); lz_hechos = _n; lz_punto = 0 }
    if (is_array(trazo)) { pinta_trazo(trazo, lz_punto); lz_punto = array_length(trazo) - 2 }
    surface_reset_target()
    camera_apply(view_camera[0])
}
pinta_trazo = function(_t, _de) {
    var _col = com_colores(), _gr = com_grosores(), _r = _gr[_t[1]]
    draw_set_alpha(1)
    draw_set_colour((_t[0] < COM_GOMA) ? _col[_t[0]] : c_white)
    _de = max(2, _de)
    com_punto(_t[_de], _t[_de + 1], _r)
    for (var k = _de + 2; k + 1 < array_length(_t); k += 2) com_trazo(_t[k - 2], _t[k - 1], _t[k], _t[k + 1], _r)
    draw_set_colour(c_white)
}

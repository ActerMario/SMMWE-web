/// @description Respuestas del servidor
var _al = red_resp()
var _id = _al[? "id"]
if (_al[? "status"] == 1 || _id < 0 || (_id != req && _id != req_otro && _id != req_env)) exit
var r = online_parse_response()
if (_id == req)
{
    req = -1
    lista = []
    scroll = 0
    if (!r.ok) { error_txt = online_error_text(r.error); exit }
    com_olvida()
    lista = r.comments
    total = r.total
    pags = max(1, r.pages)
    pag = r.page
    bloqueado = (r.locked == true)
    ahora = variable_struct_exists(r, "time") ? r.time : 0
    arregla()
}
else if (_id == req_otro)
{
    req_otro = -1
    if (!r.ok) { snd3dw_play(snd_wrong, 0, false); scr_toast(1, online_error_text(r.error)); exit }
    snd3dw_play(snd_aceptar, 0, false)
    if (lista[otro].del) com_pide((array_length(lista) == 1) ? max(0, pag - 1) : pag)
    else scr_toast(0, tr("¡Gracias! Comentario denunciado", "Thanks! Comment reported", "Obrigado! Comentário denunciado", "Grazie! Commento segnalato", "感谢！已举报该评论"))
}
else
{
    req_env = -1
    sub = ""
    if (!r.ok) { snd3dw_play(snd_wrong, 0, false); scr_toast(1, online_error_text(r.error)); exit }
    snd3dw_play(snd_1up, 0, false)
    scr_toast(0, tr("Comentario publicado", "Comment posted", "Comentário publicado", "Commento pubblicato", "评论已发布"))
    // Ya sale también dentro del nivel, sin volver a pedirlos. Si la lista no había llegado, se empieza con este y se piden los demás
    if (modo == "poner" && (!variable_global_exists("com_nivel") || !is_struct(global.com_nivel) || global.com_nivel.code != codigo))
        global.com_nivel = { code: codigo, lista: [], t: -999999 }
    if (variable_global_exists("com_nivel") && is_struct(global.com_nivel) && global.com_nivel.code == codigo)
        array_insert(global.com_nivel.lista, 0, { id: r.id, type: tipo, body: (tipo == 0) ? string_trim(texto) : ((tipo == 1) ? com_dibujo_texto(trazos) : string(sello)), emotion: emo, x: round(px), y: round(py), zone: pz, mine: true, ab: 0 })
    instance_destroy()
}

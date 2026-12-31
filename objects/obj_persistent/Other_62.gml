// Respuesta del aviso "sigo conectado": mensajes de los administradores para esta cuenta
if (pj_cuenta_respuesta()) exit   // tu personaje, de la cuenta
if (hist_cuenta_respuesta()) exit   // Modo Historia
if (sinfin_nube_respuesta()) exit   // Desafío de Mario Sin Fin
if (async_load[? "id"] == global.nj_req && global.nj_req != -1 && async_load[? "status"] != 1)
{
    // Contrarreloj Ninji: si has mejorado tu tiempo
    global.nj_req = -1
    var _rn = online_parse_response()
    if (_rn.ok && is_struct(global.nj_res)) { global.nj_res.record = _rn.record; global.nj_res.pos = _rn.pos }
    exit
}
if (async_load[? "id"] != online_ping_id)
{
    if (mode == 1 && async_load[? "status"] != 1) red_guarda()   // en pleno fundido: quien la espera está desactivado
    exit
}
online_ping_id = -1
var _r = online_parse_response()
if (!_r.ok || !variable_struct_exists(_r, "mensajes") || !is_array(_r.mensajes)) exit
for (var i = 0; i < array_length(_r.mensajes); i++)
{
    var _m = _r.mensajes[i]
    if (is_struct(_m)) array_push(admin_msgs, { de: string(_m.de), texto: string(_m.texto) })
}

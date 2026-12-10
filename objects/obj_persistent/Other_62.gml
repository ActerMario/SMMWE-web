// Respuesta del aviso "sigo conectado": mensajes de los administradores para esta cuenta
if (async_load[? "id"] != online_ping_id) exit
online_ping_id = -1
var _r = online_parse_response()
if (!_r.ok || !variable_struct_exists(_r, "mensajes") || !is_array(_r.mensajes)) exit
for (var i = 0; i < array_length(_r.mensajes); i++)
{
    var _m = _r.mensajes[i]
    if (is_struct(_m)) array_push(admin_msgs, { de: string(_m.de), texto: string(_m.texto) })
}

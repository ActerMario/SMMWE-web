/// @description Dirección del servidor y, después, el token (opcional) que pida ese servidor
if (async_load[? "id"] == peticion)
{
    peticion = -1
    if (!async_load[? "status"])
        exit
    var _antes = aj_api_externo()
    global.api_url_manual = aj_api_normalizar(string(async_load[? "result"]))
    aj_api_guardar()
    aj_api_cambiado(_antes)
    if (global.api_url_manual != "")
    {
        scr_toast(0, "API: " + global.api_url_manual)
        // Solo para servidores de otros: si piden un token, lo pone el propio jugador
        if (aj_api_externo() != "")
            peticion_token = get_string_async("Token (opcional)", global.api_token)
    }
    exit
}
if (async_load[? "id"] == peticion_token)
{
    peticion_token = -1
    if (async_load[? "status"])
    {
        global.api_token = string_trim(string(async_load[? "result"]))
        aj_api_guardar()
    }
}

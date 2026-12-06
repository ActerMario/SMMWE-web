if (async_load[? "id"] != peticion) exit
peticion = -1
if (async_load[? "status"])
{
    global.api_url_manual = aj_api_normalizar(string(async_load[? "result"]))
    aj_api_guardar()
    if (global.api_url_manual != "")
        scr_toast(0, "API: " + global.api_url_manual)
}

// Código de un Mii pegado (Maker → Mii)
if (mii_peticion != -1 && ds_map_find_value(async_load, "id") == mii_peticion)
{
    mii_peticion = -1
    if (ds_map_find_value(async_load, "status") && string(ds_map_find_value(async_load, "result")) != "")
    {
        if (mii_importar(string(ds_map_find_value(async_load, "result"))))
        {
            mii_sucio = true
            mii_ir(maker_pest)
        }
        else scr_toast(1, mm.mii_mal)
    }
    exit
}
// Cuadro de texto del sistema (Android): lo escrito va al campo y se suelta el foco, para que al volver a
// tocar el campo se abra otra vez. En el chat, además, se envía
if (ds_map_find_value(async_load, "id") == peticion_texto)
{
    peticion_texto = -1
    if (ds_map_find_value(async_load, "status"))
    {
        foco = peticion_foco
        keyboard_string = string_replace_all(ds_map_find_value(async_load, "result"), "#", "")
        texto_al_campo()
        if (peticion_foco == "chat" && pantalla == "chat") enviar_chat()
        // Nombre del creador: lo escrito se manda ya (en el juego se manda al pulsar Intro)
        if (peticion_foco == "maker_nombre" && nombre_nuevo != "" && nombre_nuevo != global.online_user && req_nombre == -1)
            req_nombre = online_request("POST", "/api/me/name", { username: nombre_nuevo })
    }
    foco = ""; foco_antes = ""; keyboard_string = ""
}

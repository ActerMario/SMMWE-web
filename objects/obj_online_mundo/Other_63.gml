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
    }
    foco = ""; foco_antes = ""; keyboard_string = ""
}

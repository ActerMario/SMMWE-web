if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (instance_exists(obj_iname) && obj_iname.new_texto != "" && obj_iname.new_texto != " " && (!instance_exists(obj_toast)) && press == 0)
{
    snd3dw_play(snd_aceptar, 0, false)
    image_index = 1
    global.my1 = obj_iname.new_texto
    autor_registrar(global.my1)
    press = 1
    mensaje = ""
    codigo = ""
    with (obj_persistent)
        event_user(7)
    room_goto(rm_title)
}
else
    snd3dw_play(snd_wrong, 0, false)
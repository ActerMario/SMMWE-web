if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (room == rm_aniversario && !obj_aniversario.saludo)
{
    snd3dw_play(snd_back, 0, false)
    room_goto(rm_guardabot)
}

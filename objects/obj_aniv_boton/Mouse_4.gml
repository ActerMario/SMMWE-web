if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (!canpress || pulsado) exit
with (obj_aniv_boton) canpress = 0
pulsado = 1
if (tipo < 2)
{
    with (obj_aniversario) saludo = 1
    snd3dw_play(snd_inventory, 0, false)
    snd3dw_play(snd_letsgo, 0, false)
    alarm[1] = 30
}
else
{
    snd3dw_play((tipo == 2) ? snd_salir_del_nivel : snd_inventory, 0, false)
    alarm[1] = 6
}

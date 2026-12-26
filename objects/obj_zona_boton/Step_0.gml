carro_paso()
if (pasos < 45)
{
    pasos++
    if (pasos == 3 || pasos == 15 || pasos == 45)   // (el nivel puede tardar un poco en cargarse)
        revisa = 1
    if (pasos == 4)
        zona_boton_llegar()
    if (pasos == 1)
        zona_cartas(false)
    if (pasos == 4 && global.zona == 1 && global.zona_carga == 0 && global.zona_poner == 0 && zona_id_libre() == 1)
        scr_toast(0, tr("Pon una tubería verde para unir las dos zonas", "Place a green pipe to link both areas", "Coloque um cano verde para ligar as duas zonas", "Metti un tubo verde per unire le due zone", "放置绿色水管来连接两个区域"))
}
if (revisa > 0 && obj_levelmanager.editor == 1)
{
    revisa--
    if (revisa == 0)
        ver = (global.zona == 1 || zona_tubo_inicio() != noone)
}
if (zona_t > 0)
    zona_t--
zona_paso()

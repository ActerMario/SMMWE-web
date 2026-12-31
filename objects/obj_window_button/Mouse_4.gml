if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (transform != 4)
    snd3dw_play(snd_cambio_objecto, 0, false)
if (icono == -2 && instance_exists(id_object))   // tipo de rampa
{
    if (!rampa_cambia(id_object, transform)) scr_toast(1, tr("No hay sitio para esa rampa.", "There's no room for that slope.", "Não há espaço para essa rampa.", "Non c'è spazio per quella pendenza.", "没有足够的空间放这个斜坡。"))
    with (obj_ventana) can_anim2 = 1
    exit
}
var _riel = riel_es_boton(id)
if (image_index == 0 || _riel || icono == spr_icono_infinito)
{
    if (id_object != obj_lighting && instance_exists(id_object))
    {
        with (id_object)
        {
            transform = other.transform
            event_user(1)
        }
    }
}
with (obj_ventana)
    can_anim2 = 1



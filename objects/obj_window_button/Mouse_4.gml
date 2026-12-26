if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (transform != 4)
    snd3dw_play(snd_cambio_objecto, 0, false)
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



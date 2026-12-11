if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (transform != 4)
    audio_play_sound(snd_cambio_objecto, 0, false)
var _riel = (id_object != obj_lighting && instance_exists(id_object) && id_object.object_index == obj_rails_res)
if (image_index == 0 || _riel)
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



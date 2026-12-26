// Champiñón recién puesto encima de una flor de fuego: se fusionan en vez de borrar la flor
if (pos_cal == 1 && object_index == obj_mushroom_res && (other.object_index == obj_fireflower_res || other.object_index == obj_superflower_res) && obj_levelmanager.editor == 1)
{
    with (other.id)
    {
        if (progresivo == 0)
            event_user(3)
    }
    instance_destroy()
    exit
}
// Moneda / llave recién puesta encima de una base: Coinbase / Keybase
if (pos_cal == 1 && obj_levelmanager.editor == 1 && base_destino() == other.id)
{
    base_meter(other.id)
    exit
}
// Estrella soltada encima de un Thwomp: más rápido (con rayo naranja / azul)
if (pos_cal == 1 && object_index == obj_star_res && obj_levelmanager.editor == 1 && (other.object_index == obj_thwomp_res || other.object_index == obj_thwomp_rojo_res || other.object_index == obj_thwomp_hielo_res || other.object_index == obj_thwomp_morado_res))
{
    with (other.id)
        thwomp_res_estrella()
    instance_destroy()
    exit
}
// Torbellino soltado encima de un Thwomp (de cualquier color): Thwomp de aire
if (pos_cal == 1 && object_index == obj_torbellino_res && obj_levelmanager.editor == 1 && (other.object_index == obj_thwomp_res || other.object_index == obj_thwomp_rojo_res || other.object_index == obj_thwomp_hielo_res || other.object_index == obj_thwomp_morado_res))
{
    with (other.id)
        thwomp_res_aire()
    instance_destroy()
    exit
}
// Elemento recién puesto encima de un enemigo que lo admite
if (pos_cal == 1 && obj_levelmanager.editor == 1 && elem_meter(other.id))
    exit
// Podoboo (fuego) / bloque de hielo soltado encima de un Thwomp: Thwomp rojo / Thwomp de hielo
// (fuego + hielo: Thwomp morado, que hace las dos cosas)
if (pos_cal == 1 && (object_index == obj_podoboo_res || object_index == obj_ice_res) && obj_levelmanager.editor == 1 && (other.object_index == obj_thwomp_res || other.object_index == obj_thwomp_rojo_res || other.object_index == obj_thwomp_hielo_res || other.object_index == obj_thwomp_morado_res))
{
    var _fuego = (object_index == obj_podoboo_res)
    with (other.id)
        thwomp_res_convertir(thwomp_res_destino(_fuego))
    instance_destroy()
    exit
}
if (pos_cal == 1 && other != id && object_get_parent(other.object_index) != obj_parent_sounds)
{
    with (other.id)
    {
        if (object_index == obj_ground)
        {
            event_user(2)
            instance_create(x, y, obj_tile_trigger)
        }
        else if (object_index == obj_slopes)
        {
            event_user(2)
            instance_create(x, y, obj_tile_trigger)
        }
        else if (object_index != obj_platform_res && object_index != obj_platform_blue_res && object_index != obj_vine_res && object_index != obj_semisolid_platform1 && object_index != obj_mushroom_platform_res && object_index != obj_door_res && object_index != obj_door_exit_res && object_index != obj_door_switch_res && object_index != obj_door_switch_exit_res && object_index != obj_door_lock_res && object_index != obj_door_lock_exit_res && object_index != obj_oneway_res && object_index != obj_platform_res && object_index != obj_platform_blue_res && object_index != obj_nube_res)
            instance_destroy()
    }
}

// En una rampa de suelo la decoración va inclinada (ver scr_auto_tile_slope)
var _en_rampa = (rampa_angulo(image_index) != 0)
if (collision_point(x, (y - 8), obj_ground, 0, 1) || collision_point(x, (y - 8), obj_decoracion_1, 0, 1) || collision_point(x, (y - 8), obj_decoracion_2, 0, 1) || collision_point(x, (y - 8), obj_decoracion_3, 0, 1) || collision_point(x, (y - 8), obj_decoracion_4, 0, 1) || collision_point((x - 8), (y - 8), obj_decoracion_4, 0, 1) || collision_point((x + 24), (y - 8), obj_decoracion_4, 0, 1))
{
    alarm[2] = -1
    exit
}
else if (create_bgo == round(random(100)) || create_bgo == round(random(100)) || create_bgo == round(random(100)) || create_bgo == round(random(100)) || create_bgo == round(random(100)) || create_bgo == round(random(100)) || create_bgo == round(random(100)) || create_bgo == round(random(100)) || create_bgo == round(random(100)))
{
    snd3dw_stop(snd_decoracion)
    snd3dw_play(snd_decoracion, 0, false)
    // La decoración ancha no puede quedar encima del suelo de rampas de al lado
    if ((!_en_rampa) && (!rampa_marcada(x - 16, y)) && (!rampa_marcada(x + 16, y)) && collision_point((x - 8), (y + 8), obj_ground, 0, 1) && collision_point((x + 24), (y + 8), obj_ground, 0, 1) && (!collision_point((x - 8), (y - 8), obj_decoracion_1, 0, 1)) && (!collision_point((x + 24), (y - 8), obj_decoracion_1, 0, 1)) && (!collision_point((x - 8), (y - 8), obj_decoracion_2, 0, 1)) && (!collision_point((x + 24), (y - 8), obj_decoracion_2, 0, 1)) && (!collision_point((x - 8), (y - 8), obj_decoracion_3, 0, 1)) && (!collision_point((x + 24), (y - 8), obj_decoracion_3, 0, 1)))
    {
        create_bgo2 = choose(0, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1, 0, 1, 1)
        if (create_bgo2 == 0)
            instance_create((x + 16), (y - 16), obj_decoracion_4)
        else
            instance_create(x, (y - 16), choose(obj_decoracion_1, obj_decoracion_2, obj_decoracion_3, obj_decoracion_1, obj_decoracion_2, obj_decoracion_1, obj_decoracion_3, obj_decoracion_3))
    }
    else
        instance_create(x, (y - 16), choose(obj_decoracion_1, obj_decoracion_2, obj_decoracion_3, obj_decoracion_2, obj_decoracion_1, obj_decoracion_3))
}
rampa_dec_ajustar(image_index)

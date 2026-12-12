global.apariencia = irandom_range(0, 3)
global.estilo_3dw = 0
global.bg_level = entorno[irandom_range(0, 11)]
global.modo_noche = irandom_range(0, 1)
if (global.apariencia == 3)
{
    with (mj_cual(true)) repeat (mj_cargar())
    {
        mj_pasar_a(instance_create(x, y, obj_marioU))
        instance_destroy()
    }
}
pos_y = (room_height - 16)
pos_y_limit = pos_y
global.timer = 300
event_user(2)
event_user(3)


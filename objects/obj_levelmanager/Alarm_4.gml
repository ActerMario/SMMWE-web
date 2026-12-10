if instance_exists(obj_mario)
{
    global.timer = 0
    alarm[10] = 1
    instance_create(camera_get_view_x(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), obj_timeup)
    // Primero se quitan los Marios y luego la muerte: con varios jugadores, si queda alguno vivo la
    // muerte no reinicia el nivel (y luego desaparecían todos: la partida se quedaba colgada)
    var _dx = obj_mario.x, _dy = obj_mario.y
    with (obj_mario)
        instance_destroy()
    with (instance_create(_dx, _dy, obj_deadmario))
        timeup = 1
    exit
}
else
    alarm[4] = 1


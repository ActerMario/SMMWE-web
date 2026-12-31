/// @description Stop fading to black

// Tubería a la otra zona del nivel: ya está en negro, y así se queda hasta que se llega (scr_zonas)
if (global.zona_negro == 1)
{
    global.zona_negro = 2
    zona_negro_t = 600
    instance_activate_all()
    if sprite_exists(back)
        sprite_delete(back)
    var _tz = global.zona_tubo
    if (instance_exists(_tz))
    {
        with (_tz) zona_viajar()
    }
    else zona_abrir()
    exit
}

//Set mode to fade from black
mode = 0

//Begin fading from black
if (!instance_exists(obj_mariostart))
{
    done = 0
    instance_activate_all()
}

red_reparte()

//Delete the screenshot
if sprite_exists(back)
    sprite_delete(back)


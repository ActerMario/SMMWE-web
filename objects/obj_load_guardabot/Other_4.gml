global.instance_deactivate = 0
if (room == rm_title)
{
    global.levelguardabot = global.last_level
    // Sin ningún nivel tuyo que enseñar: uno de los diez niveles del título de la 3.6.0 (o, a veces, un paisaje al azar)
    if (global.levelguardabot == "" || !file_exists(global.directorio + global.levelguardabot))
    {
        var _n = irandom_range(1, 12)
        if (_n <= 10 && titulo_nivel(_n))
        {
            global.levelguardabot = ONLINE_TMP_LEVEL
            event_user(1)
            global.last_level = ""   // no es el último que has jugado
            exit
        }
    }
}
if (global.nm_play == 0)
    event_user(1)
else
    event_user(4)


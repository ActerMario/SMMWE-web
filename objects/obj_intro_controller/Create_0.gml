image_speed = 0
we_ver = 1      // la intro de los viernes la esconde hasta el final
we_esc = 1
ready = 0
intro5_t = 0
intro5_voz = 0
omitir = 0
alarm[0] = 8   // (antes medio segundo: el Enter de ese rato se perdía)
date = 0
alpha = 0
day = "DOMINGO"
if (current_day == 24 && current_month == 12)
    day = scr_language(9)
else if (current_day == 1 && current_month == 1)
    day = scr_language(10)
else
{
    switch current_weekday
    {
        case 0:
            day = scr_language(8)
            break
        case 1:
            day = scr_language(2)
            break
        case 2:
            day = scr_language(3)
            break
        case 3:
            day = scr_language(4)
            break
        case 4:
            day = scr_language(5)
            break
        case 5:
            day = scr_language(6)
            break
        case 6:
            day = scr_language(7)
            break
    }

}

// En la web las texturas se cargan al usarse por primera vez: precargamos el fondo de la pantalla
// de inicio para que al saltar la intro con Enter no se vea un segundo todo amarillo
sprite_prefetch(bg_lg)
sprite_prefetch(spr_letters)

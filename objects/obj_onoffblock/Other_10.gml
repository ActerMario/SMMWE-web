switch global.apariencia
{
    case 0:
        audio_play_sound(snd_SMB_switch, 0, false)
        break
    case 1:
        audio_play_sound(snd_SMB3_switch, 0, false)
        break
    case 2:
        audio_play_sound(snd_warning, 0, false)
        break
    case 3:
        audio_play_sound(snd_NSMBU_switch, 0, false)
        break
}

if (enable == 0)
{
    // Cambia su interruptor; el sprite lo pone cada bloque en su Step
    if (verde == 1)
        global.onoffblock2 = (global.onoffblock2 == 0) ? 1 : 0
    else
        global.onoffblock = (global.onoffblock == 0) ? 1 : 0
    with (obj_onoffblock)
    {
        sprite_index = onoff_sprite(verde, verde ? global.onoffblock2 : global.onoffblock)
        enable = 1
        alarm[4] = 5
    }
}

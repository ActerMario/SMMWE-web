if (verde >= 2)   // bloque P (scr_artilugios)
{
    if (enable != 0) exit
    enable = (verde == 2) ? 2 : 1
    alarm[4] = (verde == 2) ? -1 : 12
    bloque_p_golpe()
    exit
}
switch global.apariencia
{
    case 0:
        snd3dw_play(snd_SMB_switch, 0, false)
        break
    case 1:
        snd3dw_play(snd_SMB3_switch, 0, false)
        break
    case 2:
        snd3dw_play(snd_warning, 0, false)
        break
    case 3:
        snd3dw_play(snd_NSMBU_switch, 0, false)
        break
}

if (enable == 0)
{
    // Cambia su interruptor; el sprite lo pone cada bloque en su Step
    if (verde == 1)
        global.onoffblock2 = (global.onoffblock2 == 0) ? 1 : 0
    else
        global.onoffblock = (global.onoffblock == 0) ? 1 : 0
    with (obj_onoffblock) if (verde < 2)
    {
        sprite_index = onoff_sprite(verde, verde ? global.onoffblock2 : global.onoffblock)
        enable = 1
        alarm[4] = 5
    }
}

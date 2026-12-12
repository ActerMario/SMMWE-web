switch global.apariencia
{
    case 0:
        snd3dw_stop(snd_SMB3_estalactita_break)
        snd3dw_play(snd_SMB3_estalactita_break, 0, false)
        break
    case 1:
        snd3dw_stop(snd_SMB3_estalactita_break)
        snd3dw_play(snd_SMB3_estalactita_break, 0, false)
        break
    case 2:
        snd3dw_stop(snd_estalactita_break)
        snd3dw_play(snd_estalactita_break, 0, false)
        break
    case 3:
        snd3dw_stop(snd_NSMBU_estalactita_break)
        snd3dw_play(snd_NSMBU_estalactita_break, 0, false)
        break
}




switch global.apariencia
{
    case 0:
        snd3dw_stop(snd_SMB3_estalactita_fall)
        snd3dw_play(snd_SMB3_estalactita_fall, 0, false)
        break
    case 1:
        snd3dw_stop(snd_SMB3_estalactita_fall)
        snd3dw_play(snd_SMB3_estalactita_fall, 0, false)
        break
    case 2:
        snd3dw_stop(snd_estalactita_fall)
        snd3dw_play(snd_estalactita_fall, 0, false)
        break
    case 3:
        snd3dw_stop(snd_NSMBU_estalactita_fall)
        snd3dw_play(snd_NSMBU_estalactita_fall, 0, false)
        break
}

gravity = 0.15
rot = 0
rotacion = 0


switch global.apariencia
{
    case 2:
        snd3dw_stop(snd_coin10)
        snd3dw_play(snd_coin10, 0, false)
        break
    case 3:
        snd3dw_stop(snd_NSMBU_coin10)
        snd3dw_play(snd_NSMBU_coin10, 0, false)
        break
    default:
        snd3dw_stop(snd_SMB3_coin10)
        snd3dw_play(snd_SMB3_coin10, 0, false)
}


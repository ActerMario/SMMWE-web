switch global.apariencia
{
    case 0:
        snd3dw_stop(snd_SMB_clawin)
        snd3dw_play(snd_SMB_clawin, 0, false)
        break
    case 1:
        snd3dw_stop(snd_SMB3_clawin)
        snd3dw_play(snd_SMB3_clawin, 0, false)
        break
    case 2:
        snd3dw_stop(snd_clawin)
        snd3dw_play(snd_clawin, 0, false)
        break
    case 3:
        snd3dw_stop(snd_NSMBU_clawin)
        snd3dw_play(snd_NSMBU_clawin, 0, false)
        break
}


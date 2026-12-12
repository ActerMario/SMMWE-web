switch global.apariencia
{
    case 0:
        snd3dw_stop(snd_SMB_clawout)
        snd3dw_play(snd_SMB_clawout, 0, false)
        break
    case 1:
        snd3dw_stop(snd_SMB3_clawout)
        snd3dw_play(snd_SMB3_clawout, 0, false)
        break
    case 2:
        snd3dw_stop(snd_clawout)
        snd3dw_play(snd_clawout, 0, false)
        break
    case 3:
        snd3dw_stop(snd_NSMBU_clawout)
        snd3dw_play(snd_NSMBU_clawout, 0, false)
        break
}




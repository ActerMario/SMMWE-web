switch global.apariencia
{
    case 0:
        snd3dw_stop(snd_SMB3_thwomp_original)
        snd3dw_play(snd_SMB3_thwomp_original, 0, false)
        break
    case 1:
        snd3dw_stop(snd_SMB3_thwomp_original)
        snd3dw_play(snd_SMB3_thwomp_original, 0, false)
        break
    case 2:
        snd3dw_stop(snd_tread_boss)
        snd3dw_play(snd_tread_boss, 0, false)
        break
    case 3:
        snd3dw_stop(snd_NSMBU_bowser_impact)
        snd3dw_play(snd_NSMBU_bowser_impact, 0, false)
        break
}



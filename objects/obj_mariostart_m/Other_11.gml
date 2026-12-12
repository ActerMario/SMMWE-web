switch global.apariencia
{
    case 0:
        snd3dw_play(snd_SMB_smalljump, 0, false)
        break
    case 1:
        snd3dw_play(snd_SMB3_jump, 0, false)
        break
    case 2:
        snd3dw_play(snd_jump, 0, false)
        break
    case 3:
        snd3dw_play(snd_NSMBU_jump, 0, false)
        break
}




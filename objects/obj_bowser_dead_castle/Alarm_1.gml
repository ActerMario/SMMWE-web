gravity = 0.2
switch global.apariencia
{
    case 0:
        snd3dw_stop(snd_SMB_bowser_dead)
        snd3dw_play(snd_SMB_bowser_dead, 0, false)
        break
    case 1:
        snd3dw_stop(snd_SMB3_bowser_dead)
        snd3dw_play(snd_SMB3_bowser_dead, 0, false)
        break
    case 2:
        snd3dw_stop(snd_bowser_dead)
        snd3dw_play(snd_bowser_dead, 0, false)
        break
    case 3:
        snd3dw_stop(snd_NSMBU_bowser_castle2)
        snd3dw_play(snd_NSMBU_bowser_castle2, 0, false)
        snd3dw_stop(snd_NSMBU_bowser_dead)
        snd3dw_play(snd_NSMBU_bowser_dead, 0, false)
        break
}



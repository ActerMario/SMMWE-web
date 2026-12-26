t++
nubes = (nubes + 0.5) mod 1024
if (px_m < 384) px_m += 1
camera_set_view_pos(view_get_camera(0), clamp(px_m - 192, 0, 320), 0)
// La princesa cierra los ojos un momento de vez en cuando
sig--
if (sig <= 0)
{
    beso = 1 - beso
    sig = beso ? 10 : 120 + irandom(120)
}
if (fase == 0 && t >= 960)
{
    fase = 1
    snd3dw_stop(snd_music_ending)
    snd3dw_play(snd_credits, 99, false)
}
if (fase == 3)
{
    secreto += 1 / 60
    if (secreto > 2 && (!snd3dw_playing(snd_badending) || mouse_check_button_pressed(mb_left))) { fase = 2; snd3dw_stop(snd_badending); room_goto(rm_aniversario) }
}
if (fase == 1)
{
    negro = min(1, negro + 1 / 60)
    if (negro >= 1) sube += 0.3
    // Al terminar (o si se pulsa cuando ya se han leído) se vuelve a la portada
    if (sube > 216 + alto + 10 || (sube > 60 && mouse_check_button_pressed(mb_left)))
    {
        if (fase == 1)
        {
            fase = 2
            if (sube > 216 + alto + 10 && date_get_hour(date_current_datetime()) == 3)
            {
                fase = 3
                snd3dw_stop(snd_credits)
                snd3dw_play(snd_badending, 0, false)
            }
            else room_goto(rm_aniversario)
        }
    }
}

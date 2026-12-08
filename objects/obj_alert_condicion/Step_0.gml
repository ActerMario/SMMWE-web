// Igual que la 3.5.1: aparece con fundido, se queda y se desvanece
if (ready == 4)
{
    alpha += 0.1
    if (alpha >= 1)
    {
        alpha = 1
        ready = 1
    }
}
if (ready == 2)
{
    alpha -= 0.1
    if (alpha <= 0)
    {
        alpha = 0
        ready = 3
    }
}
if (ready == 3 && alpha == 0)
    instance_destroy()
if (keyboard_check_pressed(vk_anykey) && nochance == 0 && lose == 0)
{
    nochance = 1
    alarm[0] = 40
}

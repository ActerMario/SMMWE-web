t += 1 / 14
if (!instance_exists(destino) || t >= 1)
{
    instance_destroy()
    exit
}
// En arco: sube un poco y entra por el centro de la base, haciéndose pequeña
var _tx = destino.fx + 16 - sprite_width / 2 + sprite_xoffset
var _ty = destino.fy + 16 - sprite_height / 2 + sprite_yoffset
x = lerp(x0, _tx, t)
y = lerp(y0, _ty, t) - sin(t * pi) * 24
image_xscale = 1 - t * 0.5
image_yscale = image_xscale

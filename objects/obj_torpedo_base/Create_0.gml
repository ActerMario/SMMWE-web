var dark;
if (global.bg_level == "castle" || global.bg_level == "ghost" || global.bg_level == "underground" || global.modo_noche == 1)
    dark = 1
else
    dark = 0
switch global.apariencia
{
    case 0:
        image_index = (dark == 1) ? 4 : 0
        break
    case 1:
        image_index = (dark == 1) ? 5 : 1
        break
    case 2:
        image_index = 2
        break
    case 3:
        image_index = 3
        break
}
image_speed = 0
direct_t = 1

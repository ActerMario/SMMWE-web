event_inherited()
image_speed = 0
if (!variable_global_exists("serp_rapida")) global.serp_rapida = 0
elem = 5 + 100 * global.serp_rapida   // largo, y +100 la rápida
ruta = "R"
poder_girar = 0
anim = 0
exception = 1   // que siga despierta aunque solo se vea su camino
sprite_index = spr_square
mask_index = spr_square

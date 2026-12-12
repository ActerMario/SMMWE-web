if (global.apariencia == 3)
{
    snd3dw_stop(snd_NSMBU_magic_destroy)
    snd3dw_play(snd_NSMBU_magic_destroy, 0, false)
}
with (instance_create((x - 8), (y - 8), obj_smoke))
    sprite_index = spr_boltspark_magic
with (instance_create((x - 8), (y + 8), obj_smoke))
    sprite_index = spr_boltspark_magic
with (instance_create(x, y, obj_smoke))
    sprite_index = spr_boltspark_magic
with (instance_create((x + 8), (y - 8), obj_smoke))
    sprite_index = spr_boltspark_magic
with (instance_create((x + 8), (y + 8), obj_smoke))
    sprite_index = spr_boltspark_magic
instance_destroy()


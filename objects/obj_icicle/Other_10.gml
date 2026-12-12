switch global.apariencia
{
    case 0:
        snd3dw_stop(snd_SMB3_estalactita_break)
        snd3dw_play(snd_SMB3_estalactita_break, 0, false)
        break
    case 1:
        snd3dw_stop(snd_SMB3_estalactita_break)
        snd3dw_play(snd_SMB3_estalactita_break, 0, false)
        break
    case 2:
        snd3dw_stop(snd_estalactita_break)
        snd3dw_play(snd_estalactita_break, 0, false)
        break
    case 3:
        snd3dw_stop(snd_NSMBU_estalactita_break)
        snd3dw_play(snd_NSMBU_estalactita_break, 0, false)
        break
}

with (instance_create((x - 4), (y + 4), obj_shard))
{
    motion_set(30, 5)
    sprite_index = spr_icicle_break
    image_index = global.apariencia
    dir = 1
    direct = -1
}
with (instance_create((x - 4), (y + 12), obj_shard))
{
    motion_set(45, 5)
    sprite_index = spr_icicle_break
    image_index = global.apariencia
    dir = 1
    direct = -1
}
with (instance_create((x + 4), (y + 12), obj_shard))
{
    motion_set(135, 5)
    sprite_index = spr_icicle_break
    image_index = global.apariencia
    dir = 0
}
with (instance_create((x + 4), (y + 4), obj_shard))
{
    motion_set(150, 5)
    sprite_index = spr_icicle_break
    image_index = global.apariencia
    dir = 0
}
y = (room_height + 64)


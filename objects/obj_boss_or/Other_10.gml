my_object = instance_create(x, y, obj_efecto_musica)
my_object.sprite_index = spr_bowser
// Sobre quien lo toca, como el de Bowsy
my_object.sobre = true
my_object.sx = x + 8
my_object.sy = y + 8
global.boss_music = 1
global.bowser_obj = id
global.ef_repeat = 1



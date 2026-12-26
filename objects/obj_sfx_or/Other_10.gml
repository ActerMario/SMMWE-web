if (sfx_es_musica(tipo) && global.smm2_mus == tipo) exit
my_object = instance_create(x, y, obj_sfx)
with (my_object) { tipo = other.tipo; sfx_empezar() }
can_active = 1

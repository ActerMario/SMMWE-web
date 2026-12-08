// Fuera del nivel se acaba el multijugador
if (room != rm_guardabot_play)
{
	if (split) mj_split_quitar()
	mj_terminar()
	instance_destroy()
	exit
}
// Nivel (re)empezado: hay que volver a repartir los Marios
if (split) mj_split_quitar()
pend_inicio = true
resp_t = array_create(4, 0)
muertes = []
global.mj_dueno = noone
global.mj_ctx = noone
global.jugador = global.mj_jug[0].pj
global.powerup = 0
global.yoshi = 0

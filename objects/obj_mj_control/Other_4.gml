// Fuera del nivel se acaba el multijugador
if (room != rm_guardabot_play)
{
	if (global.mp_red) mp_fin_nivel()
	if (split) mj_split_quitar()
	mj_terminar()
	instance_destroy()
	exit
}
// Nivel (re)empezado: hay que volver a repartir los Marios
if (split) mj_split_quitar()
pend_inicio = true
global.mp_cuenta = -1
resp_t = array_create(4, 0)
muerto_en = array_create(4, undefined)
burb = array_create(4, undefined)
burb_pop = []
reponer = []
reponer_vistos = {}
reponer_tope = 0
reponer_cuenta = 0
sin_nadie = 0
muertes = []
global.mj_dueno = noone
global.mj_ctx = noone
global.jugador = global.mj_jug[0].pj
global.powerup = 0
global.yoshi = 0

// En red: el nivel ya está cargado, se espera a que lo esté en todos los navegadores
mp_nivel_listo()

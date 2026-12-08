// Controla una partida de multijugador local (ver scr_multijugador)
persistent = true
resp_t = array_create(4, 0)     // cuándo reaparece cada jugador muerto (0 = no está esperando)
pend_inicio = true              // falta repartir los Marios al empezar el nivel
start_pulsado = false
// Pantalla dividida: cuando los jugadores se separan mucho, cada uno tiene su vista
split = false
split_cams = []      // cámaras de las vistas 1..3 (la 0 es la del juego)
split_borde = [0, 0]
muertes = []          // animaciones de muerte de los jugadores que reaparecen

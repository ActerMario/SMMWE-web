// Controla una partida de multijugador local (ver scr_multijugador)
persistent = true
resp_t = array_create(4, 0)     // cuándo reaparece cada jugador muerto (0 = no está esperando)
pend_inicio = true              // falta repartir los Marios al empezar el nivel
start_pulsado = false

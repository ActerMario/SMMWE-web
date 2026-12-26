follow_y = 0
candie = 1
espera_tubo = false   // al llegar de la otra zona: no avanza hasta que el jugador sale de la tubería
velocidad = 0.6
alarm[0] = 6
if (zona_es_vertical()) instance_destroy()   // el autoavance va hacia la derecha

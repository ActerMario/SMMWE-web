// Controla una partida de multijugador local (ver scr_multijugador)
persistent = true
chat_txt = undefined            // lo que se escribe en el chat (PC y Android; en la web es un cuadro de la página)
resp_t = array_create(4, 0)     // cuándo reaparece cada jugador muerto (0 = no está esperando)
muerto_en = array_create(4, undefined)  // dónde murió cada jugador que espera para reaparecer
burb = array_create(4, undefined)       // burbuja en la que vuelve cada jugador (ver scr_mj_contacto)
burb_pop = []                            // las que acaban de explotar
reponer = []
reponer_vistos = {}
reponer_tope = 0
reponer_cuenta = 0                    // cosas del nivel que se gastaron y vuelven a salir al rato
pend_inicio = true              // falta repartir los Marios al empezar el nivel
start_pulsado = false
pausa_hover = 0; pausa_pulsado = 0; pausa_bits = 0; pausa_anim = 0; pausa_voto = 0; pausa_rep = 0; pausa_aj = 0; pausa_req = -1
// Pantalla dividida: cuando los jugadores se separan mucho, cada uno tiene su vista
split = false
split_cams = []      // cámaras de las vistas 1..3 (la 0 es la del juego)
split_borde = [0, 0]
muertes = []          // animaciones de muerte de los jugadores que reaparecen
// En red: al dibujar, la cámara se desplaza hasta tu personaje y luego vuelve (la lógica no lo nota)
vista_off_x = -1
vista_off_y = 0
vista_cambiada = false
vista_x = 0
vista_y = 0
vista_obj = noone
vista_dib_x = 0       // dónde está la cámara que se ve (para los indicadores de la interfaz)
vista_dib_y = 0
sin_nadie = 0        // fotogramas sin ningún Mario vivo
inicio_x = 0         // dónde empieza el nivel (en red se reaparece ahí)
inicio_y = 0

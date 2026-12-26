// Carrito del editor, como en SMM2: al pulsarlo sale una barra para ir al principio (S), al final (G) o a
// cualquier punto del nivel y, si hay alguna tubería verde, pasar a la otra zona (scr_zonas)
if (!variable_global_exists("carro_abierto")) global.carro_abierto = false   // (sigue abierta al cambiar de zona)
anim = 0
effect_hover = 0
image_speed = 0
baja = 0       // se esconde hacia abajo al arrastrar algo por encima
arrastra = false
g_pulsa = 0    // la G: 1 = pulsada, 2 = arrastrando la meta con ella
g_x = 0
g_alto = 432   // zona vertical: el alto que va a tener al soltar la G
mueve = 0     // animación de la barra: 1 = se abre, 2 = se cierra
mueve_t = 0
clic_fuera = false   // sigue pulsado el clic que cerró la barra
agarre = 0
ir = false     // la cámara va hacia ir_x, ir_y
ir_x = 0
ir_y = 0
ver = (global.zona == 1)   // el cambio de zona solo se enciende si hay alguna tubería (o en la zona 2, para volver)
revisa = 0   // pasos que faltan para volver a mirar si hay tuberías
pasos = 0
pide = 0     // 1 = poniendo la tubería a la otra zona, 2 = puesta, a punto de ir, 3 = eligiendo la orientación, 4 = poniendo la pareja al llegar (scr_zonas)
pide_t = 0
cartel = ""    // letrero de ayuda abajo (botón rojo de las tuberías) y los pasos que le quedan
cartel_t = 0
pide_nueva = false   // la zona 2 no existe todavía
pide_tubo = noone
pide_antes = obj_resource_empty   // lo que estaba elegido
pide_carta = noone
zona_t = 0   // pasos que queda la tapa negra (al llegar a esta zona jugando)

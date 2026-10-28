/// @description Botones "Publicar" (modo 0) y "Exportar" (modo 1) de la ficha de nivel del Guardabot
online_load_session()
modo = 0                // lo cambia obj_gb_level al crear el botón de Exportar
sprite_index = spr_bt_play  // para que las esquinas del efecto al pasar el cursor usen su tamaño
hover = false
anim = 0
req = -1
es = (global.idioma == 0)
c_button = make_colour_rgb(29, 42, 67)
// Como Editar/Jugar (alarm[0] = 15): no responde nada más aparecer, para que el clic que abre la
// ficha del nivel no pulse también Publicar o Exportar
espera = 15

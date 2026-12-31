/// @description Creates a background by copying an area from a surface.
/// @param index The index of the surface to create from.
/// @param x The x position to copy from.
/// @param y The y position to copy from.
/// @param w The width of the area to be copied (from the x position).
/// @param h The height of the area to be copied (from the y position).
/// @param removeback Indicates whether to make all pixels with the same colour (left-bottom pixel) transparent.
/// @param smooth Indicates whether to smooth the edges.
/// @returns {number} resource name for the new background
function background_create_from_surface(argument0, argument1, argument2, argument3, argument4, argument5, argument6) {

	// Foto de la pantalla entera: a su tamaño exacto (el de la ventana, ver scr_suave), para que al dibujarla con
	// foto_dibujar quede idéntica. Pasándola a 2x y volviéndola a estirar se deformaban las letras
	if (argument0 == application_surface && argument1 == 0 && argument2 == 0 && argument3 == global.gw * 2 && argument4 == global.gh * 2)
		return sprite_create_from_surface(argument0, 0, 0, surface_get_width(application_surface), surface_get_height(application_surface), argument5, argument6, 0, 0)
	// Las demás copias siguen siendo a 2x
	if (argument0 == application_surface && surface_get_width(application_surface) != global.gw * 2)
	{
		var _s = surface_create(global.gw * 2, global.gh * 2)
		surface_set_target(_s)
		gpu_set_blendenable(false)
		draw_surface_stretched(application_surface, 0, 0, global.gw * 2, global.gh * 2)
		gpu_set_blendenable(true)
		surface_reset_target()
		var _r = sprite_create_from_surface(_s, argument1, argument2, argument3, argument4, argument5, argument6, 0, 0)
		surface_free(_s)
		return _r
	}
	return sprite_create_from_surface(argument0, argument1, argument2, argument3, argument4, argument5, argument6, 0, 0);


}

// Dibuja una foto de la pantalla entera justo encima de ella, píxel a píxel
function foto_dibujar(_foto, _reves = false) {
	// (draw_sprite_stretched le quita los decimales a la posición en la web, y todo saltaba medio píxel a la derecha)
	if (_reves) { draw_sprite_ext(_foto, 0, vista_x(), vista_y() + vista_h(), vista_w() / sprite_get_width(_foto), -vista_h() / sprite_get_height(_foto), 0, c_white, 1); exit }
	draw_sprite_ext(_foto, 0, vista_x(), vista_y(), vista_w() / sprite_get_width(_foto), vista_h() / sprite_get_height(_foto), 0, c_white, 1)
}

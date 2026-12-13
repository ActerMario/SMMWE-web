/// @function draw_sprite_custom_origin(sprite,subimg,x,y,axis_x,axis_y,xscale,yscale,rot,col,alpha);
/// @param sprite
/// @param subimg
/// @param x
/// @param y
/// @param rot_x
/// @param rot_y
/// @param xscale
/// @param yscale
/// @param rot
/// @param col
/// @param alpha
function draw_sprite_custom_origin() {
	var _ax = argument[2], _ay = argument[3]
	// 3D World con relieve: los bloques van adelantados como el frente del suelo (ver relieve_3dw_bloque)
	if (variable_instance_exists(id, "rel_b") && rel_b && relieve_3dw_on())
	{
		if (argument[8] == 0 && argument[6] == 1 && argument[7] == 1)
		{
			relieve_3dw_pinta(argument[0], argument[1], _ax, _ay, -0.5, argument[9], argument[10])
			exit
		}
		var _w = sprite_get_width(argument[0]), _h = sprite_get_height(argument[0])
		_ay = round(_ay - relieve_3dw_dy(y - sprite_get_yoffset(argument[0]) + _h / 2) / 2)
	}
	//If not necessary to build the matrix, draw normally
	if (argument[8] == 0 && argument[6] == 1 && argument[7] == 1)
	
		draw_sprite_ext(argument[0], argument[1], _ax, _ay, argument[6], argument[7], argument[8], argument[9], argument[10]);
	
	//Otherwise, draw from the given axis
	else {
	
		//Build & set the matrix
		matrix_set(matrix_world, matrix_build(_ax-sprite_get_xoffset(sprite_index)+argument[4], _ay-sprite_get_yoffset(sprite_index)+argument[5], 0, 0, 0, argument[8]*argument[6], argument[6], argument[7], 1));
			
		//Draw sprite
		draw_sprite_ext(argument[0], argument[1], sprite_get_xoffset(sprite_index)-argument[4], sprite_get_yoffset(sprite_index)-argument[5], 1, 1, 0, argument[9], argument[10]);

		//Set back to normal
		matrix_set(matrix_world, matrix_build_identity());
	}
}
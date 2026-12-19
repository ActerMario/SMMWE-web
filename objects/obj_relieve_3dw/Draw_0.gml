// Estilo 3D World: relieve del suelo (ver relieve_3dw_pieza). Detrás de cada pieza se dibuja
// varias veces, más oscura, hacia el punto de fuga: así se ve el grosor del bloque.
// Solo jugando: en el editor, al darle a jugar el relieve sale poco a poco, y al darle a editar
// se va igual (con las piezas del editor, que es lo que queda)
if (!variable_global_exists("rel_a") || global.rel_a <= 0) exit
var _c = view_get_camera(0)
var _x1 = camera_get_view_x(_c) - 32, _y1 = camera_get_view_y(_c) - 32
var _x2 = _x1 + camera_get_view_width(_c) + 64, _y2 = _y1 + camera_get_view_height(_c) + 64
if (!global.rel_juego)
{
	var _pq = ds_priority_create()   // (de abajo arriba, como jugando)
	with (obj_ground) if (x >= _x1 && x <= _x2 && y >= _y1 && y <= _y2) ds_priority_add(_pq, id, y)
	while (!ds_priority_empty(_pq))
		with (ds_priority_delete_max(_pq)) relieve_3dw_pieza(_x1, _y1, _x2, _y2, -0.5)
	ds_priority_destroy(_pq)
	with (obj_ground2) relieve_3dw_suelo2(_x1, _x2, -0.5)
}
else
{
	// Decoraciones encima del suelo (menos la valla / el arco): en la parte de atrás del relieve,
	// por detrás de él y de Mario
	with (obj_modelbgo) if (!relieve_3dw_es_suelo() && !variable_instance_exists(id, "dec_frente") && visible && bbox_right > _x1 && bbox_left < _x2 && bbox_bottom > _y1 && bbox_top < _y2)
	{
		if (image_xscale == 1 && image_yscale == 1 && image_angle == 0)
			relieve_3dw_pinta(sprite_index, image_index, x, y, 0.5, image_blend, image_alpha)
		else
			draw_self()
	}
	with (obj_lava_water) if (variable_instance_exists(id, "num_tile_ancho")) relieve_3dw_lava(_x1, _x2)
	// De abajo arriba: el relieve de una pieza sube hacia el fondo, y el de las de arriba tiene que
	// tapar el de las de debajo (si no, los bordes de los lados de abajo salían como rayas en el suelo)
	var _pq = ds_priority_create()
	with (obj_modelsolid) if (x >= _x1 && x <= _x2 && y >= _y1 && y <= _y2) ds_priority_add(_pq, id, y)
	with (obj_modelbgo) if (x >= _x1 && x <= _x2 && y >= _y1 && y <= _y2) ds_priority_add(_pq, id, y)
	while (!ds_priority_empty(_pq))
		with (ds_priority_delete_max(_pq)) relieve_3dw_pieza(_x1, _y1, _x2, _y2, -0.5)
	ds_priority_destroy(_pq)
	with (obj_ground2) relieve_3dw_suelo2(_x1, _x2, -0.5)
	with (obj_blockparent) if (relieve_3dw_es_bloque(object_index)) relieve_3dw_bloque(_x1, _y1, _x2, _y2)
	with (obj_pblock) relieve_3dw_bloque(_x1, _y1, _x2, _y2)
	with (obj_anti_pblock) relieve_3dw_bloque(_x1, _y1, _x2, _y2)
	with (obj_block_ice) relieve_3dw_bloque(_x1, _y1, _x2, _y2)
	with (obj_block_rock) relieve_3dw_bloque(_x1, _y1, _x2, _y2)
}

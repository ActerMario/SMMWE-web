/// @description Creates an instance of a given object at a given position.
/// @param x The x position the object will be created at.
/// @param y The y position the object will be created at.
/// @param obj The object to create an instance of.
function instance_create(argument0, argument1, argument2) {
	var myDepth = object_get_depth( argument2 );
	if (global.cond_activa) cond_nace(id, argument2)   // condiciones especiales (scr_condiciones)
	if (global.pega_modo == 0) return instance_create_depth( argument0, argument1, myDepth, argument2 );
	var _nueva = instance_create_depth( argument0, argument1, myDepth, argument2 );
	pegado_nace(id, _nueva)   // sonidos pegados (scr_pegados)
	return _nueva;


}

// Sombras (como en SMM): todo lo del nivel proyecta una sombra negra al 40 %, 3 píxeles abajo a la
// derecha, en todos los estilos, jugando y en el editor. Este objeto va por detrás del terreno y los
// objetos (depth 320), así la sombra solo cae sobre el fondo. No hacen sombra las decoraciones (obj_decoracion_parent), el
// fondo ni la interfaz (en el editor, solo los recursos del nivel), ni lo invisible o lo que está fuera de la cámara.
var _cam = view_get_camera(0)
var _vx = camera_get_view_x(_cam) - 32
var _vy = camera_get_view_y(_cam) - 32
var _vw = camera_get_view_width(_cam) + 64
var _vh = camera_get_view_height(_cam) + 64
var _ed = (instance_exists(obj_levelmanager) && obj_levelmanager.editor == 1)
with (all)
{
    // En el editor solo lo del nivel (recursos, el suelo del borde y Mario); jugando, todo menos los
    // gestores (tienen un sprite de marcador que no se dibuja)
    var _vale = _ed ? (object_is_ancestor(object_index, obj_parent_resource) || object_index == obj_ground2 || object_index == obj_mario_editor) : (object_index != obj_levelmanager && object_index != obj_editormanager)
    if (object_is_ancestor(object_index, obj_decoracion_parent))
        _vale = false
    // Llaves detrás de Mario: se dibujan en las posiciones guardadas (como en su Draw), no en x/y
    if (_vale && object_index == obj_key_fallow)
    {
        _vale = false
        if (global.keys > 0 && global.keys < 6)
        {
            for (var _k = 1; _k < followers; _k++)
                draw_sprite_ext(sprite_index, image_index, oldx[(_k * closeness)] + 3, oldy[(_k * closeness)] + 3, 1, 1, 0, c_black, 0.4)
        }
    }
    // Mario del editor: se dibuja con su propio sprite y posición (como en su Draw)
    if (_vale && object_index == obj_mario_editor && visible)
    {
        _vale = false
        var _mx = x_draw + 8 + round(hspeed), _my = y_draw - 15 + round(vspeed)
        if (global.apariencia == 3 && drag == 0)
        {
            _mx = x_draw + ((direct == 1) ? 0 : 16) + round(hspeed)
            _my = y_draw + 1 + round(vspeed)
        }
        if (sprite_exists(sprite))
            draw_sprite_ext(sprite, index, _mx + 3, _my + 3, direct, 1, 0, c_black, 0.4 * image_alpha)
    }
    if (_vale && visible && depth > -12 && depth < 299 && sprite_index >= 0 && image_alpha > 0 && bbox_right > _vx && bbox_left < (_vx + _vw) && bbox_bottom > _vy && bbox_top < (_vy + _vh))
    {
        var _sx = image_xscale, _sy = image_yscale, _px = x, _py = y
        // Recursos del editor: se dibujan en x_draw/y_draw con s_scalex/s_scaley
        if (_ed && variable_instance_exists(id, "x_draw"))
        {
            _px = x_draw
            _py = y_draw
            if (variable_instance_exists(id, "s_scalex")) _sx = s_scalex
            if (variable_instance_exists(id, "s_scaley")) _sy = s_scaley
        }
        else if (variable_instance_exists(id, "direct") && (direct == 1 || direct == -1) && object_index != obj_thwomp && object_index != obj_marioU)
            _sx = abs(_sx) * direct
        draw_sprite_ext(sprite_index, image_index, round(_px) + 3, round(_py) + 3, _sx, _sy, image_angle, c_black, 0.4 * image_alpha)
    }
}

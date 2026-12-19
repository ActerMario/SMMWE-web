// Sombras (como en SMM): todo lo del nivel proyecta una sombra negra al 40 %, 3 píxeles abajo a la
// derecha, en todos los estilos, jugando y en el editor. Este objeto va por detrás del terreno y los
// objetos (depth 320), así la sombra solo cae sobre el fondo. No hacen sombra las decoraciones (obj_decoracion_parent), el
// fondo ni la interfaz (en el editor, solo los recursos del nivel), ni lo invisible o lo que está fuera de la cámara.
// 3D World jugando: por encima del relieve del suelo (obj_relieve_3dw, depth 250) y por debajo de lo demás
if (global.tv_ligero) exit   // tele que no puede con ellas (ver obj_persistent)
depth = relieve_3dw_on() ? 249 : 320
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
    // Ni el cursor ni los efectos de los sonidos (el de la N64 y demás se dibujan sobre la pantalla)
    if (object_index == obj_cursor || object_index == obj_efecto_sonido || object_is_ancestor(object_index, obj_efecto_sonido)
        || object_index == obj_efecto_musica || object_is_ancestor(object_index, obj_efecto_musica) || object_index == obj_efecto_musica_bonus
        || object_index == obj_effect_touch || object_index == obj_effect_link)
        _vale = false
    // Jugando, las decoraciones son obj_modelbgo sin ser suelo: tampoco. Y en 3D World con relieve el
    // suelo se dibuja desplazado: su sombra salía donde no está (rayas oscuras raras)
    if (object_index == obj_modelbgo_dec && !relieve_3dw_es_suelo())
        _vale = false
    if (relieve_3dw_on() && (object_index == obj_modelbgo || object_index == obj_modelsolid || object_index == obj_modelbgo_dec || object_index == obj_ground || object_index == obj_ground2))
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
    // Mario de NSMBU / 3D World (obj_marioU): se dibuja con mario_spr() y girado con direct (como en su Draw)
    if (_vale && object_index == obj_marioU && visible && image_alpha > 0)
    {
        _vale = false
        if (stompstyle == 1 || (helice_fly > 0 && helice_fly < 5))
            draw_sprite_ext(sprite_index, image_index, round(x) + 3, round(y) + 4, 1, 1, 0, c_black, 0.4 * image_alpha)
        else
        {
            var _ms = mario_spr()
            if (sprite_exists(_ms))
                draw_sprite_ext(_ms, mario_img(), round(x) + 3, round(y) + 4, direct, 1, 0, c_black, 0.4 * image_alpha)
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
        // Volteado según direct solo si el sprite tiene el origen en el centro (enemigos, Mario...). Los que lo tienen
        // en la esquina (setas y demás objetos) se dibujan sin voltear: si no, la sombra salía al revés y a un lado
        else if (variable_instance_exists(id, "direct") && (direct == 1 || direct == -1) && object_index != obj_thwomp && object_index != obj_marioU && abs(sprite_get_xoffset(sprite_index) - sprite_get_width(sprite_index) / 2) <= 2)
            _sx = abs(_sx) * direct
        draw_sprite_ext(sprite_index, image_index, round(_px) + 3, round(_py) + 3, _sx, _sy, image_angle, c_black, 0.4 * image_alpha)
    }
}

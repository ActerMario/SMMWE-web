bal_paso()   // balanceo de lo que se lleva en la mano
autoguardar_paso()   // (scr_ajustes2)
if (obj_levelmanager.editor == 1 && instance_exists(obj_mario_editor))
{
	camera_set_view_target(view_get_camera(0), id)
    if instance_exists(obj_levelmanager)
    {
        with (obj_levelmanager)
        {
            x = other.x
            y = other.y
            fallow_mario = 1
            fallw = 1
        }
    }
    if (obj_cursor.move_view == 1)
    {
        if (mouse_x > ((camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0))) - 80))
            hspeed = 4
        else if (mouse_x < (camera_get_view_x(view_get_camera(0)) + 80))
            hspeed = -4
        else
            hspeed = 0
        if (mouse_y < (camera_get_view_y(view_get_camera(0)) + 48))
            vspeed = -4
        else if (mouse_y > ((camera_get_view_y(view_get_camera(0)) + camera_get_view_height(view_get_camera(0))) - 48))
            vspeed = 4
        else
            vspeed = 0
    }
    var _tirador = camara_tirador()   // y arrastrando la salida o la meta (scr_carrito)
    // Mientras arrastras a Mario (move_view) la cámara la mueve el ratón: el teclado no debe ponerla a 0
    if (!_tirador && obj_cursor.move_view == 0 && (obj_editormanager.expand_open == 0 || obj_levelmanager.editor_water == 1) && instance_exists(obj_mario_editor) && (!instance_exists(obj_ventana_water)))
    {
        if keyboard_check(global.lanzar_agarrar)
            move_velocity = 8
        else
            move_velocity = 0
        // Mario se mueve solo (obj_mario_editor); la cámara le sigue cuando llega cerca de un borde en la
        // dirección en la que va. Antes las condiciones estaban al revés y además frenaban a Mario, así
        // que desde el principio solo se podía ir a la izquierda y nunca arriba ni abajo.
        var _cx = camera_get_view_x(view_get_camera(0)), _cy = camera_get_view_y(view_get_camera(0))
        var _cw = camera_get_view_width(view_get_camera(0)), _ch = camera_get_view_height(view_get_camera(0))
        var _mx = obj_mario_editor.x, _my = obj_mario_editor.y
        if (keyboard_check(global.arriba) && (!keyboard_check(global.abajo)) && _my < (_cy + 48))
            vspeed = (-4 - move_velocity)
        else if (keyboard_check(global.abajo) && (!keyboard_check(global.arriba)) && _my > (_cy + _ch - 48))
            vspeed = (4 + move_velocity)
        else
            vspeed = 0
        if (keyboard_check(global.derecha) && (!keyboard_check(global.izquierda)) && _mx > (_cx + _cw - 80))
            hspeed = (4 + move_velocity)
        else if (keyboard_check(global.izquierda) && (!keyboard_check(global.derecha)) && _mx < (_cx + 80))
            hspeed = (-4 - move_velocity)
        else
            hspeed = 0
    }
}
else
    camera_set_view_target(view_get_camera(0), obj_levelmanager)
if (keyboard_check_pressed(vk_space) && obj_persistent.modo_android == 0 && obj_levelmanager.editor_water == 0 && obj_levelmanager.editor == 1 && obj_editormanager.expand_open == 0 && (!instance_exists(obj_panelparent)) && (!instance_exists(obj_ventana)) && room_width >= 768 && (!place_meeting(mouse_x, mouse_y, obj_dog)) && (!place_meeting(mouse_x, mouse_y, obj_creator_jugar_editar)))
{
    if (zoom == 0)
    {
        global.play_lock = 1
        zoom = 1
        with (obj_cursor)
        {
            anim_right = 0
            anim_left = 0
            anim_top = 0
            cont_panel_right = 0
            cont_panel_left = 0
            cont_panel_top = 0
            event_user(3)
        }
    }
    else if (zoom == 2)
    {
        zoom = 3
        if instance_exists(obj_zoomclose)
        {
            with (obj_zoomclose)
                instance_destroy()
        }
    }
}
if instance_exists(obj_erase)
{
    if (obj_erase.active == 1)
        anim_goma += 0.1
    else
        anim_goma = 0
}


// Al salir de un nivel o del editor se para todo: antes solo se paraba una lista de sonidos y los
// demás en bucle (Boom Boom, el payaso, la hélice, nadar...) seguían sonando en los menús
if (room == rm_guardabot_play || room == rm_editor)
{
    audio_stop_all()
}
global.mp_sonido = {}
var sx = obj_persistent.s
global.save_changes = 0
global.sounds_level = 0
mode = 1
back = background_create_from_surface(application_surface, 0, 0, (global.gw * 2), (global.gh * 2), false, false)
alarm[1] = 1

// En Android, al cambiar de pantalla se sueltan las texturas que ya no se usan (vuelven solas al dibujarlas). Si no,
// se van quedando todas cargadas (más de 500 MB) y el móvil acaba cerrando el juego
if (!IS_WEB && os_type == os_android)
{
    var _tex = texturegroup_get_textures("Default")
    for (var _i = 0; _i < array_length(_tex); _i++)
        texture_flush(_tex[_i])
}

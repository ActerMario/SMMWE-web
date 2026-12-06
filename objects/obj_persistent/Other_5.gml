// Al salir de un nivel o del editor se para todo: antes solo se paraba una lista de sonidos y los
// demás en bucle (Boom Boom, el payaso, la hélice, nadar...) seguían sonando en los menús
if (room == rm_guardabot_play || room == rm_editor)
    audio_stop_all()
var sx = obj_persistent.s
global.save_changes = 0
global.sounds_level = 0
mode = 1
back = background_create_from_surface(application_surface, 0, 0, (global.gw * sx), (global.gh * sx), false, false)
alarm[1] = 1


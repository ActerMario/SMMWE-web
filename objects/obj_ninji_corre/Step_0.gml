if (!global.nj_activo || (room != rm_guardabot_play && global.level_g != 1)) { instance_destroy(); exit }
anim += 0.12
if (!instance_exists(obj_mario)) exit
depth = obj_mario.depth + 1
var _i = floor((global.ms + global.ms_check) / NJ_MS), _n = array_length(global.nj_rec)
if (_i < _n - 1) { array_resize(global.nj_rec, _i + 1); exit }   // has vuelto a empezar (o al punto de control)
if (_i < _n || _n >= NJ_MAX) exit
var _m = [round(obj_mario.x), round(obj_mario.bbox_bottom), variable_global_exists("zona") ? global.zona : 0]
while (array_length(global.nj_rec) <= _i) array_push(global.nj_rec, _m)

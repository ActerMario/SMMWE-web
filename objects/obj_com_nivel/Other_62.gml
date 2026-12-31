var _al = red_resp()
if (_al[? "id"] != req || _al[? "status"] == 1) exit
req = -1
var r = online_parse_response()
if (!r.ok) exit
com_olvida()
for (var i = 0; i < array_length(r.comments); i++) r.comments[i].ab = 0
global.com_nivel = { code: global.level_id, lista: r.comments, t: current_time }

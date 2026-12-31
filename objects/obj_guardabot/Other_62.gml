/// @description Cuántos niveles has publicado
var _al = red_resp()
if (_al[? "id"] != req_pubs || _al[? "status"] == 1) exit
req_pubs = -1
var _r = online_parse_response()
publicados = _r.ok ? _r.total : 0

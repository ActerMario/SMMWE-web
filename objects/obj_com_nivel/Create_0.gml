/// @description Comentarios dentro del nivel: un globito donde los puso cada uno, que se abre al acercarse (scr_comentarios)
req = -1
req_t = current_time   // cuándo se ha pedido la lista
req_n = 0              // veces que se ha vuelto a pedir
if (!variable_global_exists("com_nivel")) global.com_nivel = undefined
if (!is_struct(global.com_nivel) || global.com_nivel.code != global.level_id || current_time - global.com_nivel.t > 300000)
    req = online_request("GET", "/api/levels/" + string(global.level_id) + "/comments?in=1", undefined)

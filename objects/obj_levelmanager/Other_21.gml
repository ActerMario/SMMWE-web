// Fondos NSMBU: paralaje de la 3.5.1 (scr_backgrounds.gml)
if (scr_bg_paralaje(!fondo_dibujando))
    exit
var _cx = camera_get_view_x(view_get_camera(fondo_dibujando ? view_current : 0))
// Cielo y barco aéreo en SMB1, SMB3 y SMW: las nubes se desplazan solas jugando (3.5.1)
if ((global.bg_level == "sky" || global.bg_level == "airship") && global.apariencia <= 2)
{
    if (!variable_global_exists("bg_spd"))
        global.bg_spd = 0
    if (fondo_dibujando) { }
    else if (editor == 0)
        global.bg_spd += 0.1
    else
        global.bg_spd = 0
    var _m
    if (global.bg_level == "sky")
        _m = (global.modo_noche == 0) ? 2 : 0
    else
        _m = (global.modo_noche == 0) ? 3 : 4
    __background_set( e__BG.X, 0, (_cx * ((global.apariencia == 2) ? 0.6 : 0)) - global.bg_spd * _m )
}
else if (global.apariencia == 2)
{
    __background_set( e__BG.X, 0, (_cx * 0.6) )
    __background_set( e__BG.X, 1, (_cx * 0.5) )
    __background_set( e__BG.X, 2, (_cx * 0.4) )
}

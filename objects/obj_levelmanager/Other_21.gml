// Fondos NSMBU: paralaje de la 3.5.1 (scr_backgrounds.gml)
if (scr_bg_paralaje())
    exit
if (global.apariencia == 2 && global.bg_level != "sky" && global.bg_level != "airship")
{
    __background_set( e__BG.X, 0, (camera_get_view_x(view_get_camera(0)) * 0.6) )
    __background_set( e__BG.X, 1, (camera_get_view_x(view_get_camera(0)) * 0.5) )
    __background_set( e__BG.X, 2, (camera_get_view_x(view_get_camera(0)) * 0.4) )
}

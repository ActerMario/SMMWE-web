// El fondo, de lado a lado y de arriba abajo
if (global.vdx > 0 || global.vdy > 0)
{
    // (el dibujo se repite cada 95 píxeles: a 380 no se nota la unión)
    var _lx = camera_get_view_x(view_get_camera(0)), _ly = camera_get_view_y(view_get_camera(0))
    if (global.vdx > 0)
    {
        for (var i = ceil(global.vdx / 380); i > 0; i--)
        {
            draw_sprite(bg_lg, 0, _lx - 380 * i, _ly)
            draw_sprite(bg_lg, 0, _lx + 380 * i, _ly)
        }
    }
    draw_sprite(bg_lg, 0, _lx, _ly)
    if (global.vdy > 0)
    {
        draw_sprite_part_ext(bg_lg, 0, 0, 0, 1, 1, vista_x(), vista_y(), vista_w(), global.vdy, c_white, 1)
        draw_sprite_part_ext(bg_lg, 0, 0, 215, 1, 1, vista_x(), camera_get_view_y(view_get_camera(0)) + 216, vista_w(), global.vdy + 1, c_white, 1)
    }
}
draw_sprite(spr_letters_super, 1, (camera_get_view_x(view_get_camera(0)) + 96), (camera_get_view_y(view_get_camera(0)) + 36))
// En diciembre, gorro de Papá Noel sobre la "S" de SUPER
if (current_month == 12)
    draw_sprite(spr_gorro_navidad, 0, (camera_get_view_x(view_get_camera(0)) + 89), (camera_get_view_y(view_get_camera(0)) + 27))
draw_sprite(spr_letters_white, 0, (camera_get_view_x(view_get_camera(0)) + 96), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 1, (camera_get_view_x(view_get_camera(0)) + 119), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 2, (camera_get_view_x(view_get_camera(0)) + 138), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 3, (camera_get_view_x(view_get_camera(0)) + 157), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 4, (camera_get_view_x(view_get_camera(0)) + 165), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 4, (camera_get_view_x(view_get_camera(0)) + 165), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 0, (camera_get_view_x(view_get_camera(0)) + 195), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 1, (camera_get_view_x(view_get_camera(0)) + 218), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 5, (camera_get_view_x(view_get_camera(0)) + 237), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 6, (camera_get_view_x(view_get_camera(0)) + 256), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_letters_white, 2, (camera_get_view_x(view_get_camera(0)) + 273), (camera_get_view_y(view_get_camera(0)) + 57))
draw_sprite(spr_we, 1, (camera_get_view_y(view_get_camera(0)) + 214), (camera_get_view_y(view_get_camera(0)) + 90))


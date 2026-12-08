// Como obj_pages_settings_button de la 3.5.1: con el cursor encima se oscurece
draw_self()
if (position_meeting(mouse_x, mouse_y, id) && !menu_tapa(depth))
    draw_sprite(spr_nm_pages_mask_black, 0, x, y)

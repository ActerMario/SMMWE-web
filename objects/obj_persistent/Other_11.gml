s = (filter + 1)
display_reset(0, 0)
if (!aj_pc()) window_set_size((global.gw * s), (global.gh * s))
pantalla_gui()
surface_resize(application_surface, (global.gw * global.pantalla_k), (global.gh * global.pantalla_ky))
alarm[2] = 1


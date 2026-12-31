/// @description Because GM: Studio is buggy, delay applying settings

//Apply fullscreen
if (!aj_pc()) window_set_fullscreen(fullscreen)   // (en PC, pc_ventana_paso)

//Set window size and resize surface
event_user(1)


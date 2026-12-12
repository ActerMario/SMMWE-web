if (menu_tapa(depth)) exit   // hay un menú abierto delante
if (!visible) exit
snd3dw_stop(snd_aceptar)
snd3dw_play(snd_aceptar, 0, false)
if (global.keymod == 0)
{
    aj_pagina1_destruir()
    aj_pagina2_crear()
}
else if (global.keymod == 2)
{
    aj_pagina2_destruir()
    global.keymod = 0
    instance_destroy(obj_button_settings_close)
    with (obj_settings_panel)
        event_user(0)
}

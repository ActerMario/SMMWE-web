if (IS_WEB)
{
    // localStorage: no hay carpetas que crear
}
else if (os_type != os_android)
{
    if (!directory_exists(global.directorio))
        directory_create(global.directorio)
}
else
{
    carpeta_niveles()   // (scr_online)
}
var _string_code = nivel_serializar()
SaveStringToFile((global.directorio + global.save_changes), _string_code)
global.last_level = global.save_changes
global.levelguardabot = global.last_level
with (obj_load_image)
    instance_destroy()
scr_toast(0, scr_language(95))
global.instance_deactivate = 1
obj_editormanager.expand_open = 0
if instance_exists(obj_panel_save_load)
{
    with (obj_panel_save_load)
        event_user(0)
}
if instance_exists(obj_robot)
{
    with (obj_robot)
    {
        active = 0
        canpress = 0
    }
}
global.ag_t = current_time   // el guardado automático vuelve a contar

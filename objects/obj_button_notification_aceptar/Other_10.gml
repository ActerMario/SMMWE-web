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
global.etiqueta1_temp = global.etiqueta1
global.etiqueta2_temp = global.etiqueta2
var _string_code = nivel_serializar()
SaveStringToFile(((global.directorio + obj_input.new_texto) + ".swe"), _string_code)
global.save_changes = (obj_input.new_texto + ".swe")
global.last_level = (obj_input.new_texto + ".swe")
global.levelguardabot = global.last_level
global.etiqueta1_temp = global.etiqueta1
global.etiqueta2_temp = global.etiqueta2
with (obj_load_image)
    instance_destroy()
scr_toast(0, scr_language(90))
global.instance_deactivate = 1
obj_editormanager.expand_open = 0
with (obj_window_alert)
    instance_destroy()
global.ag_t = current_time   // el guardado automático vuelve a contar

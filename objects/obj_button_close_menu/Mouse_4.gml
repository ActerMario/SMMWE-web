if (menu_tapa(depth)) exit   // hay un menú abierto delante
if ((!instance_exists(obj_settings_panel)) && instance_exists(obj_cursor) && obj_cursor.active_menu == 0)
{
    audio_play_sound(snd_cerrar_menu, 0, false)
    with (obj_edit_menu)
        instance_destroy()
    if instance_exists(obj_editormanager)
        obj_editormanager.expand_open = 0
    // El botón amarillo del menú está debajo de esta X: al reactivarse recibía este mismo clic y
    // volvía a abrir el menú (pasaba en el Guardabot). Lo bloqueamos hasta que salte su alarma.
    if instance_exists(obj_menu_editor_ext)
    {
        with (obj_menu_editor_ext)
        {
            can_press = 0
            alarm[0] = 15
        }
    }
    if instance_exists(obj_guardabot)
    {
       audio_resume_sound(snd_guardabot)
        with (obj_guardabot)
            can_anim = 1
    }


}
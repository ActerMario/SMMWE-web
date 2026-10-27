/// @description Cambiar entre "Iniciar sesión" (2 recuadros) y "Crear cuenta" (3 recuadros)
modo_registro = !modo_registro
// Ningún recuadro queda escribiendo, así lo ya escrito no se pierde al cambiar de modo
with (obj_lun)
    write = 0
with (obj_lp)
    write = 0
mensaje = ""
audio_play_sound(snd_select_guardabot, 0, false)
if (modo_registro)
{
    campo_user.y = y + 80
    campo_clave.y = y + 104
    // En crear cuenta la flecha baja al tercer recuadro, así que el de la contraseña va entero
    campo_clave.ancho_completo = 1
    campo_clave.mask_index = spr_lg
    campo_repetir = instance_create((x + 14), (y + 128), obj_lp)
    flecha.y = y + 128
}
else
{
    if instance_exists(campo_repetir)
        instance_destroy(campo_repetir)
    campo_repetir = noone
    campo_user.y = y + 95
    campo_clave.y = y + 120
    campo_clave.ancho_completo = 0
    campo_clave.mask_index = spr_lg2
    flecha.y = y + 120
}

/// @description Crear una cuenta con el usuario y la contraseña (repetida) escritos
if (instance_exists(campo_repetir) && campo_repetir.new_texto != campo_clave.new_texto)
{
    mensaje = es ? "Las contraseñas no coinciden" : "Passwords do not match"
    audio_play_sound(snd_wrong, 0, false)
    exit
}
online_send_credentials(id, "/api/register")

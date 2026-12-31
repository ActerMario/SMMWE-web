/// @description Publicar un nivel como en SMM:WE 3.5.1: "¡NIVEL SUPERADO!" (si viene de comprobarlo),
/// "Publicando..." y la ventana con el ID y "Copiar y salir"
// fase: 0 nivel superado, 1 publicando, 2 publicado, 3 error. Quien lo crea puede poner fase = 1.
fase = 0
t = 0
req = -1
espera_envio = 0
codigo = ""
error_txt = ""
com_lock = -1         // comentarios: 0 se ven siempre, 1 solo tras superar el nivel (se pregunta antes de publicar)
opc = -1
hover = false
anim = 0
archivo = global.levelguardabot
instance_deactivate_all(true)
instance_activate_object(obj_persistent)
instance_activate_object(obj_cursor)
// En la sala de jugar no hay cursor (la pausa lo crea): se crea aquí y por delante de esta pantalla
if (!instance_exists(obj_cursor))
    instance_create(mouse_x, mouse_y, obj_cursor)
with (obj_cursor)
{
    visible = true
    depth = other.depth - 10
}
txt_superado = tr("¡NIVEL SUPERADO!", "COURSE CLEAR!", "NÍVEL CONCLUÍDO!", "LIVELLO SUPERATO!", "关卡通关！")
txt_publicando = tr("Publicando...", "Uploading...", "Publicando...", "Pubblicazione...", "发布中...")
txt_ok = tr("Se ha publicado el nivel exitosamente.", "The course was uploaded successfully.", "O nível foi publicado com sucesso.", "Il livello è stato pubblicato.", "关卡发布成功。")
txt_copiar = tr("Copiar y salir", "Copy and exit", "Copiar e sair", "Copia ed esci", "复制并退出")
txt_salir = tr("Salir", "Exit", "Sair", "Esci", "退出")

publicar = function() {
    fase = 1
    var _nombre = archivo
    if (string_pos(".swe", _nombre) == string_length(_nombre) - 3)
        _nombre = string_copy(_nombre, 1, string_length(_nombre) - 4)
    var _datos = online_level_payload(global.directorio + archivo, _nombre)
    if (is_undefined(_datos))
    {
        fase = 3
        error_txt = online_error_text("nivel_invalido")
        exit
    }
    _datos.comments_lock = max(0, com_lock)
    req = online_request("POST", "/api/levels", _datos)
}

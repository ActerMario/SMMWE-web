/// @description Pantalla de "¡NIVEL SUPERADO!" (como en SMM:WE 3.5.1): fundido en mosaico a amarillo,
/// el texto animado y después la franja amarilla con los datos del nivel, los votos y los botones
// Desde el Guardabot (no Niveles Mundiales) se hace lo mismo que en las demás metas
if (global.aniv_activo) aniv_superado()
else if (global.hist_activo) hist_superado()
else if (global.nm_play == 0 && global.level_g == 1)
{
    nivel_marcar_completado(global.levelguardabot)
    if (global.verpub == 1)
        instance_create_depth(0, 0, -100000, obj_publicar_nivel)
    else
    {
        scr_init_globals()
        room_goto(rm_guardabot)
    }
    instance_destroy()
    exit
}
// Niveles Mundiales / Sin Fin: se apunta en el servidor que lo has superado (para la dificultad)
if (global.nm_play != 0 && online_logged_in() && string(global.level_id) != "")
{
    // Con el tiempo que has tardado, para el récord del nivel (jugando en compañía no cuenta)
    req_clear = online_request("POST", "/api/levels/" + string(global.level_id) + "/clear", global.mj_activo ? undefined : { ms: round(global.ms + global.ms_check) })
}
else
    req_clear = -1
// Contrarreloj Ninji: el tiempo con el recorrido (obj_persistent recoge la respuesta)
if (global.nj_activo && online_logged_in())
{
    global.nj_res = { ms: round(global.ms + global.ms_check), record: false, pos: 0 }
    global.nj_req = online_request("POST", "/api/ninji/" + string(global.nj_semana), { ms: round(global.ms + global.ms_check), ghost: nj_texto(global.nj_rec) })
}
primero = false       // "1st Clear!" si eres el primero en superarlo
t = 0
fase = 0              // 0 mosaico, 1 texto, 2 la franja se forma, 3 pantalla final
anim = 0
voto_hover = 0
req_voto = -1
botones = false
// Tiempo que has tardado (global.ms lo cuenta obj_levelmanager mientras juegas)
milis = round(global.ms + global.ms_check)   // como el original
// Datos del nivel: el de Niveles Mundiales o el del Guardabot
if (global.aniv_activo)
    nombre = global.aniv_nombres[clamp(global.aniv_nivel - 1, 0, 5)]
else if (global.nm_play != 0 || global.hist_activo)
    nombre = global.level_name
else
    nombre = string_copy(global.levelguardabot, 1, max(0, string_length(global.levelguardabot) - 4))
etiqueta1 = global.tag1_pub
etiqueta2 = global.tag2_pub
texto_spr = (global.idioma == 0 || global.idioma == 2) ? spr_superado_text : spr_superado_text_en
// Se para todo lo demás y suena la fanfarria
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
audio_stop_all()
snd3dw_play(snd_course_clear, 0, false)

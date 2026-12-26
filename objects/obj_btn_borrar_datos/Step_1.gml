/// @description Entrada (Begin Step: antes que los eventos de ratón del resto)
var cx = camera_get_view_x(view_get_camera(0))
var cy = camera_get_view_y(view_get_camera(0))
var mxv = mouse_x - cx
var myv = mouse_y - cy
var dentro = function(_x, _y, _x1, _y1, _w, _h) { return (_x >= _x1 && _y >= _y1 && _x < _x1 + _w && _y < _y1 + _h); }

// En el menú de inicio (junto a las redes sociales) y en Ajustes (junto a VSYNC)
// Solo en la pantalla principal de Ajustes, junto a VSYNC (en Configurar los Controles VSYNC no está)
en_ajustes = instance_exists(obj_settings_panel) && instance_exists(obj_vsync)
var en_titulo = (instance_exists(obj_btn_invitado) || instance_exists(obj_btn_iniciar)) && !instance_exists(obj_settings_panel)
if (!variable_instance_exists(id, "abx_base")) { abx_base = abx; aby_base = aby }
aby = aby_base + aj_fila(aby_base)
abx = abx_base - floor(global.vdx)   // en Ajustes, los botones de la izquierda van pegados a su lado
if (room == rm_intro) { bx = 16 - global.vdx; by = 185 + global.vdy }
visible = en_titulo || en_ajustes || confirmando
if (!visible)
    exit

if (!confirmando)
{
    if (en_ajustes)
        hover = dentro(mxv, myv, abx, aby, abw, abh) ? 1 : 0
    else
        hover = dentro(mxv, myv, bx, by, bw, bh) ? 1 : 0
    // Sonido al pasar por encima, como el resto de botones de Ajustes (FPS, CRÉDITOS, VSYNC)
    if (hover == 1 && !hover_antes && en_ajustes)
    {
        snd3dw_stop(snd_settings_move)
        snd3dw_stop(snd_settings_player_move)
        snd3dw_play(snd_settings_player_move, 0, false)
    }
    hover_antes = (hover == 1)
    // Pulsar o soltar: según el navegador, un clic muy rápido solo deja uno de los dos estados
    if (hover == 1 && (mouse_check_button_pressed(mb_left) || mouse_check_button_released(mb_left)))
    {
        snd3dw_play(snd_abrir_menu, 0, false)
        textos()
        confirmando = true
        esperar_soltar = mouse_check_button(mb_left)
        mouse_clear(mb_left)
    }
    exit
}

// Ignora el "soltar" del mismo clic que abrió la advertencia
if (esperar_soltar)
{
    if (!mouse_check_button(mb_left))
        esperar_soltar = false
    io_clear()
    exit
}

var _hover_antes = hover
hover = 0
if dentro(mxv, myv, sx, oy, ow, oh) hover = 2
else if dentro(mxv, myv, nx, oy, ow, oh) hover = 3
// Sonido al pasar por Sí / No, como en las demás ventanas de confirmación (obj_ventana_verificar)
if (hover != 0 && hover != _hover_antes)
{
    snd3dw_stop(snd_paloma_move)
    snd3dw_play(snd_paloma_move, 0, false)
}

var pulsado = mouse_check_button_pressed(mb_left) || mouse_check_button_released(mb_left)
if ((pulsado && hover == 3) || keyboard_check_pressed(vk_escape))
{
    snd3dw_play(snd_back, 0, false)
    confirmando = false
}
else if (pulsado && hover == 2)
{
    audio_stop_all()
    scr_borrar_datos()
    game_restart()
    exit
}
// Mientras la advertencia está abierta, nadie más recibe teclado ni ratón
io_clear()

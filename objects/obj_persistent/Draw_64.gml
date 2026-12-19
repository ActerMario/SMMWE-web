/// @description Deals with the application surface and fading
gpu_set_blendenable(0)
if shock_enabled
{
    shader_set(shd_shockwave)
    var_time_var += 0.03
    shader_set_uniform_f(uni_time, var_time_var)
    shader_set_uniform_f(uni_mouse_pos, var_mouse_pos_x, var_mouse_pos_y)
    shader_set_uniform_f(uni_resolution, var_resolution_x, var_resolution_y)
    shader_set_uniform_f(uni_shock_amplitude, var_shock_amplitude)
    shader_set_uniform_f(uni_shock_refraction, var_shock_refraction)
    shader_set_uniform_f(uni_shock_width, var_shock_width)
}
// Tema glitch jugando: colores separados y "fallos" cada pocos segundos (si los efectos están activados)
else if (es_glitch() && instance_exists(obj_levelmanager) && obj_levelmanager.editor == 0 && global.effect_star == 1 && shader_is_compiled(sh_glitch))
{
    if (!variable_instance_exists(id, "glitch_f"))
    {
        glitch_f = 0
        glitch_t = 0
    }
    glitch_t += 1
    if (glitch_f > 0)
        glitch_f = max(0, glitch_f - 0.05)
    else if (irandom(160) == 0)
        glitch_f = random_range(0.5, 1)
    var _tex = surface_get_texture(application_surface)
    shader_set(sh_glitch)
    shader_set_uniform_f(shader_get_uniform(sh_glitch, "u_t"), glitch_t)
    shader_set_uniform_f(shader_get_uniform(sh_glitch, "u_f"), glitch_f)
    shader_set_uniform_f(shader_get_uniform(sh_glitch, "u_px"), texture_get_texel_width(_tex), texture_get_texel_height(_tex))
}
// Con la ventana muy pequeña, al reducir sin suavizado se saltaban filas y columnas de píxeles y los
// gráficos se veían deformados: en ese caso se reduce con interpolación
var _suave = (window_get_width() > 0 && window_get_width() < global.gw * 1.5)
if (_suave) gpu_set_texfilter(true)
draw_surface_stretched(application_surface, 0, port_y, (global.gw * (filter + 1)), (global.gh * (filter + 1)))
if (_suave) gpu_set_texfilter(false)
shader_reset()
gpu_set_blendenable(1)
if (done < 1)
{
    done += (1/30)
    if (mode == 0)
        draw_set_alpha((1 - done))
    else
        draw_set_alpha(done)
    draw_set_color(c_black)
    draw_rectangle(0, 0, 5000, 5000, false)
    draw_set_alpha(1)
    draw_set_color(c_white)
}
if global.showfps && room != rm_logo && room != rm_intro && room != rm_credito
{
    draw_set_font(global.font_google)
    if (fps >= 60)
        draw_text_colour(2, 2, string_hash_to_newline((string(fps) + " FPS")), c_lime, c_lime, c_lime, c_lime, 1)
    else if (fps < 60)
        draw_text_colour(2, 2, string_hash_to_newline((string(fps) + " FPS")), c_yellow, c_yellow, c_yellow, c_yellow, 1)
    else if (fps < 30)
        draw_text_colour(2, 2, string_hash_to_newline((string(fps) + " FPS")), c_red, c_red, c_red, c_red, 1)
		
}

// Mensaje de un administrador (panel /admin): arriba en el centro, con quién lo manda, 8 segundos cada uno
if (array_length(admin_msgs) > 0)
{
    var _ahora = get_timer() / 1000
    if (admin_msg_t == 0) admin_msg_t = _ahora
    var _edad = _ahora - admin_msg_t
    if (_edad > 8000) { array_delete(admin_msgs, 0, 1); admin_msg_t = 0 }
    else
    {
        var _gw = display_get_gui_width(), _k = _gw / 384, _m = admin_msgs[0]
        var _al = min(1, _edad / 200, (8000 - _edad) / 400)
        var _y = 6 * _k * min(1, _edad / 200)
        draw_set_font(global.font_google)
        var _t1 = tr("Mensaje de ", "Message from ", "Mensagem de ", "Messaggio da ", "消息来自 ") + _m.de, _t2 = _m.texto
        var _ancho = max(string_width(_t1), string_width(_t2)) * _k + 16 * _k
        _ancho = min(_ancho, _gw - 8 * _k)
        draw_set_alpha(0.88 * _al); draw_set_colour(make_colour_rgb(40, 48, 60))
        draw_roundrect_ext(_gw / 2 - _ancho / 2, _y, _gw / 2 + _ancho / 2, _y + 26 * _k, 8 * _k, 8 * _k, false)
        draw_set_alpha(_al)
        draw_set_halign(fa_center); draw_set_valign(fa_top)
        draw_set_colour(make_colour_rgb(255, 214, 0))
        draw_text_transformed(_gw / 2, _y + 2 * _k, _t1, _k, _k, 0)
        draw_set_colour(c_white)
        draw_text_ext_transformed(_gw / 2, _y + 13 * _k, _t2, -1, (_ancho - 8 * _k) / _k, _k, _k, 0)
        draw_set_alpha(1); draw_set_halign(fa_left)
    }
}

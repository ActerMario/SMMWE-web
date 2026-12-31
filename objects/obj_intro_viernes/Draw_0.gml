var _cx = cam_x, _cy = cam_y, _px = puerta_x + pdesl
// Puerta
if (pspr == spr_in5_doorlock_anim)
    draw_sprite(pspr, floor(pfr), _cx + _px, _cy + 168)
else
    draw_sprite(pspr, floor(pfr), _cx + _px - 8, _cy + 168)
if (llave_puerta >= 0)
    draw_sprite(spr_in5_doorlock_anim_key, floor(llave_puerta), _cx + _px - 8, _cy + 168)
if (brillo >= 0)
    draw_sprite(spr_sparkles_door, floor(brillo), _cx + _px - 8, _cy + 168)
// Personajes
if (bvis > 0) draw_sprite_ext(bspr, floor(bfr), _cx + bx + desliza, _cy + suelo, bdir, 1, 0, c_white, (bvis > 1) ? (1 - (bvis - 1) / 8) : 1)
if (evis > 0) draw_sprite_ext(espr, floor(efr), _cx + ex + desliza, _cy + suelo, edir, 1, 0, c_white, (evis > 1) ? (1 - (evis - 1) / 8) : 1)
if (mvis > 0) draw_sprite_ext(mspr, floor(mfr), _cx + mx + desliza, _cy + suelo, mdir, 1, 0, c_white, 1)
if (lvis > 0) draw_sprite_ext(lspr, floor(lfr), _cx + lx, _cy + suelo, ldir, 1, 0, c_white, 1)
if (kvis > 0) draw_sprite(spr_in5_key, floor(kfr), _cx + kx, _cy + ky)
if (navidad)
{
    // Gorro de Papá Noel encima de la cabeza de cada uno
    if (bvis > 0) draw_sprite_ext(spr_gorro_navidad, 0, _cx + bx + desliza - 6 * bdir, _cy + suelo + 6, 0.6 * bdir, 0.6, 0, c_white, (bvis > 1) ? (1 - (bvis - 1) / 8) : 1)
    if (evis > 0) draw_sprite_ext(spr_gorro_navidad, 0, _cx + ex + desliza - 6 * edir, _cy + suelo + 6, 0.6 * edir, 0.6, 0, c_white, (evis > 1) ? (1 - (evis - 1) / 8) : 1)
    if (mvis > 0) draw_sprite_ext(spr_gorro_navidad, 0, _cx + mx + desliza - 6 * mdir, _cy + suelo + 6, 0.6 * mdir, 0.6, 0, c_white, 1)
    if (lvis > 0) draw_sprite_ext(spr_gorro_navidad, 0, _cx + lx - 6 * ldir, _cy + suelo + 4, 0.6 * ldir, 0.6, 0, c_white, 1)
    // Nieve
    draw_set_color(c_white)
    for (var _i = 0; _i < n_copos; _i++)
    {
        copo_y[_i] += copo_v[_i]
        copo_t[_i] += 0.03
        if (copo_y[_i] > 218 + vy) { copo_y[_i] = -2 - vy; copo_x[_i] = random_range(-vx, 384 + vx) }
        var _nx = _cx + copo_x[_i] + sin(copo_t[_i]) * 3, _ny = _cy + copo_y[_i]
        draw_rectangle(_nx, _ny, _nx + 1, _ny + 1, false)
    }
}
// Círculo negro del principio
if (radio < 460)
{
    var _ccx = _cx + (lx + kx + 8) / 2, _ccy = _cy + 166
    draw_set_color(c_black)
    var _w = camera_get_view_width(view_get_camera(0)) + ceil(vx), _h = camera_get_view_height(view_get_camera(0)) + ceil(vy), _x0 = _cx - ceil(vx)
    for (var _yy = -ceil(vy); _yy < _h; _yy++)
    {
        var _d = (_cy + _yy + 0.5) - _ccy
        if (abs(_d) >= radio)
            draw_rectangle(_x0, _cy + _yy, _cx + _w, _cy + _yy, false)
        else
        {
            var _hw = sqrt(radio * radio - _d * _d)
            draw_rectangle(_x0, _cy + _yy, _ccx - _hw, _cy + _yy, false)
            draw_rectangle(_ccx + _hw, _cy + _yy, _cx + _w, _cy + _yy, false)
        }
    }
    draw_set_color(c_white)
}

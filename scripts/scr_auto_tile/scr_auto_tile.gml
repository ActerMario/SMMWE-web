// Pieza del suelo que toca en la casilla (_cx, _cy) según el suelo de alrededor. Antes solo miraba
// las piezas del mismo objeto; ahora el suelo del inicio y el de la meta (obj_ground2/3) también
// cuentan, así se unen con el que pones (y ellos usan esto en sus bordes)
function scr_auto_tile() //gml_Script_scr_auto_tile
{
    var _f = scr_auto_tile_en(x, y, object_index)
    if (object_index == obj_ground)
    {
        rampa_calc_ov(_f)
        rampa_dec_ajustar(_f)
    }
    return _f
}

// ¿Hay suelo en la casilla de 16x16 con esquina (_px, _py)?
function suelo_en(_px, _py, _obj) {
    if (collision_rectangle(_px + 1, _py + 1, _px + 14, _py + 14, _obj, false, true) != noone) return true
    if (_obj == obj_ground && suelo_jugando_en(_px, _py)) return true
    // El suelo del inicio y de la meta llega por debajo del nivel: esa parte no cuenta (si no, el
    // suelo de al lado pondría una esquina, como si el de abajo a un lado sí estuviera)
    if (_obj == obj_ground && _py < room_height && suelo_inicio_se_une())
    {
        var _r = false
        with (obj_ground2) if (_px >= x && _px < x + size_x * 16 && _py >= y && _py < y + size_y * 16) { _r = true; break }
        if (!_r) with (obj_ground3) if (_px >= x && _px < x + size_x * 16 && _py >= y && _py < y + size_y * 16) { _r = true; break }
        return _r
    }
    return false
}

function scr_auto_tile_en(_cx, _cy, _obj)
{
    // Suelo de rampas en escalera: rampa (ver scr_auto_tile_slope)
    var _rf = rampa_frame_en(_cx, _cy, _obj, sprite_index, rampa_mia())
    if (_rf >= 0)
        return _rf;
    var iw = 16
    var w_left = suelo_en((_cx - iw), _cy, _obj)
    var w_right = suelo_en((_cx + iw), _cy, _obj)
    var w_up = suelo_en(_cx, (_cy - iw), _obj)
    var w_down = suelo_en(_cx, (_cy + iw), _obj)
    var w_upleft = suelo_en((_cx - iw), (_cy - iw), _obj)
    var w_downleft = suelo_en((_cx - iw), (_cy + iw), _obj)
    var w_upright = suelo_en((_cx + iw), (_cy - iw), _obj)
    var w_downright = suelo_en((_cx + iw), (_cy + iw), _obj)
    var vent1 = (!(suelo_en((_cx + (iw * 2)), _cy, _obj)))
    var vent2 = (!(suelo_en(_cx, (_cy - (iw * 2)), _obj)))
    var vent3 = (!(suelo_en(_cx, (_cy + (iw * 2)), _obj)))
    var vent4 = (!(suelo_en((_cx + (iw * 2)), (_cy + iw), _obj)))
    var borde1 = (!(suelo_en((_cx - (iw * 2)), _cy, _obj)))
    var borde2 = (!(suelo_en(_cx, (_cy + (iw * 2)), _obj)))
    if ((_cx - iw) < 0)
    {
        w_left = 1
        w_upleft = 1
        w_downleft = 1
    }
    if ((_cx + iw) > room_width)
    {
        w_right = 1
        w_upright = 1
        w_downright = 1
    }
    if ((_cy - iw) < 0)
    {
        w_up = 1
        w_upright = 1
        w_upleft = 1
    }
    if ((_cy + iw) > room_height)
    {
        w_down = 1
        w_downright = 1
        w_downleft = 1
    }
    if (_cy == (room_height - 16))
        var tile = 2
    else
        tile = 44
    if w_up
    {
        if (_cy == (room_height - 16))
            tile = 45
        else
            tile = 0
        if w_right
        {
            if (_cy == (room_height - 16))
                tile = 17
            else
                tile = 4
            if w_down
            {
                tile = 12
                if w_left
                {
                    tile = 28
                    if w_upright
                    {
                        tile = 29
                        if w_downright
                        {
                            tile = 33
                            if w_downleft
                            {
                                tile = 39
                                if w_upleft
                                {
                                    if ((vent1 && vent2) || (vent3 && vent4))
                                        tile = 49
                                    else if (borde1 && borde2)
                                        tile = 48
                                    else
                                        tile = 43
                                }
                            }
                            else if w_upleft
                                tile = 40
                        }
                        else if w_downleft
                        {
                            tile = 37
                            if w_upleft
                                tile = 41
                        }
                        else if w_upleft
                            tile = 36
                    }
                    else if w_downright
                    {
                        tile = 30
                        if w_downleft
                        {
                            tile = 34
                            if w_upleft
                                tile = 42
                        }
                        else if w_upleft
                            tile = 38
                    }
                    else if w_downleft
                    {
                        tile = 31
                        if w_upleft
                            tile = 35
                    }
                    else if w_upleft
                        tile = 32
                }
                else if w_upright
                {
                    tile = 16
                    if w_downright
                        tile = 18
                }
                else if w_downright
                    tile = 17
            }
            else if w_left
            {
                if (_cy == (room_height - 16))
                    tile = 34
                else
                    tile = 15
                if w_upright
                {
                    if (_cy == (room_height - 16))
                        tile = 39
                    else
                        tile = 25
                    if w_upleft
                    {
                        if (_cy == (room_height - 16))
                            tile = 43
                        else
                            tile = 27
                    }
                }
                else if w_upleft
                {
                    if (_cy == (room_height - 16))
                        tile = 42
                    else
                        tile = 26
                }
            }
            else if w_upright
            {
                if (_cy == (room_height - 16))
                    tile = 18
                else
                    tile = 8
            }
        }
        else if w_down
        {
            tile = 45
            if w_left
            {
                tile = 14
                if w_downleft
                {
                    tile = 22
                    if w_upleft
                        tile = 24
                }
                else if w_upleft
                    tile = 23
            }
        }
        else if w_left
        {
            if (_cy == (room_height - 16))
                tile = 22
            else
                tile = 7
            if w_upleft
            {
                if (_cy == (room_height - 16))
                    tile = 24
                else
                    tile = 11
            }
        }
    }
    else if w_right
    {
        if (_cy == (room_height - 16))
            tile = 9
        else
            tile = 1
        if w_down
        {
            tile = 5
            if w_left
            {
                tile = 13
                if w_downright
                {
                    tile = 19
                    if w_downleft
                        tile = 21
                }
                else if w_downleft
                    tile = 20
            }
            else if w_downright
                tile = 9
        }
        else if w_left
        {
            if (_cy == (room_height - 16))
                tile = 21
            else
                tile = 46
        }
    }
    else if w_down
    {
        tile = 2
        if w_left
        {
            tile = 6
            if w_downleft
                tile = 10
        }
    }
    else if w_left
    {
        if (_cy == (room_height - 16))
            tile = 10
        else
            tile = 3
    }
    return tile;
}

// En el Barco volador el suelo del inicio y de la meta va aparte (como en el original): no se une
function suelo_inicio_se_une() {
    return !(variable_global_exists("bg_level") && global.bg_level == "airship")
}

// ¿Hay suelo puesto (obj_ground) alrededor de esta casilla? (para obj_ground2/3)
function suelo_cerca(_px, _py) {
    if (!suelo_inicio_se_une()) return false
    if (collision_rectangle(_px - 15, _py - 15, _px + 30, _py + 30, obj_ground, false, true) != noone) return true
    if (instance_number(obj_ground) > 0) return false
    return collision_rectangle(_px - 15, _py - 15, _px + 30, _py + 30, obj_modelsolid, false, true) != noone || collision_rectangle(_px - 15, _py - 15, _px + 30, _py + 30, obj_modelbgo, false, true) != noone
}

// Al jugar, el suelo puesto ya no es obj_ground: se convierte en obj_modelsolid (la fila de arriba)
// y obj_modelbgo (el resto). Sin esto el suelo del inicio y de la meta dibujaban su borde al lado
// del suelo puesto (una raya), aunque en el editor salieran unidos. Solo cuentan los que tienen el
// sprite del suelo (el del que pregunta), no otros bloques.
function suelo_jugando_en(_px, _py) {
    if (instance_number(obj_ground) > 0) return false
    var _i = collision_point(_px + 8, _py + 8, obj_modelsolid, false, true)
    if (_i != noone && _i.sprite_index == sprite_index) return true
    _i = collision_point(_px + 8, _py + 8, obj_modelbgo, false, true)
    return (_i != noone && _i.sprite_index == sprite_index)
}

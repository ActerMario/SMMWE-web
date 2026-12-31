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

// Al cargar un nivel cada pieza mira las casillas de alrededor, y buscarlas entre todos los objetos tardaba
// muchos segundos en los niveles con mucho suelo. Mientras se carga hay una lista casilla -> pieza de suelo.
// (solo entre abrir y cerrar: después el suelo se puede mover)
global.suelo_rejilla = -1
global.suelo_rejilla_sola = false   // la lista ya lleva también el suelo de estar jugando
function suelo_rejilla_abrir() {
    suelo_rejilla_cerrar()
    global.suelo_rejilla = ds_map_create()
    with (obj_ground) global.suelo_rejilla[? (x div 16) + (y div 16) * 10000] = id
}
function suelo_rejilla_cerrar() {
    if (global.suelo_rejilla >= 0) ds_map_destroy(global.suelo_rejilla)
    global.suelo_rejilla = -1
}
// La pieza de suelo de la casilla, o noone (con la lista abierta)
function suelo_rejilla_en(_px, _py) {
    if (_px < 0 || _py < 0) return noone
    var _i = global.suelo_rejilla[? (_px div 16) + (_py div 16) * 10000]
    if (is_undefined(_i)) return noone
    return _i
}

// ¿Hay suelo en la casilla de 16x16 con esquina (_px, _py)?
function suelo_en(_px, _py, _obj) {
    if (_obj == obj_ground && global.suelo_rejilla >= 0)
    {
        var _q = suelo_rejilla_en(_px, _py)
        if (_q != noone && _q != id) return true
    }
    else
    if (collision_rectangle(_px + 1, _py + 1, _px + 14, _py + 14, _obj, false, true) != noone) return true
    if (_obj == obj_ground && !global.suelo_rejilla_sola && suelo_jugando_en(_px, _py)) return true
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
    // Debajo de una rampa el hueco de al lado lo tapa la rampa (con su esquina, rampa_ov1): sin esto la pieza
    // ponía además su rincón con hierba y asomaba un trocito en cada escalón de la cuesta
    var _lisa = false
    if (_obj == obj_ground && object_index == obj_ground && w_up && (!w_upleft || !w_upright)
        && sprite_get_number(sprite_index) >= RAMPA_FRAMES && _cy - 16 >= 0 && rampa_marcada(_cx, _cy - 16))
    {
        var _rt = rampa_tipo_en(_cx, _cy - 16, _obj, true)
        if (_rt == 1) w_upleft = true
        else if (_rt == 2) w_upright = true
        else if (_rt == 0 && rampa_valor(_cx, _cy - 16) == 2)
        {
            _rt = suave_en(_cx, _cy - 16)
            if (_rt == 1) w_upleft = true
            else if (_rt == 4) w_upright = true
        }
        _lisa = (_rt != 0)   // y lisa: las piezas con adornos salían cortadas en cada escalón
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
                                    if (_lisa)
                                        tile = 43
                                    else if ((vent1 && vent2) || (vent3 && vent4))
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
    // (la usa solo suelo_piezas, con la lista de casillas ya hecha)
    for (var _j = -16; _j <= 16; _j += 16)
        for (var _k = -16; _k <= 16; _k += 16)
            if (suelo_rejilla_en(_px + _k, _py + _j) != noone) return true
    return false
}

// (self = obj_ground2 / obj_ground3) Piezas del suelo de la salida o de la meta, por filas. Mirar qué
// suelo hay al lado cuesta mucho y se dibujan varias veces por fotograma (relieve de 3D World): se
// guardan y se vuelven a mirar cada 100 ms (1 s jugando), o al momento si el suelo cambia de sitio o de tamaño
function suelo_piezas() {
    if (variable_instance_exists(id, "pz_t") && current_time < pz_t && current_time > pz_t - 1100 && pz_x == x && pz_y == y && pz_sx == size_x && pz_sy == size_y && pz_s == sprite_index) return pz
    pz_t = current_time + 100
    if (instance_exists(obj_levelmanager) && obj_levelmanager.editor == 0) pz_t = current_time + 1000   // jugando el suelo ya no cambia
    pz_x = x
    pz_y = y
    pz_sx = size_x
    pz_sy = size_y
    pz_s = sprite_index
    pz = []
    // El suelo puesto cerca, por casillas y de una vez: preguntar por cada casilla entre todas las piezas
    // costaba medio segundo por fotograma en los niveles grandes al jugar, al editar y al guardar (con todo despierto)
    var _une = suelo_inicio_se_une(), _antes = global.suelo_rejilla, _sola = global.suelo_rejilla_sola
    var _x1 = x - 48, _x2 = x + size_x * 16 + 48, _y1 = y - 48, _y2 = y + size_y * 16 + 48, _s = sprite_index, _m = ds_map_create()
    if (_une)
    {
        if (instance_exists(obj_ground))
        {
            with (obj_ground) if (x >= _x1 && x <= _x2 && y >= _y1 && y <= _y2) _m[? (x div 16) + (y div 16) * 10000] = id
        }
        else
        {
            with (obj_modelsolid) if (sprite_index == _s && x >= _x1 && x <= _x2 && y >= _y1 && y <= _y2) _m[? (x div 16) + (y div 16) * 10000] = id
            with (obj_modelbgo) if (sprite_index == _s && x >= _x1 && x <= _x2 && y >= _y1 && y <= _y2) _m[? (x div 16) + (y div 16) * 10000] = id
        }
    }
    var _hay = (ds_map_size(_m) > 0)
    global.suelo_rejilla = _m
    global.suelo_rejilla_sola = true
    // La meta tiene el borde a la izquierda; la salida, a la derecha
    var _meta = (object_index == obj_ground3), _n = 0
    for (var v = 0; v < size_y; v++)
        for (var h = 0; h < size_x; h++)
        {
            var _bd = (h == size_x - 1), _i = 47
            if (_meta) _bd = (h == 0)
            if (v == 0)
            {
                _i = 21
                if (_bd) { if (_meta) _i = 9; else _i = 10 }
            }
            else if (_bd) { if (_meta) _i = 18; else _i = 24 }
            // Con suelo puesto al lado, esa casilla se une a él (autoajuste, como el suelo normal)
            if (_hay && suelo_cerca(x + (h * 16), y + (v * 16)))
                _i = scr_auto_tile_en(x + (h * 16), y + (v * 16), obj_ground)
            pz[_n] = _i
            _n++
        }
    global.suelo_rejilla = _antes
    global.suelo_rejilla_sola = _sola
    ds_map_destroy(_m)
    return pz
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

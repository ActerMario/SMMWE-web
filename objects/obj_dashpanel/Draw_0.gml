// La primera mitad de los fotogramas es la animación normal; la segunda, encendido
var _n = sprite_get_number(sprite_index) div 2
var _f = (current_time div 100) mod _n
if (luz > 0)
    _f = _n + ((current_time div 50) mod _n)
draw_sprite(sprite_index, _f, x, y)

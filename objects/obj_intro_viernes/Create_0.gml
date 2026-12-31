// Intro de los viernes (hecha con código, como las del Thwomp, el caparazón y los Goombas):
// Luigi tiene la llave; Mario, Toad azul y Toadette esperan junto a la puerta con cerradura,
// salen corriendo detrás de Luigi, vuelven con la llave, abren la puerta y entran. Luigi llega el último.
t = 0
vx = global.vdx        // lo que se ve de más por los lados y arriba y abajo
vy = global.vdy
cam_x = camera_get_view_x(view_get_camera(0))
cam_y = camera_get_view_y(view_get_camera(0))
suelo = 152          // y de los personajes pequeños (los pies a 184)
puerta_x = 303       // centro de la puerta
// Luigi
lx = 92
ldir = 1
lspr = spr_luigi_small_walk
lfr = 0
lvis = 1
// Llave que sigue a quien la lleva
kx = 62
ky = 147
kfr = 0
kvis = 1
// Mario, Toad azul y Toadette
mx = puerta_x - 78
bx = puerta_x - 55
ex = puerta_x - 29
mdir = -1
bdir = -1
edir = -1
mspr = spr_mario_small_walk
bspr = spr_toad_small_walk
espr = spr_toadette_small_walk
mfr = 0
bfr = 0
efr = 0
mvis = 1
bvis = 1
evis = 1
desliza = 180
pdesl = 288 + vx
vmas = (311 + vx) / 311   // para llegar a la vez viniendo de más lejos
desliza = 180 + vx
// Puerta
pspr = spr_in5_doorlock_anim
pfr = 0
pvel = 0
// Animaciones sueltas (llave entrando en la cerradura y brillos)
llave_puerta = -1
brillo = -1
// Logo y caja WORLD ENGINE
with (obj_intro_controller)
{
    x = other.cam_x + 288 + other.vx
    y = other.cam_y
    we_ver = 0
}
radio = 0
// En diciembre: gorros de Papá Noel y nieve cayendo
navidad = (current_month == 12)
n_copos = 60
for (var _i = 0; _i < n_copos; _i++)
{
    copo_x[_i] = random_range(-vx, 384 + vx)
    copo_y[_i] = random_range(-vy, 216 + vy)
    copo_v[_i] = random_range(0.3, 0.8)
    copo_t[_i] = random(100)
}

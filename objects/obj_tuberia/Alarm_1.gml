if (warp == 3 && !zona_llega)
{
    zona_salir()   // oscurece y, ya en negro, cambia de zona
    exit
}
if (warp == 5)   // a recorrer el camino de bloques
{
    tubo_camino_empezar()
    exit
}
var _de_zona = zona_llega;   // llega de la otra zona del nivel
zona_llega = false
var pipe;
if (!global.mj_activo)
{
    with (instance_create(w_posx, w_posy, obj_curtainin))
        fallow = 1
}
if instance_exists(obj_autoscroll)
{
    with (obj_autoscroll)
    {
        if ((other.w_posx + 16) < 192)
            x = 192
        else
            x = (other.w_posx + 16)
        if (_de_zona)
        {
            // El autoavance espera a que el jugador salga de la tubería (su alarma 0)
            hspeed = 0
            espera_tubo = true
            alarm[0] = 1
        }
        else
            hspeed = velocidad
    }
}
switch w_direct
{
    case 0:
        pipe = instance_create(w_posx, w_posy, obj_player_warp)
        with (pipe)
        {
            direction = 90
            direct = 1
        }
        break
    case 1:
        pipe = instance_create(w_posx, (w_posy - 1), obj_player_warp)
        with (pipe)
        {
            direction = 0
            direct = 1
        }
        break
    case 2:
        pipe = instance_create(w_posx, (w_posy - 16), obj_player_warp)
        with (pipe)
        {
            direction = 270
            direct = 1
        }
        break
    case 3:
        pipe = instance_create(w_posx, (w_posy - 1), obj_player_warp)
        with (pipe)
        {
            direction = 180
            direct = -1
        }
        break
}

with (pipe)
{
    canmove = 0
    alarm[0] = 30
    salir = 1
    holding = other.holding
    helmet = other.helmet
    myitem = global.warp_item
    alarm[2] = 1
    w_posx = other.m_posx
    w_posy = other.m_posy
    w_direct = other.direct_t
    tuberia_mj_sale(other)
}
with (obj_levelmanager)
{
    barrier = 1
    alarm[6] = 2
}
if (_de_zona) zona_abrir()   // ya está todo en negro: solo se abre
else if (!global.mj_activo)   // en multijugador no se congela ni se oscurece el nivel (los demás siguen jugando)
{
    with (obj_persistent)
        event_user(0)
}


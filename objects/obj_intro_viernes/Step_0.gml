t++
var _f = t
var _px = puerta_x

// ---------- Luigi: corre hacia el logo (se mueve la cámara), luego sale corriendo y vuelve el último ----------
if (_f < 180)       { lx = 92; lspr = spr_luigi_small_run; ldir = 1 }   // corre sin moverse: la "cámara" le sigue
else if (_f < 528)  { lx = 92; lspr = spr_luigi_small_idle; ldir = 1 }
else if (_f < 540)  { lx = 92; lspr = spr_luigi_small_idle; ldir = -1 }
else if (_f < 1160) { lx = max(92 - (_f - 540) * 2.5, -80 - vx); lspr = spr_luigi_small_run; ldir = -1 }
else if (lx < _px)  { lx = min(-8 - vx + (_f - 1160) * 2.5 * vmas, _px); lspr = spr_luigi_small_run; ldir = 1 }
else                { lx = _px; lspr = spr_luigi_small_idle; ldir = 1 }
if (_f >= 1350) lvis = 0
if (lspr == spr_luigi_small_run) lfr += 0.3
else if (lspr == spr_luigi_small_walk) lfr += 0.12
else lfr = 0

// ---------- Mario, Toad azul y Toadette: llegan con la puerta (se mueve la cámara, ellos están quietos) ----------
// la puerta llega con el logo (la cámara sigue a Luigi); el grupo entra andando cuando la cámara ya se ha parado
pdesl = (288 + vx) * clamp(1 - (_f - 96) / 84, 0, 1)
if (_f < 180) desliza = 180 + vx
else desliza = max(desliza - (180 + vx) / 120, 0)
if (desliza > 0)
{
    mspr = spr_mario_small_walk; bspr = spr_toad_small_walk; espr = spr_toadette_small_walk
    mdir = -1; bdir = -1; edir = -1
}
else if (_f < 564)
{
    mspr = spr_mario_small_idle; bspr = spr_toad_small_idle; espr = spr_toadette_small_idle
    mdir = -1; bdir = -1; edir = -1
    if (_f >= 336 && _f < 360) mdir = 1                       // Mario mira un momento hacia la puerta
}
else if (_f < 780)
{
    // salen corriendo detrás de Luigi
    mx = max(mx - 2.2, -40 - vx); bx = max(bx - 2.2, -40 - vx); ex = max(ex - 2.2, -40 - vx)
    mspr = spr_mario_small_run; bspr = spr_toad_small_run; espr = spr_toadette_small_run
    mdir = -1; bdir = -1; edir = -1
}
else
{
    if (_f == 780) { mx = -8 - vx; bx = -64 - vx; ex = -92 - vx }
    mdir = 1; bdir = 1; edir = 1
    // Mario vuelve corriendo con la llave y se para en la puerta
    if (mx < _px) { mx = min(mx + 2.2 * vmas, _px); mspr = spr_mario_small_run }
    else mspr = spr_mario_small_idle
    // Toad y Toadette esperan detrás y luego entran andando
    if (_f < 1052)
    {
        if (bx < _px - 30) { bx = min(bx + 2.2 * vmas, _px - 30); bspr = spr_toad_small_run } else bspr = spr_toad_small_idle
        if (ex < _px - 56) { ex = min(ex + 2.2 * vmas, _px - 56); espr = spr_toadette_small_run } else espr = spr_toadette_small_idle
    }
    else
    {
        if (bx < _px) { bx = min(bx + 1, _px); bspr = spr_toad_small_walk } else { bspr = spr_toad_small_idle; if (bvis == 1) bvis = 2 }
        if (ex < _px) { ex = min(ex + 1, _px); espr = spr_toadette_small_walk } else { espr = spr_toadette_small_idle; if (evis == 1) evis = 2 }
    }
    if (_f >= 1040) mvis = 0
    if (bvis >= 2) bvis++
    if (evis >= 2) evis++
    if (bvis > 8) bvis = 0
    if (evis > 8) evis = 0
}
if (mspr == spr_mario_small_run) mfr += 0.3; else if (mspr == spr_mario_small_walk) mfr += 0.12; else mfr = 0
if (bspr == spr_toad_small_run) bfr += 0.3; else if (bspr == spr_toad_small_walk) bfr += 0.12; else bfr = 0
if (espr == spr_toadette_small_run) efr += 0.3; else if (espr == spr_toadette_small_walk) efr += 0.12; else efr = 0

// ---------- Llave ----------
kfr += 0.25
var _tx, _ty = 147 + sin(t * 0.1) * 2
if (_f < 780) _tx = lx - 30 * ldir
else if (_f < 920) _tx = mx - 28
else { _tx = _px - 8; _ty = 160 }
if (_f == 780) kx = mx - 28
kx += (_tx - kx) * 0.12
ky += (_ty - ky) * 0.2
if (_f == 932)
{
    kvis = 0
    llave_puerta = 0
    snd3dw_play(snd_doorlock_open, 0, false)
}
if (llave_puerta >= 0) { llave_puerta += 0.3; if (llave_puerta >= sprite_get_number(spr_in5_doorlock_anim_key)) llave_puerta = -1 }

// ---------- Puerta ----------
if (_f == 952) { pspr = spr_in5_doorlock_unlock; pfr = 0; pvel = 0; brillo = 0 }
if (_f == 980 || _f == 1290) { pspr = spr_in5_doorlock_unlock; pfr = 0; pvel = 0.15; snd3dw_play(snd_door, 0, false) }
if (_f == 1150 || _f == 1370) { pspr = spr_in5_doorlock_unlock_close; pfr = 0; pvel = 0.2; snd3dw_play(snd_door_close, 0, false) }
pfr += pvel
if (pfr > sprite_get_number(pspr) - 1)
{
    if (pspr == spr_in5_doorlock_anim) pfr = 0
    else pfr = sprite_get_number(pspr) - 1
    pvel = 0
}
if (brillo >= 0) { brillo += 0.3; if (brillo >= sprite_get_number(spr_sparkles_door)) brillo = -1 }

// ---------- Golpes fuera de la pantalla ----------
if (_f == 712 || _f == 737 || _f == 762) snd3dw_play(snd_kick, 0, false)

// ---------- Logo: llega desde la derecha como si Luigi corriera hacia él; la caja WORLD ENGINE sale al final ----------
with (obj_intro_controller)
{
    x = other.cam_x + (288 + other.vx) * clamp(1 - (_f - 96) / 84, 0, 1)
    y = other.cam_y
    if (_f == 180) date = 1
    if (_f == 1420)
    {
        we_ver = 1
        we_esc = 0
        snd3dw_play(snd_SMM_intro, 0, false)
        with (obj_persistent)
            alarm[4] = 240   // 4 s: el audio "Super Mario Maker" dura 3,8
    }
    if (we_ver == 1 && we_esc < 1) we_esc = min(we_esc + 0.12, 1)
}

// ---------- Círculo del principio ----------
if (_f < 12) radio = 36 * _f / 12
else if (_f < 96) radio = 36
else radio = 36 + (_f - 96) * 40

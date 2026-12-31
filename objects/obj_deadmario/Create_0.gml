// Multijugador: si quedan otros Marios vivos no se reinicia el nivel (el jugador reaparece)
if (mj_muerte()) { instance_destroy(id, false); exit }
if (room == rm_guardabot_play && global.nm_play == 1) est_suma("deaths")   // para la ficha
jug_marcar()   // multijugador: de qué jugador es
sprite_index = scr_mariodead()
if (vuelta_es()) depth = -12   // se le da la vuelta con el nivel
image_speed = 0
dead_lava = 0
if (global.apariencia == 3)
    snd3dw_play(scr_NSMBU_snd_dead(global.dead_type), 0, false)
else
    snd3dw_play(scr_snd_dead(), 1, false)
global.dead_type = 0
if (global.powerup == -50)
{
    snd3dw_stop(obj_levelmanager.levelmusic)
    with (obj_levelmanager)
    {
        levelmusic = levelmusic_temp
        levelmusic_temp = 0
    }
}
with (obj_levelmanager)
{
    event_user(3)
    alarm[2] = 0
    alarm[10] = 1
    speed = 0
}
snd3dw_stop(scr_snd_starman())
snd3dw_stop(scr_music_link())
snd3dw_stop(snd_n64)
snd3dw_stop(scr_snd_skid())
snd3dw_stop(snd_pmeter)
snd3dw_stop(snd_NSMBU_vine_up)
snd3dw_stop(snd_clown_damage)
snd3dw_stop(snd_SMB3_clown_damage)
snd3dw_stop(snd_SMB3_clown_fire_charge)
snd3dw_stop(snd_clown_fire_charge)
snd3dw_stop(snd_NSMBU_clown_fly)
snd3dw_stop(snd_NSMBU_clown_charge_start)
snd3dw_stop(snd_NSMBU_clown_charge_end)
if (global.checkpointroom == -4 || obj_levelmanager.pink_coins_draw == 0)
{
    with (obj_levelmanager)
        pink_coins_draw = 1
    global.pinkcoins_count = 0
    global.pink_coins = 0
    global.pink_coin1_x = 0
    global.pink_coin1_y = 0
    global.pink_coin2_x = 0
    global.pink_coin2_y = 0
    global.pink_coin3_x = 0
    global.pink_coin3_y = 0
    global.pink_coin4_x = 0
    global.pink_coin4_y = 0
    global.pink_coin5_x = 0
    global.pink_coin5_y = 0
    global.pink_coin6_x = 0
    global.pink_coin6_y = 0
    global.pink_coin7_x = 0
    global.pink_coin7_y = 0
    global.pink_coin8_x = 0
    global.pink_coin8_y = 0
    global.pink_coin9_x = 0
    global.pink_coin9_y = 0
    global.pink_coin10_x = 0
    global.pink_coin10_y = 0
}
if (global.checkpointroom != -4 && instance_exists(obj_checkpoint) && obj_levelmanager.pink_coins_draw == 1 && global.pink_coins != 0)
{
    with (obj_checkpoint)
        global.pink_coins = pink_coins
}
url = ""
global.n64_music = 0
global.smm2_mus = 0
global.smm2_pide = 0
global.boss_music = 0
global.bowser_obj = 0
global.bonus_music = 0
global.bonus_obj = 0
global.ef_repeat = 0
timeup = 0
direct = 1
anim_dead2 = 0
global.died = 1
global.powerup = 0
if (global.apariencia == 3)
{
    image_speed = 1
    alarm[0] = 40
}
else
{
    image_speed = 0
    alarm[0] = 30
}


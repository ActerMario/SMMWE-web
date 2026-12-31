// Lo que varios objetos hacen exactamente igual: una sola copia (sus eventos solo llaman a esto)

// (obj_1up_res, obj_SMB2_mushroom_res, obj_bobomb_ready_res, obj_coin_res, obj_donut_res, obj_egg_red_res, obj_fireflower_res, obj_frogsuit_res, obj_goomba_b_res, obj_goomba_res, obj_goombrat_b_res, obj_goombrat_res, obj_hen_mushroom_res, obj_lakitu_res, obj_link_res, obj_mushroom_res, obj_plant_fire_res, obj_pplant_res, obj_rock_res, obj_spring_land_res, obj_spring_res, obj_star_res, obj_superflower_res)
function comun_1up_res_Other_14() {
	if (wings == 0)
	{
	    snd3dw_play(snd_agregar_wings, 0, false)
	    wings = 1
	}
	else
	{
	    snd3dw_play(snd_remove_wings, 0, false)
	    with (instance_create((x + 17), (y + 8), obj_wings_dead))
	        direct = -1
	    with (instance_create((x - 3), (y + 8), obj_wings_dead))
	    {
	        sprite_index = spr_wings_dead2
	        direct = -1
	    }
	    wings = 0
	}
}

// (obj_NSMBU_boomboom, obj_NSMBU_boomboom_b)
function comun_NSMBU_boomboom_Create_0() {
	hardness = 0
	stomp = 4
	edible = 2
	direct = -1
	polvo = 0
	ready = 0
	inv = 0
	fly = 0
	hitpoints = 3
	firehitpoints = 14
	increment = 1
	wings = 0
	w_wings = 0
	paracaidas = 0
	apilar = 0
	innave = 0
	dead_h = 0
	key = 0
	cooldown = 0
	grito = 0
	swimming = 0
	image_speed = 0.5
	if ((!instance_exists(obj_mario)) || obj_mario.x < x)
	    hspeed = -1
	else
	    hspeed = 1
	alarm[10] = 80
}

// (obj_NSMBU_charginchuck, obj_charginchuck)
function comun_NSMBU_charginchuck_Other_10() {
	imdead = instance_create(x, y, obj_enemy_dead)
	imdead.direct = direct
	imdead.sprite_index = s_charginchuck_walk
	imdead.image_speed = 0.3
	if (dead_h == 0)
	{
	    if (other.hspeed == 0)
	    {
	        if ((other.bbox_left + (bbox_right / 2)) < (bbox_left + (bbox_right / 2)))
	            imdead.hspeed = 1
	        else if ((other.bbox_left + (bbox_right / 2)) > (bbox_left + (bbox_right / 2)))
	            imdead.hspeed = -1
	    }
	    else if (other.hspeed > 0)
	        imdead.hspeed = 1
	    else if (other.hspeed < 0)
	        imdead.hspeed = -1
	}
	else
	{
	    imdead.hspeed = 0
	    with (instance_create(imdead.x, (imdead.y - 5), obj_smoke))
	        sprite_index = spr_spinthump
	}
	instance_destroy()
}

// (obj_SMB2_mushroom, obj_mushroom)
function comun_SMB2_mushroom_Alarm_10() {
	if (wings == 1 && paracaidas == 0)
	{
	    hspeed = (0.5 * direct)
	    vspeed = -0.5
	}
	else if (paracaidas == 1)
	    hspeed = -0.6
	else if (paracaidas == 0)
	{
	    if (vspeed < 0 || collision_rectangle(bbox_left, (bbox_bottom - 1), bbox_right, (bbox_bottom + 1), obj_solidtop, 0, 0) || collision_rectangle(bbox_left, (bbox_bottom - 1), bbox_right, (bbox_bottom + 1), obj_physicssolid, 0, 0) || rampa_debajo())
	    {
	        if (global.modo_noche == 1)
	        {
	            if ((!instance_exists(obj_mario)) || obj_mario.x < x)
	                hspeed = (1 - (0.5 * swimming))
	            else
	                hspeed = (-((1 - (0.5 * swimming))))
	        }
	        else
	            hspeed = (1 - (0.5 * swimming))
	    }
	    else
	        alarm[10] = 2
	}
}

// (obj_SMB2_mushroom, obj_mushroom)
function comun_SMB2_mushroom_Collision_obj_blockparent() {
	if (other.vspeed < 0 && other.y < (other.ystart - 2) && bbox_bottom < (other.yprevious + 5) && wings == 0)
	{
	    if (collision_rectangle(bbox_left, (bbox_top - 1), bbox_right, bbox_top, obj_solid, 1, 0) || collision_rectangle(bbox_left, (bbox_top - 1), bbox_right, bbox_top, obj_physicssolid, 1, 0) || collision_rectangle(bbox_left, (bbox_top - 1), bbox_right, bbox_top, obj_bullebill_base, 1, 0) || collision_rectangle(bbox_left, (bbox_top - 1), bbox_right, bbox_top, obj_onewaygate_bottom, 1, 0))
	    {
	        with (instance_create(x, y, obj_smoke))
	        {
	            if (global.apariencia == 3)
	                sprite_index = spr_NSMBU_smoke_flag
	        }
	        instance_destroy()
	    }
	    else
	    {
	        if (global.bg_level == "underwater" || (global.bg_level == "sky" && global.modo_noche == 1) || (global.bg_level == "airship" && global.modo_noche == 1))
	            vspeed = -1.8
	        else
	            vspeed = -3
	        if (hspeed == 0)
	            hspeed = 1
	        else if ((x + (sprite_width / 2)) > (other.x + (sprite_width / 2)))
	            hspeed = 1
	        else if ((x + (sprite_width / 2)) < (other.x + (sprite_width / 2)))
	            hspeed = -1
	    }
	}
	else if (other.vspeed > 0 && other.bbox_bottom < (bbox_top + 4) && vspeed == 0 && gravity == 0)
	{
	    instance_create(x, y, obj_smoke)
	    instance_destroy()
	}
}

// (obj_angrysun_res, obj_night_change)
function comun_angrysun_res_Other_13() {
	///@description Create lava or delete it
	if (global.bg_level == "mountain"
	&& global.modo_noche == 1){
	if instance_exists(obj_lava_water) {
		with (obj_lava_water)
			instance_destroy()
	}
	with (instance_create(camera_get_view_x(view_get_camera(0)), (room_height - 4), obj_lava_water)){
		switch global.apariencia
		{
		case 0:
			sprite_index = spr_SMB_lava
			break
		case 1:
			sprite_index = spr_SMB3_lava
			break
		case 2:
			sprite_index = spr_lava
			break
		case 3:
			sprite_index = spr_NSMBU_lava
			break
		}     
	}
	}
	else if global.bg_level != "castle"
	&& global.bg_level != "beach"
	&& global.bg_level != "forest"{
	if instance_exists(obj_lava_water) {
		with (obj_lava_water)
			instance_destroy()
	}
	}
}

// (obj_autoavance, obj_bg_selection)
function comun_autoavance_Mouse_4() {
	if (menu_tapa(depth)) exit   // hay un menú abierto delante
	if (image_speed == 0 && image_index == 4 && mouse_x > ((camera_get_view_x(view_get_camera(0)) - global.vdx) + 201) && mouse_x < ((camera_get_view_x(view_get_camera(0)) - global.vdx) + 212) && mouse_y > ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 40) && mouse_y < ((camera_get_view_y(view_get_camera(0)) - global.vdy) + 50))
	{
	    snd3dw_play(snd_panel_close, 0, false)
	    event_user(0)
	}
}

// (obj_big_pplant, obj_piranhaplant, obj_plant_fire)
function comun_big_pplant_Other_11() {
	// Pisada (solo pasa en 3D World, con stomp = 0): la planta se queda aplastada en el sitio un momento
	// (obj_stomped, como los enemigos pisados) y desaparece; no sale volando
	var _esc = 0.35
	with (instance_create(x, y, obj_stomped))
	{
	    sprite_index = other.sprite_index
	    image_index = other.image_index
	    image_angle = variable_instance_exists(other, "rotacion") ? other.rotacion : 0
	    direct = variable_instance_exists(other, "direct") ? other.direct : 1
	    direct2 = _esc
	    // Escala desde el origen del sprite: se baja para que siga apoyada donde estaba su base
	    y = other.bbox_bottom + 1 - (sprite_get_height(sprite_index) - sprite_get_yoffset(sprite_index)) * _esc
	    depth = other.depth
	}
	instance_destroy()
}

// (obj_big_pplant_b_res, obj_big_pplant_res)
function comun_big_pplant_b_res_Draw_0() {
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) || outside_view())
	    exit
	if (drag == 1)
	    rejilla_pinta(grid_selected, drop_lock, x, y, 1, 1, 0, c_white, 1)
	else if (mouse_up == 1 && global.cursor == 0)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	if (paracaidas == 1)
	    draw_sprite_ext(p_sprite, global.apariencia, (x_draw + para_x), (y_draw - para_y), s_scalex, s_scaley, 1, c_white, m_alpha)
	switch inup
	{
	    case 1:
	        draw_sprite_ext(sprite_index, image_index, x_draw, (y_draw + 16), 1, -1, 0, c_white, m_alpha)
	        break
	    case 2:
	        draw_sprite_ext(sprite_index, image_index, (x_draw + 16), y_draw, 1, 1, 270, c_white, m_alpha)
	        break
	    case 3:
	        draw_sprite_ext(sprite_index, image_index, x_draw, (y_draw + 16), 1, 1, 90, c_white, m_alpha)
	        break
	    default:
	        draw_sprite_ext(sprite_index, image_index, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)
	}

	if (wings == 1)
	    draw_sprite_ext(w_sprite, global.apariencia, (x_draw + wings_x), (y_draw - wings_y), s_scalex, s_scaley, 1, c_white, m_alpha)
	if (mouse_up == 1 && drag == 0 && global.cursor == 2)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	bal_fin()
}

// (obj_billbanzai_red_res, obj_billbanzai_res)
function comun_billbanzai_red_res_Draw_0() {
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
	    exit
	if (drag == 1)
	    rejilla_pinta(grid_selected, drop_lock, x, y, image_xscale, image_yscale, 0, c_white, 1)
	else if (mouse_up == 1 && global.cursor == 0)
	    rejilla_pinta(grid_selected, 0, x, y, image_xscale, image_yscale, 0, c_white, 1)
	draw_sprite_ext(sprite_index, image_index, x_draw, y_draw, 1, s_scaley, rotacion, c_white, 1)
	if (drag == 0)
	    draw_sprite_ext(spr_button_change, 0, x, y, 1, 1, rotacion, c_white, 1)
	if (mouse_up == 1 && drag == 0 && global.cursor == 2)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	bal_fin()
}

// (obj_block_hidden, obj_block_hidden)
function comun_block_hidden_Collision_obj_shell() {
	if (other.vspeed < 0 && other.bbox_top > (bbox_bottom + other.vspeed))
	{
	    with (instance_create(x, y, obj_block))
	    {
	        if (global.apariencia == 1)
	            sprite_index = spr_SMB3_block_hidden
	        else if (global.apariencia == 2)
	            sprite_index = spr_qblock_empty
	        ready = 1
	        vspeed = -2
	        alarm[0] = 4
	        sprout = other.sprout
	        event_user(0)
	    }
	    instance_destroy()
	}
}

// (obj_block_hidden_res, obj_block_res)
function comun_block_hidden_res_Collision_obj_parent_resource() {
	if (other.object_index == obj_mushroom_res || other.object_index == obj_SMB2_mushroom_res || other.object_index == obj_fireflower_res || other.object_index == obj_superflower_res || other.object_index == obj_hen_mushroom_res || other.object_index == obj_frogsuit_res || other.object_index == obj_cap_res || other.object_index == obj_1up_res || other.object_index == obj_star_res || other.object_index == obj_egg_res || other.object_index == obj_egg_red_res || other.object_index == obj_vine_res || other.object_index == obj_coin_res || other.object_index == obj_spring_res || other.object_index == obj_pswitch_res || other.object_index == obj_spring_land_res || other.object_index == obj_pow_res || other.object_index == obj_clown_res || other.object_index == obj_clown_fire_res || other.object_index == obj_buzzy_shell_res || other.object_index == obj_spiny_shell_res || other.object_index == obj_shell_drybones_res || other.object_index == obj_key_res || other.object_index == obj_koopa_res || other.object_index == obj_koopa_red_res || other.object_index == obj_buzzybeetle_res || other.object_index == obj_spiny_res || other.object_index == obj_cheepcheep_res || other.object_index == obj_cheepcheep2_res || other.object_index == obj_goomba_res || other.object_index == obj_goombrat_res || other.object_index == obj_bobomb_res || other.object_index == obj_bobomb_ready_res || other.object_index == obj_hammerbro_res || other.object_index == obj_boo_res || other.object_index == obj_muncher_res || other.object_index == obj_monty_res || other.object_index == obj_pplant_res || other.object_index == obj_drybones_res || other.object_index == obj_plant_fire_res || other.object_index == obj_sledgebro || other.object_index == obj_podoboo_res)
	{
	    if (drag == 0 && other.drag == 0)
	    {
	        snd3dw_play(snd_colocar_item_bloque, 0, false)
	        sprout = scr_sprite_get_constant_res(other.sprite_index)
	        wings = 0
	        progresivo = 0
	        with (other.id)
	        {
	            if (variable_instance_exists(object_index, "wings") && wings == 1)
	                other.wings = 1
	        }
	        if (other.object_index == obj_fireflower_res || other.object_index == obj_superflower_res || other.object_index == obj_frogsuit_res || other.object_index == obj_hen_mushroom_res || other.object_index == obj_cap_res)
	            progresivo = other.progresivo
	        with (other.id)
	            instance_destroy()
	    }
	}
}

// (obj_block_hidden_res, obj_block_res, obj_noteblock_res, obj_qblock_res)
function comun_block_hidden_res_Draw_0() {
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) || outside_view())
	    exit
	if (drag == 1)
	    rejilla_pinta(grid_selected, drop_lock, x, y, 1, 1, 0, c_white, 1)
	else if (mouse_up == 1 && global.cursor == 0)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	draw_sprite_ext(sprite_index, image_index, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, 1)
	if (sprout != 0)
	    draw_sprite(spr_icon_hidden, 0, x_draw, y_draw)
	if (mouse_up == 1 && drag == 0 && global.cursor == 2)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	bal_fin()
}

// (obj_bobomb_res, obj_mechakoopa_res)
function comun_bobomb_res_Other_11() {
	with (instance_create(x, y, obj_smoke))
	{
	    sprite_index = spr_effect_transform
	    image_speed = 0.3
	}
	global.bobomb = 1
	with (instance_create(x, y, obj_bobomb_ready_res))
	{
	    wings = other.wings
	    paracaidas = other.paracaidas
	}
	if instance_exists(obj_card_item)
	{
	    with (obj_card_item)
	    {
	        if (obj == obj_bobomb_res)
	        {
	            obj = obj_bobomb_ready_res
	            obj_draw = 27
	        }
	    }
	}
	instance_destroy()
}

// (obj_bobomb_res, obj_muncher_b_res)
function comun_bobomb_res_Step_2() {
	var dark;
	if (obj_levelmanager.editor == 1)
	{
	    if (global.bg_level == "castle" || global.bg_level == "ghost" || global.bg_level == "underground" || global.modo_noche == 1)
	        dark = 1
	    else
	        dark = 0
	    switch global.apariencia
	    {
	        case 0:
	            if (dark == 1)
	                image_index = 1
	            else
	                image_index = 0
	            break
	        case 1:
	            if (dark == 1)
	                image_index = 3
	            else
	                image_index = 2
	            break
	        case 2:
	            image_index = 4
	            break
	        case 3:
	            image_index = 5
	            break
	    }

	}
}

// (obj_bones_yoshi, obj_bones_yoshi_one)
function comun_bones_yoshi_Collision_obj_enemyparent() {
	if (other.hardness < 99 && obj_levelmanager.editor == 0 && other.object_index != obj_grinder && other.object_index != obj_thwomp && other.object_index != obj_banzaibill && other.object_index != obj_podoboo && other.object_index != obj_boo && other.object_index != obj_thwomp)
	{
	    snd3dw_play(snd_kick, 0, false)
	    with (instance_create(other.x, other.y, obj_score))
	        event_user(0)
	    with (other.id)
	        event_user(0)
	    event_user(0)
	}
	else
	{
	    snd3dw_play(snd_kick, 0, false)
	    event_user(0)
	}
}

// (obj_bones_yoshi, obj_bones_yoshi_one)
function comun_bones_yoshi_Other_10() {
	imdead = instance_create(other.x, other.y, obj_enemy_dead)
	imdead.girar = 1
	imdead.sprite_index = sprite_index
	if (other.hspeed == 0)
	{
	    if ((other.bbox_left + (bbox_right / 2)) < (bbox_left + (bbox_right / 2)))
	        imdead.hspeed = 1
	    else if ((other.bbox_left + (bbox_right / 2)) > (bbox_left + (bbox_right / 2)))
	        imdead.hspeed = -1
	}
	else if (other.hspeed > 0)
	    imdead.hspeed = 1
	else if (other.hspeed < 0)
	    imdead.hspeed = -1
	with (other.id)
	    instance_destroy()
}

// (obj_bonybeetle, obj_drybones)
function comun_bonybeetle_Draw_0() {
	if (paracaidas == 1)
	    draw_sprite_ext(spr_paracaidas, global.apariencia, (x - (3 * direct)), (y + para_y), 1, 1, image_angle, c_white, 1)
	draw_sprite_ext(sprite_index, image_index, suave(x), y, direct, image_yscale, 0, c_white, 1)
	if (wings == 1)
	    draw_sprite_ext(sprite_wings, wings_anim, (x - (9 * direct)), (y - 25), direct, 1, 0, c_white, 1)
}

// (obj_bonybeetle_b_res, obj_bonybeetle_res)
function comun_bonybeetle_b_res_Draw_0() {
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
	    exit
	if (drag == 1)
	{
	    if (drop_lock == 1)
	        rejilla_pinta(grid_selected, 1, (floor((mouse_x / 16)) * 16), (floor((mouse_y / 16)) * 16), 1, 1, 0, c_white, 1)
	    else
	        rejilla_pinta(grid_selected, 0, (floor((mouse_x / 16)) * 16), (floor((mouse_y / 16)) * 16), 1, 1, 0, c_white, 1)
	}
	else if (mouse_up == 1 && global.cursor == 0)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	if (paracaidas == 1)
	    draw_sprite_ext(p_sprite, global.apariencia, (x_draw + para_x), (y_draw - para_y), s_scalex, s_scaley, 1, c_white, m_alpha)
	draw_sprite_ext(sprite_index, image_index, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)
	if (wings == 1)
	    draw_sprite_ext(w_sprite, global.apariencia, (x_draw + wings_x), (y_draw - wings_y), s_scalex, s_scaley, 1, c_white, m_alpha)
	if (mouse_up == 1 && drag == 0 && global.cursor == 2)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	bal_fin()
}

// (obj_bossparent, obj_bossparent)
function comun_bossparent_Collision_obj_fireball() {
	if (hardness < 2 && ready == 0)
	{
	    event_user(15)
	    firehitpoints--
	    cooldown = 6
	    if (firehitpoints <= 0)
	    {
	        if (object_index == obj_bowserjr || object_index == obj_NSMBU_bowserjr)
	        {
	            firehitpoints = 5
	            event_user(1)
	        }
	        else if (object_index == obj_boomboom || object_index == obj_NSMBU_boomboom || object_index == obj_boomboom_b || object_index == obj_NSMBU_boomboom_b)
	        {
	            firehitpoints = 10
	            event_user(1)
	        }
	        else
	            event_user(0)
	    }
	    with (other.id)
	        event_user(0)
	}
}

// (obj_bossparent, obj_bossparent)
function comun_bossparent_Collision_obj_snow_ball_held() {
	if (hardness < 2)
	{
	    event_user(15)
	    firehitpoints -= 5
	    cooldown = 6
	    if (firehitpoints <= 0)
	    {
	        if (object_index == obj_bowserjr || object_index == obj_NSMBU_bowserjr)
	        {
	            firehitpoints = 5
	            event_user(1)
	        }
	        else if (object_index == obj_boomboom || object_index == obj_NSMBU_boomboom || object_index == obj_boomboom_b || object_index == obj_NSMBU_boomboom_b)
	        {
	            firehitpoints = 10
	            event_user(1)
	        }
	        else
	            event_user(0)
	    }
	    with (other.id)
	        event_user(0)
	}
}

// (obj_brickhelmet, obj_helmet)
function comun_brickhelmet_Other_19() {
	if instance_exists(obj_mario)
	{
	    if (global.apariencia == 0)
	    {
	        if instance_exists(obj_kuriboshoe)
	        {
	            var off = obj_kuriboshoe.offset
	            if (global.powerup == 0 || global.powerup == -85)
	            {
	                if (obj_mario.isduck == 1)
	                    pos_y = 12
	                else
	                    pos_y = (9 - off)
	            }
	            else if (global.powerup == -77)
	            {
	                if (obj_mario.isduck == 1)
	                    pos_y = -8
	                else
	                    pos_y = (-14 - off)
	            }
	            else if (obj_mario.isduck == 1)
	                pos_y = 11
	            else
	                pos_y = (7 - off)
	        }
	        else if instance_exists(obj_kuribo_drybones)
	        {
	            off = obj_kuribo_drybones.offset
	            if (global.powerup == 0 || global.powerup == -85)
	            {
	                if (obj_mario.isduck == 1)
	                    pos_y = 12
	                else
	                    pos_y = (10 - off)
	            }
	            else if (obj_mario.isduck == 1)
	                pos_y = 10
	            else
	                pos_y = (7 - off)
	        }
	        else if (global.powerup == 0 || global.powerup == -85)
	        {
	            if (obj_mario.isduck == 1)
	                pos_y = 19
	            else
	                pos_y = 16
	        }
	        else if (global.powerup == -78)
	        {
	            if (obj_mario.isduck == 1)
	                pos_y = 13
	            else
	                pos_y = 0
	        }
	        else if (global.powerup == -77)
	        {
	            if (obj_mario.isduck == 1)
	                pos_y = 8
	            else
	                pos_y = 0
	        }
	        else if (obj_mario.isduck == 1)
	            pos_y = 11
	        else
	            pos_y = 2
	    }
	    else if (global.apariencia == 1)
	    {
	        if instance_exists(obj_kuriboshoe)
	        {
	            off = obj_kuriboshoe.offset
	            if (global.powerup == 0)
	            {
	                if (obj_mario.isduck == 1)
	                    pos_y = 12
	                else
	                    pos_y = (9 - off)
	            }
	            else if (obj_mario.isduck == 1)
	                pos_y = 12
	            else
	                pos_y = (8 - off)
	        }
	        else if instance_exists(obj_kuribo_drybones)
	        {
	            off = obj_kuribo_drybones.offset
	            if (global.powerup == 0)
	            {
	                if (obj_mario.isduck == 1)
	                    pos_y = 11
	                else
	                    pos_y = (9 - off)
	            }
	            else if (obj_mario.isduck == 1)
	                pos_y = 10
	            else
	                pos_y = (5 - off)
	        }
	        else if (global.powerup == 0)
	        {
	            if (obj_mario.isduck == 1)
	                pos_y = 20
	            else
	                pos_y = 17
	        }
	        else if (obj_mario.isduck == 1)
	            pos_y = 17
	        else
	            pos_y = 8
	    }
	    else if (global.apariencia == 2)
	    {
	        if instance_exists(obj_kuribo_drybones)
	        {
	            if (obj_mario.state == 0)
	                off = obj_kuribo_drybones.offset
	            else
	                off = (obj_kuribo_drybones.offset - 2)
	            if (global.powerup == 0)
	            {
	                if (obj_mario.isduck == 1)
	                    pos_y = 11
	                else
	                    pos_y = (9 - off)
	            }
	            else if (obj_mario.isduck == 1)
	                pos_y = 10
	            else
	                pos_y = (7 - off)
	        }
	        else if instance_exists(obj_yoshi2)
	        {
	            if obj_yoshi2.licking
	            {
	                if (obj_yoshi2.jumping == 0)
	                {
	                    if (global.powerup == 0)
	                        pos_y = 8
	                    else
	                        pos_y = 3
	                }
	                else if (obj_yoshi2.locked == 2)
	                {
	                    if (global.powerup == 0)
	                        pos_y = 9
	                    else
	                        pos_y = 3
	                }
	                else if (global.powerup == 0)
	                    pos_y = 4
	                else
	                    pos_y = -1
	            }
	            else if (global.powerup == 0)
	            {
	                if (obj_mario.isduck == 1)
	                    pos_y = 13
	                else
	                    pos_y = 3
	            }
	            else if (obj_mario.isduck == 1)
	                pos_y = 10
	            else
	                pos_y = -1
	        }
	        else if (global.powerup == 0)
	        {
	            if ((obj_mario.isup == 1 || obj_mario.isuphold == 1) && obj_mario.state == 0)
	                pos_y = 15
	            else if (obj_mario.isduckhold == 1)
	                pos_y = 18
	            else if (obj_mario.isduck == 1)
	                pos_y = 20
	            else
	                pos_y = 14
	        }
	        else if ((obj_mario.isup == 1 || obj_mario.isuphold == 1) && obj_mario.state == 0)
	            pos_y = 11
	        else if (obj_mario.isduckhold == 1)
	            pos_y = 15
	        else if (obj_mario.isduck == 1)
	            pos_y = 19
	        else
	            pos_y = 8
	    }
	}
}

// (obj_brickhelmet, obj_helmet)
function comun_brickhelmet_Other_22() {
	if instance_exists(obj_doormario)
	    fallow = obj_doormario
	else if instance_exists(obj_doormario_exit)
	    fallow = obj_doormario_exit
	else if instance_exists(obj_player_warp)
	    fallow = obj_player_warp
	else if instance_exists(obj_player_goal_parent)
	    fallow = obj_player_goal_parent
}

// (obj_brickhelmet, obj_helmet)
function comun_brickhelmet_Other_23() {
	if instance_exists(fallow)
	{
	    if (fallow == obj_player_goal_smw && fallow.pose == 1)
	        visible = false
	    if (global.apariencia == 0)
	    {
	        if instance_exists(obj_kuriboshoe)
	        {
	            var off = obj_kuriboshoe.offset
	            if (global.powerup == 0 || global.powerup == -85)
	                pos_y = (9 - off)
	            else if (global.powerup == -77)
	                pos_y = (-14 - off)
	            else
	                pos_y = (7 - off)
	        }
	        else if instance_exists(obj_kuribo_drybones)
	        {
	            off = obj_kuribo_drybones.offset
	            if (global.powerup == 0 || global.powerup == -85)
	                pos_y = (10 - off)
	            else
	                pos_y = (7 - off)
	        }
	        else if (global.powerup == 0 || global.powerup == -85)
	            pos_y = 16
	        else if (global.powerup == -78)
	            pos_y = 0
	        else if (global.powerup == -77)
	            pos_y = 0
	        else
	            pos_y = 2
	    }
	    else if (global.apariencia == 1)
	    {
	        if instance_exists(obj_kuriboshoe)
	        {
	            off = obj_kuriboshoe.offset
	            if (global.powerup == 0)
	                pos_y = (9 - off)
	            else
	                pos_y = (8 - off)
	        }
	        else if instance_exists(obj_kuribo_drybones)
	        {
	            off = obj_kuribo_drybones.offset
	            if (global.powerup == 0)
	                pos_y = (9 - off)
	            else
	                pos_y = (5 - off)
	        }
	        else if (global.powerup == 0)
	            pos_y = 17
	        else
	            pos_y = 8
	    }
	    else if (global.apariencia == 2)
	    {
	        if instance_exists(obj_kuribo_drybones)
	        {
	            if (fallow.hspeed == 0)
	                off = obj_kuribo_drybones.offset
	            else
	                off = (obj_kuribo_drybones.offset - 2)
	            if (global.powerup == 0)
	                pos_y = (9 - off)
	            else
	                pos_y = (7 - off)
	        }
	        else if instance_exists(obj_yoshi2)
	        {
	            if (global.powerup == 0)
	                pos_y = 3
	            else
	                pos_y = -1
	        }
	        else if (global.powerup == 0)
	        {
	            if (fallow.sprite_index == scr_marioduck())
	                pos_y = 21
	            else
	                pos_y = 15
	        }
	        else if (fallow.sprite_index == scr_marioduck())
	            pos_y = 20
	        else
	            pos_y = 9
	    }
	}
}

// (obj_btn_header_1, obj_btn_header_2, obj_btn_header_3, obj_btn_header_4)
function comun_btn_header_1_Draw_0() {
	if (rueda_moviendo() && rueda_seccion(obj_panel_expand.rde) != rueda_seccion(obj_panel_expand.ra)) exit   // los dibuja obj_header
	if (global.hd) draw_sprite_ext(sprite_index, image_index, x, y + 2, image_xscale, image_yscale, 0, c_black, 0.22)   // sombra de la 5.0.0
	draw_self();
	if (effect_hover == 1){
	    anim += 0.3
	    scr_anim_hover(x, y, anim, 2)
	}
}

// (obj_bullebill_base, obj_physicssolid)
function comun_bullebill_base_Collision_obj_bossparent() {
	if (other.visible == true)
	{
	    if ((bbox_bottom - vspeed) < (other.bbox_top + 2) && vspeed > 0 && vspeed != 0)
	        other.y += vspeed
	    if ((bbox_bottom - vspeed) < (other.bbox_top + 1) && vspeed > 0 && (collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_solidtop, 0, 0) || collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_physicssolid, 0, 0)))
	    {
	        snd3dw_stop(scr_snd_kick())
	        snd3dw_play(scr_snd_kick(), 0, false)
	        with (other.id)
	            event_user(0)
	    }
	}
}

// (obj_bullebill_base, obj_physicssolid)
function comun_bullebill_base_Collision_obj_enemyparent() {
	if (other.hardness < 99 && other.hardness != 6 && other.visible == true && other.object_index != obj_grinder && other.object_index != obj_banzaibill && other.object_index != obj_podoboo && other.object_index != obj_angrysun && other.object_index != obj_cheepcheep && other.object_index != obj_thwomp && other.object_index != obj_boo && other.object_index != obj_cannonball && other.object_index != obj_cannonball_red)
	{
	    if ((bbox_bottom - vspeed) < (other.bbox_top + 2) && vspeed > 0 && vspeed != 0)
	        other.y += vspeed
	    if ((bbox_bottom - vspeed) < (other.bbox_top + 1) && vspeed > 0 && (collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_solidtop, 0, 0) || collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_physicssolid, 0, 0)))
	    {
	        if (other.object_index == obj_bobomb || other.object_index == obj_bobomb_ready)
	        {
	            with (other.id)
	            {
	                instance_create(x, y, obj_explosion)
	                instance_destroy()
	            }
	        }
	        else
	        {
	            snd3dw_stop(scr_snd_kick())
	            snd3dw_play(scr_snd_kick(), 0, false)
	            with (other.id)
	                event_user(0)
	        }
	    }
	}
}

// (obj_bullebill_base, obj_physicssolid)
function comun_bullebill_base_Collision_obj_enemyparent_held() {
	if ((bbox_bottom - vspeed) < (other.bbox_top + 2) && vspeed > 0 && vspeed != 0)
	    other.y += vspeed
	if ((bbox_bottom - vspeed) < (other.bbox_top + 1) && vspeed > 0 && (collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_solidtop, 0, 0) || collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_physicssolid, 0, 0)))
	{
	    snd3dw_stop(scr_snd_kick())
	    snd3dw_play(scr_snd_kick(), 0, false)
	    with (other.id)
	        event_user(0)
	}
}

// (obj_bullebill_base, obj_physicssolid)
function comun_bullebill_base_Collision_obj_mario() {
	mj_ctx_otro()
	if ((bbox_bottom - vspeed) < (other.bbox_top + 2) && vspeed > 0 && other.state > 1)
	    other.y += vspeed
	if ((bbox_bottom - vspeed) < (other.bbox_top + 1) && vspeed > 0 && (other.state < 2 || collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_solidtop, 0, 0) || collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_physicssolid, 0, 0)))
	{
	    instance_create(other.x, other.y, obj_deadmario)
	    with (other.id)
	        instance_destroy()
	}
}

// (obj_bullebill_base, obj_physicssolid)
function comun_bullebill_base_Collision_obj_powerupparent() {
	if (other.object_index != obj_cap && other.object_index != obj_propellershroom)
	{
	    if ((bbox_bottom - vspeed) < (other.bbox_top + 2) && vspeed > 0 && vspeed != 0)
	        other.y += vspeed
	    if ((bbox_bottom - vspeed) < (other.bbox_top + 1) && vspeed > 0 && (collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_solidtop, 0, 0) || collision_rectangle((other.bbox_left + 4), (other.bbox_bottom + vspeed), (other.bbox_right - 4), (other.bbox_bottom + vspeed), obj_physicssolid, 0, 0)))
	    {
	        instance_create(other.x, other.y, obj_smoke)
	        with (other.id)
	            instance_destroy()
	    }
	}
}

// (obj_bullebill_base_red_res, obj_bullebill_base_res)
function comun_bullebill_base_red_res_Draw_0() {
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
	    exit
	if (drag == 1)
	    rejilla_pinta(grid_selected, drop_lock, x, y, image_xscale, image_yscale, 0, c_white, 1)
	else if (mouse_up == 1 && global.cursor == 0)
	    rejilla_pinta(grid_selected, 0, x, y, image_xscale, image_yscale, 0, c_white, 1)
	for (v = 0; v < size_y; v++)
	{
	    if (v == 0)
	        index = 0
	    else if (v == 1)
	        index = 1
	    else
	        index = 2
	    draw_sprite(sprite_index, index, x_draw, (y_draw + (v * 16)))
	}
	if (drag == 0)
	{
	    if (draw_p == 1)
	        draw_sprite_ext(spr_move_lianas, anim, x, y, 1, 1, 0, c_white, 1)
	    else if (mouse_up == 1)
	        draw_sprite_ext(spr_move_lianas, 0, x, y, 1, 1, 0, c_white, 1)
	}
	if (mouse_up == 1 && drag == 0 && global.cursor == 2)
	    rejilla_pinta(grid_selected, 0, x, y, image_xscale, image_yscale, 0, c_white, 1)
	if (color != 0)
	    draw_sprite(spr_icon_hidden, 0, x_draw, (y_draw + 16))
	bal_fin()
}

// (obj_cannon_red_res, obj_cannon_res)
function comun_cannon_red_res_Draw_0() {
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
	    exit
	if (drag == 1)
	    rejilla_pinta(grid_selected, drop_lock, x, y, image_xscale, image_yscale, 0, c_white, 1)
	else if (mouse_up == 1 && global.cursor == 0)
	    rejilla_pinta(grid_selected, 0, x, y, image_xscale, image_yscale, 0, c_white, 1)
	draw_sprite_ext(sprite_index, image_index, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, 1)
	if (d == 1)
	    draw_sprite_ext(sprite_index, 8, x_draw, y_draw, s_scalex, s_scaley, 0, c_white, 1)
	else if (u == 1)
	    draw_sprite_ext(sprite_index, 9, x_draw, y_draw, s_scalex, s_scaley, 0, c_white, 1)
	else if (r == 1)
	    draw_sprite_ext(sprite_index, 10, x_draw, y_draw, s_scalex, s_scaley, 0, c_white, 1)
	else if (l == 1)
	    draw_sprite_ext(sprite_index, 11, x_draw, y_draw, s_scalex, s_scaley, 0, c_white, 1)
	else
	    draw_sprite_ext(sprite_index, 12, x_draw, y_draw, s_scalex, s_scaley, 0, c_white, 1)
	if (drag == 0)
	    draw_sprite_ext(spr_button_change_32x32, 0, (x + 8), (y + 8), 1, 1, 0, c_white, 1)
	if (mouse_up == 1 && drag == 0 && global.cursor == 2)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	bal_fin()
}

// (obj_cannon_red_res, obj_cannon_res)
function comun_cannon_red_res_Other_24() {
	if (place_meeting(x, (y + 16), obj_ground) || place_meeting(x, (y + 16), obj_block_res) || place_meeting(x, (y + 16), obj_qblock_res) || place_meeting(x, (y + 16), obj_rock_res) || place_meeting(x, (y + 16), obj_ice_res) || place_meeting(x, (y + 16), obj_onoffplatform_res) || place_meeting(x, (y + 16), obj_onoffblock_res) || place_meeting(x, (y + 16), obj_pinchos_res))
	    d2 = 1
	else
	    d2 = 0
	if (place_meeting(x, (y - 16), obj_ground) || place_meeting(x, (y - 16), obj_block_res) || place_meeting(x, (y - 16), obj_qblock_res) || place_meeting(x, (y - 16), obj_rock_res) || place_meeting(x, (y - 16), obj_ice_res) || place_meeting(x, (y - 16), obj_onoffblock_res) || place_meeting(x, (y - 16), obj_onoffplatform_res) || place_meeting(x, (y - 16), obj_pinchos_res))
	    u2 = 1
	else
	    u2 = 0
	if (place_meeting((x - 16), y, obj_ground) || place_meeting((x - 16), y, obj_block_res) || place_meeting((x - 16), y, obj_qblock_res) || place_meeting((x - 16), y, obj_rock_res) || place_meeting((x - 16), y, obj_ice_res) || place_meeting((x - 16), y, obj_onoffblock_res) || place_meeting((x - 16), y, obj_onoffplatform_res) || place_meeting((x - 16), y, obj_pinchos_res))
	    l2 = 1
	else
	    l2 = 0
	if (place_meeting((x + 16), y, obj_ground) || place_meeting((x + 16), y, obj_block_res) || place_meeting((x + 16), y, obj_qblock_res) || place_meeting((x + 16), y, obj_rock_res) || place_meeting((x + 16), y, obj_ice_res) || place_meeting((x + 16), y, obj_onoffblock_res) || place_meeting((x + 16), y, obj_onoffplatform_res) || place_meeting((x + 16), y, obj_pinchos_res))
	    r2 = 1
	else
	    r2 = 0
}

// (obj_cannon_red_res, obj_cannon_res)
function comun_cannon_red_res_Other_25() {
	if (place_meeting(x, (y + 16), obj_ground) || place_meeting(x, (y + 16), obj_parent_resource_block) || place_meeting(x, (y + 16), obj_bullebill_base_res) || place_meeting(x, (y + 16), obj_muncher_res) || place_meeting(x, (y + 16), obj_nube_res) || place_meeting(x, (y + 16), obj_donut_res) || place_meeting(x, (y + 16), obj_thwomp_res) || place_meeting(x, (y + 16), obj_icicle_res) || place_meeting(x, (y + 16), obj_icicle2_res) || place_meeting(x, (y + 16), obj_mini_icicle_res) || place_meeting(x, (y + 16), obj_mini_icicle2_res) || place_meeting(x, (y + 16), obj_spring_land_res))
	{
	    u = 0
	    d = 1
	    l = 0
	    r = 0
	    if (direct > 4)
	        direct = 2
	}
	else if (place_meeting(x, (y - 16), obj_ground) || place_meeting(x, (y - 16), obj_parent_resource_block))
	{
	    u = 1
	    d = 0
	    l = 0
	    r = 0
	    if (direct != 0 && direct != 4 && direct != 5 && direct != 6 && direct != 7)
	        direct = 6
	}
	else if (place_meeting((x - 16), y, obj_ground) || place_meeting((x - 16), y, obj_parent_resource_block))
	{
	    u = 0
	    d = 0
	    l = 1
	    r = 0
	    if (direct != 0 && direct != 1 && direct != 2 && direct != 6 && direct != 7)
	        direct = 0
	}
	else if (place_meeting((x + 16), y, obj_ground) || place_meeting((x + 16), y, obj_parent_resource_block))
	{
	    u = 0
	    d = 0
	    l = 0
	    r = 1
	    if (direct != 2 && direct != 3 && direct != 4 && direct != 5 && direct != 6)
	        direct = 4
	}
	else
	{
	    u = 0
	    d = 1
	    l = 0
	    r = 0
	    if (direct > 4)
	        direct = 2
	}
}

// (obj_cap_res, obj_fireflower_res, obj_frogsuit_res, obj_hen_mushroom_res, obj_superflower_res)
function comun_cap_res_Other_13() {
	with (instance_create(x, y, obj_smoke))
	{
	    sprite_index = spr_effect_transform
	    image_speed = 0.3
	}
	if (progresivo == 0)
	{
	    snd3dw_play(snd_add_hongo, 0, false)
	    progresivo = 1
	}
	else
	{
	    snd3dw_play(snd_remove_hongo, 0, false)
	    progresivo = 0
	    with (instance_create(x, y, obj_enemy_dead))
	    {
	        girar = 1
	        sprite_index = spr_mushroon_deads
	        image_index = global.apariencia
	        hspeed = 1
	    }
	}
}

// (obj_cheepcheep2_res, obj_cheepcheep_res)
function comun_cheepcheep2_res_Step_2() {
	if (obj_levelmanager.editor == 1)
	{
	    image_index = global.apariencia
	    if (instance_exists(obj_lava_water) && y >= (obj_lava_water.y + 16) && ((global.bg_level == "forest" && global.modo_noche == 0) || global.bg_level == "beach"))
	        modo_water = 1
	    else
	        modo_water = 0
	}
}

// (obj_cinta_on_res, obj_cinta_res)
function comun_cinta_on_res_Collision_obj_parent_resource() {
	if ((pos_cal == 1) && (other != id))
	{
	    with (other.id)
	    {
	        if (object_index == obj_ground)
	        {
	            event_user(2)
	            instance_create(x, y, obj_tile_trigger)
	        }
	        else if ((object_index != obj_platform_res) && ((object_index != obj_platform_blue_res) && ((object_index != obj_vine_res) && ((object_index != obj_semisolid_platform1) && (object_index != obj_mushroom_platform_res)))))
	            instance_destroy()
	    }
	}
}

// (obj_clown_fire_res, obj_clown_res)
function comun_clown_fire_res_Draw_0() {
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0))
	    exit
	if (drag == 1)
	    rejilla_pinta(grid_selected, drop_lock, x, y, image_xscale, image_yscale, 0, c_white, 1)
	else if (mouse_up == 1 && global.cursor == 0)
	    rejilla_pinta(grid_selected, 0, x, y, image_xscale, image_yscale, 0, c_white, 1)
	if (paracaidas == 1)
	    draw_sprite(p_sprite, global.apariencia, (x_draw + para_x), (y_draw - para_y))
	draw_sprite_ext(sprite_index, image_index, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, 1)
	if (wings == 1)
	    draw_sprite(w_sprite, global.apariencia, (x_draw + wings_x), (y_draw - wings_y))
	if (mouse_up == 1 && drag == 0 && global.cursor == 2)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	bal_fin()
}

// (obj_crumblebony, obj_crumblebony_b)
function comun_crumblebony_Other_10() {
	snd3dw_stop(scr_snd_break())
	snd3dw_play(scr_snd_break(), 0, false)
	switch global.apariencia
	{
	    case 0:
	        s_dry = spr_SMB_bonybeetle_deads
	        break
	    case 1:
	        s_dry = spr_SMB3_bonybeetle_deads
	        break
	    case 2:
	        s_dry = spr_bonybeetle_deads
	        break
	    case 3:
	        s_dry = spr_SMB_bonybeetle_deads
	        break
	}

	imdead = instance_create(x, y, obj_enemy_dead)
	imdead.girar = 1
	imdead.sprite_index = s_dry
	imdead.image_speed = 0
	imdead.image_index = 0
	imdead.direct = direct
	imdead.gravity = 0.16
	imdead2 = instance_create(x, y, obj_enemy_dead)
	imdead2.girar = 1
	imdead2.sprite_index = s_dry
	imdead2.image_speed = 0
	imdead2.image_index = 1
	imdead2.direct = direct
	imdead2.gravity = 0.16
	imdead3 = instance_create(x, y, obj_enemy_dead)
	imdead3.girar = 1
	imdead3.sprite_index = s_dry
	imdead3.image_speed = 0
	imdead3.image_index = 2
	imdead3.direct = direct
	imdead3.gravity = 0.16
	if ((other.bbox_left + (bbox_right / 2)) < (bbox_left + (bbox_right / 2)))
	{
	    imdead.hspeed = -1
	    imdead2.hspeed = 1
	    imdead3.hspeed = 0.3
	}
	else if ((other.bbox_left + (bbox_right / 2)) > (bbox_left + (bbox_right / 2)))
	{
	    imdead.hspeed = 1
	    imdead2.hspeed = -1
	    imdead3.hspeed = -0.3
	}
	instance_destroy()
}

// (obj_curtainin, obj_curtainout)
function comun_curtainin_Step_0() {
	event_user(0)
	if (!surface_exists(surf))
	    surf = surface_create(vista_w(), vista_h())
	else
	{
	    surface_set_target(surf)
	    draw_clear((c_white - surf_colour))
	    gpu_set_blendmode(bm_subtract)
	    draw_circle_colour_precise((x - vista_x()), (vuelta_y(y) - vista_y()), scale, 16777215, 16777215, 0, 64)
	    gpu_set_blendmode(bm_normal)
	    surface_reset_target()
	}
}

// (obj_door, obj_door_switch)
function comun_door_Alarm_0() {
	if instance_exists(obj_doormario)
	{
	    if instance_exists(obj_levelmanager)
	    {
	        with (obj_levelmanager)
	            alarm[2] = other.time_blow
	    }
	    with (doorexit)
	    {
	        get = 1
	        alarm[3] = 40
	    }
	    with (instance_create((doorexit.x + 8), doorexit.y, obj_curtainin))
	        fallow = 1
	    if instance_exists(obj_autoscroll)
	    {
	        with (obj_autoscroll)
	        {
	            if (other.doorexit.x < 192)
	                x = 192
	            else
	                x = other.doorexit.x
	            hspeed = velocidad
	        }
	    }
	    image_index = 0
	    image_speed = 0
	    with (instance_create((doorexit.x + 8), (doorexit.y - 16), obj_doormario_exit))
	    {
	        direct = 1
	        helmet = obj_doormario.helmet
	        holding = obj_doormario.holding
	        myitem = obj_doormario.myitem
	    }
	    with (obj_levelmanager)
	    {
	        barrier = 1
	        alarm[6] = 2
	    }
	    with (obj_doormario)
	        instance_destroy()
	    with (obj_persistent)
	        event_user(0)
	    alarm[1] = 15
	}
}

// (obj_door, obj_door_exit)
function comun_door_Other_7() {
	if (sprite_index == spr_door || sprite_index == spr_SMB3_door || sprite_index == spr_SMB_door || sprite_index == spr_NSMBU_door)
	{
	    image_speed = 0
	    image_index = 2
	}
	else if (sprite_index == spr_door_close || sprite_index == spr_SMB3_door_close || sprite_index == spr_SMB_door_close || sprite_index == spr_NSMBU_door_close)
	{
	    switch global.apariencia
	    {
	        case 0:
	            sprite_index = spr_SMB_door
	            break
	        case 1:
	            sprite_index = spr_SMB3_door
	            break
	        case 2:
	            sprite_index = spr_door
	            break
	        case 3:
	            sprite_index = spr_NSMBU_door
	            break
	    }

	    image_speed = 0
	    image_index = 0
	    snd3dw_play(scr_snd_door_close(), 0, false)
	}
}

// (obj_door_lock, obj_door_lock_exit)
function comun_door_lock_Other_7() {
	if (sprite_index == s_doorlock_anim)
	{
	    sprite_index = s_doorlock_unlock
	    image_index = 0
	    image_speed = 0
	    alarm[3] = 20
	}
	else if (sprite_index == s_doorlock_unlock)
	{
	    image_speed = 0
	    image_index = 2
	}
	else if (sprite_index == s_doorlock_unlock_close)
	{
	    sprite_index = s_doorlock_unlock
	    image_speed = 0
	    image_index = 0
	    snd3dw_play(scr_snd_door_close(), 0, false)
	}
}

// (obj_door_switch, obj_door_switch_exit)
function comun_door_switch_Step_0() {
	if (!snd3dw_playing(scr_snd_switchsong()))
	    sprite_index = s_door_switch_outline
	else if (sprite_index != s_door_switch_close)
	    sprite_index = s_door_switch
	if (mj_k(global.arriba) && place_meeting(x, y, obj_mario) && get == 0 && obj_mario.state < 2 && obj_mario.inclown == 0 && visible == true && y > (obj_mario.y + 10) && y < (obj_mario.y + 17) && obj_mario.x >= x && obj_mario.x <= (x + 16) && sprite_index == s_door_switch)
	{
	    if instance_exists(obj_levelmanager)
	    {
	        time_blow = obj_levelmanager.alarm[2]
	        with (obj_levelmanager)
	            alarm[2] = 0
	    }
	    snd3dw_play(scr_snd_door_open(), 0, false)
	    image_index = 0
	    image_speed = 0.12
	    with (instance_create(obj_mario.x, (y - 16), obj_doormario))
	    {
	        direct = obj_mario.direct
	        snow = obj_mario.snow
	        helmet = obj_mario.helmet
	        holding = obj_mario.holding
	    }
	    with (mj_cual(true)) repeat (mj_cargar())
	        instance_destroy()
	    if instance_exists(obj_autoscroll)
	    {
	        with (obj_autoscroll)
	            hspeed = 0
	    }
	    alarm[0] = 55
	}
}

// (obj_egg, obj_egg_blue)
function comun_egg_Draw_0() {
	switch global.apariencia
	{
	    case 0:
	        if (object_index == obj_egg_red)
	            draw_sprite_ext(spr_SMB_kuriboshoe2, anim, suave(x), (suave_y(y) + 1), direct, 1, 0, c_white, 1)
	        else
	            draw_sprite_ext(spr_SMB_kuriboshoe, anim, suave(x), (suave_y(y) + 1), direct, 1, 0, c_white, 1)
	        if ready
	            draw_sprite_ext(sprite_index, -1, x, (suave_y(y) - 15), direct, 1, 0, c_white, 1)
	        if (paracaidas == 1)
	            draw_sprite_ext(spr_paracaidas, global.apariencia, x, y, 1, 1, image_angle, c_white, 1)
	        break
	    case 1:
	        if (object_index == obj_egg_red)
	            draw_sprite_ext(spr_kuriboshoe2, anim, suave(x), (suave_y(y) + 1), direct, 1, 0, c_white, 1)
	        else
	            draw_sprite_ext(spr_kuriboshoe, anim, suave(x), (suave_y(y) + 1), direct, 1, 0, c_white, 1)
	        if ready
	            draw_sprite_ext(sprite_index, -1, x, (suave_y(y) - 15), direct, 1, 0, c_white, 1)
	        if (paracaidas == 1)
	            draw_sprite_ext(spr_paracaidas, global.apariencia, x, y, 1, 1, image_angle, c_white, 1)
	        break
	    case 2:
	        draw_sprite_ext(sprite_index, -1, suave(x), (suave_y(y) + 1), 1, 1, 0, c_white, 1)
	        if (wings == 1)
	            draw_sprite(spr_wings_items, wings_anim, x, y)
	        if (paracaidas == 1)
	            draw_sprite_ext(spr_paracaidas, global.apariencia, (x + 8), y, 1, 1, image_angle, c_white, 1)
	        break
	    case 3:
	        draw_sprite_ext(sprite_index, -1, suave(x), (suave_y(y) + 1), 1, 1, 0, c_white, 1)
	        if (wings == 1)
	            draw_sprite(spr_NSMBU_wings_items, wings_anim, x, y)
	        if (paracaidas == 1)
	            draw_sprite_ext(spr_paracaidas, global.apariencia, (x + 8), y, 1, 1, image_angle, c_white, 1)
	        break
	}
}

// (obj_enemyfrozen, obj_frozenmario)
function comun_enemyfrozen_Other_18() {
	switch global.apariencia
	{
	    case 0:
	        snd3dw_stop(snd_SMB3_estalactita_break)
	        snd3dw_play(snd_SMB3_estalactita_break, 0, false)
	        break
	    case 1:
	        snd3dw_stop(snd_SMB3_estalactita_break)
	        snd3dw_play(snd_SMB3_estalactita_break, 0, false)
	        break
	    case 2:
	        snd3dw_stop(snd_estalactita_break)
	        snd3dw_play(snd_estalactita_break, 0, false)
	        break
	    case 3:
	        snd3dw_stop(snd_NSMBU_estalactita_break)
	        snd3dw_play(snd_NSMBU_estalactita_break, 0, false)
	        break
	}
}

// (obj_flipblock, obj_pblock)
function comun_flipblock_Other_20() {
	var col_enemy, col_enemy_held, col_munchers, col_bosses, col_clown, col_bullet, col_powerup, col_cannon, col_held;
	col_enemy = collision_rectangle(bbox_left, bbox_top, bbox_right, bbox_bottom, obj_enemyparent, 0, 0)
	col_enemy_held = collision_rectangle(bbox_left, (bbox_top + 4), bbox_right, (bbox_bottom - 1), obj_enemyparent_held, 0, 0)
	col_munchers = collision_rectangle(bbox_left, (bbox_top + 4), bbox_right, (bbox_bottom - 1), obj_muncher, 0, 0)
	col_bosses = collision_rectangle(bbox_left, (bbox_top + 4), bbox_right, (bbox_bottom - 1), obj_bossparent, 0, 0)
	col_clown = collision_rectangle(bbox_left, (bbox_top + 4), bbox_right, (bbox_bottom - 1), obj_clown, 0, 0)
	col_bullet = collision_rectangle(bbox_left, (bbox_top + 4), bbox_right, (bbox_bottom - 1), obj_bullebill_base, 0, 0)
	col_powerup = collision_rectangle(bbox_left, (bbox_top + 4), bbox_right, (bbox_bottom - 1), obj_powerupparent, 0, 0)
	col_cannon = collision_rectangle(bbox_left, (bbox_top + 4), bbox_right, (bbox_bottom - 1), obj_cannon, 0, 0)
	col_held = collision_rectangle(bbox_left, (bbox_top + 4), bbox_right, (bbox_bottom - 1), obj_holdparent, 0, 0)
	if (col_enemy && place_meeting(x, y, obj_enemyparent))
	{
	    if (col_enemy.object_index != obj_grinder && col_enemy.object_index != obj_podoboo && col_enemy.object_index != obj_boo && col_enemy.object_index != obj_banzaibill && col_enemy.object_index != obj_bulletbill && col_enemy.object_index != obj_cannonball && col_enemy.object_index != obj_cannonball_red && col_enemy.object_index != obj_cheepcheep)
	    {
	        if (col_enemy.object_index == obj_bobomb || col_enemy.object_index == obj_bobomb_ready)
	        {
	            with (col_enemy)
	            {
	                instance_create(x, y, obj_explosion)
	                instance_destroy()
	            }
	        }
	        else
	        {
	            with (col_enemy)
	                event_user(0)
	        }
	    }
	}
	if (col_enemy_held && col_enemy_held.held == 0 && place_meeting(x, y, obj_enemyparent_held))
	{
	    if (col_enemy_held.object_index == obj_bobomb_hold)
	    {
	        with (col_enemy_held)
	        {
	            instance_create(x, y, obj_explosion)
	            instance_destroy()
	        }
	    }
	    else
	    {
	        with (col_enemy_held)
	            event_user(0)
	    }
	}
	if (col_munchers && place_meeting(x, y, obj_muncher))
	{
	    with (col_munchers)
	        event_user(0)
	}
	if (col_bosses && place_meeting(x, y, obj_bossparent))
	{
	    with (col_bosses)
	        event_user(0)
	}
	if (col_clown && place_meeting(x, y, obj_clown))
	{
	    with (col_clown)
	        event_user(0)
	}
	if (col_bullet && place_meeting(x, y, obj_bullebill_base))
	{
	    with (col_bullet)
	        event_user(0)
	}
	if (col_powerup && place_meeting(x, y, obj_powerupparent))
	{
	    with (col_powerup)
	    {
	        instance_create(x, y, obj_smoke)
	        instance_destroy()
	    }
	}
	if (col_held && place_meeting(x, y, obj_holdparent))
	{
	    with (col_held)
	    {
	        instance_create(x, y, obj_smoke)
	        instance_destroy()
	    }
	}
	if (col_cannon && place_meeting(x, y, obj_cannon))
	{
	    with (col_cannon)
	        event_user(0)
	}
}

// (obj_galoomba2, obj_galoomba2_b)
function comun_galoomba2_Other_15() {
	var imheld;
	if (global.apariencia < 2 || global.apariencia == 3)
	    event_user(0)
	else if (global.apariencia == 2)
	{
	    imheld = instance_create(x, (y - 2), obj_galoomba_hold2)
	    if ((!collision_rectangle(bbox_left, (bbox_top - 1), bbox_right, bbox_top, obj_solid, 1, 0)) && (!collision_rectangle(bbox_left, (bbox_top - 1), bbox_right, bbox_top, obj_physicssolid, 1, 0)) && (!collision_rectangle(bbox_left, (bbox_top - 1), bbox_right, bbox_top, obj_solidphy, 1, 0)) && (!collision_rectangle(bbox_left, (bbox_top - 1), bbox_right, bbox_top, obj_bullebill_base, 1, 0)))
	    {
	        if (swimming == 1)
	            imheld.vspeed = -1.8
	        else
	            imheld.vspeed = -3
	    }
	    imheld.direct = direct
	    imheld.key = key   // (al darle desde abajo se perdía la llave)
	    key = 0
	}
	instance_destroy()
}

// (obj_goomba_b_res, obj_goombrat_b_res)
function comun_goomba_b_res_Draw_0() {
	bal_ini()
	if ((!instance_exists(obj_levelmanager) || obj_levelmanager.editor == 0) || outside_view())
	    exit
	if (drag == 1)
	    rejilla_pinta(grid_selected, drop_lock, x, y, 1, 1, 0, c_white, 1)
	else if (mouse_up == 1 && global.cursor == 0)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	if (paracaidas == 1)
	    draw_sprite_ext(p_sprite, global.apariencia, (x_draw + para_x), (y_draw - para_y), s_scalex*2, s_scaley*2, 1, c_white, m_alpha)
	if (!anda_cogido())   // (scr_artilugios)
	    draw_sprite_ext(sprite_index, image_index, x_draw, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)
	if (wings == 1)
	    draw_sprite_ext(w_sprite, global.apariencia, (x_draw + wings_x), (y_draw - wings_y), s_scalex, s_scaley, 1, c_white, m_alpha)
	if (mouse_up == 1 && drag == 0 && global.cursor == 2)
	    rejilla_pinta(grid_selected, 0, x, y, 1, 1, 0, c_white, 1)
	elem_res_dibujar_si()
	bal_fin()
}

// (obj_grrrol, obj_grrrol_b, obj_grrrol_new)
function comun_grrrol_Collision_obj_enemyparent() {
	if (other.hardness < 99 && other.object_index != obj_grinder && other.object_index != obj_podoboo && other.object_index != obj_boo && other.object_index != obj_banzaibill && other.object_index != obj_bulletbill)
	{
	    snd3dw_play(scr_snd_kick(), 0, false)
	    with (other.id)
	        event_user(0)
	}
}

// (obj_grrrol, obj_grrrol_b, obj_grrrol_new)
function comun_grrrol_Other_10() {
	imdead = instance_create(x, y, obj_enemy_dead)
	imdead.girar = 1
	imdead.sprite_index = sprite_index
	imdead.image_index = image_index
	if (dead_h == 0)
	{
	    if (other.hspeed == 0)
	    {
	        if ((other.bbox_left + (bbox_right / 2)) < (bbox_left + (bbox_right / 2)))
	            imdead.hspeed = 1
	        else if ((other.bbox_left + (bbox_right / 2)) > (bbox_left + (bbox_right / 2)))
	            imdead.hspeed = -1
	    }
	    else if (other.hspeed > 0)
	        imdead.hspeed = 1
	    else if (other.hspeed < 0)
	        imdead.hspeed = -1
	}
	else
	{
	    imdead.hspeed = 0
	    with (instance_create(imdead.x, (imdead.y - 5), obj_smoke))
	        sprite_index = spr_spinthump
	}
	instance_destroy()
}

// (obj_grrrol, obj_grrrol_b, obj_grrrol_new)
function comun_grrrol_Other_12() {
	var overlap;
	overlap = collision_rectangle(bbox_left, bbox_top, bbox_right, (bbox_bottom - 4), obj_grrrol, 0, 1)
	if (overlap && overlap != id)
	{
	    if (((bbox_left + bbox_right) * 0.5) > ((overlap.bbox_left + overlap.bbox_right) * 0.5) || (((bbox_left + bbox_right) * 0.5) == ((overlap.bbox_left + overlap.bbox_right) * 0.5) && id > overlap.id))
	        hspeed = abs(hspeed)
	    else
	    {
	        hspeed = (-abs(hspeed))
	        if (gravity == 0)
	            vspeed = -1
	    }
	}
}

// (obj_grrrol, obj_grrrol_new)
function comun_grrrol_Other_13() {
	var block_right, block_left, rock_right, rock_left, col_one_left, col_one_right;
	block_right = collision_rectangle(((bbox_left - 3) + hspeed), (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_blockparent, 1, 0)
	block_left = collision_rectangle(bbox_right, (bbox_top + 4), ((bbox_right + 3) + hspeed), (bbox_bottom - 4), obj_blockparent, 1, 0)
	rock_right = collision_rectangle(((bbox_left - 3) + hspeed), (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_rockparent, 1, 0)
	rock_left = collision_rectangle(bbox_right, (bbox_top + 4), ((bbox_right + 3) + hspeed), (bbox_bottom - 4), obj_rockparent, 1, 0)
	if (hspeed < 0 && rock_right)
	{
	    with (rock_right)
	        alarm[0] = 1
	}
	if (hspeed > 0 && rock_left)
	{
	    with (rock_left)
	        alarm[0] = 1
	}
	if (hspeed < 0 && block_right)
	{
	    with (block_right)
	    {
	        if (object_index == obj_noteblock || object_index == obj_musicblock || object_index == obj_noteblock_s || object_index == obj_onoffblock)
	        {
	            snd3dw_play(snd_bump, 0, false)
	            ready = 1
	            vspeed = -1.5
	            event_user(0)
	            if (object_index == obj_onoffblock)
	                alarm[0] = 4
	            with (other.id)
	            {
	                hspeed = (-hspeed)
	                if (gravity == 0)
	                    vspeed = -1
	            }
	        }
	        else
	            alarm[2] = 1
	    }
	}
	if (hspeed > 0 && block_left)
	{
	    with (block_left)
	    {
	        if (object_index == obj_noteblock || object_index == obj_musicblock || object_index == obj_noteblock_s || object_index == obj_onoffblock)
	        {
	            snd3dw_play(snd_bump, 0, false)
	            ready = 1
	            vspeed = -1.5
	            event_user(0)
	            if (object_index == obj_onoffblock)
	                alarm[0] = 4
	            with (other.id)
	            {
	                hspeed = (-hspeed)
	                if (gravity == 0)
	                    vspeed = -1
	            }
	        }
	        else
	            alarm[2] = 1
	    }
	}
	if ((hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 4), bbox_left, (bbox_bottom - 4 - rampa_pie()), obj_solid, 1, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 4), (bbox_right + 1), (bbox_bottom - 4 - rampa_pie()), obj_solid, 1, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_physicssolid, 1, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 4), ((bbox_right + 1) + hspeed), (bbox_bottom - 4), obj_physicssolid, 1, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_bullebill_base, 1, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 4), ((bbox_right + 1) + hspeed), (bbox_bottom - 4), obj_bullebill_base, 1, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_onewaygate_right, 0, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 4), (bbox_right + 1), (bbox_bottom - 4), obj_onewaygate_left, 0, 0)))
	{
	    col_one_left = collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_onewaygate_left, 0, 0)
	    col_one_right = collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_onewaygate_right, 0, 0)
	    if (hspeed > 0 && col_one_left)
	    {
	        with (col_one_left)
	        {
	            rot = 1
	            event_user(0)
	        }
	    }
	    if (hspeed < 0 && col_one_right)
	    {
	        with (col_one_right)
	        {
	            rot = 1
	            event_user(0)
	        }
	    }
	    snd3dw_stop(scr_snd_bump())
	    snd3dw_play(scr_snd_bump(), 0, false)
	    if (global.apariencia == 3)
	    {
	        with (instance_create((x + (22 * sign(hspeed))), y, obj_smoke))
	            sprite_index = spr_NSMBU_stargrrrol
	    }
	    hspeed = (-hspeed)
	    if (vspeed == 0)
	        vspeed = -1
	    while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4 - rampa_pie()), obj_solid, 1, 0)
	        x--
	    while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4 - rampa_pie()), obj_solid, 1, 0)
	        x++
	    while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4), obj_physicssolid, 1, 0)
	        x--
	    while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_physicssolid, 1, 0)
	        x++
	    while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4), obj_solidphy, 1, 0)
	        x--
	    while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_solidphy, 1, 0)
	        x++
	    while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4), obj_bullebill_base, 1, 0)
	        x--
	    while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_bullebill_base, 1, 0)
	        x++
	    while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4), obj_onewaygate_left, 1, 0)
	        x--
	    while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_onewaygate_right, 1, 0)
	        x++
	}
}

// (obj_grrrol, obj_grrrol_b, obj_grrrol_new)
function comun_grrrol_Step_0() {
	if (global.bg_level == "underwater" || (instance_exists(obj_lava_water) && (y + 8) >= (obj_lava_water.y - 12)) || (global.modo_noche == 1 && global.bg_level == "sky") || (global.modo_noche == 1 && global.bg_level == "airship") || (instance_exists(obj_lava_water) && y > (obj_lava_water.y + 4) && ((global.bg_level == "forest" && global.modo_noche == 0) || global.bg_level == "beach")))
	    swimming = 1
	else
	    swimming = 0
	event_user(3)
	event_user(4)
	event_user(2)
	if (global.modo_noche == 1)
	{
	    if ((!instance_exists(obj_mario)) || obj_mario.x < x)
	    {
	        hspeed -= 0.0224
	        if (swimming == 1)
	        {
	            if (hspeed < -1)
	                hspeed = -1
	        }
	        else if (hspeed < -1.2)
	            hspeed = -1.2
	    }
	    else
	    {
	        hspeed += 0.0324
	        if (swimming == 1)
	        {
	            if (hspeed > 1)
	                hspeed = 1
	        }
	        else if (hspeed > 1.2)
	            hspeed = 1.2
	    }
	}
	angle -= (3.5 * sign(hspeed))
	if (swimming == 1)
	{
	    if (hspeed > 1)
	    {
	        hspeed -= 0.08
	        if (hspeed <= 1)
	            hspeed = 1
	    }
	    else if (hspeed < -1)
	    {
	        hspeed += 0.08
	        if (hspeed >= -1)
	            hspeed = -1
	    }
	}
	else if (hspeed > 2)
	{
	    hspeed -= 0.08
	    if (hspeed <= 1.2)
	        hspeed = 1.2
	}
	else if (hspeed < -1.2)
	{
	    hspeed += 0.08
	    if (hspeed >= -1.2)
	        hspeed = -1.2
	}
	if ((modo_lava == 0 && instance_exists(obj_lava_water) && (bbox_bottom - 8) >= (obj_lava_water.y - 12) && global.bg_level == "castle") || (modo_lava == 0 && instance_exists(obj_lava_water) && (bbox_bottom - 8) >= (obj_lava_water.y - 12) && global.bg_level == "forest" && global.modo_noche == 1))
	{
	    modo_lava = 1
	    if (global.apariencia != 0)
	    {
	        if (global.bg_level == "castle")
	            instance_create(x, (obj_lava_water.y - 26), obj_splash_lava)
	        else
	            instance_create(x, (obj_lava_water.y - 26), obj_splash_posion)
	    }
	}
	else if ((bbox_top - 16) > room_height)
	    instance_destroy()
	if (instance_exists(obj_lava_water) && (bbox_bottom - 8) <= (obj_lava_water.y - 12) && obj_lava_water.vspeed > 0 && (modo_lava == 1 || swimming == 1))
	    y = (obj_lava_water.y - 20)
}

// (obj_hammerbro, obj_sledgebro)
function comun_hammerbro_Alarm_10() {
	if (hspeed == 0)
	{
	    if (paracaidas == 1)
	        hspeed = -0.5
	    else if ((!instance_exists(obj_mario)) || obj_mario.x < x)
	    {
	        if (global.bg_level == "underwater" || (global.bg_level == "sky" && global.modo_noche == 1) || (global.bg_level == "airship" && global.modo_noche == 1))
	            hspeed = -0.3
	        else
	            hspeed = -0.4
	    }
	    else if (global.bg_level == "underwater" || (global.bg_level == "sky" && global.modo_noche == 1) || (global.bg_level == "airship" && global.modo_noche == 1))
	        hspeed = 0.3
	    else
	        hspeed = 0.4
	}
}

// (obj_helmet, obj_helmet)
function comun_helmet_Collision_obj_bulletbill() {
	if (object_index == obj_helmet_spiny)
	{
	    snd3dw_stop(snd_helmet_spiny)
	    snd3dw_play(snd_helmet_spiny, 0, false)
	}
	else
	{
	    snd3dw_stop(snd_helmet)
	    snd3dw_play(snd_helmet, 0, false)
	    with (instance_create(x, y, obj_smoke))
	        sprite_index = spr_starhelmet
	}
	with (instance_create(x, y, obj_score))
	    event_user(0)
	with (other.id)
	    event_user(0)
}

// (obj_iname, obj_rename)
function comun_iname_Draw_0() {
	var copy, new_string;
	draw_self()
	draw_set_font(global.font_google)
	draw_set_color(c_black)
	if (string_width(string_hash_to_newline(new_texto)) > 100)
	{
	    var copy = string_copy(new_texto, 0, 20)
	    var new_string = (copy + "...")
	}
	else
	    new_string = new_texto
	draw_text((x + 20), (y + 2), string_hash_to_newline(new_string))
}

// (obj_iname, obj_lp, obj_lun, obj_rename)
function comun_iname_Other_63() {
	var i_d = ds_map_find_value(async_load, "id")
	if (i_d == peticion)
	{
	    if ds_map_find_value(async_load, "status")
	    {
	        if (ds_map_find_value(async_load, "result") != "")
	        {
	            var text_temp = ds_map_find_value(async_load, "result")
	            var buff = string_replace_all(text_temp, "#", "")
	            new_texto = buff
	        }
	    }
	}
}

// (obj_iname, obj_rename)
function comun_iname_Step_0() {
	var buff;
	image_index = write
	if (!teclado_movil())
	{
	    if (write == 1)
	    {
	        if (string_width(string_hash_to_newline(new_texto)) < TX || keyboard_check(vk_backspace))
	        {
	            buff = string_replace_all(keyboard_string, "#", "")
	            new_texto = buff
	        }
	        else
	            keyboard_string = new_texto
	    }
	    if mouse_check_button_pressed(mb_left)
	    {
	        if (mouse_x >= x && mouse_x <= (x + TX) && mouse_y >= y && mouse_y <= (y + TY))
	        {
	            with (obj_lp)
	                write = 0
	            write = 1
	            keyboard_string = new_texto
	        }
	        else
	            write = 0
	    }
	    if keyboard_check(vk_return)
	        write = 0
	}
}

// (obj_input_desc, obj_input_rename, obj_rename_input)
function comun_input_desc_Other_63() {
	var i_d = ds_map_find_value(async_load, "id")
	if (i_d == peticion)
	{
	    if ds_map_find_value(async_load, "status")
	    {
	        if (ds_map_find_value(async_load, "result") != "")
	        {
	            text_temp = ds_map_find_value(async_load, "result")
	            var buff = string_replace_all(text_temp, "#", "")
	            new_texto = buff
	        }
	    }
	}
}

// (obj_key, obj_key_appear)
function comun_key_Other_10() {
	var _sk = snd_SMB_key_destroy
	if (global.apariencia == 3) _sk = snd_NSMBU_key_destroy
	else if (global.apariencia == 2) _sk = snd_SMB3_key_destroy
	snd3dw_stop(_sk)
	snd3dw_play(_sk, 0, false)
	imdead = instance_create((x + 8), (y + 8), obj_enemy_dead)
	imdead.girar = 1
	imdead.direct = 1
	switch global.apariencia
	{
	    case 0:
	        imdead.sprite_index = spr_SMB_key_deads
	        break
	    case 1:
	        imdead.sprite_index = spr_SMB3_key_deads
	        break
	    case 2:
	        imdead.sprite_index = spr_key_deads
	        break
	    case 3:
	        imdead.sprite_index = spr_NSMBU_key_deads
	        break
	}

	if (other.hspeed == 0)
	{
	    if ((other.bbox_left + (bbox_right / 2)) < (bbox_left + (bbox_right / 2)))
	        imdead.hspeed = 1
	    else if ((other.bbox_left + (bbox_right / 2)) > (bbox_left + (bbox_right / 2)))
	        imdead.hspeed = -1
	}
	else if (other.hspeed > 0)
	    imdead.hspeed = 1
	else if (other.hspeed < 0)
	    imdead.hspeed = -1
	instance_destroy()
}

// (obj_koopa, obj_koopa_red)
function comun_koopa_Draw_0() {
	if (paracaidas == 1)
	    draw_sprite_ext(spr_paracaidas, global.apariencia, (x - (3 * direct)), (y + para_y), 1, 1, image_angle, c_white, 1)
	draw_sprite_ext(sprite_index, image_index, suave(x), y, direct, image_yscale, image_angle, c_white, 1)
	if (wings == 1)
		draw_sprite_ext(sprite_wings, wings_anim, (x - (9 * direct)), (y-25), direct, 1, image_angle, c_white, 1)
}

// (obj_koopa_b, obj_koopa_red_b)
function comun_koopa_b_Draw_0() {
	if (paracaidas == 1)
	    draw_sprite_ext(spr_paracaidas, global.apariencia, (x - (6 * direct)), (y + para_y), 1, 1, image_angle, c_white, 1)
	draw_sprite_ext(sprite_index, image_index, suave(x), y, direct, image_yscale, image_angle, c_white, 1)
	if (wings == 1)
	    draw_sprite_ext(sprite_wings, wings_anim, (x - (8 * direct)), (y - 16), direct, 1, image_angle, c_white, 1)
}

// (obj_leafmaker, obj_snowmaker)
function comun_leafmaker_Step_2() {
	part_emitter_region(snow_sys, emitter, (camera_get_view_x(view_get_camera(0)) - 600), ((camera_get_view_x(view_get_camera(0)) + camera_get_view_width(view_get_camera(0))) + 600), camera_get_view_y(view_get_camera(0)), camera_get_view_y(view_get_camera(0)), 3, 0)
}

// (obj_link_atack, obj_link_dash_atack)
function comun_link_atack_Collision_obj_blockparent() {
	if (ready == 0 && other.ready == 0)
	{
	    with (other.id)
	    {
	        if (object_index == obj_noteblock || object_index == obj_musicblock || object_index == obj_noteblock_s)
	        {
	            ready = 1
	            vspeed = -2
	            alarm[0] = 7
	            event_user(0)
	        }
	        else
	        {
	            ready = 1
	            vspeed = -2
	            alarm[0] = 4
	            event_user(0)
	            event_user(1)
	        }
	    }
	    ready = 1
	}
}

// (obj_meteorites, obj_meteorites_big, obj_spike_ball)
function comun_meteorites_Collision_obj_mario() {
	mj_ctx_otro()
	if (other.bbox_bottom < ((bbox_top - vspeed) + 5) && (global.yoshi > 0 || other.stompstyle == 1))
	{
	    with (other.id)
	        event_user(1)
	    snd3dw_play(scr_snd_stomp(), 0, false)
	    instance_create(other.x, (other.y + 22), obj_spinthump)
	}
	else if instance_exists(obj_invincibility)
	    event_user(0)
	else
	{
	    with (other.id)
	        event_user(0)
	}
}

// (obj_muncher, obj_pokey, obj_spring_land)
function comun_muncher_Alarm_0() {
	if (instance_exists(mebelow) && instance_exists(obj_mario))
	    offsetxscale = (-mebelow.offsetxscale)
	switch offsetnext
	{
	    case 0:
	        offset = offsetxscale
	        break
	    case 1:
	        offset = 0
	        break
	    case 2:
	        offset = (-offsetxscale)
	        break
	    case 3:
	        offset = 0
	        break
	}

	offsetnext++
	if (offsetnext == 4)
	    offsetnext = 0
	alarm[0] = 12
}

// (obj_onewaygate_bottom, obj_onewaygate_left, obj_onewaygate_right)
function comun_onewaygate_bottom_Create_0() {
	switch global.apariencia
	{
	    case 0:
	        sprite_index = spr_SMB_oneway
	        break
	    case 1:
	        sprite_index = spr_SMB3_oneway
	        break
	    case 2:
	        sprite_index = spr_oneway
	        break
	    case 3:
	        sprite_index = spr_NSMBU_oneway
	        break
	}

	if (global.apariencia == 3)
	    image_speed = 0.2
	else
	    image_speed = 0.1
	rotacion = 0
	rot = 0
	up = 0
	rot_angle = 0
}

// (obj_onewaygate_bottom, obj_onewaygate_left, obj_onewaygate_right)
function comun_onewaygate_bottom_Step_2() {
	if (rot == 1)
	{
	    if (up == 0)
	    {
	        if (rotacion > (rot_angle - 5))
	            rotacion -= 1
	        else
	            up = 1
	    }
	    if (up == 1)
	    {
	        if (rotacion < (rot_angle + 5))
	            rotacion += 1
	        else
	            up = 2
	    }
	    else if (up == 2)
	    {
	        if (rotacion > rot_angle)
	            rotacion -= 1
	        else
	        {
	            up = 0
	            rot = 0
	        }
	    }
	}
	else
	    rotacion = rot_angle
}

// (obj_physicsparent, obj_waddlewing)
function comun_physicsparent_Other_13() {
	if ((hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4 - rampa_pie()), obj_solid, 0, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4 - rampa_pie()), obj_solid, 0, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_physicssolid, 0, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_physicssolid, 0, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_solidphy, 0, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_solidphy, 0, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_thwomp, 0, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_thwomp, 0, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_bullebill_base, 0, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_bullebill_base, 0, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_enemyparent_held, 0, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_enemyparent_held, 0, 0)) || (hspeed > 0 && collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_onewaygate_left, 0, 0)) || (hspeed < 0 && collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_onewaygate_right, 0, 0)))
	{
	    var col_one_left = collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_onewaygate_left, 0, 0)
	    var col_one_right = collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_onewaygate_right, 0, 0)
	    if (hspeed > 0 && col_one_left)
	    {
	        with (col_one_left)
	        {
	            rot = 1
	            event_user(0)
	        }
	    }
	    if (hspeed < 0 && col_one_right)
	    {
	        with (col_one_right)
	        {
	            rot = 1
	            event_user(0)
	        }
	    }
	    if (object_index == obj_galoomba_hold || object_index == obj_bobomb_hold)
	        direct = (-direct)
	    hspeed = (-hspeed)
	    if ((!(collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4 - rampa_pie()), obj_solid, 0, 0))) && (!(collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_physicssolid, 0, 0))) && (!(collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_solidphy, 0, 0))) && (!(collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_bullebill_base, 0, 0))) && (!(collision_rectangle((bbox_left - 1), (bbox_top + 1), bbox_left, (bbox_bottom - 4), obj_onewaygate_right, 0, 0))))
	    {
	        while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4), obj_physicssolid, 1, 0)
	            x--
	        while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4), obj_solidphy, 1, 0)
	            x--
	        while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4), obj_bullebill_base, 1, 0)
	            x--
	        while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4), obj_onewaygate_left, 1, 0)
	            x--
	    }
	    if ((!(collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4 - rampa_pie()), obj_solid, 0, 0))) && (!(collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_physicssolid, 0, 0))) && (!(collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_solidphy, 0, 0))) && (!(collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_bullebill_base, 0, 0))) && (!(collision_rectangle(bbox_right, (bbox_top + 1), (bbox_right + 1), (bbox_bottom - 4), obj_onewaygate_left, 0, 0))))
	    {
	        while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_physicssolid, 1, 0)
	            x++
	        while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_solidphy, 1, 0)
	            x++
	        while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_bullebill_base, 1, 0)
	            x++
	        while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4), obj_onewaygate_right, 1, 0)
	            x++
	    }
	    while collision_rectangle(bbox_right, (bbox_top + 4), bbox_right, (bbox_bottom - 4 - rampa_pie()), obj_solid, 1, 0)
	        x--
	    while collision_rectangle(bbox_left, (bbox_top + 4), bbox_left, (bbox_bottom - 4 - rampa_pie()), obj_solid, 1, 0)
	        x++
	}
}

// (obj_physicsparent, obj_player_goal_parent)
function comun_physicsparent_Step_0() {
	if (global.bg_level == "underwater" || (global.modo_noche == 1 && global.bg_level == "sky") || (global.modo_noche == 1 && global.bg_level == "airship") || (instance_exists(obj_lava_water) && y > (obj_lava_water.y + 16) && ((global.bg_level == "forest" && global.modo_noche == 0) || global.bg_level == "beach")))
	    swimming = 1
	else
	    swimming = 0
	event_user(3)
	event_user(4)
}

// (obj_pokey_res, obj_puente_res)
function comun_pokey_res_Collision_obj_parent_resource() {
	if (pos_cal == 1 && other != id)
	{
	    with (other.id)
	    {
	        if (object_index == obj_ground)
	        {
	            event_user(2)
	            instance_create(x, y, obj_tile_trigger)
	        }
	        else if (object_index != obj_platform_res && object_index != obj_platform_blue_res && object_index != obj_vine_res && object_index != obj_semisolid_platform1 && object_index != obj_mushroom_platform_res && object_index != obj_door_res && object_index != obj_door_exit_res && object_index != obj_door_switch_res && object_index != obj_door_switch_exit_res && object_index != obj_door_lock_exit_res && object_index != obj_door_lock_res && object_index != obj_grinder_res)
	            instance_destroy()
	    }
	}
}

// (obj_shell, obj_shell_held)
function comun_shell_Other_10() {
	imdead = instance_create(x, (y + 8), obj_enemy_dead)
	imdead.girar = 1
	switch sprite_index
	{
	    case spr_SMB_shell:
	        imdead.sprite_index = spr_SMB_shell_deads
	        break
	    case spr_SMB_shell_red:
	        imdead.sprite_index = spr_SMB_shell_red_deads
	        break
	    case spr_SMB_shell_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_SMB_shell_red_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_SMB_shell_buzzy_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_SMB_shell_buzzy_night_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_SMB_shell_buzzy:
	        imdead.sprite_index = spr_SMB_shell_buzzy_deads
	        imdead.image_index = 0
	        imdead.image_speed = 0
	        break
	    case spr_SMB_shell_buzzy_night:
	        imdead.sprite_index = spr_SMB_shell_buzzy_deads
	        imdead.image_index = 1
	        imdead.image_speed = 0
	        break
	    case spr_SMB_spiny_dead:
	        imdead.sprite_index = spr_SMB_shell_spiny_deads
	        break
	    case spr_SMB_shell_empty:
	        imdead.sprite_index = spr_SMB_shell_buzzy_empty_deads
	        break
	    case spr_SMB_shell_empty_night:
	        imdead.sprite_index = spr_SMB_shell_buzzy_empty_night_deads
	        break
	    case spr_SMB_shell_empty_spiny:
	        imdead.sprite_index = spr_SMB_shell_spiny_empty_deads
	        break
	    case spr_SMB3_shell:
	        imdead.sprite_index = spr_SMB3_koopa_deads
	        break
	    case spr_SMB3_shell_red:
	        imdead.sprite_index = spr_SMB3_koopa_red_deads
	        break
	    case spr_SMB3_shell_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_SMB3_shell_red_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_SMB3_spiny_dead:
	        imdead.sprite_index = spr_SMB3_shell_spiny_deads
	        break
	    case spr_SMB3_shell_buzzy_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_SMB3_shell_buzzy_night_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_SMB3_shell_buzzy:
	        imdead.sprite_index = spr_SMB3_shell_buzzy_deads
	        imdead.image_index = 0
	        imdead.image_speed = 0
	        break
	    case spr_SMB3_shell_buzzy_night:
	        imdead.sprite_index = spr_SMB3_shell_buzzy_deads
	        imdead.image_index = 1
	        imdead.image_speed = 0
	        break
	    case spr_SMB3_shell_empty:
	        imdead.sprite_index = spr_SMB3_shell_buzzy_empty_deads
	        break
	    case spr_SMB3_shell_empty_night:
	        imdead.sprite_index = spr_SMB3_shell_buzzy_empty_night_deads
	        break
	    case spr_SMB3_shell_spiny_empty:
	        imdead.sprite_index = spr_SMB3_shell_spiny_empty_deads
	        break
	    case spr_shell:
	        imdead.sprite_index = spr_shell_deads
	        break
	    case spr_shell_red:
	        imdead.sprite_index = spr_shell_red_deads
	        break
	    case spr_shell_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_shell_red_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_shell_buzzy:
	        imdead.sprite_index = spr_shell_buzzy_deads
	        break
	    case spr_shell_buzzy_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_spiny_dead:
	        imdead.sprite_index = spr_shell_spiny_deads
	        break
	    case spr_shell_buzzy_empty:
	        imdead.sprite_index = spr_buzzy_empty_deads
	        break
	    case spr_shell_spiny_empty:
	        imdead.sprite_index = spr_spiny_empty_deads
	        break
	    case spr_NSMBU_shell:
	        imdead.sprite_index = spr_NSMBU_shell_deads
	        break
	    case spr_NSMBU_shell_red:
	        imdead.sprite_index = spr_NSMBU_shell_red_deads
	        break
	    case spr_NSMBU_shell_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_NSMBU_shell_red_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_NSMBU_spiny_dead:
	        imdead.sprite_index = spr_NSMBU_shell_spiny_deads
	        break
	    case spr_NSMBU_shell_buzzy:
	        imdead.sprite_index = spr_NSMBU_shell_buzzy_deads
	        break
	    case spr_NSMBU_shell_buzzy_b:
	        imdead.sprite_index = sprite_index
	        break
	    case spr_NSMBU_shell_buzzy_empty:
	        imdead.sprite_index = spr_NSMBU_shell_buzzy_empty_deads
	        break
	    case spr_NSMBU_shell_spiny_empty:
	        imdead.sprite_index = spr_NSMBU_shell_spiny_empty_deads
	        break
	    default:
	        imdead.sprite_index = spr_shell_deads
	}

	if (dead_h == 0)
	{
	    if (other.hspeed == 0)
	    {
	        if ((other.bbox_left + (bbox_right / 2)) < (bbox_left + (bbox_right / 2)))
	            imdead.hspeed = 1
	        else if ((other.bbox_left + (bbox_right / 2)) > (bbox_left + (bbox_right / 2)))
	            imdead.hspeed = -1
	    }
	    else if (other.hspeed > 0)
	        imdead.hspeed = 1
	    else if (other.hspeed < 0)
	        imdead.hspeed = -1
	}
	else
	{
	    imdead.hspeed = 0
	    with (instance_create(imdead.x, (imdead.y - 5), obj_smoke))
	        sprite_index = spr_spinthump
	}
	instance_destroy()
}

// (obj_shell_drybones, obj_shell_drybones_held)
function comun_shell_drybones_Other_10() {
	snd3dw_play(scr_snd_break(), 0, false)
	switch global.apariencia
	{
	    case 0:
	        s_dry = spr_SMB_shell_drybones_deads
	        break
	    case 1:
	        s_dry = spr_SMB3_shell_drybones_deads
	        break
	    case 2:
	        s_dry = spr_shell_drybones_deads2
	        break
	    case 3:
	        s_dry = spr_NSMBU_shell_drybones_deads
	        break
	}

	imdead = instance_create(x, y, obj_enemy_dead)
	imdead.girar = 1
	imdead.sprite_index = s_dry
	imdead.image_speed = 0
	imdead.image_index = 0
	imdead.direct = direct
	imdead.gravity = 0.16
	imdead2 = instance_create(x, y, obj_enemy_dead)
	imdead2.girar = 1
	imdead2.sprite_index = s_dry
	imdead2.image_speed = 0
	imdead2.image_index = 1
	imdead2.direct = direct
	imdead2.gravity = 0.16
	imdead3 = instance_create(x, y, obj_enemy_dead)
	imdead3.girar = 1
	imdead3.sprite_index = s_dry
	imdead3.image_speed = 0
	imdead3.image_index = 2
	imdead3.direct = direct
	imdead3.gravity = 0.16
	imdead.hspeed = -0.5
	imdead.vspeed = -0.5
	imdead2.hspeed = -0.5
	imdead3.hspeed = 0.5
	instance_destroy()
}

// (obj_spring_land, obj_spring_land)
function comun_spring_land_Collision_obj_buzzybeetle() {
	if (other.wings == 0)
	{
	    if (collision_rectangle(bbox_left, bbox_top, (bbox_right - 4), bbox_top, obj_physicsparent, 0, 0) && (other.bbox_left + (bbox_right / 2)) < (bbox_left + (bbox_right / 2)))
	    {
	        other.hspeed = -3
	        if (other.inup == 1)
	            other.inup = 0
	        else
	            other.vspeed = (-(2.9 - (1.5 * swimming)))
	        event_user(1)
	    }
	    else if (collision_rectangle((bbox_left - 4), bbox_top, bbox_right, bbox_top, obj_physicsparent, 0, 0) && (other.bbox_left + (bbox_right / 2)) > (bbox_left + (bbox_right / 2)))
	    {
	        other.hspeed = 3
	        if (other.inup == 1)
	            other.inup = 0
	        else
	            other.vspeed = (-(2.9 - (1.5 * swimming)))
	        event_user(1)
	    }
	}
}

// (obj_thwomp, obj_thwomp_b)
function comun_thwomp_Other_10() {
	imdead = instance_create(x, y, obj_enemy_dead)
	imdead.girar = 1
	imdead.direct = direct
	imdead.sprite_index = sprite_index
	imdead.image_index = image_index
	if (dead_h == 0)
	{
	    if (other.hspeed == 0)
	    {
	        if ((other.bbox_left + (bbox_right / 2)) < (bbox_left + (bbox_right / 2)))
	            imdead.hspeed = 1
	        else if ((other.bbox_left + (bbox_right / 2)) > (bbox_left + (bbox_right / 2)))
	            imdead.hspeed = -1
	    }
	    else if (other.hspeed > 0)
	        imdead.hspeed = 1
	    else if (other.hspeed < 0)
	        imdead.hspeed = -1
	}
	else
	{
	    imdead.hspeed = 0
	    with (instance_create(imdead.x, (imdead.y - 5), obj_smoke))
	        sprite_index = spr_spinthump
	}
	instance_destroy()
}

// (obj_tongue, obj_tongue_blue)
function comun_tongue_Collision_obj_coin10() {
	if (!hunger)
	{
	    hunger = 1
	    ready = 1
	    alarm[0] = 8
	    foodsprite = other.sprite_index
	    foodoffset = 8
	    snd3dw_stop(snd_coin10)
	    snd3dw_play(snd_coin10, 0, false)
	    if (other.object_index == obj_coin50)
	        { global.coins += 50; cond_suma(49) }
	    else if (other.object_index == obj_coin30)
	        { global.coins += 30; cond_suma(48) }
	    else
	        { global.coins += 10; cond_suma(47) }
	    with (instance_create(other.x, other.y, obj_score))
	        event_user(0)
	    if (global.apariencia != 0)
	        instance_create((other.x + 8), other.y, obj_sparkles_coin)
	    with (other.id)
	        instance_destroy()
	}
}

// (obj_wings_dead, obj_wings_dead_b)
function comun_wings_dead_Step_0() {
	if (sprite_index == spr_wings_deads)
	{
	    if (vol == 0)
	    {
	        image_angle -= 5
	        if (image_angle <= -90)
	            vol = 1
	    }
	    else if (vol == 1)
	    {
	        image_angle += 5
	        if (image_angle >= -50)
	            vol = 2
	    }
	    else if (vol == 2)
	    {
	        image_angle -= 5
	        if (image_angle <= -90)
	            vol = 1
	    }
	}
	else if (vol == 0)
	{
	    image_angle += 5
	    if (image_angle >= 90)
	        vol = 1
	}
	else if (vol == 1)
	{
	    image_angle -= 5
	    if (image_angle <= 50)
	        vol = 2
	}
	else if (vol == 2)
	{
	    image_angle += 5
	    if (image_angle >= 90)
	        vol = 1
	}
	if (vspeed > 0)
	{
	    if (global.bg_level == "underwater" || (global.bg_level == "sky" && global.modo_noche == 1) || (global.bg_level == "airship" && global.modo_noche == 1))
	    {
	        if (vspeed > 0.8)
	            vspeed = 0.8
	    }
	    else if (vspeed > 1.8)
	        vspeed = 1.8
	    if ((y - 8) > room_height)
	        instance_destroy()
	}
}

var mundos, _wrapper,_list, _map, _list2, j, z, _map2, o_ground, _list3, k, _map3, object, o_objecto, _list4, l, _map4, _list5, _map5, sprite, _list6, _map6, _list7, _map7, _list8, _map8;
var _pend = global.zona_pend   // solo se cambia de zona: el nivel viene de memoria (scr_zonas)
if (!_pend)
{
    global.zona = 0
    global.zona_otra = ""
    global.zona_forma = ""
}
global.zona_vertical = 0
room_height = 432
if (global.levelguardabot != "" || _pend)
{
    if (_pend || file_exists((global.directorio + global.levelguardabot)))
    {
        mundos = zona_leer(global.directorio + global.levelguardabot)
        // Archivo dañado o ilegible: se avisa en vez de abrir el editor vacío sin decir nada
        if (_pend ? (!swe_351_es_mapa(mundos) || !ds_map_exists(mundos, "MAIN")) : nivel_roto(mundos))
        {
            if (!_pend && !global.ed_red)
            {
                global.repara_nivel = global.levelguardabot
                repara_pregunta(method(obj_persistent.id, function() {   // (este objeto se borra ahora mismo)
                    var _n = repara_guardado(global.repara_nivel)
                    if (_n == "") exit
                    scr_toast(0, global.repara_aviso)
                    global.repara_aviso = ""
                    global.last_level = _n
                    room_restart()
                }))
            }
            else
                scr_toast(1, tr("No se pudo leer el nivel: ", "Could not read the level: ", "Não foi possível ler o nível: ", "Impossibile leggere il livello: ", "无法读取关卡：") + string(global.levelguardabot))
            if instance_exists(obj_levelmanager)
                obj_levelmanager.leveltime = 300
            event_user(1)
            event_user(2)
            instance_destroy()
            exit
        }
        _wrapper = zona_elegir(mundos)
        _list = ds_map_find_value(_wrapper, "AJUSTES")
        _map = ds_list_find_value(_list, 0)
        // En el editor en red el nivel es del anfitrión: se puede editar igual
        if (!_pend && !global.ed_red && !autor_es_propio(ds_map_find_value(_map, "user")))
        {
            ds_map_destroy(_wrapper)
            global.zona_otra = ""
            scr_toast(1, scr_language(96))
            if instance_exists(obj_levelmanager)
                obj_levelmanager.leveltime = 300
            event_user(1)
            event_user(2)
            instance_destroy()
            exit
        }
        if (_pend)
            global.save_changes = global.zona_save
        else
        {
            global.save_changes = global.levelguardabot
            global.last_level = global.levelguardabot
        }
        global.apariencia = ds_map_find_value(_map, "apariencia")
        if (global.apariencia > 3 || global.apariencia < 0)
            global.apariencia = choose(0, 1, 2, 3)
        global.estilo_3dw = estilo_3dw_de(_map)
        global.bg_level = entorno_cargar(ds_map_find_value(_map, "entorno"))
        if (global.bg_level != "ground" && global.bg_level != "underground" && global.bg_level != "castle" && global.bg_level != "underwater" && global.bg_level != "desert" && global.bg_level != "ghost" && global.bg_level != "airship" && global.bg_level != "sky" && global.bg_level != "forest" && global.bg_level != "snow" && global.bg_level != "beach" && global.bg_level != "fall" && global.bg_level != "mountain")
            global.bg_level = "ground"
        global.modo_noche = ds_map_find_value(_map, "modo_noche")
        if (global.modo_noche != 0 && global.modo_noche != 1)
            global.modo_noche = 0
        if instance_exists(obj_levelmanager)
        {
            obj_levelmanager.leveltime = ds_map_find_value(_map, "cronometro")
            if (obj_levelmanager.leveltime > 500 || obj_levelmanager.leveltime < 10)
                obj_levelmanager.leveltime = 300
        }
        global.autoavance = ds_map_find_value(_map, "autoavance")
        if (global.autoavance > 3 || global.autoavance < 0)
            global.autoavance = 0
        if instance_exists(obj_ground2)
        {
            obj_ground2.y = ds_map_find_value(_map, "ground2")
            obj_ground2.size_y = ((432 - obj_ground2.y) / 16)
            // Si el suelo de salida es más alto que antes, Mario se queda encima y no enterrado
            with (obj_mario_editor)
            {
                if (y > obj_ground2.y && x >= obj_ground2.x && x < obj_ground2.x + obj_ground2.size_x * 16)
                {
                    y = obj_ground2.y
                    y_draw = y
                    prev_y = y
                }
            }
        }
        if instance_exists(obj_ground3)
        {
            obj_ground3.x = ds_map_find_value(_map, "ground3_x")
            obj_ground3.y = ds_map_find_value(_map, "ground3_y")
            obj_ground3.size_y = ((432 - obj_ground3.y) / 16)
        }
        room_width = ds_map_find_value(_map, "size")
        if (room_width > 9216)
            room_width = 9216
        if (room_width < 384)
            room_width = 496
        zona_medidas(_map)
        zona_suelos(false)
        if instance_exists(obj_card_bout)
        {
            obj_card_bout.pos_y = ds_map_find_value(_map, "water_level")
            obj_card_bout.pos_y_limit = ds_map_find_value(_map, "water_level_limit")
            global.water_speed = ds_map_find_value(_map, "water_level_speed")
            if (global.water_speed != 0.2 && global.water_speed != 0.5 && global.water_speed != 0.8)
                global.water_speed = 0.2
        }
        global.etiqueta1_temp = ds_map_find_value(_map, "etiqueta1")
        global.etiqueta2_temp = ds_map_find_value(_map, "etiqueta2")
        global.condiciones = ds_map_find_value(_map, "condiciones")
        global.condiciones_type = ds_map_find_value(_map, "condiciones_type")
        global.condiciones_object = ds_map_find_value(_map, "condiciones_object")
        global.condiciones_count = ds_map_find_value(_map, "condiciones_count")
        cond_revisa()   // (scr_condiciones)
        if ds_map_exists(_map, "ds_s")
            global.sounds_level = ds_map_find_value(_map, "ds_s")
        if (global.sounds_level != 0 && global.sounds_level != 1)
            global.sounds_level = 0
		if ds_map_exists(_map, "meteorites")
            global.meteoritos = ds_map_find_value(_map, "meteorites")
        if (global.meteoritos != 0 && global.meteoritos != 1)
            global.meteoritos = 0
		if ds_map_exists(_map, "description")
            global.desc = ds_map_find_value(_map, "description")
        event_user(1)
        event_user(2)
        _list2 = ds_map_find_value(_wrapper, "SUELO")
        for (j = 0; j < ds_list_size(_list2); j++)
        {
            _map2 = ds_list_find_value(_list2, j)
            o_ground = instance_create(0, 0, obj_ground)
			o_ground.x = ds_map_find_value(_map2, "x_pos")
			o_ground.y = ds_map_find_value(_map2, "y_pos")
			o_ground.x_draw = ds_map_find_value(_map2, "x_pos")
			o_ground.y_draw = ds_map_find_value(_map2, "y_pos")
            o_ground.image_index = ds_map_find_value(_map2, "index")
            if (ds_map_exists(_map2, "rampa")) o_ground.rampa = ds_map_find_value(_map2, "rampa")
        }
        // Niveles de SMM:WE 3.5.1: recalcular cada pieza del suelo con el autoajuste de OpenWE
        if (ds_map_exists(mundos, "RECALCULAR_SUELO"))
        {
            suelo_rejilla_abrir()
            with (obj_ground)
                image_index = scr_auto_tile()
            suelo_rejilla_cerrar()
        }
        _list3 = ds_map_find_value(_wrapper, "NIVEL")
        for (k = 0; k < ds_list_size(_list3); k++)
        {
            _map3 = ds_list_find_value(_list3, k)
            object = asset_get_index(ds_map_find_value(_map3, "object"))
            if (object != obj_tuberia_res && object != obj_cannon_res && object != obj_cannon_red_res && object != obj_semisolid_platform1 && object != obj_mushroom_platform_res && object != obj_vine_res && object != obj_pokey_res && object != obj_bullebill_base_red_res && object != obj_bullebill_base_res && object != obj_platform_res && object != obj_platform_blue_res && object != obj_puente_res && object != obj_door_res && object != obj_door_exit_res && object != obj_door_switch_res && object != obj_door_switch_exit_res && object != obj_door_lock_res && object != obj_door_lock_exit_res && (object != obj_cinta_res) && (object != obj_cinta_on_res) && object != obj_ground && object != obj_slopes)
            {
                o_objecto = instance_create(0, 0, object)
                o_objecto.x = ds_map_find_value(_map3, "x_pos")
                o_objecto.y = ds_map_find_value(_map3, "y_pos")
                o_objecto.x_draw = ds_map_find_value(_map3, "x_pos")
                o_objecto.y_draw = ds_map_find_value(_map3, "y_pos")
                o_objecto.sprout = ds_map_find_value(_map3, "sprout")
                o_objecto.direct_t = ds_map_find_value(_map3, "direct_t")
                o_objecto.progresivo = ds_map_find_value(_map3, "progresivo")
                o_objecto.wings = ds_map_find_value(_map3, "wings")
                o_objecto.rotacion = ds_map_find_value(_map3, "rotacion")
                o_objecto.paracaidas = ds_map_find_value(_map3, "paracaidas")
                o_objecto.key = ds_map_find_value(_map3, "key")
                o_objecto.inup = ds_map_find_value(_map3, "inup")
                o_objecto.modo_water = ds_map_find_value(_map3, "modo_water")
                o_objecto.s_scaley = ds_map_find_value(_map3, "s_scaley")
                o_objecto.elem = ds_map_exists(_map3, "elem") ? ds_map_find_value(_map3, "elem") : 0
                if (ds_map_exists(_map3, "ruta")) o_objecto.ruta = ds_map_find_value(_map3, "ruta")
            }
        }
        _list4 = ds_map_find_value(_wrapper, "TUBERIAS")
        for (l = 0; l < ds_list_size(_list4); l++)
        {
            _map4 = ds_list_find_value(_list4, l)
            o_objecto = instance_create(0, 0, obj_tuberia_res)
            o_objecto.x = ds_map_find_value(_map4, "x_pos")
            o_objecto.y = ds_map_find_value(_map4, "y_pos")
            o_objecto.x_draw = ds_map_find_value(_map4, "x_pos")
            o_objecto.y_draw = ds_map_find_value(_map4, "y_pos")
            o_objecto.size = ds_map_find_value(_map4, "size")
            o_objecto.rotacion = ds_map_find_value(_map4, "rotacion")
            o_objecto.R = ds_map_find_value(_map4, "rotacion")
            o_objecto.direct_t = ds_map_find_value(_map4, "direct_t")
            o_objecto.s_scalex = ds_map_find_value(_map4, "scalex")
            o_objecto.color = ds_map_find_value(_map4, "color")
            o_objecto.plant = ds_map_find_value(_map4, "mask")
            o_objecto.image_xscale = ds_map_find_value(_map4, "xscale")
            o_objecto.image_yscale = ds_map_find_value(_map4, "yscale")
            if ds_map_exists(_map4, "enemigo")
                o_objecto.enemigo = ds_map_find_value(_map4, "enemigo")
            if ds_map_exists(_map4, "camino")
                o_objecto.camino = true
            if ds_map_exists(_map4, "zona_id")
                o_objecto.zona_id = ds_map_find_value(_map4, "zona_id")
            if ds_map_exists(_map4, "warp")
            {
                o_objecto.warp = ds_map_find_value(_map4, "warp")
                o_objecto.t_x_pos = ds_map_find_value(_map4, "t_x_pos")
                o_objecto.t_y_pos = ds_map_find_value(_map4, "t_y_pos")
                o_objecto.t_size = ds_map_find_value(_map4, "t_size")
                o_objecto.t_rotacion = ds_map_find_value(_map4, "t_rotacion")
                o_objecto.t_direct_t = ds_map_find_value(_map4, "t_direct_t")
                o_objecto.t_s_scalex = ds_map_find_value(_map4, "t_s_scalex")
                o_objecto.t_color = ds_map_find_value(_map4, "t_color")
                o_objecto.t_xscale = ds_map_find_value(_map4, "t_xscale")
                o_objecto.t_yscale = ds_map_find_value(_map4, "t_yscale")
            }
        }
        _list5 = ds_map_find_value(_wrapper, "DECORACION")
        for (l = 0; l < ds_list_size(_list5); l++)
        {
            _map5 = ds_list_find_value(_list5, l)
            object = asset_get_index(ds_map_find_value(_map5, "object"))
            sprite = asset_get_index(ds_map_find_value(_map5, "sprite"))
            o_objecto = instance_create(0, 0, object)
            o_objecto.x = ds_map_find_value(_map5, "x_pos")
            o_objecto.y = ds_map_find_value(_map5, "y_pos")
            o_objecto.sprite_index = sprite
            o_objecto.image_index = ds_map_find_value(_map5, "index")
        }
        _list6 = ds_map_find_value(_wrapper, "CANNON")
        for (l = 0; l < ds_list_size(_list6); l++)
        {
            _map6 = ds_list_find_value(_list6, l)
            object = asset_get_index(ds_map_find_value(_map6, "object"))
            o_objecto = instance_create(0, 0, object)
            o_objecto.x = ds_map_find_value(_map6, "x_pos")
            o_objecto.y = ds_map_find_value(_map6, "y_pos")
            o_objecto.x_draw = ds_map_find_value(_map6, "x_pos")
            o_objecto.y_draw = ds_map_find_value(_map6, "y_pos")
            o_objecto.direct = ds_map_find_value(_map6, "direct")
            o_objecto.d = ds_map_find_value(_map6, "down")
            o_objecto.u = ds_map_find_value(_map6, "up")
            o_objecto.l = ds_map_find_value(_map6, "left")
            o_objecto.r = ds_map_find_value(_map6, "right")
        }
        _list7 = ds_map_find_value(_wrapper, "PLATAFORMAS")
        for (l = 0; l < ds_list_size(_list7); l++)
        {
            _map7 = ds_list_find_value(_list7, l)
            object = asset_get_index(ds_map_find_value(_map7, "object"))
            o_objecto = instance_create(0, 0, object)
            o_objecto.x = ds_map_find_value(_map7, "x_pos")
            o_objecto.y = ds_map_find_value(_map7, "y_pos")
            o_objecto.x_draw = ds_map_find_value(_map7, "x_pos")
            o_objecto.y_draw = ds_map_find_value(_map7, "y_pos")
            o_objecto.size_x = ds_map_find_value(_map7, "width")
            o_objecto.size_y = ds_map_find_value(_map7, "height")
            o_objecto.sprite_index = asset_get_index(ds_map_find_value(_map7, "sprite"))
            o_objecto.color = ds_map_find_value(_map7, "color")
            o_objecto.depth = ds_map_find_value(_map7, "depth")
            o_objecto.direct_t = ds_map_find_value(_map7, "direct_t")
            o_objecto.wings = ds_map_find_value(_map7, "wings")
        }
        _list8 = ds_map_find_value(_wrapper, "PUERTAS")
        for (l = 0; l < ds_list_size(_list8); l++)
        {
            _map8 = ds_list_find_value(_list8, l)
            object = asset_get_index(ds_map_find_value(_map8, "object"))
            if ((object == obj_door_res && limit_door_1 < 4) || (object == obj_door_switch_res && limit_door_2 < 4) || (object == obj_door_lock_res && limit_door_3 < 4))
            {
                o_objecto = instance_create(0, 0, object)
                o_objecto.x = ds_map_find_value(_map8, "x_pos")
                o_objecto.y = ds_map_find_value(_map8, "y_pos")
                o_objecto.x_draw = ds_map_find_value(_map8, "x_pos")
                o_objecto.y_draw = ds_map_find_value(_map8, "y_pos")
                o_objecto.door_x = ds_map_find_value(_map8, "door_x")
                o_objecto.door_y = ds_map_find_value(_map8, "door_y")
                if (object == obj_door_res)
                    limit_door_1++
                else if (object == 590)
                    limit_door_2++
                else
                    limit_door_3++
            }
        }
        ds_map_destroy(_wrapper)
        instance_destroy()
    }
    else
    {
        // No está el archivo del nivel: se avisa (antes se abría el editor vacío sin decir nada)
        scr_toast(1, tr("No se encontró el nivel: ", "Level not found: ", "Nível não encontrado: ", "Livello non trovato: ", "找不到关卡：") + string(global.levelguardabot))
        if instance_exists(obj_levelmanager)
            obj_levelmanager.leveltime = 300
        event_user(1)
        event_user(2)
        instance_destroy()
    }
}
else
{
    if instance_exists(obj_levelmanager)
        obj_levelmanager.leveltime = 300
    event_user(1)
    event_user(2)
    instance_destroy()
}
if instance_exists(obj_editormanager)
{
    with (obj_creator_jugar_editar)
        event_user(2)
}
else
{
    if (global.postnivel == 1)
    {
        global.checkpoint = -4
        global.checkpointroom = -4
        global.checkpoint_x = 0
        global.checkpoint_y = 0
    }
	if global.dsm = 1 and !instance_exists(obj_button_superado)
		global.coins = 0	
    // Desafío de Mario Sin Fin: cada muerte cuesta una vida; sin vidas, Game Over
    if (global.aniv_activo)
    {
        // Super Anniversary World: una vida menos; sin vidas, Game Over y vuelta al primer nivel
        if (!aniv_perder_vida())
        {
            room_goto(rm_gameover)
            exit
        }
    }
    else if (global.sm_activo)
    {
        // Supermundos: una vida menos; sin vidas, Game Over y al principio del mundo
        if (!sm_perder_vida())
        {
            global.online_return = 0
            room_goto(rm_gameover)
            exit
        }
    }
    else if (global.dsm == 1)
    {
        global.lives--
        if (global.lives <= 0)
        {
            global.lives = 0
            global.sf_resultado = "gameover"
            global.online_return = 0
            sinfin_game_over()
            room_goto(rm_gameover)
            exit
        }
        sinfin_guardar()
    }
    scr_restart()
}


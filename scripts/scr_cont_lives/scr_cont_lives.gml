// Contador de 1-UP del Desafío de Mario Sin Fin (como en 3.5.1: un sprite por estilo).
// Estaba vacía y devolvía undefined: en la web no se dibujaba nada, pero en las versiones
// nativas (APK) draw_sprite_ext da error y el juego se cierra al empezar un nivel del desafío.
function scr_cont_lives() {
	switch (global.apariencia)
	{
		case 0: return spr_SMB_cont_lives;
		case 1: return spr_SMB3_cont_lives;
		case 3: return spr_NSMBU_cont_lives;
	}
	return spr_cont_lives;
}

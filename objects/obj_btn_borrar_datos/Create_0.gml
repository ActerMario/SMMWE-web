/// @description Botón "Borrar datos" del menú principal
confirmando = false
esperar_soltar = false
hover = 0      // 0 nada, 1 botón, 2 sí, 3 no
hover_antes = false

// Textos en el idioma actual (se vuelven a poner al abrir la advertencia, por si se cambió el idioma en Ajustes)
textos = function() {
    switch (global.idioma)
    {
        case 0:  txt_boton = "Borrar datos"; txt_aviso = "¿Estás seguro?"; txt_detalle = "Se borrarán tus niveles, ajustes y progreso.\nEl juego se reiniciará."; txt_si = "Sí"; txt_no = "No"; break;
        case 2:  txt_boton = "Apagar dados"; txt_aviso = "Tem certeza?"; txt_detalle = "Seus níveis, ajustes e progresso serão apagados.\nO jogo será reiniciado."; txt_si = "Sim"; txt_no = "Não"; break;
        case 3:  txt_boton = "Elimina dati"; txt_aviso = "Sei sicuro?"; txt_detalle = "Livelli, impostazioni e progressi verranno eliminati.\nIl gioco verrà riavviato."; txt_si = "Sì"; txt_no = "No"; break;
        case 4:  txt_boton = "删除数据"; txt_aviso = "你确定吗？"; txt_detalle = "你的关卡、设置和进度都将被删除。\n游戏将会重新启动。"; txt_si = "是"; txt_no = "否"; break;
        default: txt_boton = "Delete data"; txt_aviso = "Are you sure?"; txt_detalle = "Your levels, settings and progress will be deleted.\nThe game will restart."; txt_si = "Yes"; txt_no = "No"; break;
    }
}
textos()

// Geometría en coordenadas de la vista (384x216). El botón imita a obj_btn_social (16x16, y = 185)
bw = 16; bh = 16
bx = 16; by = 185
mw = 232; mh = 96
mx = (384 - mw) div 2; my = (216 - mh) div 2
ow = 48; oh = 16
sx = mx + mw div 2 - ow - 6; nx = mx + mw div 2 + 6; oy = my + mh - oh - 8

// En Ajustes: botón pequeño al lado de VSYNC (spr_aj_sombras, 17x19), junto al de las sombras
abx = 154; aby = 191; abw = 17; abh = 19
anim_h = 0
en_ajustes = false

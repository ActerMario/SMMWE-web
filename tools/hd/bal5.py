for R in('HD','OpenWE'):
    p=f'D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-{R}/scripts/scr_artilugios/scr_artilugios.gml'
    s=open(p,encoding='utf8',newline='').read();crlf='\r\n' in s;s=s.replace('\r\n','\n')
    i=s.index('// Cuelga de la mano: al moverlo');j=s.index('function bal_fin()')
    s=s[:i]+'''// Todo el rato de un lado a otro y siempre igual, se mueva mucho, poco o nada (medido en la 5.0.0: 13 grados, 0,42 s)
global.bal_a = 0
global.bal_t = -1   // cuándo se ha pulsado
global.bal_e = 1
global.bal_on = false
function bal_paso()
{
	if (!mouse_check_button(mb_left))
	{
		global.bal_t = -1
		global.bal_a = 0
		global.bal_e = 1
		exit
	}
	if (global.bal_t < 0) global.bal_t = current_time
	var _t = current_time - global.bal_t
	global.bal_a = 13 * sin(_t * 2 * pi / 420)
	global.bal_e = global.hd ? 1 + 0.2 * min(1, _t / 100) : 1   // en HD crece un poco al cogerlo, como en la 5.0.0
}
// (self = el objeto) Antes y después de dibujarlo
function bal_ini()
{
	if (global.bal_on || drag != 1 || global.bal_t < 0) exit
	var _g = max(1, bbox_right - bbox_left, bbox_bottom - bbox_top)
	var _a = global.bal_a * min(1, 36 / _g), _e = 1 + (global.bal_e - 1) * min(1, 36 / _g)
	var _x = (bbox_left + bbox_right) / 2, _y = (bbox_top + bbox_bottom) / 2
	global.bal_on = true
	matrix_set(matrix_world, matrix_multiply(matrix_build(-_x, -_y, 0, 0, 0, 0, 1, 1, 1), matrix_build(_x, _y, 0, 0, 0, _a, _e, _e, 1)))
}
'''+s[j:]
    s=s.replace('#macro BAL_SIGNO 1\n','')
    open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if crlf else s)

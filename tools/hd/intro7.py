# Intro HD como la 5.0.0: el logo crece en el centro, WORLD ENGINE sube desde abajo y al acabar la voz todo sube a su sitio
B='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/'
def ed(p,f):
    s=open(B+p,encoding='utf8',newline='').read();c='\r\n' in s;s=f(s.replace('\r\n','\n'));open(B+p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if c else s)
ed('scripts/scr_anim_hover/scr_anim_hover.gml',lambda s:s.rstrip()+'''

// ---------- Logo de la intro (medido en la 5.0.0 a 60 fps). Milisegundos desde que asoma ----------
// (self = obj_intro_controller) empieza: el logo ya está en su sitio y lo que se mueve es el dibujo
function intro5_empieza() {
	ready = 3
	vspeed = 0
	gravity = 0
	y = camera_get_view_y(view_get_camera(0))
	date = 1
	intro5_t = current_time
	intro5_voz = 0
}
function intro5_paso() {
	var _t = current_time - intro5_t
	if (intro5_voz == 0 && _t >= 180) {
		intro5_voz = 1
		snd3dw_play(snd_SMM_intro, 0, false)
	}
	if (_t >= 4830) {
		ready = 4
		with (obj_persistent) alarm[4] = 1
	}
}
// cuánto está por debajo de su sitio: en el centro, baja un poco para coger impulso y sube de golpe
function intro5_dy(_t) {
	if (_t < 3730) return 43;
	var _b = 43 + 51 * (1 - exp(-0.012 * (_t - 3730)))
	if (_t < 4180) return _b;
	return _b * (1 - curva(_t - 4180, [0,0, 33,.036, 67,.076, 100,.137, 133,.224, 167,.347, 200,.528, 233,.785, 267,.958, 300,1]));
}
function intro5_letra(_s, _f, _lx, _ly, _e, _d, _a) {
	draw_sprite_ext(_s, _f, x + 192 + (_lx - 192) * _e, y + _d + 59 + (_ly - 59) * _e, _e, _e, 0, c_white, _a)
}
function intro5_dibuja() {
	var _t = (ready == 3) ? current_time - intro5_t : 5000
	var _d = intro5_dy(_t)
	var _e = curva(_t, [0,.9, 67,1.1, 100,1.25, 133,1.36, 167,1.43, 200,1.48, 233,1.52, 300,1.56, 367,1.584, 400,1.6, 433,1.56, 467,1.49, 500,1.4, 533,1.27, 567,1.08, 600,1.03, 633,1.08, 700,1.11, 733,1.12, 767,1.07, 800,1.02, 833,1])
	var _a = clamp(_t / 260, 0, 1)
	intro5_letra(spr_letters_super, 0, 96, 36, _e, _d, _a)
	if (current_month == 12) intro5_letra(spr_gorro_navidad, 0, 89, 27, _e, _d, _a)
	var _n = [0, 1, 2, 3, 4, 0, 1, 5, 6, 2], _x = [96, 119, 138, 157, 165, 195, 218, 237, 256, 273]
	for (var _i = 0; _i < 10; _i++) intro5_letra(spr_letters, _n[_i], _x[_i], 57, _e, _d, _a)
	if (_t >= 1020) {
		var _q = exp(-0.00566 * (_t - 1050))
		draw_sprite_ext(spr_we, 0, x + 214, y + 90 + _d + (74 + global.vdy) * _q, 1 + .87 * _q, 1 + .87 * _q, 0, c_white, 1)
	}
}
''')
def st(s):
    assert s.startswith('if (ready == 1)');return 'if (global.hd && ready == 1) intro5_empieza()   // (scr_anim_hover)\nif (ready == 3) intro5_paso()\n'+s
ed('objects/obj_intro_controller/Step_2.gml',st)
def dr(s):
    k='draw_sprite(spr_letters_super, 0,';assert s.count(k)==1;return s.replace(k,'if (ready >= 3)\n{\n    intro5_dibuja()   // HD, como en la 5.0.0 (scr_anim_hover)\n    exit\n}\n'+k)
ed('objects/obj_intro_controller/Draw_0.gml',dr)
ed('objects/obj_intro_controller/Create_0.gml',lambda s:s.replace('ready = 0\n','ready = 0\nintro5_t = 0\nintro5_voz = 0\n',1))

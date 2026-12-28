# goomba y goombrat (pequeños y grandes) caminan mientras los tienes cogidos (solo HD)
B='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/'
def ed(p,f):
    s=open(B+p,encoding='utf8',newline='').read();c='\r\n' in s;s=f(s.replace('\r\n','\n'));open(B+p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if c else s)
def uno(a,b):
    def f(s):
        assert s.count(a)==1,(a,s.count(a));return s.replace(a,b)
    return f
ed('scripts/scr_artilugios/scr_artilugios.gml',lambda s:s.rstrip()+'''

// (self = el objeto del editor) Cogido con la mano, el goomba camina con su sprite de jugar. true si lo ha dibujado
function anda_cogido()
{
	if (!global.hd || drag != 1) return false
	var _s = -1, _a = global.apariencia, _g = 1
	switch (object_index)
	{
		case obj_goomba_res:
			if (_a == 0) _s = spr_SMB_goomba
			if (_a == 1) _s = spr_SMB3_goomba
			if (_a == 2) _s = spr_galoomba
			if (_a == 3) _s = spr_NSMBU_goomba
			break
		case obj_goombrat_res:
			if (_a == 0) _s = spr_SMB_goomba2
			if (_a == 1) _s = spr_SMB3_goomba2
			if (_a == 2) _s = spr_galoomba2
			if (_a == 3) _s = spr_NSMBU_goombrat
			break
		case obj_goomba_b_res:
			_g = 2
			if (_a == 0) _s = spr_SMB_goomba_b
			if (_a == 1) _s = spr_SMB3_goomba_b
			if (_a == 2) _s = spr_galoomba_b
			if (_a == 3) _s = spr_NSMBU_goomba_b
			break
		case obj_goombrat_b_res:
			_g = 2
			if (_a == 0) _s = spr_SMB_goomba2_b
			if (_a == 1) _s = spr_SMB3_goomba2_b
			if (_a == 2) _s = spr_galoomba2_b
			if (_a == 3) _s = spr_NSMBU_goombrat_b
			break
	}
	if (_s < 0) return false
	// el mismo ritmo que jugando: 9 dibujos por segundo (30 en NSMBU)
	var _f = floor(current_time * (_a == 3 ? 0.03 : 0.009)) mod sprite_get_number(_s)
	draw_sprite_ext(_s, _f, x_draw + 8 * _g * s_scalex, y_draw, s_scalex, s_scaley, rotacion, c_white, m_alpha)
	return true
}
''')
ed('objects/obj_parent_resource/Draw_0.gml',uno('''else
    draw_sprite_ext(sprite_index, image_index, x_draw + crece_dx()''','''else if (!anda_cogido())   // (scr_artilugios)
    draw_sprite_ext(sprite_index, image_index, x_draw + crece_dx()'''))
for o in('goomba','goombrat'):
    ed(f'objects/obj_{o}_b_res/Draw_0.gml',uno('\ndraw_sprite_ext(sprite_index, image_index, x_draw, y_draw,','\nif (!anda_cogido())   // (scr_artilugios)\n    draw_sprite_ext(sprite_index, image_index, x_draw, y_draw,'))

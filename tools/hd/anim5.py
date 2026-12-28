# Animaciones 5.0.0 (código fuente): solo una vez
import io,re,sys
sys.stdout.reconfigure(encoding='utf8')
B='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/'
F={}
def lee(p):
    if p not in F:F[p]=open(B+p,encoding='utf8',newline='').read()
    return F[p]
def cam(p,a,b,n=1):
    t=lee(p);nl='\r\n' if '\r\n' in t else '\n';a=a.replace('\n',nl);b=b.replace('\n',nl)
    assert t.count(a)==n,(p,a[:60],t.count(a));F[p]=t.replace(a,b)
def ini(p,b):
    t=lee(p);nl='\r\n' if '\r\n' in t else '\n';F[p]=b.replace('\n',nl)+t
def fin(p,b):
    t=lee(p);nl='\r\n' if '\r\n' in t else '\n';F[p]=t.rstrip()+nl+b.replace('\n',nl)
fin('scripts/scr_anim_hover/scr_anim_hover.gml','''
// ---- Animaciones de la 5.0.0 (solo en HD), medidas en sus vídeos ----
// Valor en el instante _t (milisegundos) de una lista [tiempo, valor, tiempo, valor...]
function curva(_t, _c) {
	var _n = array_length(_c)
	if (_t <= _c[0]) return _c[1];
	for (var _i = 2; _i < _n; _i += 2)
	{
		if (_t < _c[_i])
		{
			var _u = (_t - _c[_i - 2]) / (_c[_i] - _c[_i - 2])
			return lerp(_c[_i - 1], _c[_i + 1], _u);
		}
	}
	return _c[_n - 1];
}
// La ruedita: empieza pequeña, llega a su tamaño y rebota
function rueda_crece(_t) {
	return curva(_t, [0, 0.08, 60, 0.26, 130, 0.62, 190, 0.88, 230, 0.999, 290, 0.92, 330, 0.93, 390, 1]);
}
function rueda_esc5() {
	if (!global.hd || !instance_exists(obj_panel_circle)) return 1;
	if (obj_panel_circle.can_anim == 0) return 1;
	return obj_panel_circle.anim;
}
// La claqueta se queda en su sitio hasta que acaba el golpe
function claqueta_quieta() {
	if (!global.hd || !instance_exists(obj_creator_jugar_editar)) return false;
	return (current_time - obj_creator_jugar_editar.golpe_t) < 433;
}
// Copias de la pantalla: 0 = lo de detrás del panel, 1 = el panel abierto, 2 = el nivel sin botones
function sup5_copia(_i) {
	var _w = surface_get_width(application_surface), _h = surface_get_height(application_surface)
	var _s = global.sup5[_i]
	if (surface_exists(_s) && (surface_get_width(_s) != _w || surface_get_height(_s) != _h)) surface_free(_s)
	if (!surface_exists(_s))
	{
		_s = surface_create(_w, _h)
		global.sup5[_i] = _s
	}
	surface_copy(_s, 0, 0, application_surface)
}
function sup5_trozo(_i, _x, _y, _w, _h, _k) {
	var _s = global.sup5[_i]
	if (!surface_exists(_s)) exit
	var _ex = surface_get_width(_s) / vista_w(), _ey = surface_get_height(_s) / vista_h()
	draw_surface_part_ext(_s, (_x - vista_x()) * _ex, (_y - vista_y()) * _ey, _w * _ex, _h * _ey, _x, _y, _k / _ex, 1 / _ey, c_white, 1)
}
// Paneles de la izquierda: se abren y se cierran con lo de dentro ya puesto
function panel5_abre() {
	if (!global.hd) exit
	global.pan5_t = current_time
	global.pan5_dir = 1
	global.pan5_spr = sprite_index
	event_perform(ev_other, 7)   // los botones, desde el primer momento
	text = 1
}
function panel5_cierra() {
	if (!global.hd || global.pan5_spr != sprite_index) exit
	global.pan5_t = current_time
	global.pan5_dir = -1
}
// Al empezar a dibujar un panel: true = no lo dibujes (se está cerrando)
function panel5_antes() {
	if (!global.hd) return false;
	if (image_speed < 0) return true;
	if (global.pan5_dir == 1 && current_time - global.pan5_t < 260) sup5_copia(0)
	return false;
}
// Cuando ya está todo dibujado menos la mano
function panel5_despues() {
	if (!global.hd || global.pan5_dir == 0) exit
	var _t = current_time - global.pan5_t, _k = 1
	var _x = vista_x() + 53, _y = vista_y() - sprite_get_yoffset(global.pan5_spr), _h = sprite_get_height(global.pan5_spr), _w = 167
	if (global.pan5_spr == spr_cronometro) _w = 127
	if (global.pan5_spr == spr_panel_apariencia_anim) _w = 125
	if (global.pan5_spr == spr_panel_condiciones) _w = 292
	if (global.pan5_dir == 1)
	{
		if (!instance_exists(obj_time) && !instance_exists(obj_bg_selection) && !instance_exists(obj_apariencia) && !instance_exists(obj_autoavance) && !instance_exists(obj_condiciones))
		{
			global.pan5_dir = 0
			exit
		}
		sup5_copia(1)
		_k = curva(_t, [0, 0.15, 40, 0.5, 90, 0.85, 140, 0.97, 180, 1])
		if (_k >= 1) exit
	}
	else
	{
		_k = curva(_t, [0, 0.9, 33, 0.67, 67, 0.3, 100, 0.13, 133, 0.05, 160, 0])
		if (_k <= 0)
		{
			global.pan5_dir = 0
			exit
		}
	}
	gpu_set_blendenable(false)
	if (global.pan5_dir == 1) sup5_trozo(0, _x, _y, _w, _h, 1)
	sup5_trozo(1, _x, _y, _w, _h, _k)
	gpu_set_blendenable(true)
}
// Cambio de apariencia o entorno: lo de antes se va en cuadritos de 16 píxeles desde arriba a la izquierda
function trans5_empieza(_espera) {
	if (!global.hd) exit
	if (!instance_exists(obj_bg_selection) && !instance_exists(obj_apariencia)) exit
	if (!surface_exists(global.sup5[2])) exit
	global.trans5_t = current_time + _espera
	global.trans5 = 1
}
// Con el nivel ya dibujado y sin los botones
function trans5_dibuja() {
	if (!global.hd) exit
	if (global.trans5 == 0)
	{
		if (instance_exists(obj_bg_selection) || instance_exists(obj_apariencia)) sup5_copia(2)
		exit
	}
	var _s = global.sup5[2]
	if (!surface_exists(_s))
	{
		global.trans5 = 0
		exit
	}
	var _t = current_time - global.trans5_t, _x = vista_x(), _y = vista_y(), _w = vista_w(), _h = vista_h()
	var _nx = ceil(_w / 16), _ny = ceil(_h / 16)
	if (_t > (_nx + _ny) * 20 + 330)
	{
		global.trans5 = 0
		exit
	}
	var _ex = surface_get_width(_s) / _w, _ey = surface_get_height(_s) / _h
	for (var _j = 0; _j < _ny; _j++)
	{
		for (var _i = 0; _i < _nx; _i++)
		{
			var _u = (_t - (_i + _j) * 20) / 330
			if (_u >= 1) continue
			if (_u <= 0)   // de aquí a la derecha aún no ha llegado
			{
				draw_surface_part_ext(_s, _i * 16 * _ex, _j * 16 * _ey, (_w - _i * 16) * _ex, min(16, _h - _j * 16) * _ey, _x + _i * 16, _y + _j * 16, 1 / _ex, 1 / _ey, c_white, 1)
				break
			}
			var _cw = 1 - _u, _ch = 1 - 0.6 * _u
			draw_surface_part_ext(_s, _i * 16 * _ex, _j * 16 * _ey, 16 * _ex, 16 * _ey, _x + _i * 16 + 8 * _u, _y + _j * 16 + 8 * 0.6 * _u, _cw / _ex, _ch / _ey, c_white, 1 - _u)
		}
	}
}
''')
cam('objects/obj_persistent/Create_0.gml','global.time_digits_white = font_add','''global.sup5 = [-1, -1, -1]   // animaciones de la 5.0.0 (scr_anim_hover)
global.pan5_t = 0
global.pan5_dir = 0
global.pan5_spr = spr_cronometro
global.trans5 = 0
global.trans5_t = 0
global.time_digits_white = font_add''')
for o in('obj_time','obj_bg_selection','obj_apariencia','obj_autoavance','obj_condiciones'):
    fin(f'objects/{o}/Create_0.gml','panel5_abre()   // (scr_anim_hover)\n')
    ini(f'objects/{o}/Draw_0.gml','if (panel5_antes()) exit   // (scr_anim_hover)\n')
    fin(f'objects/{o}/Other_10.gml','panel5_cierra()\n')
ini('objects/obj_cursor/Draw_0.gml','panel5_despues()   // paneles abriéndose y cerrándose (scr_anim_hover)\n')
ini('objects/obj_panel_left/Draw_0.gml','trans5_dibuja()   // cambio de apariencia o entorno (scr_anim_hover)\n')
cam('objects/obj_card_logo/Mouse_4.gml','if (obj_levelmanager.editor == 1 && instance_exists(obj_card_logo))\n{\n','if (obj_levelmanager.editor == 1 && instance_exists(obj_card_logo))\n{\n    trans5_empieza(250)\n')
cam('objects/obj_bg1/Mouse_4.gml','if (obj_levelmanager.editor == 1)\n{\n','if (obj_levelmanager.editor == 1)\n{\n    trans5_empieza(250)\n')
cam('objects/obj_night_change/Other_10.gml','if (global.modo_noche == 0)','trans5_empieza(0)\nif (global.modo_noche == 0)')
cam('objects/obj_panel_time/Draw_0.gml','if (active == 1)\n','draw_set_color(c_white)   // si no, sale del color del último texto\nif (active == 1)\n')
# claqueta
P='objects/obj_creator_jugar_editar/'
cam(P+'Create_0.gml','moment = 0\n','moment = 0\ngolpe_t = -99999   // cuándo se ha pulsado (golpe de la 5.0.0)\ngolpe_jugar = 1\n')
ini(P+'Draw_0.gml','''var _r1 = rot1, _r2 = rot2
if (global.hd)   // se abre, golpea y se queda un poco levantada y girada por el golpe
{
    var _gt = current_time - golpe_t
    _r1 = 0
    _r2 = 0
    if (_gt < 700)
    {
        if (golpe_jugar == 1)
        {
            _r1 = curva(_gt, [0, 0, 33, 15, 67, 21, 110, 22, 140, 18, 175, 9, 205, 0, 240, 4, 275, 8, 320, 11])
            _r2 = curva(_gt, [0, 0, 33, -5, 67, -7, 110, -7, 140, -5, 175, -2, 205, 0, 240, -1, 275, -2.5, 320, -4])
        }
        else
        {
            _r1 = curva(_gt, [0, 0, 33, 14, 67, 21, 110, 22, 167, 22, 200, 17, 233, 9, 260, 0, 300, 4, 335, 8, 400, 11, 530, 11, 570, 7, 600, 3, 630, 0])
            _r2 = curva(_gt, [0, 0, 33, -4, 67, -6.5, 110, -7, 167, -7, 200, -5, 233, -2, 260, 0, 300, -1, 335, -2.5, 400, -4, 530, -4, 570, -2, 600, -1, 630, 0])
        }
    }
}
''')
cam(P+'Draw_0.gml','rot1, c_white','_r1, c_white');cam(P+'Draw_0.gml','rot2, c_white','_r2, c_white')
ini(P+'Other_12.gml','golpe_t = current_time\ngolpe_jugar = obj_levelmanager.editor\n')
cam(P+'Mouse_4.gml','delante\n','delante\nif (global.hd && current_time - golpe_t < 700) exit   // aún está dando el golpe\n')
cam(P+'Other_13.gml','        alarm[4] = 25\n','        alarm[4] = global.hd ? 50 : 25   // espera al golpe\n')
cam(P+'Other_13.gml','    alarm[5] = 10\n','    alarm[5] = global.hd ? 38 : 10\n')
cam('objects/obj_cursor/Step_1.gml','if (cont_panel_creator == 1 && anim_creator <= 84)','if (cont_panel_creator == 1 && anim_creator <= 84 && !claqueta_quieta())')
cam('objects/obj_cursor/Other_14.gml','cont_panel_creator = 1','cont_panel_creator = global.hd ? 0 : 1   // en la 5.0.0 no se va: cambia en el sitio')
# lupa
P='objects/obj_expand/'
fin(P+'Create_0.gml','salto_t = -99999   // saltito al pulsarla (5.0.0)\nsalto_e = 0\n')
fin(P+'Step_0.gml','''if (salto_e == 1 && current_time - salto_t >= 170)   // acaba el salto y se abre la ruedita
{
    salto_e = 2
    event_perform(ev_mouse, ev_left_press)
    salto_e = 0
}
''')
SA='''        if (global.hd && salto_e != 2)
        {
            if (salto_e == 0)
            {
                salto_e = 1
                salto_t = current_time
            }
            exit
        }
'''
t=lee(P+'Mouse_4.gml').replace('\r\n','\n');assert t.count('snd3dw_play(snd_open_palette, 0, false)')==2
t=re.sub(r'\n( *)snd3dw_play\(snd_open_palette',lambda m:'\n'+SA+m[0][1:],t);F[P+'Mouse_4.gml']=t
cam(P+'Draw_0.gml','draw_sprite_ext(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) + 356 + global.vdx), ((camera_get_view_y(view_get_camera(0))) - obj_cursor.anim_top - global.vdy), 1, 1, 0, c_white, 1)','''var _e = 1
if (global.hd) _e = curva(current_time - salto_t, [0, 1, 50, 1.22, 110, 0.9, 150, 1])
var _dx = (sprite_get_width(sprite_index) / 2 - sprite_get_xoffset(sprite_index)) * (1 - _e), _dy = (sprite_get_height(sprite_index) / 2 - sprite_get_yoffset(sprite_index)) * (1 - _e)
draw_sprite_ext(sprite_index, image_index, (camera_get_view_x(view_get_camera(0)) + 356 + global.vdx) + _dx, ((camera_get_view_y(view_get_camera(0))) - obj_cursor.anim_top - global.vdy) + _dy, _e, _e, 0, c_white, 1)''')
# ruedas
fin('objects/obj_panel_circle/Create_0.gml','rueda_t0 = current_time\n')
cam('objects/obj_panel_circle/Step_2.gml','''    if (anim < 1)
        anim += 0.07''','''    if (global.hd && current_time - rueda_t0 < 390)
        anim = rueda_crece(current_time - rueda_t0)
    else if (!global.hd && anim < 1)
        anim += 0.07''')
P='objects/obj_next_before/Draw_0.gml'
cam(P,'    var _pm = obj','    var _e5 = rueda_esc5(), _d5 = 14.5 * (1 - _e5)   // crecen a la vez que la grande\n    var _pm = obj')
cam(P,'y + 15, 0.5, 0, 0, 1)','y + 15, 0.5 * _e5, 0, 0, 1)')
cam(P,'draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale,','draw_sprite_ext(sprite_index, image_index, x + _d5, y + _d5, image_xscale * _e5, image_yscale * _e5,',2)
P='objects/obj_rueda_sonidos/'
cam(P+'Create_0.gml','esc = 0.6','esc = global.hd ? 0.08 : 0.6')
cam(P+'Step_0.gml','if (esc < 1)\n{\n\tesc += 0.07','if (global.hd) esc = rueda_crece(t * 1000 / 60)\nelse if (esc < 1)\n{\n\tesc += 0.07')
cam(P+'Step_0.gml','if (t < 16) exit','if (t < (global.hd ? 24 : 16)) exit')
cam(P+'Draw_0.gml','''_y + 126, 0.5, 0, 0, 1)''','''_y + 126, 0.5 * esc, 0, 0, 1)''',2)
cam(P+'Draw_0.gml','''	draw_sprite(spr_next_before, 0, _x + 51, _y + 111)
	draw_sprite(spr_next_before, 1, _x + 304, _y + 111)''','''	var _d5 = 14.5 * (1 - esc)
	draw_sprite_ext(spr_next_before, 0, _x + 51 + _d5, _y + 111 + _d5, esc, esc, 0, c_white, 1)
	draw_sprite_ext(spr_next_before, 1, _x + 304 + _d5, _y + 111 + _d5, esc, esc, 0, c_white, 1)''')
for p,t in F.items():open(B+p,'w',encoding='utf8',newline='').write(t)
print(len(F),'archivos')
# el número del cronómetro, también en la 3.0.0
p='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-OpenWE/objects/obj_panel_time/Draw_0.gml';t=open(p,encoding='utf8',newline='').read();nl='\r\n' if '\r\n' in t else '\n'
assert t.count('if (active == 1)'+nl)==1;open(p,'w',encoding='utf8',newline='').write(t.replace('if (active == 1)'+nl,'draw_set_color(c_white)   // si no, sale del color del último texto'+nl+'if (active == 1)'+nl))

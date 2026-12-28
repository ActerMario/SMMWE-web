import re
R='D:/Neizan/SMM_WE 3.5.1 Portable/'
def ed(p,f):
    s=open(p,encoding='utf8',newline='').read();c='\r\n' in s;s=f(s.replace('\r\n','\n'));open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if c else s)
def r(s,a,b,n=1):
    assert s.count(a)==n,(a,s.count(a));return s.replace(a,b)
for rp in('SMM-WE-HD/','SMM-WE-OpenWE/'):
    B=R+rp;C=B+'objects/obj_online_mundo/Create_0.gml'
    s=open(C,encoding='utf8',newline='').read().replace('\r\n','\n')
    i=s.index('#macro NM_ROPA_FILE');j=s.index('pedir_perfil = function()')
    blo=s[i:j]
    m=re.search(r'^dibujar_recortado = function.*?^\}\n',s[:i]+s[j:],re.S|re.M)
    rec=m.group(0) if m else ''
    if rec: assert rec not in blo
    ed(C,lambda t:r(r(t,blo,'pj_funciones()   // tu personaje: ropa, piel y dibujo (scr_web; también lo usa obj_profile)\n'),rec,'') if rec else r(t,blo,'pj_funciones()   // tu personaje: ropa, piel y dibujo (scr_web; también lo usa obj_profile)\n'))
    mac=''.join(re.findall(r'^#macro .*\n',blo,re.M));blo=re.sub(r'^#macro .*\n','',blo,flags=re.M)
    blo=re.sub(r'\bnm_surf(_base)?\b',r'global.nm_surf\1',blo)
    blo=re.sub(r'^global\.nm_surf(_base)? = -1',lambda k:'if (!variable_global_exists("nm_surf%s")) global.nm_surf%s = -1'%((k.group(1) or '',)*2),blo,flags=re.M)
    if '    if (global.hd) { draw_set_colour(c_white); px_roundrect(' in blo:
        blo=r(blo,'    // En HD, como la 5.0.0: fondo blanco','    // Como la 5.0.0: fondo blanco');blo=r(blo,'    if (global.hd) { draw_set_colour(c_white); px_roundrect(','    draw_set_colour(c_white); px_roundrect(');blo=r(blo,'_y + 21, 2, 2, false) }','_y + 21, 2, 2, false)')
    else:
        a=re.search(r'dibujar_icono = function.*?px_roundrect\(_x, _y, _x \+ 23, _y \+ 23, 4, 4, false\)\n',blo,re.S).group(0)
        blo=r(blo,a,a+'    // Como la 5.0.0: fondo blanco con el marco amarillo\n    draw_set_colour(c_white); px_roundrect(_x + 2, _y + 2, _x + 21, _y + 21, 2, 2, false)\n')
    ed(B+'scripts/scr_web/scr_web.gml',lambda t:t.rstrip('\n')+'\n\n// ---- Dibujar tu personaje con su ropa ----\n// Da al objeto que la llama las funciones del personaje (dibujar_pj, dibujar_icono...). La lista de la ropa está\n// explicada en obj_online_mundo\n'+mac+'function pj_funciones()\n{\n'+rec+blo+'}\n')
    ed(B+'objects/obj_profile/Create_0.gml',lambda t:t.rstrip('\n')+'\npj_funciones()   // para dibujar tu icono (scr_web)\n')
    ed(B+'objects/obj_profile/Draw_0.gml',lambda t:re.sub(r'// Avatar.*\ndraw_sprite_ext\(spr_nm_player.*\n','// Tu icono, con tu ropa, como en Niveles Mundiales\ndibujar_icono(x + 3, y + 3)\ndraw_set_colour(c_white)\n',t))
    assert 'dibujar_icono' in open(B+'objects/obj_profile/Draw_0.gml',encoding='utf8').read()
    # rueda: al abrirse ya lleva los objetos y el dibujo de su página
    def ru(t):
        t=r(t,'		array_push(_todas, [_l, (sprite_index == spr_panel_circle_7) ? 7 : 8, floor(image_index)])','		array_push(_todas, [_l, (sprite_index == spr_panel_circle_7) ? 7 : 8, floor(image_index), image_selected])')
        return r(t,'	posicion = obj_panel_expand.value - 1\n','	posicion = obj_panel_expand.value - 1\n	image_selected = _todas[posicion][3]   // lo del medio, desde que empieza a abrirse\n')
    ed(B+'scripts/scr_rueda/scr_rueda.gml',ru)
    ed(B+'objects/obj_panel_circle/Draw_0.gml',lambda t:r(t,'draw_self()\n','''// Abriéndose: ya con sus objetos y el color de su página
if (can_anim == 1 && array_length(obj_panel_expand.paginas) > 0)
{
    rueda_pinta(false, obj_panel_expand.value - 1, x, y, anim, 1, 1, 1)
    exit
}
draw_self()
'''))
    ed(B+'objects/obj_rueda_sonidos/Draw_0.gml',lambda t:r(t,'draw_sprite_ext(spr_rueda_sonidos, pag, _x + 192, _y + 125, esc, esc, 0, c_white, 1)\nif (esc >= 1)\n','if (esc < 1) rueda_pinta(true, pag, _x + 192, _y + 125, esc, 1, 1, 1)   // abriéndose, ya con sus sonidos\nelse\n').replace('else\n{\n	var _c = cartas[pag]','else\n{\n	draw_sprite_ext(spr_rueda_sonidos, pag, _x + 192, _y + 125, 1, 1, 0, c_white, 1)\n	var _c = cartas[pag]',1))

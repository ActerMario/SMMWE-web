p='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/objects/obj_online_mundo/Draw_0.gml'
s=open(p,encoding='utf8',newline='').read();n='\r\n' if '\r\n' in s else '\n'
k='            if (_i == 0) draw_sprite_ext(spr_nm_ovni,';assert s.count(k)==1
s=s.replace(k,n.join(['            if (_i == 1)','            {','                // el robot cruza de lado a lado subiendo y bajando sin parar, de arriba del todo a abajo del todo (cada 8 segundos)','                var _lado = 34 + global.vdx','                _x0 = (_c mod 2 == 0) ? -_lado : 384 + _lado','                _x1 = 384 - _x0','                _fx = cx + lerp(_x0, _x1, _u)','                _fy = cy + 112 + sin(t * 2 * pi / 8) * (84 + global.vdy)','            }',k]))
open(p,'w',encoding='utf8',newline='').write(s)

import re
B='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/objects/obj_online_mundo/'
p=B+'Draw_0.gml';s=open(p,encoding='utf8',newline='').read();n='\r\n' if '\r\n' in s else '\n';s=s.replace('\r\n','\n')
i=s.index('        // El ovni y el robot cruzan la pantalla');j=s.index('    else draw_sprite_ext(spr_nm_robot, 0, cx + 288',i)
s=s[:i]+'''        // El robot y el ovni cruzan la pantalla de lado a lado haciendo olas (medido en la 5.0.0: el robot a 24 px/s, sube y baja
        // 20 px cada 5,2 s y da la vuelta a 25 grados/s). Solo cambian de altura cuando ya están fuera
        for (var _i = 0; _i < 2; _i++)
        {
            var _lado = 34 + global.vdx
            var _dur = (384 + 2 * _lado) / (_i ? 24.2 : 36)
            var _tf = t - flota_t0 + _dur * 0.3, _k = floor(_tf / _dur) * 2 + _i + flota_s, _u = (_tf mod _dur) / _dur
            var _a = abs(frac(sin(_k * 12.9898) * 43758.5453)), _b = abs(frac(sin(_k * 78.233) * 43758.5453))
            var _dir = (_b < 0.5) ? 1 : -1
            var _fx = cx + 192 + _dir * (_u - 0.5) * (384 + 2 * _lado)
            var _my = (_a < 0.4) ? 58 : ((_a < 0.7) ? 108 : 160)
            if (_i == 0) draw_sprite_ext(spr_nm_ovni, (current_time div 150) mod 4, _fx, cy + _my + sin(t * 2 * pi / 9) * 26, 1, 1, sin(t * 0.7) * 10, c_white, 1)
            else draw_sprite_ext(spr_nm_robot, 0, _fx, cy + _my + sin(t * 2 * pi / 5.2) * 20, 1, 1, 360 - ((t * 25) mod 360), c_white, 1)
        }
    }
'''+s[j:]
a='cy - _vb + 13 + sin(t * 2.5) * 2, 1, 1, 360 - ((t * 80) mod 360)';assert s.count(a)==2
s=s.replace(a,'cy - _vb + (global.hd ? 10.5 : 13) + sin(t * 2.5) * 2, 1, 1, 360 - ((t * (global.hd ? 60 : 80)) mod 360)')
open(p,'w',encoding='utf8',newline='').write(s.replace('\n',n))
p=B+'Create_0.gml';s=open(p,encoding='utf8',newline='').read();a='_cy + 13 + sin(current_time / 400) * 2, 1, 1, 360 - ((current_time * 0.08) mod 360)';assert s.count(a)==1
open(p,'w',encoding='utf8',newline='').write(s.replace(a,'_cy + (global.hd ? 10.5 : 13) + sin(current_time / 400) * 2, 1, 1, 360 - ((current_time * (global.hd ? 0.06 : 0.08)) mod 360)'))

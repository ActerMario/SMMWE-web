import re
from PIL import Image
exec(open('menus.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
for i in(0,1):
    a=np.asarray(fr('spr_lg')[i]).astype(int);b=np.asarray(fr('spr_lg2')[i]).astype(int)
    f=a[::-1];o=b[:,:80];c=np.concatenate([o,f[:,80:]],1)
    m=c[2:18,20:128,1];print(i,'trama seguida',(m[:,:-4]==m[:,4:]).all(),'borde igual',(a[...,3]==f[...,3]).all(),(f[:2,80:128]==a[:2,80:128]).all())
G='''    // La trama del recuadro largo va al revés que la del corto: dándole la vuelta en vertical encajan
    %sdraw_sprite_part_ext(spr_lg, image_index, 80, 0, 52, 20, x + 80, y + 20, 1, -1, c_white, 1)'''
V='draw_sprite_part(spr_lg, image_index, 80, 0, 52, 20, x + 80, y)'
for r in('SMM-WE-HD','SMM-WE-OpenWE'):
    p=f'D:/Neizan/SMM_WE 3.5.1 Portable/{r}/objects/obj_lp/Draw_0.gml';s=open(p,encoding='utf8',newline='').read();n='\r\n' if '\r\n' in s else '\n'
    assert s.count('    '+V)==1
    g=G%'' if r!='SMM-WE-HD' else '    if (global.hd)\n        '+V+'\n    else\n    '+(G%'    ').replace('\n    ','\n    ')
    s=s.replace('    '+V,g.replace('\n',n));open(p,'w',encoding='utf8',newline='').write(s);print(s[:700])
for q in('D:/Temp/smmwe-out-hd','D:/Temp/smmwe-hd','D:/Temp/smmwe-out','D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-OpenWE/build/html5'):
    q+='/html5game/SMM_WE.js';s=open(q,encoding='utf8',newline='').read();k=s.index('function gml_Object_obj_lp_Draw_0(')
    m=re.compile(r'draw_sprite_part\( _inst , (YYASSET_REF\(\w+\)), _inst\.image_index, 80, 0, 52, 20, [^\n]*\);').search(s,k);assert m.start()<k+700
    e=f'draw_sprite_part_ext( _inst , {m[1]}, _inst.image_index, 80, 0, 52, 20, _inst.x+80, _inst.y+20, 1, -1, 16777215, 1 );'
    if '-hd' in q:e='if(global.gmlhd){'+m[0]+'}else{'+e+'}'
    s=s[:m.start()]+e+s[m.end():];open(q,'w',encoding='utf8',newline='').write(s);print(q,'ok')
s=open('D:/Temp/smmwe-out/html5game/SMM_WE.js',encoding='utf8').read();print(re.findall(r'draw_sprite_part_ext\([^\n]{0,120}',s)[:2])

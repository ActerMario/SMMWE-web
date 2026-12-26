# ON/OFF de Newer: letras enteras sobre el bloque de color de Newer
import re,shutil,numpy as np
from PIL import Image
s=open('D:/Temp/fotos/v36/dp/bloq_meter.py',encoding='utf8').read()
exec(s.split("subprocess.run([sys.executable,'tools/crear")[0])
O5=['.###.','#####','##.##','##.##','##.##','##.##','#####','.###.']
N6=['##..#','###.#','###.#','#####','#.###','#.###','#..##','#..##']
O4=['.##.','####','#..#','#..#','#..#','#..#','####','.##.']
F4=['####','####','##..','###.','###.','##..','##..','##..']
T={'on':[(2,O5),(8,N6)],'off':[(1,O4),(6,F4),(11,F4)]}
def bloque(b,t,i):
    g=np.asarray(b).copy(); L=np.zeros((16,16),bool)
    for x,m in T[t]:
        for y,l in enumerate(m):
            for k,c in enumerate(l):
                if c=='#': L[y+4,x+k]=True
    if i==0:
        q=np.zeros_like(L); q[1:,1:]|=L[:-1,:-1]; q[:,1:]|=L[:,:-1]; q[1:]|=L[:-1]; q&=~L; q[:,15]=False
        for x,m in T[t]:
            w=len(m[0]); q[5:11,x+1:x+w-1]&=(t!='off')&False
        g[q,:3]=(g[q,:3]*.42).astype(np.uint8); g[L,:3]=(255,255,255)
    else: g[L,:3]=(g[L,:3]*.3).astype(np.uint8)
    return Image.fromarray(g)
ab=lambda n,g:Image.open(f'sprites/{n}/{g}.png').convert('RGBA')
V=Image.new('RGB',(1000,420),(120,170,230)); h='snw_spr_cards_NSMBU'; C=fr(h); cam=[]
for j,(n,p,t) in enumerate((('on','','on'),('off','_blue','off'),('verde','_verde','on'),('rosa','_rosa','off'))):
    sp='snw_spr_NSMBU_onoffblock_'+n; pl='snw_spr_NSMBU_onoffplatform'+p; b=ab(pl,fr(pl)[1])
    vi=ab(sp,fr(sp)[0]).tobytes()
    for i in(0,1):
        im=bloque(b,t,i)
        if i==0:
            for k,g in enumerate(C):
                q=ab(h,g)
                if q.crop((3,9,19,25)).tobytes()==vi: q.paste(im,(3,9)); pon(h,g,q); cam.append(k)
        pon(sp,fr(sp)[i],im); z=im.resize((192,192),0); V.paste(z,(j*245+5,5+i*200),z)
    shutil.rmtree('sprites/sgl_'+sp,ignore_errors=True)
shutil.rmtree('sprites/sgl_'+h,ignore_errors=True); print('cartas',cam); V.save('D:/Temp/fotos/p.png')

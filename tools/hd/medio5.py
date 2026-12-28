# botones y cabeceras de la rueda de sonidos: a medio píxel, sin suavizado
import numpy as np,shutil,os,glob
from PIL import Image
o=Image.new('RGB',(1500,420),(130,130,130));x=5
for n in('spr_rueda_sonidos_boton','spr_rueda_sonidos_cabecera'):
    os.makedirs(f'v7/{n}',exist_ok=True)
    for i in range(5):
        p=f'ui/{n}/{i}.png';A=np.array(Image.open(p).convert('RGBA')).astype(int)
        if not os.path.exists(f'v7/{n}/{i}_antes.png'):shutil.copy(p,f'v7/{n}/{i}_antes.png')
        h,w=A.shape[:2];f=A[h//2,6,:3];k=np.array([89,15,16])
        t=((A[...,:3]-f)@(k-f)/((k-f)@(k-f))).clip(0,1)*(A[...,3]>128)
        B=lambda M:M.reshape(h//2,2,w//2,2).mean((1,3))
        m=B(t)>=.5;a=B((A[...,3]>128)*1.)>=.5
        O=np.zeros((h//2,w//2,4),'uint8');O[a]=(*f,255);O[a&m]=(*k,255)
        Image.fromarray(O.repeat(2,0).repeat(2,1)).save(p)
        z=Image.fromarray(O).resize((w,h) if n.endswith('cabecera') else (w*2,h*2),0)
        if n.endswith('cabecera'):o.paste(z,(5+(i%3)*490,200+(i//3)*95),z)
        else:o.paste(z,(5+i*185,5),z)
o.save('tit/me.png')

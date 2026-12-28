# La pestaña granate de los paneles rodea el botón entero, con las esquinas de la izquierda redondeadas como el botón (5.0.0)
import numpy as np,glob
from PIL import Image
C=np.array(Image.open('ui/spr_cartels_bg/0.png').convert('RGBA'));f=C.shape[1]//int(__import__('re').search(r'"width":(\d+)',open(glob.glob('D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/spr_cartels_bg/*.yy')[0]).read())[1])
al=C[...,3][::max(1,f//2),::max(1,f//2)]>200;print('escala',f,al.shape)
esq=al[:10,:10]&True
o=Image.new('RGB',(1500,400),(120,140,255));x=0
for n,r0,r1 in(('spr_panel_apariencia_anim',10,51),('spr_panel_entorno_anim',58,95),('spr_panel_autoavance_anim',102,139)):
    for f in sorted(glob.glob(f'ui/{n}/*.png')):
        A=np.array(Image.open(f).convert('RGBA'));c=A[(r0+r1)//2,40].copy();print(n,f[-5:],c)
        A[r0:r1+1,12:30]=c
        for y in range(10):
            for k in range(10):
                if not esq[y,k]:A[r0+y,12+k]=0;A[r1-y,12+k]=0
        Image.fromarray(A).save(f)
    i=Image.fromarray(A[:150,:120]);j=i.resize((360,450),0);o.paste(j,(x,5),j);x+=400
o.save('tit/pe.png')

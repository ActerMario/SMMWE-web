# Raíles de NSMBU en HD con las piezas oficiales
import os,shutil
from ofi_u import *
S=np.array(Image.open('D:/Temp/efx/lay/WU_Field_plain/WU_Field_plain.png').convert('RGBA'))
t=lambda c,r:baja(S[r*64:r*64+64,c*64:c*64+64],2)
y,x=np.mgrid[:32,:32]+.5;x=x-16;y=y-16
M=[x>=0,x<0,y>=0,y<0,x+y>=0,x+y<0,x-y>=0,x-y<0]
cab=[(0,7),(1,7),(2,7),(3,7),(4,7),(5,7),(6,7),(7,7)];bol=[(0,8),(1,8),(2,8),(3,8),(4,8),(5,8),(6,8),(7,8)]
O=fr('spr_riel_NSMBU');sal=[t(*c) for c in cab+bol];L=[(0,6),(1,6),(2,6),(3,6)]
q=lambda a,b:float((((a-b)**2).mean())**.5)
def mitad(i):   # media línea: la recta entera de la hoja que mejor va, recortada
    o=pm(O[16+i]);b=(9e9,)
    for cx,cy in [(a,b) for a in range(16) for b in range(5,12)]:
        a=t(cx,cy)*M[i][...,None];e=q(o,a.reshape(16,2,16,2,4).mean((1,3)));b=min(b,(e,cx,cy))
    print('mitad',i,b);return t(b[1],b[2])*M[i][...,None]
sal+=[mitad(i) for i in range(8)]
c=sal[2].copy();c[y>7]=0;sal.append(c)
shutil.rmtree('of/spr_NSMBU_cooligan_mask',ignore_errors=True);os.makedirs('of/spr_riel_NSMBU',exist_ok=True)
o=Image.new('RGBA',(1300,220),(88,120,200,255))
for i,a in enumerate(sal):
    a=un(a);Image.fromarray(a).save('of/spr_riel_NSMBU/%d.png'%i);print(i,round(q(pm(O[i]),pm(a).reshape(16,2,16,2,4).mean((1,3))),1),end=' ')
    z=Image.fromarray(O[i]).resize((96,96),0);o.paste(z,(i%13*100,i//13*110),z) if i<13 else None
    z=Image.fromarray(a).resize((96,96),0);o.paste(z,(i%13*100,110),z) if i<13 else None
o2=Image.new('RGBA',(1300,220),(88,120,200,255))
for i in range(13,25):
    for k,s in((0,O[i]),(110,un(sal[i]))):z=Image.fromarray(s).resize((96,96),0);o2.paste(z,((i-13)*100,k),z)
u=Image.new('RGBA',(1300,450));u.paste(o,(0,0));u.paste(o2,(0,225));u.save('v7/ri.png')

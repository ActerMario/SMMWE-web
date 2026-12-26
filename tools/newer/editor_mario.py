# Mario del editor en Newer (los trajes que hay: pequeño, grande, fuego, hélice y pingüino), la ardilla con los colores
# de Newer y las cartas de los bloques; y añade el logo a spr_carteles y spr_carteles_small
import sys,os,glob,re
sys.path[:0]=['tools/newer','tools']
from PIL import Image
import numpy as np
from comp import fr
import logo
P='D:/Temp/newer_prep/'
def tira(n):
    p=glob.glob(f'{P}mario/{n}_Strip*.png')+glob.glob(f'{P}extra/{n}_Strip*.png');im=Image.open(p[0]).convert('RGBA');k=int(re.search(r'Strip(\d+)',p[0]).group(1));w=im.width//k
    return [im.crop((i*w,0,i*w+w,im.height)) for i in range(k)]
def guarda(n,F):
    q=Image.new('RGBA',(F[0].width*len(F),F[0].height))
    for i,f in enumerate(F):q.paste(f,(i*F[0].width,0))
    q.save(f'{P}extra/{n}_Strip{len(F)}.png')
for ed in('spr_NSMBU_mario_editor','spr_NSMBU_mario_editor_water'):
    o=fr(ed);F=[];K=[]      # K: la prenda de cada píxel (ver marcar_ropa en importar.py)
    for i,t in enumerate(('small','big','fire','helice','arcon','penguin')):
        g=glob.glob(f'{P}mario/spr_NSMBU_mario_{t}_{"idle" if "water" not in ed else "swim_idle"}_Strip*.png') or glob.glob(f'{P}mario/spr_NSMBU_mario_{t}_idle_Strip*.png')
        g=[] if 'water' in ed and 'swim' not in ''.join(g) else g
        if not g:g=glob.glob(f'{P}mario/spr_NSMBU_mario_{t}_idle_Strip*.png')
        if not g:
            F.append(o[i]);print('sin tira',t);a=np.asarray(o[i].convert('RGBA')).astype(int);K.append(Image.fromarray(np.where(a[...,3]==255,((a[...,0]&3)|(a[...,1]&3)<<2|(a[...,2]&3)<<4)&7,0).astype(np.uint8)));continue
        nt=re.sub(r'_Strip.*','',os.path.basename(g[0]));q=tira(nt)[0];cj=q.getbbox();k=Image.open(f'{P}mario_marcas/{nt}.png').crop(cj);q=q.crop(cj);b=o[i].getbbox();c=Image.new('RGBA',o[i].size)
        c.paste(q,((b[0]+b[2]-q.width)//2,min(b[3],40)-q.height),q);F.append(c);kc=Image.new('L',o[i].size);kc.paste(k,((b[0]+b[2]-q.width)//2,min(b[3],40)-q.height));K.append(kc)
    guarda(ed,F);m=Image.new('L',(F[0].width*len(F),F[0].height))
    for i,k in enumerate(K):m.paste(k,(i*F[0].width,0))
    m.save(f'{P}mario_marcas/{ed}.png')
if '--logo' in sys.argv:
    sys.argv=['x','-','-'];from importar import anadir_frame
    G,C=Image.fromarray(logo.grande()),Image.fromarray(logo.chico())
    for n,im,k in(('spr_carteles',G,6),('sgl_spr_carteles',G,6),('spr_carteles_small',C,5),('sgl_spr_carteles_small',C,5)):
        if len(fr(n))==k:print(n,anadir_frame(n,im))

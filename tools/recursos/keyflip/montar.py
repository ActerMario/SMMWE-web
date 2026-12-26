# Keyflip: la llave oficial de cada estilo, tumbada (aro a la izquierda, dientes abajo).
# Uso: python tools/recursos/keyflip/montar.py   (deja los .png en esta carpeta)
import numpy as np, os, re
from PIL import Image
A=os.path.dirname(os.path.abspath(__file__)); SP=os.path.join(A,'..','..','..','sprites')
def fr(n):
    s=open(f'{SP}/{n}/{n}.yy',encoding='utf8').read()
    return [Image.open(f'{SP}/{n}/{i}.png').convert('RGBA') for i in re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"',s)]
def tumba(q):
    t=np.array(q.crop(q.getbbox())).transpose(1,0,2); o=np.zeros((16,16,4),np.uint8); h,w=t.shape[:2]; h=min(h,16);w=min(w,16)
    o[16-h:, (16-w)//2:(16-w)//2+w]=t[:h,:w]; return Image.fromarray(o)
if __name__=='__main__':
    v=Image.new('RGB',(1500,700),(90,160,150))
    for i,n in enumerate(['spr_SMB_key','spr_SMB3_key','spr_key','spr_NSMBU_key','s3dw_spr_NSMBU_key']):
        for j,q in enumerate(fr(n)):
            q=tumba(q).resize((80,80),0); v.paste(q,(j*86+4,i*88+4),q)
    for i,n in enumerate(['spr_SMB_key_deads','spr_SMB3_key_deads','spr_key_deads','spr_NSMBU_key_deads']):
        q=tumba(fr(n)[0]).resize((160,160),0); v.paste(q,(i*180+4,460),q)
    v.save('D:/Temp/fotos/kfm.png')

# Crea los sprites de la Keyflip y su carta (249) en las hojas. Uso: python tools/recursos/keyflip/crear.py
import os,sys,subprocess,re,glob
from PIL import Image
from montar import fr,tumba,SP,A
R=os.path.join(A,'..','..','..'); py=sys.executable
def nuevo(n,im):
    p=os.path.join(A,n+'.png'); im.save(p)
    if not os.path.isdir(f'{SP}/{n}'): subprocess.check_call([py,R+'/tools/nuevo_sprite.py','spr_square_b',n,p,'0','0'])
    return im
# (en SMB1 el contorno es negro, como el de la de SMB3)
S={'SMB':nuevo('spr_SMB_keyflip',tumba(fr('spr_SMB3_key')[0])),'SMB3':nuevo('spr_SMB3_keyflip',tumba(fr('spr_SMB3_key')[0])),
   'SMW':nuevo('spr_keyflip',tumba(fr('spr_key')[0])),'NSMBU':nuevo('spr_NSMBU_keyflip',tumba(fr('spr_NSMBU_key')[0])),
   '3D':nuevo('s3dw_spr_NSMBU_keyflip',tumba(fr('s3dw_spr_NSMBU_key')[0]))}
for h,k in (('spr_cards_SMB','SMB'),('spr_cards_SMB3','SMB3'),('spr_cards_SMW','SMW'),('spr_cards_NSMBU','NSMBU'),('s3dw_spr_cards_NSMBU','3D'),
            ('snw_spr_cards_NSMBU','NSMBU'),('sgl_spr_cards_SMB','SMB'),('sgl_spr_cards_SMB3','SMB3'),('sgl_spr_cards_SMW','SMW'),
            ('sgl_spr_cards_NSMBU','NSMBU'),('sgl_s3dw_spr_cards_NSMBU','3D')):
    f=fr(h)
    # centrada en la carta (centro en y = 17, como las demás); en el nivel se apoya en el suelo
    l=S[k].crop(S[k].getbbox()); c=Image.new('RGBA',f[0].size); c.alpha_composite(l,(11-l.width//2,17-l.height//2))
    if len(f)>249:
        i=re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"',open(f'{SP}/{h}/{h}.yy',encoding='utf8').read())[249]
        for r in [f'{SP}/{h}/{i}.png']+glob.glob(f'{SP}/{h}/layers/{i}/*.png'): c.save(r)
        print(h,c.getbbox()); continue
    q=A+'/_carta.png'; c.save(q)
    subprocess.check_call([py,R+'/tools/anadir_fotograma.py',h,q]); os.remove(q)

# Los enemigos colocados en el editor (spr_*_res: el fotograma 3 es el de NSMBU) con el dibujo de Newer
import sys,glob,re,os
sys.path[:0]=['tools/newer','tools']
from PIL import Image,ImageDraw
from comp import fr
P='D:/Temp/newer_prep/'
M={'spr_goomba_res':'goomba','spr_goomba_b_res':'goomba_b','spr_koopa_res':'koopa','spr_koopa_red_res':'koopa_red','spr_koopa_b_res':'koopa_b','spr_koopa_red_b_res':'koopa_red_b','spr_spiny_res':'spiny','spr_buzzybeetle_b_res':'buzzybeetle_b','spr_NSMBU_buzzybeetle_res':'buzzybeetle','spr_NSMBU_boo_overworld_res':'boo_overworld','spr_thwomp_res':'thwomp','spr_cheepcheep_res':'cheepcheep','spr_cheepcheep2_res':'cheepcheep2','spr_star_res':'star'}
o=Image.new('RGB',(900,1200),(110,130,170));y=0
for r,n in M.items():
    if not os.path.isdir('sprites/'+r):continue
    F=fr(r);i=3 if len(F)>3 else 0;p=glob.glob(f'{P}ene/spr_NSMBU_{n}_Strip*.png')[0];k=int(re.search(r'Strip(\d+)',p).group(1));s=Image.open(p).convert('RGBA');j=0 if n=="star" else k*3//5;w=s.width//k;s=s.crop((j*w,0,j*w+w,s.height));s=s.crop(s.getbbox()).transpose(Image.FLIP_LEFT_RIGHT)
    b=F[i].getbbox();print(r,len(F),F[0].size,b,s.size);c=Image.new('RGBA',F[i].size)
    v=F[i].copy();x=min(max((b[0]+b[2]-s.width)//2,0),max(0,c.width-s.width));c.paste(s,(x,max(0,b[3]-s.height)),s)
    izq=v.crop(b);F[i]=c
    q=Image.new('RGBA',(c.width*len(F),c.height))
    for j,f in enumerate(F):q.paste(f,(j*c.width,0))
    q.save(f'{P}extra/{r}_Strip{len(F)}.png');d=ImageDraw.Draw(o);d.text((0,y),r)
    for a,z in((220,v),(500,c)):z=z.resize((z.width*2,z.height*2),0);o.paste(z,(a,y),z)
    y+=c.height*2+6
o.crop((0,0,900,y)).save('D:/Temp/fotos/res.png')

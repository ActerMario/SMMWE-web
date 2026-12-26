# Muestra animada: arriba NSMBU, abajo Newer
from comp import fr
from PIL import Image,ImageDraw
import glob
S='big_idle big_walk big_run big_runmax big_jump1 big_triple_jump2 big_spinjump big_groundpound big_swim small_walk small_run fire_shoot fire_run helice_fly helice_jump1 penguin_walk penguin_slide penguin_runmax'.split();C=9;E=3;cw,ch=44*E,44*E;FR=[]
D=[]
for n in S:
    n='spr_NSMBU_mario_'+n;f=fr(n);t=Image.open(glob.glob(f'D:/Temp/newer_prep/mario/{n}_Strip*')[0]).convert('RGBA');w=t.width//len(f);D.append((f,[t.crop((i*w,0,i*w+w,t.height)) for i in range(len(f))]))
for k in range(60):
    o=Image.new('RGB',(C*cw,4*ch+12),(120,170,235))
    for j,(a,b) in enumerate(D):
        for q,l in enumerate((a,b)):
            im=l[k*1%len(l)];im=im.resize((im.width*E,im.height*E),0);o.paste(im,(j%C*cw+(cw-im.width)//2,(j//C*2+q)*ch+j//C*12+ch-im.height-3),im)
    FR.append(o)
FR[0].save('D:/Temp/fotos/mario_newer.gif',save_all=True,append_images=FR[1:],duration=50,loop=0);FR[8].save('D:/Temp/fotos/mg.png')

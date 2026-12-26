# Muestra animada de nadar: arriba NSMBU, abajo Newer
from comp import fr
from PIL import Image
import glob
S='big_swim big_swim_float small_swim fire_swim helice_swim big_swim_walk penguin_swim_kick'.split();E=4;cw,ch=44*E,42*E;D=[]
for n in S:
    n='spr_NSMBU_mario_'+n;f=fr(n);t=Image.open(glob.glob(f'D:/Temp/newer_prep/mario/{n}_Strip*')[0]).convert('RGBA');w=t.width//len(f);D.append((f,[t.crop((i*w,0,i*w+w,t.height)) for i in range(len(f))]))
FR=[]
for k in range(56):
    o=Image.new('RGB',(len(S)*cw,2*ch),(40,110,190))
    for j,d in enumerate(D):
        for q,l in enumerate(d):im=l[k%len(l)];im=im.resize((im.width*E,im.height*E),0);o.paste(im,(j*cw+(cw-im.width)//2,q*ch+ch-im.height-3),im)
    FR.append(o)
FR[0].save('D:/Temp/fotos/mario_agua.gif',save_all=True,append_images=FR[1:],duration=60,loop=0);FR[6].save('D:/Temp/fotos/mg.png')

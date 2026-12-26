# Muestra animada: arriba NSMBU, abajo Newer
from comp import fr
from PIL import Image
import glob
S='big_walk big_run big_jump1 big_jump3 big_triple_jump1 big_groundpound small_walk helice_jump1 penguin_walk penguin_run penguin_swim penguin_slide_jump'.split();D=[]
for n in S:
    f=fr('spr_NSMBU_mario_'+n);t=Image.open(glob.glob(f'D:/Temp/newer_prep/mario/spr_NSMBU_mario_{n}_Strip*')[0]).convert('RGBA');w=t.width//len(f);D.append((f,[t.crop((i*w,0,i*w+w,t.height)) for i in range(len(f))]))
F=[]
for k in range(72):
    o=Image.new('RGB',(6*150,4*140),(120,170,235))
    for j,p in enumerate(D):
        for q,l in enumerate(p):im=l[k%len(l)];im=im.resize((im.width*3,im.height*3),0);o.paste(im,(j%6*150+(150-im.width)//2,j//6*280+q*140+136-im.height),im)
    F.append(o)
F[0].save('D:/Temp/fotos/mario_completo.gif',save_all=True,append_images=F[1:],duration=50,loop=0)

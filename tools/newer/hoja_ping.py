# Hoja y muestra animada del pingüino: arriba NSMBU, abajo Newer
from comp import fr
from PIL import Image,ImageDraw
import glob
S='walk run runmax idle jump1 ground_idle swim swim_idle swim_kick swim_shoot swim_hold slide slide_jump walkhold walkhome walkpipes skid skid_left hurt triple_jump0 triple_jump1 triple_jump3'.split();D=[]
for n in S:
    n='spr_NSMBU_mario_penguin_'+n;f=fr(n);t=Image.open(glob.glob(f'D:/Temp/newer_prep/mario/{n}_Strip*')[0]).convert('RGBA');w=t.width//len(f);D.append((f,[t.crop((i*w,0,i*w+w,t.height)) for i in range(len(f))]))
def pon(o,im,x,y,W,H,E):
    b=im.getbbox()
    if b:im=im.crop(b);im=im.resize((im.width*E,im.height*E),0);o.paste(im,(x+(W-im.width)//2,y+H-im.height),im)
o=Image.new('RGB',(1900,1750),(120,170,235));d=ImageDraw.Draw(o)
for j,(n,p) in enumerate(zip(S,D)):
    x0,y0=(j%2)*950,(j//2)*158;d.text((x0+2,y0+2),n,fill=0)
    for q,l in enumerate(p):
        for k in range(8):pon(o,l[k*len(l)//8],x0+70+k*108,y0+q*78,108,76,2)
o.save('D:/Temp/fotos/ping.png')
FR=[]
for k in range(70):
    o=Image.new('RGB',(11*130,4*125),(120,170,235))
    for j,p in enumerate(D):
        for q,l in enumerate(p):im=l[k%len(l)];im=im.resize((im.width*3,im.height*3),0);o.paste(im,(j%11*130+(130-im.width)//2,j//11*250+q*125+122-im.height),im)
    FR.append(o)
FR[0].save('D:/Temp/fotos/pinguino.gif',save_all=True,append_images=FR[1:],duration=60,loop=0)

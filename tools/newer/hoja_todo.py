# Hoja de Mario grande/pequeño para repasar (nombres por argumento): arriba NSMBU, abajo Newer
import sys,glob
from comp import fr
from PIL import Image,ImageDraw
S=sys.argv[2:];o=Image.new('RGB',(1900,(len(S)+1)//2*150),(120,170,235));d=ImageDraw.Draw(o)
for j,n in enumerate(S):
    f=fr('spr_NSMBU_mario_'+n);t=Image.open(glob.glob(f'D:/Temp/newer_prep/mario/spr_NSMBU_mario_{n}_Strip*')[0]).convert('RGBA');w=t.width//len(f);x0,y0=(j%2)*950,j//2*150;d.text((x0+2,y0+2),n,fill=0)
    for q,l in enumerate((f,[t.crop((i*w,0,i*w+w,t.height)) for i in range(len(f))])):
        for k in range(9):
            im=l[k*(len(l)-1)//8];b=im.getbbox()
            if b:im=im.crop(b);im=im.resize((im.width*2,im.height*2),0);o.paste(im,(x0+60+k*98+(98-im.width)//2,y0+q*74+73-im.height),im)
o.save(sys.argv[1])

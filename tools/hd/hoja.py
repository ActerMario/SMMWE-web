import os,glob
from PIL import Image,ImageDraw
im=None;x=y=h=0;pg=[]
for s in sorted(os.listdir('fo')):
    if 'circle_' in s or 'rueda' in s: continue
    f=sorted(glob.glob('fo/%s/*.png'%s),key=lambda q:int(os.path.basename(q)[:-4]))
    for q in f[:1]:
        a=Image.open(q);a=a.resize((a.width*2,a.height*2),0) if a.width<100 else a;a.thumbnail((330,250),0);w=max(a.width+4,len(s)*6)
        if im is None or x+w>1900:x=0;y+=h;h=0
        if im is None or y+a.height+14>1900:
            im=Image.new('RGB',(1900,1900),(110,110,140));pg.append(im);x=y=h=0;D=ImageDraw.Draw(im)
        D.text((x,y),s[4:],fill=(255,255,0));im.paste(a,(x,y+12),a);x+=w;h=max(h,a.height+14)
for i,p in enumerate(pg):p.save('v5/fo_%d.png'%i)
print(len(pg))

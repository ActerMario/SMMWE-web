import sys,os,glob
from PIL import Image,ImageDraw
o,cw,ch,cols=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]);F=sys.argv[5:]
R=-(-len(F)//cols);im=Image.new('RGB',(cols*(cw+4),R*(ch+14)),(70,70,90));d=ImageDraw.Draw(im)
for i,f in enumerate(F):
    a=Image.open(f).convert('RGBA');a.thumbnail((cw,ch));x=i%cols*(cw+4);y=i//cols*(ch+14)
    d.text((x,y),os.path.basename(f)[:-4][-cw//6:],fill='white');im.paste(a,(x,y+12),a)
im.save(o)

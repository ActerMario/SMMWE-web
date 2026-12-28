# Ajustes > Pantalla: letras e iconos en HD (x4). Después de sonidos.py
import sys,os
sys.argv=['x'];exec(open('falt.py',encoding='utf8').read().split("if __name__")[0])
import numpy as np
from PIL import ImageFont,ImageDraw,ImageChops,ImageFilter
FT='C:/Program Files/Android/Android Studio/plugins/design-tools/resources/layoutlib/data/fonts/NotoSansCJK-Regular.ttc';K=4;S=4
def letra(m,t,cx,cy,al,ancho):   # m: máscara a K*S
    F=ImageFont.truetype(FT,round(al*K*S*1.36),index=2);F.set_variation_by_axes([900]);b=F.getbbox(t,anchor='mm');w=b[2]-b[0];q=Image.new('L',(w+8,b[3]-b[1]+8));ImageDraw.Draw(q).text((4-b[0],4-b[1]),t,font=F,fill=255,anchor='mm')
    lim=int(ancho*K*S);q=q.resize((min(q.width,lim),q.height),Image.LANCZOS);m.paste(q,(round(cx*K*S-q.width/2),round(cy*K*S-q.height/2)))
def sal(m,col,W,H):   # tinta con filo blanco de un píxel
    f=m.filter(ImageFilter.MaxFilter(K*S+K*S//2+1 if (K*S+K*S//2+1)%2 else K*S+K*S//2+2));o=Image.new('RGBA',m.size,(255,255,255,0));o.paste((255,255,255,255),(0,0),f.point(lambda v:255*(v>127)));o.paste(col+(255,),(0,0),m)
    a=np.asarray(o).astype(np.float32).copy();a[...,:3]*=a[...,3:]/255;b=a.reshape(H*K,S,W*K,S,4).mean((1,3));b[...,:3]=b[...,:3]*255/np.maximum(b[...,3:],1);return Image.fromarray(b.clip(0,255).astype(np.uint8))
def iconos(m,q,W,H,b):
    d=ImageDraw.Draw(m);u=K*S;x0,y0,x1,y1=[v*u for v in b]
    if q=='estira':
        d.rounded_rectangle((x0,y0,x1-1,y1-1),u,fill=255);d.rounded_rectangle((x0+u,y0+u,x1-u-1,y1-u-1),u//2,fill=0);cy=(y0+y1)/2;a=2.6*u;xa,xb=x0+2.2*u,x1-2.2*u
        d.rectangle((xa+a*.8,cy-.65*u,xb-a*.8,cy+.65*u),fill=255);d.polygon([(xa,cy),(xa+a,cy-a),(xa+a,cy+a)],fill=255);d.polygon([(xb,cy),(xb-a,cy-a),(xb-a,cy+a)],fill=255)
    else:
        g=1.15*u;l=4*u;h=2.6*u
        for x,s in((x0,1),(x1,-1)):
            for y,t in((y0,1),(y1,-1)):
                f=lambda a,b:d.rounded_rectangle((min(a[0],b[0]),min(a[1],b[1]),max(a[0],b[0]),max(a[1],b[1])),g*.4,fill=255);f((x,y),(x+s*l,y+t*g));f((x,y),(x+s*g,y+t*h))
def hacer(s,T):
    os.makedirs('ui/'+s,exist_ok=True)
    for i,(a,t) in enumerate(zip(ours(s),T)):
        A=np.asarray(a.convert('RGBA')).astype(int);o=(A[...,3]>200)&(A[...,:3].max(2)<150);ys,xs=np.nonzero(o);b=(xs.min(),ys.min(),xs.max()+1,ys.max()+1);col=tuple(int(v) for v in np.median(A[o][:,:3],0));m=Image.new('L',(a.width*K*S,a.height*K*S))
        if t in('estira','llena'):iconos(m,t,a.width,a.height,b)
        else:letra(m,t,(b[0]+b[2])/2,(b[1]+b[3])/2,b[3]-b[1]-.4,min(a.width-2,b[2]-b[0]+1.5))
        sal(m,col,a.width,a.height).save('ui/%s/%d.png'%(s,i))
        print(s,i,b,a.size,col)
if __name__=='__main__':
    n=len(ours('spr_pantalla_web'));hacer('spr_pantalla_web',['16:9','4:3','estira','llena','FULL'][:n]);hacer('spr_settings_display',['1×','2×','3×','4×','FULL']);hacer('spr_settings_fps',['FPS']);hacer('spr_settings_vsync',['VSYNC'])
    # HD / SD del botón
    os.makedirs('ui/spr_settings_btn_hd',exist_ok=True)
    for i,t in enumerate(('HD','SD')):
        a=ours('spr_settings_btn_hd')[i];p='fo/spr_settings_btn_hd/%d.png'%i;E=np.array(Image.open(p).convert('RGBA'));c=E[6,20].copy();E[8:26,4:36]=c;E=Image.fromarray(E).resize((a.width*K,a.height*K),0);m=Image.new('L',(a.width*K*S,a.height*K*S));letra(m,t,10,8.5,8,14);q=np.array(E);w=np.asarray(m.resize(E.size,Image.BOX)).astype(float)[...,None]/255;q[...,:3]=(q[...,:3]*(1-w)+255*w).astype(np.uint8);Image.fromarray(q).save('ui/spr_settings_btn_hd/%d.png'%i)
    o=Image.new('RGB',(1200,420),(255,205,40));x=y=0
    for s in('spr_pantalla_web','spr_settings_display','spr_settings_fps','spr_settings_vsync','spr_settings_btn_hd'):
        for f in sorted(os.listdir('ui/'+s)):
            q=Image.open('ui/%s/%s'%(s,f));q=q.resize((q.width*2,q.height*2),0) if q.width<200 else q
            if x+q.width>1200:x=0;y+=q.height+4
            o.paste(q,(x,y),q);x+=q.width+6
    o.save('v7/pw.png')

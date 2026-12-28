# Guardabot en HD: tapas, cabecera, ficha y iconos. Después de goma.py
import sys,os
sys.argv=['x'];exec(open('fondos.py',encoding='utf8').read().split("if __name__=='__main__'")[0])
from PIL import ImageFont,ImageDraw
def guarda(s,L):
    os.makedirs('ui/'+s,exist_ok=True)
    for i,a in enumerate(L):(a if isinstance(a,Image.Image) else Image.fromarray(np.asarray(a).clip(0,255).astype(np.uint8))).save('ui/%s/%d.png'%(s,i))
E2=lambda a:epx(a.convert('RGBA'))
# la cueva: contornos a píxel fino y la rejilla del monitor también fina
def rejilla(im):
    A=np.array(im).astype(int);B=A.copy();az=(A[...,2]>A[...,0]+30)&(A[...,3]>0);y=np.arange(A.shape[0]);
    if az.sum()<200:return im
    c=np.unique(A[az][:,:3],axis=0,return_counts=True);o=np.argsort(-c[1])[:2];c1,c2=c[0][o[0]],c[0][o[1]] if len(o)>1 else c[0][o[0]]
    if np.abs(c1-c2).max()<30:
        for q in range(A.shape[0]):
            m=(np.abs(A[q,:,:3]-c1).max(1)<=2)|(np.abs(A[q,:,:3]-c2).max(1)<=2);B[q,m,:3]=c1 if q%2==0 else c2
    return Image.fromarray(B.astype(np.uint8))
bg=rejilla(E2(ours('bg_guardabot')[0]));guarda('bg_guardabot',[bg]);guarda('bg_guardabot_ext',[E2(ours('bg_guardabot_ext')[0])])
for s,y in(('spr_gb_cover1',0),('spr_gb_cover2',206)):
    a=ours(s)[0];b=np.array(rejilla(E2(a)));al=np.repeat(np.repeat(np.asarray(a.convert('RGBA'))[...,3:],2,0),2,1);b[...,3:]=al;guarda(s,[b])
FT='C:/Program Files/Android/Android Studio/plugins/design-tools/resources/layoutlib/data/fonts/NotoSansCJK-Regular.ttc'
F=ImageFont.truetype(FT,19,index=2);F.set_variation_by_axes([500])
for s,t in(('spr_guardabot_head','Guardabot'),('spr_guardabot_head_en',None),('spr_guardabot_head_it',None),('spr_guardabot_head_ch',None)):
    L=[]
    for a in ours(s):
        A=np.array(a.convert('RGBA')).astype(int);Y=(A[...,0]>200)&(A[...,1]>190)&(A[...,2]<170)&(A[...,3]>200);Y[:,:24]=0;Y[:,-24:]=0;Y[:9]=0
        if t and Y.sum()>30:
            ys,xs=np.nonzero(Y);x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1;col=tuple(int(v) for v in np.median(A[Y][:,:3],0))
            z=A[y0-1:y1+1,x0-2:x1+2];fo=z[z[...,:3].sum(2)<200];c=np.median(fo,0) if len(fo) else z[0,0]
            for yy in range(y0-1,y1+1):A[yy,x0-2:x1+2]=A[yy,x0-6]
            e=rejilla(E2(Image.fromarray(A.astype(np.uint8))));ImageDraw.Draw(e).text((x0+x1,y0+y1+1),t,font=F,fill=col+(255,),anchor='mm')
        else:e=rejilla(E2(a))
        L.append(e)
    guarda(s,L)
for s in('spr_guardabot_level','spr_guardabot_tabs','spr_condiciones_guardabot','spr_gb_anniversary','spr_day_night_icon','spr_date_time_bg'):guarda(s,[E2(a) for a in ours(s)])
o=Image.new('RGB',(1600,900),(90,130,110))
o.paste(bg.resize((768,432)),(0,0));x=780;y=0
for s in('spr_guardabot_head','spr_guardabot_level','spr_gb_cover1','spr_gb_anniversary','spr_day_night_icon'):
    q=Image.open('ui/%s/0.png'%s);o.paste(q,(x,y),q);y+=q.height+6
q=Image.open('ui/spr_guardabot_head/0.png');q=q.resize((q.width*2,q.height*2),0);o.paste(q,(0,440),q)
q=Image.open('ui/spr_guardabot_level/0.png').crop((0,0,300,130)).resize((600,260),0);o.paste(q,(0,570),q)
o.save('v7/gb2.png')

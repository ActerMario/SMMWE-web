# Rueda de sonidos (iconos originales de SMM2), panel Guardar/Cargar, esquinas del cursor e icono de las capas. Después de gbot.py
import sys,os
sys.argv=['x'];exec(open('fondos.py',encoding='utf8').read().split("if __name__=='__main__'")[0])
from PIL import ImageFont,ImageDraw
def guarda(s,L):
    import shutil;shutil.rmtree('ui/'+s,ignore_errors=True);os.makedirs('ui/'+s)
    for i,a in enumerate(L):(a if isinstance(a,Image.Image) else Image.fromarray(np.asarray(a).clip(0,255).astype(np.uint8))).save('ui/%s/%d.png'%(s,i))
def chico(im,w,h):   # reducir sin que el color de lo transparente manche
    a=np.asarray(im.convert('RGBA')).astype(np.float32);a=a.copy();a[...,:3]*=a[...,3:]/255
    b=np.dstack([np.asarray(Image.fromarray(a[...,i]).resize((w,h),Image.LANCZOS)) for i in range(4)]);al=np.clip(b[...,3:],0,255);b[...,:3]=np.clip(b[...,:3]*255/np.maximum(al,1),0,255);b[...,3:]=al;b[al[...,0]<8]=0;return Image.fromarray(b.astype(np.uint8))
O='''Shock Scream Laughter Baby Cheer Applause Kick Jump Honk Whoopee Ding Bzzzt Admiration Anguish Fireworks Halo Punch Firecracker Mario01 Mario00 Bonus Heartbeat LastBoss Boss LoudLaughter Boo Cracker Incident Clatter Drama Focus Glitch Uproar Discord Glory Doom Audience Scat Ohayasi ElectricGuitar Filter SoundEffect Calm Unrest Silence Mario03 Mario02'''.split()
K=4;L=[];A=ours('spr_cards_sounds');assert len(A)==len(O)
for a,n in zip(A,O):
    im=Image.open('smm2ui/Lyt_E_P_SE_%s.png'%n).convert('RGBA');q=np.asarray(im)[...,3]>40;ys,xs=np.nonzero(q);im=im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1))
    b=a.getbbox();cx,cy=(b[0]+b[2])/2*K,(b[1]+b[3])/2*K;z=min(18*K/im.width,18*K/im.height,.78);w,h=round(im.width*z),round(im.height*z);c=Image.new('RGBA',(a.width*K,a.height*K))
    x=min(max(0,round(cx-w/2)),c.width-w);y=round(cy-h/2);c.alpha_composite(chico(im,w,h),(x,y));L.append(c)
guarda('spr_cards_sounds',L);car=L
for s in('spr_rueda_sonidos_cabecera','spr_rueda_sonidos_boton'):
    L=[]
    for i,a in enumerate(ours(s)):
        E=np.array(Image.open('fo/%s/%d.png'%(s,i)).convert('RGBA')) if os.path.exists('fo/%s/%d.png'%(s,i)) else np.array(epx(a.convert('RGBA')))
        if E.shape[1]!=a.width*2:E=np.array(epx(a.convert('RGBA')))
        c=E[E.shape[0]//2,E.shape[1]//2 if 'cab' in s else 3].copy();o=(E[...,:3].astype(int).max(2)<120)&(E[...,3]>200);S=np.asarray(a.convert('RGBA')).astype(int);so=(S[...,:3].max(2)<120)&(S[...,3]>200);ys,xs=np.nonzero(so)
        m=E[...,3]>200;m2=np.zeros_like(m);m2[6:-6,10:-10]=1;E[m&(m2|o)]=c
        F=Image.fromarray(np.repeat(np.repeat(E,2,0),2,1));ic=np.array(Image.open('smm2ui/CategoryIcon_0%d~s.png'%(4+i)).convert('RGBA'));ic[...,:3]=(89,15,16);ic=chico(Image.fromarray(ic),52,52)
        F.alpha_composite(ic,(round((xs.min()+xs.max()+1)*2-26),round((ys.min()+ys.max()+1)*2-26)));L.append(F)
    guarda(s,L)
for s in('spr_panel_save_load','spr_button_save','spr_button_load','spr_button_save_changes'):guarda(s,[panel(a) for a in ours(s)])
guarda('spr_nm_buttons_hover',[epx(a.convert('RGBA')) for a in ours('spr_nm_buttons_hover')])
# capas 1 y 2
FT='C:/Program Files/Android/Android Studio/plugins/design-tools/resources/layoutlib/data/fonts/NotoSansCJK-Regular.ttc'
F=ImageFont.truetype(FT,30,index=2);F.set_variation_by_axes([900])
def capas(o,ox,oy,n,tinta,papel):   # o: lienzo x4; n: 0 la de delante es la 1
    d=ImageDraw.Draw(o);R=lambda x0,y0,x1,y1,r,c:d.rounded_rectangle((ox+x0*4,oy+y0*4,ox+x1*4-1,oy+y1*4-1),r,fill=c)
    f,b=((0,0,13,9),(3,3,16,12)) if n==0 else ((3,3,16,12),(0,0,13,9))
    R(*b,5,tinta);R(*f,5,tinta);R(f[0]+1,f[1]+1,f[2]-1,f[3]-1,3,papel);d.text((ox+(f[0]+f[2])*2,oy+(f[1]+f[3])*2),str(n+1),font=F,fill=tinta if tinta[3] else None,anchor='mm')
L=[]
for n in(0,1):
    m=Image.new('L',(64,48),0);t=Image.new('RGBA',(64,48),(0,0,0,255));capas(t,0,0,n,(255,255,255,255),(0,0,0,255));o=np.full((48,64,4),255,np.uint8);o[...,3]=np.asarray(t)[...,0];L.append(Image.fromarray(o))
guarda('spr_carro_capas',L)
L=[]
for n in(0,1):
    b=Image.open('ui/spr_carro_zona/%d.png'%n).convert('RGBA') if False else redondea(np.array(epx(ours('spr_carro_zona')[n])).astype(int),np.asarray(epx(ours('spr_carro_zona')[n]))[...,3]>0,7)
    b=redondea(b,b[...,3]>=150,7);v=b[...,3]>200;b[v]=(255,255,255,255);o=Image.fromarray(np.repeat(np.repeat(b.astype(np.uint8),2,0),2,1));capas(o,8,8,n,(89,15,16,255),(255,255,255,255));L.append(o)
guarda('spr_carro_zona',L)
o=Image.new('RGB',(1500,1000),(130,120,120));x=y=h=0
def pon(q):
    global x,y,h
    if x+q.width>1500:x=0;y+=h+5;h=0
    o.paste(q,(x,y),q);x+=q.width+5;h=max(h,q.height)
for c in car:pon(c.crop((0,28,88,108)))
for s in('spr_rueda_sonidos_boton','spr_rueda_sonidos_cabecera','spr_carro_capas','spr_carro_zona','spr_button_save','spr_button_save_changes','spr_nm_buttons_hover','spr_panel_save_load'):
    for f in sorted(os.listdir('ui/'+s))[-5:]:pon(Image.open('ui/%s/%s'%(s,f)).convert('RGBA'))
o.save('v7/so.png')

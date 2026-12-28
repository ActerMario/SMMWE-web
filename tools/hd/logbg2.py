# Baldosa limpia (654x980 = 47.4x70.8 px de juego) trazada sobre v7/tile0.png, fondo HD x4 y montaje
from PIL import Image, ImageDraw
import numpy as np, os
k=4;Wt,Ht=654,980
t=Image.new('L',(Wt*k,Ht*k),0);D=ImageDraw.Draw(t)
def P(pts,c=255):
    for ox in(-Wt,0,Wt):
        for oy in(-Ht,0,Ht):D.polygon([((x+ox)*k,(y+oy)*k) for x,y in pts],fill=c)
def R(x0,y0,x1,y1,c=255,r=0):
    for ox in(-Wt,0,Wt):
        for oy in(-Ht,0,Ht):D.rounded_rectangle([(x0+ox)*k,(y0+oy)*k,(x1+ox)*k-1,(y1+oy)*k-1],r*k,fill=c)
def E(x0,y0,x1,y1,c=255):
    for ox in(-Wt,0,Wt):
        for oy in(-Ht,0,Ht):D.ellipse([(x0+ox)*k,(y0+oy)*k,(x1+ox)*k-1,(y1+oy)*k-1],fill=c)
# pala
P([(100,668),(224,668),(238,682),(238,716),(212,750),(190,762),(190,776),(134,776),(134,762),(112,750),(87,716),(87,682)])
P([(126,700),(200,700),(200,718),(184,738),(142,738),(126,718)],0)
R(134,798,190,956);R(134,970,190,990)
P([(82,10),(242,10),(246,16),(246,92),(224,128),(188,160),(136,160),(100,128),(79,92),(79,16)])
# bandera
E(345,668,384,697);R(359,690,375,1056);P([(366,706),(366,776),(286,752),(284,736)])
P([(321,72),(410,72),(406,120),(332,120)])
# cartel flecha
P([(266,155),(314,155),(314,138),(340,138),(340,150),(396,147),(388,232),(342,232),(342,268),(312,268),(312,232),(276,232)])
P([(293,180),(322,180),(322,160),(357,193),(322,226),(322,208),(293,208)],0)
# rampa rayada con marco
R(112,266,357,417);R(119,273,350,410,0);R(142,297,326,391)
for i in range(-9,18):
    x=142+i*25;P([(x+88,297),(x+99,297),(x+5,391),(x-6,391)],0)
R(119,273,142,410,0);R(326,273,350,410,0);R(119,273,350,297,0);R(119,391,350,410,0)
# bloque !
R(512,44,638,170,r=4)
for x,y in((518,50),(626,50),(518,158),(626,158)):E(x,y,x+7,y+7,0)
R(556,58,596,122,0,14);E(560,134,594,166,0)
# bala
E(473,664,592,784);R(530,664,652,784,r=3);R(560,670,622,686,0,6);P([(516,680),(532,692),(508,722),(492,708)],0)
E(534,716,576,770,0);E(566,708,604,748,0);P([(626,784),(638,768),(652,784)],0)
# ladrillos
for x0,y0,x1,y1 in((506,816,577,866),(589,816,662,866),(506,872,541,913),(548,872,622,913),(630,872,662,913),(506,921,581,971),(589,921,662,971)):R(x0,y0,x1,y1,r=3)
# goomba
R(97,486,113,494,r=3);R(107,490,116,512);R(151,486,167,494,r=3);R(148,490,157,512)
E(115,484,148,512);P([(100,508),(165,508),(172,530),(181,545),(181,562),(168,572),(96,572),(84,562),(84,545),(92,530)])
E(104,508,130,540,0);E(136,508,162,540,0);E(121,512,130,532);E(135,512,144,532);R(103,546,163,556,0)
R(120,569,148,588,r=6);R(90,577,115,602,r=8);R(151,577,176,602,r=8)
# champiñón
E(512,268,652,392);E(520,276,644,384,0);E(546,266,620,340);E(554,274,612,332,0)
for x in(516,612):R(x,306,x+34,372,r=8);R(x+8,314,x+26,364,0,6)
R(530,338,636,412,r=16);R(540,348,626,402,0,12);R(562,356,572,384);R(594,356,604,384)
t.save('v7/tl.png')
# --- fondo a x4 del lienzo 384x216 ---
Q=4;cw,ch=384*Q,216*Q
O=Image.open('D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/spr_iname_bg/f7affcc5-0510-4669-bb19-32b82980b86f.png').convert('RGBA');oa=np.asarray(O)
xs=np.nonzero(oa[100,:,3])[0];ys=np.nonzero(oa[:,190,3])[0];print('caja',xs.min(),xs.max(),ys.min(),ys.max(),oa[100,xs.min():xs.min()+3].tolist())
s=6.907;pw,ph=int(xs.max()-xs.min()+1),int(ys.max()-ys.min()+1)
# posición: foto(x,y)=(25.5+6.9*wx, 19+6.907*wy), ventana en 112,12
bx,by=xs.min()-112,ys.min()-12
def fot(wx,wy):return 25.5+6.894*wx,675+6.907*(wy-95)
G=np.zeros((ph*Q,pw*Q,4));tk=np.asarray(t.resize((Wt*2,Ht*2),Image.LANCZOS)).astype(float)/255
ss=3;al=np.zeros((ph*Q,pw*Q))
for i in range(ss):
    for j in range(ss):
        wx=bx+(np.arange(pw*Q)+(i+.5)/ss)/Q;wy=by+(np.arange(ph*Q)+(j+.5)/ss)/Q
        fx,fy=fot(wx,wy);al+=tk[np.ix_((fy*4%(Ht*2)).astype(int),(fx*4%(Wt*2)).astype(int))]
al/=ss*ss
v=np.linspace(0,1,ph*Q)[:,None]
base=np.interp(v,[0,.2,.45,1],[44,36,24,17])
fa=np.interp(v,[0,.10,.24,.55,.72,.86],[0,0,1,1,.45,0])
lum=base+al*fa*15
G[...,:3]=lum[...,None];G[...,3]=255
# esquinas y borde como el nuestro
C=Image.fromarray(G.astype('uint8'),'RGBA');A=np.asarray(O.crop((int(xs.min()),int(ys.min()),int(xs.max())+1,int(ys.max())+1)).resize((pw*Q,ph*Q),0))
c=np.asarray(C).copy();bl=A[...,:3].mean(-1)>120;c[bl]=A[bl];c[...,3]=A[...,3]
F=Image.new('RGBA',(cw,ch));F.paste(Image.fromarray(c),(int(xs.min())*Q,int(ys.min())*Q));os.makedirs('ui/spr_iname_bg',exist_ok=True);F.save('ui/spr_iname_bg/0.png')
# montaje
import pers
m=Image.new('RGB',(cw,ch),(20,24,60));m.paste(F,(0,0),F)
d=ImageDraw.Draw(m);d.rounded_rectangle([126*Q,107*Q,258*Q,127*Q],8,fill=(245,245,245));d.rounded_rectangle([126*Q,132*Q,258*Q,152*Q],8,fill=(245,245,245))
B={'toad':(329,270),'mario':(560,382),'toadette':(696,366),'yama':(943,167),'luigi':(1142,342)}
for n,(px,py) in B.items():
    im=pers.im(n);wx=round((px-268)/8)+14;wy=round((py-525)/8)+95
    if n!='yama' and n!='luigi':wy=95-im.height
    print(n,im.size,wx,wy);b=im.resize((im.width*Q,im.height*Q),0);m.paste(b,((112+wx)*Q,(12+wy)*Q),b)
m.crop((108*Q,8*Q,276*Q,210*Q)).resize((1008,1212)).save('v7/mont.png')

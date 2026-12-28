# Cartas de Newer en HD: las de NSMBU HD, y encima las que cambian con los dibujos HD de Newer (D:/Temp/hd/nw). Mismo reparto que cartas.py
import re,os,shutil,glob
import sys
sys.path[:0]=['tools/newer']
import numpy as np
from PIL import Image
from comp import fr
H='D:/Temp/hd/';N=H+'nw/snw_spr_NSMBU_'
src=open('tools/newer/cartas.py',encoding='utf8').read()
D=next(d for d in('ui','pi','fo','vn','spr') if os.path.isdir(H+d+'/spr_cards_NSMBU'));print('base',D)
low=fr('snw_spr_cards_NSMBU');base=fr('spr_cards_NSMBU');OUT=H+'nw/snw_spr_cards_NSMBU'
F={int(f[:-4]):Image.open(H+D+'/spr_cards_NSMBU/'+f).convert('RGBA') for f in os.listdir(H+D+'/spr_cards_NSMBU') if f.endswith('.png')}
K=F[min(F)].width//low[0].width;print('escala',K,len(F))
def s(n,i=0):
    p=N+n+'/%d.png'%i
    if not os.path.exists(p):return None
    im=Image.open(p).convert('RGBA');return im
def en(i,im):
    if im is None:F.pop(i,None);return
    b=low[i].getbbox();im=im.crop(im.getbbox());z=min((b[2]-b[0])*K/im.width,(b[3]-b[1])*K/im.height)
    if abs(z-1)>.04:im=im.resize((max(1,round(im.width*z)),max(1,round(im.height*z))),Image.LANCZOS if z<1.6 else 0)
    c=Image.new('RGBA',(low[i].width*K,low[i].height*K));c.paste(im,((b[0]+b[2])*K//2-im.width//2,b[3]*K-im.height),im);F[i]=c
pares=re.search(r'for i,n,k in\((.*?)\):en\(',src,re.S)[1];ts=re.findall(r"\((\d+),'(\w+)',(\d+)\)",pares)
for i,n,k in ts:en(int(i),s(n,int(k)))
for k in range(6):en(17+k,s('block_rock',k))
for i,n in re.findall(r"\((\d+),'(\w+)'\)",re.search(r"for i,n in\((.*?)\):en",src,re.S)[1]):
    q=s(n,0);en(int(i),q.transpose(Image.FLIP_LEFT_RIGHT) if q else None)
E16=16*K
for i,n in {195:'ground',196:'ground2',197:'ground3',198:'ground3',199:'ground4',201:'ground5',202:'ground6',204:'ground7',205:'ground8',206:'ground9',207:'ground10'}.items():
    t=np.asarray(s(n,21).resize((E16,E16),0));c=np.zeros((low[i].height*K,low[i].width*K,4),np.uint8)
    for x in range(17*K):
        for d in range(x+1):c[27*K-1-x+d,4*K+x]=(*t[min(E16-1,d),x%E16,:3],255)
    F[i]=Image.fromarray(c)
for i,n in {72:'ground',73:'ground2',74:'ground3',75:'ground3',76:'ground4',78:'ground5',79:'ground6',81:'ground7',82:'ground8',83:'ground9',84:'ground10'}.items():en(i,s(n,44))
shutil.rmtree(OUT,ignore_errors=True);os.makedirs(OUT);n=0
for i in range(len(low)):   # las que no cambian: la de NSMBU HD
    if i in F:F[i].save(OUT+'/%d.png'%i);n+=1
print(n,'de',len(low))
o=Image.new('RGB',(1900,1000),(110,130,170));x=y=0
for i in sorted(F):
    if i>=len(low):continue
    if np.array_equal(np.asarray(low[i]),np.asarray(base[i])):continue
    for q in(low[i].resize((66,102),0),F[i].resize((66,102),0)):o.paste(q,(x,y),q);x+=64
    if x>1780:x=0;y+=96
o.save(H+'v7/cn.png')

import re,json,numpy as np
from PIL import Image
S='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/'
def spr(n):
    t=open(S+n+'/'+n+'.yy',encoding='utf8').read();f=re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"',t);return [np.array(Image.open(S+n+'/'+x+'.png').convert('RGBA')) for x in f],re.search(r'"playbackSpeed":([\d.]+)',t)[1]
H=[np.array(Image.open('D:/Temp/hd/cin/h%d.png'%i)) for i in range(4)]
def key(a):
    a=a.copy();a[(a[...,:3]==(147,187,236)).all(-1)]=0;a[(a[...,:3]==(27,89,153)).all(-1)]=0;return a
# origen de cada hoja (x de la primera casilla)
X0={0:291,1:512,3:398}
def tile(h,cx,y,w=1,hh=1):
    x=X0[h]+cx*17;return np.concatenate([np.concatenate([key(H[h][y+17*r:y+17*r+16,x+17*c:x+17*c+16]) for c in range(w)],1) for r in range(hh)],0)
def d(a,b):
    if a.shape!=b.shape:return 9e9
    m=(a[...,3]>0)!=(b[...,3]>0);return int(m.sum()*3+(np.abs(a[...,:3].astype(int)-b[...,:3]).sum(-1)*(a[...,3]>0)>30).sum())
if __name__=='__main__':
    for h,p in((0,'SMB_'),(1,'SMB3_'),(3,'')):
        for v in('cinta_middle','cinta_middle_dark','cinta_middle_night','cinta_on_middle','cinta_off_middle','cinta_left'):
            try:F,sp=spr('spr_'+p+v)
            except Exception as e:print('no',p+v);continue
            R=[]
            for f in F:
                q=min((d(f,tile(h,12+3*k+(0 if v=='cinta_left' else 1),1+17*r+dy)),r,k,dy) for r in range(5 if h!=3 else 3) for k in range(8) for dy in(-1,0,1));R.append(q)
            print(p+v,len(F),sp,F[0].shape,R)
        for v in('cinta_res','cinta_fast_res','cinta_on_res','cinta_dark_res'):
            try:F,sp=spr('spr_'+p+v)
            except:continue
            print(v,len(F),[min((d(f,tile(h,c,1+17*r+dy)),r,c,dy) for r in range(5 if h!=3 else 3) for c in range(12) for dy in(-1,0,1)) for f in F])
    for v in('left','middle','right','on_res','res'):F,sp=spr('spr_NSMBU_cinta_'+v);print('U',v,len(F),sp,F[0].shape)

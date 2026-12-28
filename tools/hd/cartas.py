import re,glob,os,numpy as np
from PIL import Image,ImageDraw
O='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/';V='D:/Neizan/SMMWE2/recursos_vene/sprites/'
def ours(s):
    t=open(O+s+'/'+s+'.yy',encoding='utf8').read();return [Image.open(O+s+'/'+f+'.png').convert('RGBA') for f in re.findall(r'"\$GMSpriteFrame":"[^"]*","%Name":"([0-9a-f-]+)"',t)]
def fe(a):
    b=a.getchannel('A').point(lambda v:255*(v>60)).getbbox()
    if not b:return None
    q=np.asarray(a.crop(b).resize((16,16),Image.BOX)).astype(float);q=q.copy();q[...,:3]=q[...,:3]*q[...,3:]/255+110*(1-q[...,3:]/255);return q[...,:3],(b[2]-b[0])/(b[3]-b[1])
import sys
for s,LIM in(('spr_cards_NSMBU',34),('spr_cards_sounds',30)):
    A=ours(s);B=[Image.open(V+s+'/%d.png'%i).convert('RGBA') for i in range(len(glob.glob(V+s+'/*.png')))];fa=[fe(a) for a in A];fb=[fe(b) for b in B];n,m=len(A),len(B)
    C=np.full((n,m),999.)
    for i,p in enumerate(fa):
        for j,q in enumerate(fb):
            if p and q:C[i,j]=np.abs(p[0]-q[0]).mean()+25*abs(np.log(p[1]/q[1]))
    # orden: j no baja; cada carta sin pareja cuesta LIM
    D=np.zeros((n+1,m+1));W=np.zeros((n+1,m+1),int)
    for i in range(1,n+1):
        D[i,0]=i*LIM
        for j in range(1,m+1):
            o=(D[i-1,j]+LIM,D[i,j-1],D[i-1,j]+C[i-1,j-1]);k=int(np.argmin(o));D[i,j]=o[k];W[i,j]=k
        W[i,0]=0
    W[0,:]=1;i,j=n,m;R={}
    while i>0:
        if W[i,j]==0 or j==0:i-=1
        elif W[i,j]==1:j-=1
        else:R[i-1]=j-1;i-=1
    if 'NSMBU' in s:
        for t in '0:0 2:4 3:4 4:5 5:6 6:6 7:7 23:19 24:20 32:27 37:31 38:32 39:33 40:35 41:35 43:36 44:37 45:38 47:40 48:41 49:42 55:51 57:199 70:69 86:105 87:197 88:197 89:198 90:46 91:47 92:48 93:61 94:109 95:110 96:2 97:111 99:139 105:119 110:123 116:122 118:130 123:1 124:131 131:138 132:140 138:150 139:151 213:148 214:149 140:115 145:154 146:53 147:52 148:54 164:169 165:169 168:172 169:173 178:49 179:49 180:49 181:49 182:161 185:180 186:181 187:182 212:192 232:192 215:143 216:116 218:193 219:194 220:195 222:106 223:107 224:108 225:183 242:177 243:177 195:88 196:89 197:90 198:91 199:92 200:92 201:93 202:94 203:95 204:96 205:97 206:98 207:99 208:100'.split():
            i,j=map(int,t.split(':'));R[i]=j
        for i in[9,10,12]+list(range(72,86))+list(range(226,230)):R.pop(i,None)
    os.makedirs('ui/'+s,exist_ok=True)
    for f in glob.glob('ui/'+s+'/*.png'):
        if R:os.remove(f)
    for i,j in R.items():
        a,b=A[i].getchannel('A').getbbox(),B[j].getchannel('A').getbbox();im=Image.new('RGBA',(A[i].width*2,A[i].height*2));c=B[j].crop(b)
        im.paste(c,(min(max(0,round(a[0]+a[2]-c.width/2)),max(0,im.width-c.width)),min(a[3]*2-c.height,im.height-c.height) if abs(a[3]-a[1]-c.height/2)>2 else round(a[1]+a[3]-c.height/2)));im.save('ui/%s/%d.png'%(s,i))
    print(s,n,m,len(R));im=Image.new('RGB',(1900,1250),(110,110,140));d=ImageDraw.Draw(im)
    for i in range(n):
        x,y=i%30*63,i//30*138;a=A[i].resize((44,68),0);im.paste(a,(x,y+4),a);d.text((x,y),str(i))
        if i in R:b=Image.open('ui/%s/%d.png'%(s,i));im.paste(b,(x,y+64),b)
    im.save('v7/%s.png'%s)

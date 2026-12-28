from PIL import Image,ImageDraw
import numpy as np,re,os,glob,sys
def fr(s):
    y=open('sprites/%s/%s.yy'%(s,s),encoding='utf8').read();n=[]
    for k in re.findall(r'"name":"([0-9a-f-]{36})"',y):
        if k not in n and os.path.exists('sprites/%s/%s.png'%(s,k)):n.append(k)
    return n,re.search(r'"xorigin":(\d+)',y)[1],re.search(r'"yorigin":(\d+)',y)[1]
A,B=fr('spr_SMB_spikeblock'),fr('spr_SMB3_spikeblock');print(A[1:],B[1:])
pal=[((200,40,0),(255,206,176)),((36,56,236),(184,204,255)),((0,146,0),(184,248,184)),((228,56,156),(255,204,232)),((208,128,0),(255,224,160))]
S=Image.new('RGB',(1500,660),(117,131,255));D=ImageDraw.Draw(S)
os.makedirs('D:/Temp/hd/pin1/spr_SMB_spikeblock',exist_ok=True)
for i in range(15):
    a=np.array(Image.open('sprites/spr_SMB3_spikeblock/%s.png'%B[0][i]).convert('RGBA'));m=a[...,3]>0;c=a[...,:3].astype(int);l=c.sum(2)
    p,q=pal[i%5];U=sorted(set(l[m].tolist()));print(i,U) if i%5==0 else 0
    # tres tonos, como en SMB1: claro, color y negro
    o=np.zeros_like(a);u=sorted(set(map(tuple,c[m])),key=sum);
    br=u[-1];dk=u[0]
    for t in u:
        z=m&(c==t).all(2);o[z]=((q if t==br else (24,16,16) if t==dk else p)+(255,))
    # contorno negro por fuera del cuerpo para que se lea sobre cualquier fondo
    im=Image.fromarray(o);im.save('D:/Temp/hd/pin1/spr_SMB_spikeblock/%d.png'%i)
    b=im.resize((im.width*5,im.height*5),0);S.paste(b,(i%5*215,i//5*215),b)
    if i<5:
        b=Image.open('sprites/spr_SMB_spikeblock/%s.png'%A[0][i]).convert('RGBA');b=b.resize((80,80),0);S.paste(b,(1100,i*90),b)
for j,n in enumerate(['spr_SMB_pinchos','spr_SMB_piedra','spr_hardblock']):
    pass
S.save('D:/Temp/hd/v5/pin1.png')

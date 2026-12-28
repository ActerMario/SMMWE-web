import zipfile,io,json,os,re
import numpy as np
from PIL import Image
z=zipfile.ZipFile('C:/Users/localuser/Downloads/SMM_WE 4.0.0.zip');N=z.namelist()
print([ (x[25:],z.getinfo(x).file_size) for x in N if re.search(r'\.(ttf|otf)$|/fonts/[^/]+/$',x)])
R=json.load(open('D:/Temp/hd/tam.json'))
S='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-OpenWE/sprites/'
P=set(N)
def fr(t):  # frames en orden
    i=t.find('"frames"');u=t[i:]
    return re.findall(r'"\$?GMSpriteFrame[^}]*?"name":"([0-9a-f-]{36})"|"compositeImage":\{"FrameId":\{"name":"([0-9a-f-]{36})"',u)
def ids(t):
    u=t[t.find('"frames"'):]
    u=u[:u.find(']')]
    return list(dict.fromkeys(re.findall(r'"([0-9a-f]{8}-[0-9a-f-]{27})"',u)))
yy={x.split('/')[-2]:x for x in N if re.search(r'/sprites/[^/]+/[^/]+\.yy$',x)}
L=json.load(open('D:/Temp/hd/real.json'));o=[]
for s in L['HD real']:
    if s.startswith(('spr_SMB','spr_mario')):continue
    a=ids(z.read(yy[s]).decode('utf8','replace'));b=ids(open(S+s+'/'+s+'.yy',encoding='utf8').read())
    d=[]
    for i,f in enumerate(b[:min(len(a),len(b))]):
        try:
            h=Image.open(io.BytesIO(z.read(os.path.dirname(yy[s])+'/'+a[i]+'.png'))).convert('RGBA');m=Image.open(S+s+'/'+f+'.png').convert('RGBA')
        except Exception as e: d.append('?');continue
        h=np.array(h.resize(m.size,Image.BOX)).astype(int);m=np.array(m).astype(int)
        h[...,:3]=h[...,:3]*h[...,3:]//255;m[...,:3]=m[...,:3]*m[...,3:]//255
        d.append(round(float(np.abs(h-m).mean()),1))
    o.append((s,len(b),len(a),R[s][1][:2],d[:6]))
for x in o:print(*x)

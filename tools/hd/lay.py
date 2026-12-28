import struct,os,sys,io,glob
import numpy as np
from PIL import Image
def yaz(d):
    n=struct.unpack('>I',d[4:8])[0];o=bytearray();p=16
    while len(o)<n:
        c=d[p];p+=1
        for b in range(7,-1,-1):
            if len(o)>=n:break
            if c>>b&1:o.append(d[p]);p+=1
            else:
                a,e=d[p],d[p+1];p+=2;l=a>>4;s=len(o)-((a&15)<<8|e)-1
                if l:l+=2
                else:l=d[p]+18;p+=1
                for i in range(l):o.append(o[s+i])
    return bytes(o)
def sarc(o):
    hs=struct.unpack('<H',o[4:6])[0];do=struct.unpack('<I',o[12:16])[0];nn=struct.unpack('<H',o[hs+6:hs+8])[0];st=hs+12+nn*16+8;R={}
    for i in range(nn):
        h,a,s,e=struct.unpack('<4I',o[hs+12+i*16:hs+28+i*16]);q=st+(a&0xffffff)*4;R[o[q:o.index(b'\0',q)].decode()]=o[do+s:do+e]
    return R
def desw(data,w,h,bpp,bh):
    wb=w*bpp;gw=(wb+63)//64;out=np.zeros((h,wb),np.uint8);y=np.arange(h)[:,None];x=np.arange(wb)[None]
    a=(y//(8*bh))*gw*512*bh+(x//64)*512*bh+((y%(8*bh))//8)*512;X=x%64;Y=y%8
    a=a+(X//32)*256+(Y//2)*64+((X%32)//16)*32+(Y%2)*16+X%16;buf=np.frombuffer(data,np.uint8);ok=a<len(buf);out[ok]=buf[a[ok]];return out.tobytes()
def dds(fmt,w,h,raw):
    hd=b'DDS '+struct.pack('<7I',124,0x81007,h,w,len(raw),0,1)+b'\0'*44+struct.pack('<2I4s5I',32,4,b'DX10',0,0,0,0,0)+struct.pack('<5I',0x1000,0,0,0,0)+struct.pack('<5I',fmt,3,0,1,0);return Image.open(io.BytesIO(hd+raw)).copy()
FM={0x1a:(71,8),0x1b:(74,16),0x1c:(77,16),0x1d:(80,8),0x1e:(83,16),0x20:(98,16)}
def bntx(d):
    U=lambda f,o:struct.unpack_from('<'+f,d,o);R={};n=U('I',0x24)[0];l=U('q',0x28)[0]
    for i in range(n):
        p=U('q',l+i*8)[0];fmt=U('I',p+0x1c)[0];w,h=U('2I',p+0x24);arr=U('I',p+0x30)[0];bh=1<<(U('I',p+0x34)[0]&7);size=U('I',p+0x50)[0];sw=d[p+0x58:p+0x5c];nm=U('q',p+0x60)[0];name=d[nm+2:nm+2+U('H',nm)[0]].decode();off=U('q',U('q',p+0x70)[0])[0];f=fmt>>8;layer=size//max(arr,1)
        for k in range(max(arr,1)):
            D=d[off+k*layer:off+(k+1)*layer]
            if f in FM:dx,b=FM[f];a=np.array(dds(dx,w,h,desw(D,(w+3)//4,(h+3)//4,b,bh)))
            else:
                b={0x0b:4,2:1,9:2,0x0c:4,7:2,5:2}.get(f)
                if not b:print('fmt',hex(fmt),name);break
                a=np.frombuffer(desw(D,w,h,b,bh),np.uint8).reshape(h,w,b)
            a=a[...,None] if a.ndim==2 else a;z=np.zeros(a.shape[:2],np.uint8);o=z+255;ch=[z,o]+[a[...,j] if j<a.shape[2] else (o if j==3 else a[...,0]) for j in range(4)]
            R[name+('' if arr<2 else '_%d'%k)]=Image.fromarray(np.dstack([ch[s] if s<6 else z for s in sw]))
    return R
if __name__=='__main__':
    os.makedirs('D:/Temp/efx/lay/out',exist_ok=True)
    for f in glob.glob('D:/Temp/efx/lay/*.szs'):
        S=sarc(yaz(open(f,'rb').read()));S={**S,**{k2:v2 for k,v in S.items() if v[:4]==b'SARC' for k2,v2 in sarc(v).items()}};print(os.path.basename(f)[:26],[k for k in S if not k.endswith('.bflan')][:12])
        for k,v in S.items():
            if v[:4]==b'BNTX':
                T=bntx(v);print(len(T),[(n,t.size) for n,t in T.items()])
                for n,t in T.items():t.save('D:/Temp/efx/lay/out/%s.png'%n.replace('^','~'))

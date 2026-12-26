# Lector de U8, LZ77 (0x10/0x11), TEX0 (brres) y suelos RGB5A3 de Wii
import struct, numpy as np
def lz(d):
    if d[:4]==b'LZ77': d=d[4:]
    t=d[0]
    if t not in(0x10,0x11): return d
    n=int.from_bytes(d[1:4],'little');p=4
    if n==0: n=int.from_bytes(d[4:8],'little');p=8
    o=bytearray()
    try:
        while len(o)<n:
            f=d[p];p+=1
            for b in range(7,-1,-1):
                if len(o)>=n: break
                if not f>>b&1: o.append(d[p]);p+=1;continue
                a=d[p]
                if t==0x10: L=(a>>4)+3;D=((a&15)<<8|d[p+1])+1;p+=2
                elif a>>4==0: L=((a&15)<<4|d[p+1]>>4)+0x11;D=((d[p+1]&15)<<8|d[p+2])+1;p+=3
                elif a>>4==1: L=((a&15)<<12|d[p+1]<<4|d[p+2]>>4)+0x111;D=((d[p+2]&15)<<8|d[p+3])+1;p+=4
                else: L=(a>>4)+1;D=((a&15)<<8|d[p+1])+1;p+=2
                if D>=L: o+=o[len(o)-D:len(o)-D+L]
                else:
                    for _ in range(L): o.append(o[-D])
    except IndexError: pass
    return bytes(o)
def u8(d):
    if d[:4]!=b'\x55\xaa\x38\x2d': return {}
    r,=struct.unpack('>I',d[4:8]);n,=struct.unpack('>I',d[r+8:r+12]);st=r+n*12;o={};pila=[(n,'')]
    for i in range(1,n):
        a,of,sz=struct.unpack('>III',d[r+i*12:r+i*12+12])
        while i>=pila[-1][0]: pila.pop()
        q=st+(a&0xffffff);nm=pila[-1][1]+d[q:d.index(b'\0',q)].decode('latin1')
        if a>>24: pila.append((sz,nm+'/'))
        else: o[nm]=d[of:of+sz]
    return o
def _bloq(a,w,h,bw,bh):
    W=-(-w//bw)*bw;H=-(-h//bh)*bh
    a=a[:W*H].reshape(H//bh,W//bw,bh,bw,-1).swapaxes(1,2).reshape(H,W,-1);return a[:h,:w]
def _565(v): return np.stack([(v>>11&31)*255//31,(v>>5&63)*255//63,(v&31)*255//31,np.full_like(v,255)],-1)
def _5a3(v):
    a=np.stack([(v>>10&31)*255//31,(v>>5&31)*255//31,(v&31)*255//31,np.full_like(v,255)],-1)
    b=np.stack([(v>>8&15)*17,(v>>4&15)*17,(v&15)*17,(v>>12&7)*255//7],-1);return np.where((v>>15)[...,None]>0,a,b)
def tam(f,w,h):
    bw,bh,bpp={0:(8,8,4),1:(8,4,8),2:(8,4,8),3:(4,4,16),4:(4,4,16),5:(4,4,16),6:(4,4,32),8:(8,8,4),9:(8,4,8),14:(8,8,4)}[f]
    return -(-w//bw)*bw*(-(-h//bh)*bh)*bpp//8
def dec(d,f,w,h,pal=None):
    n=tam(f,w,h);d=d[:n].ljust(n,b'\0');b=np.frombuffer(d,np.uint8).astype(np.int32)
    if f==0: v=np.stack([b>>4,b&15],-1).reshape(-1)*17;r=np.stack([v]*4,-1);r=_bloq(r,w,h,8,8)
    elif f==1: r=_bloq(np.stack([b]*4,-1),w,h,8,4)
    elif f==2: i=(b&15)*17;r=_bloq(np.stack([i,i,i,(b>>4)*17],-1),w,h,8,4)
    elif f==3: b=b.reshape(-1,2);r=_bloq(np.stack([b[:,1]]*3+[b[:,0]],-1),w,h,4,4)
    elif f in(4,5): v=b[::2]<<8|b[1::2];r=_bloq((_565 if f==4 else _5a3)(v),w,h,4,4)
    elif f==6:
        c=b.reshape(-1,64);ar=c[:,:32].reshape(-1,16,2);gb=c[:,32:].reshape(-1,16,2)
        r=_bloq(np.stack([ar[...,1],gb[...,0],gb[...,1],ar[...,0]],-1).reshape(-1,4),w,h,4,4)
    elif f in(8,9):
        v=np.stack([b>>4,b&15],-1).reshape(-1) if f==8 else b
        r=pal[np.minimum(v,len(pal)-1)] if pal is not None else np.stack([v*(17 if f==8 else 1)]*3+[np.full_like(v,255)],-1)
        r=_bloq(r,w,h,8,8 if f==8 else 4)
    elif f==14:
        c=b.reshape(-1,8);a=c[:,0]<<8|c[:,1];e=c[:,2]<<8|c[:,3];A=_565(a);B=_565(e);m=(a>e)[:,None]
        C=np.where(m,(2*A+B)//3,(A+B)//2);D=np.where(m,(A+2*B)//3,np.array([0,0,0,0]))
        P=np.stack([A,B,C,D],1);ix=np.stack([c[:,4+y]>>(6-2*x)&3 for y in range(4) for x in range(4)],1)
        px=np.take_along_axis(P,ix[...,None],1).reshape(-1,4,16,4)  # 4 subbloques por bloque 8x8
        q=px.reshape(-1,2,2,4,4,4).transpose(0,1,3,2,4,5).reshape(-1,4);r=_bloq(q,w,h,8,8)
    return r.astype(np.uint8)
def tex0(d):
    # todas las TEX0 de un brres (con su paleta del mismo nombre si la hay)
    def nombre(o):
        q=o+struct.unpack('>I',d[o+0x14:o+0x18])[0];return d[q:d.index(b'\0',q)].decode('latin1')
    P={};i=d.find(b'PLT0')
    while i>=0:
        of,=struct.unpack('>I',d[i+16:i+20]);f,n=struct.unpack('>IH',d[i+0x18:i+0x1e]);v=np.frombuffer(d[i+of:i+of+2*n],'>u2').astype(np.int32)
        if n: P[nombre(i)]=_565(v) if f==1 else _5a3(v) if f==2 else np.stack([v&255]*3+[v>>8],-1)
        i=d.find(b'PLT0',i+4)
    o={};i=d.find(b'TEX0')
    while i>=0:
        of,=struct.unpack('>I',d[i+16:i+20]);w,h,f=struct.unpack('>HHI',d[i+0x1c:i+0x24]);n=nombre(i)
        try: o[n]=dec(d[i+of:],f,w,h,P.get(n))
        except Exception as e: print('  fallo',n,f,w,h,e)
        i=d.find(b'TEX0',i+4)
    return o

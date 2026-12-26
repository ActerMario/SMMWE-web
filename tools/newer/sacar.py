import sys,os,zipfile
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from concurrent.futures import ProcessPoolExecutor
def uno(a):
    import wii;from PIL import Image
    k,n,d,out=a;b=os.path.basename(n).split('.')[0];r=0
    try:
        A=wii.u8(wii.lz(d)) or {'x':wii.lz(d)}
        if k=='Tilesets':
            for m,v in A.items():
                if '_tex.bin' in m:
                    t=wii.lz(v);Image.fromarray(wii.dec(t,5,1024,256)).save(f'{out}/suelos/{b}.png');r+=1
        else:
            for m,v in A.items():
                for t,im in wii.tex0(wii.lz(v)).items():
                    c=''.join(x if x.isalnum() or x in '-_' else '_' for x in t);Image.fromarray(im).save(f'{out}/{k}/{b}__{c}.png');r+=1
    except Exception as e: return n+' ERROR '+repr(e)
    return (n+' nada: '+','.join(A)[:120]) if not r else None
if __name__=='__main__':
    out=sys.argv[2];z=zipfile.ZipFile(sys.argv[1]);L=[]
    for k in('suelos','BGs','SpriteTex'): os.makedirs(f'{out}/{k}',exist_ok=True)
    for i in z.namelist():
        p=i.split('/')
        if len(p)==3 and p[1] in('Tilesets','BGs','SpriteTex') and p[2]: L.append((p[1],i,z.read(i),out))
    with ProcessPoolExecutor(6) as e:
        for r in e.map(uno,L):
            if r: print(r)
    for k in('suelos','BGs','SpriteTex'): print(k,len(os.listdir(f'{out}/{k}')))

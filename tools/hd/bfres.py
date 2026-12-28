import sys,os,glob
sys.path.insert(0,'D:/Temp/hd')
from lay import *
def tex(f):
    d=open(f,'rb').read();d=yaz(d) if d[:4]==b'Yaz0' else d
    A=[d] if d[:4]!=b'SARC' else list(sarc(d).values());R={}
    for a in A:
        i=a.find(b'BNTX\0\0\0\0')
        while i>=0:R.update(bntx(a[i:]));i=a.find(b'BNTX\0\0\0\0',i+8)
    return R
if __name__=='__main__':
    for f in sys.argv[1:]:
        n=os.path.basename(f).split('.')[0];T=tex(f);os.makedirs('D:/Temp/efx/lay/'+n,exist_ok=True);print(n,len(T),[(k,v.size) for k,v in T.items()][:80])
        for k,v in T.items():v.save('D:/Temp/efx/lay/%s/%s.png'%(n,k.replace('^','~')))

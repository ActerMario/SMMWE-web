# Punto de bucle de las canciones de Newer: vienen con el bucle repetido y un apagado al final.
# bucle(f) -> (inicio, largo, parecido) en segundos. Vale para cortar [inicio, inicio+largo] y repetirlo sin salto
import subprocess,sys
import numpy as np
SR=8000
def lee(p,sr=SR):
    return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',p,'-map','0:a:0','-ac','1','-ar',str(sr),'-f','f32le','-'],capture_output=True,check=True).stdout,'f4').astype(float)
def bucle(p,minimo=20):
    x=lee(p);n=len(x);mej=(0,0,0)
    for fin in(12,16,22,30,45):                      # trozos de 6 s antes del apagado
        a=n-(fin+6)*SR
        if a<minimo*SR:break
        t=x[a:a+6*SR];N=1<<int(np.ceil(np.log2(n+len(t))));c=np.fft.irfft(np.fft.rfft(x,N)*np.conj(np.fft.rfft(t,N)),N)[:a-minimo*SR]
        e=np.concatenate([[0],np.cumsum(x*x)]);en=np.sqrt(np.maximum(e[len(t):len(t)+len(c)]-e[:len(c)],1e-9)*(t@t)+1e-9);r=c/en;i=int(r.argmax())
        if r[i]>mej[2]+.01:mej=(a-i,a,float(r[i]))
    L,_,q=mej
    if not L:return 0,n/SR,0
    s=0;k=SR
    bien=[]
    for j in range(0,n-L-k,k):
        u,v=x[j:j+k],x[j+L:j+L+k];bien.append((u@v)/np.sqrt((u@u)*(v@v)+1e-9))
    b=[i for i,v in enumerate(bien) if v>.9];s=b[0] if b else 0
    return float(s),L/SR,q
if __name__=='__main__':
    for f in sys.argv[1:]:print(f.split('/')[-1],'inicio %.1f largo %.3f parecido %.3f'%bucle(f))

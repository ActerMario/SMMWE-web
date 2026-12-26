# Sigue cada animación de NSMBU fotograma a fotograma y encadena los movimientos de Newer que hagan falta -> caminos.json
# (pares.json solo podía dar UN movimiento por sprite, y muchas son dos o tres seguidos: saltar y caer, girarse y arrancar...)
from emparejar import *
CAMBIO,GIRO,SALTO,ATRAS=60.,12.,25.,2.5
VETO=re.compile('shock|coin_comp|course_in|^dm|RSeat|door|puton|electric')
def camino(D):       # D[f,a,g,k] -> estados con menor coste total (Viterbi)
    N,na,ng,nk=D.shape;C=D[0].copy();V=[];idx=np.arange(na*ng*nk).reshape(na,ng,nk)
    orden=[0,1,2,3,4,5];ve={0:(1,5),1:(0,2),2:(1,3),3:(2,4),4:(3,5),5:(4,0)}      # ángulos vecinos (180 y -60 se tocan)
    for f in range(1,N):
        b=C.copy();q=idx.copy()
        def prueba(c,i):
            c=np.broadcast_to(c,b.shape);m=c<b;b[m]=c[m];q[m]=np.broadcast_to(i,b.shape)[m]
        for s in(1,2,3,-1,-2):prueba(np.roll(C,s,2)+(ATRAS*-s if s<0 else .3*(s-1)),np.roll(idx,s,2))
        for g in range(ng):
            for h in ve[g]:
                for s in(0,1):
                    c=np.roll(C[:,h],s,1)+GIRO;m=c<b[:,g];b[:,g][m]=c[m];q[:,g][m]=np.roll(idx[:,h],s,1)[m]
        r=C.reshape(na,-1);j=r.argmin(1);prueba((r[np.arange(na),j]+SALTO)[:,None,None],idx.reshape(na,-1)[np.arange(na),j][:,None,None])
        j=int(C.argmin());prueba(np.full(b.shape,C.flat[j]+CAMBIO),j)
        V.append(q);C=b+D[f]
    s=[int(C.argmin())];t=float(C.min())
    for q in V[::-1]:s.append(int(q.flat[s[-1]]))
    return s[::-1],t
def suaviza(v):
    if len(v)<4:return v
    e=np.r_[2*v[0]-v[2:0:-1],v,2*v[-1]-v[-2:-4:-1]];return np.convolve(e,[.1,.22,.36,.22,.1],'valid')
def tipo(a):
    k,L_=a;d=np.load(f'D:/Temp/newer_prep/banco_{k}.npz');an=[str(x) for x in d['a']];B=d['b'];ok=np.array([not VETO.search(x) for x in an]);B=B[ok].astype(np.float32);an=[x for x,o in zip(an,ok) if o]
    na,ng=B.shape[:2];car=np.array(['carry' in x for x in an]);agu=np.array(['swim' in x or 'paddle' in x for x in an]);Bf=B.reshape(-1,B.shape[-1]);b2=(Bf**2).sum(1);R={}
    H=json.load(open('tools/newer/a_mano.json'));P=json.load(open('tools/newer/pares.json'))
    for n in L_:
        F=np.array([reduce_(np.asarray(f))[0].ravel() for f in fr(n)],np.float32);N=len(F)
        D=((F**2).sum(1)[:,None]+b2[None]-2*F@Bf.T).reshape(N,na,ng,K)
        if 'hold' in n:D=D+(~car*40.)[None,:,None,None]
        if 'swim' in n:D=D+(~agu*8.)[None,:,None,None]
        else:D=D+(agu*8.)[None,:,None,None]
        s,_=camino(D);a_,g_,k_=np.unravel_index(s,(na,ng,K));nuevo=float(D[np.arange(N),a_,g_,k_].mean())
        # lo que hay ahora, medido igual
        x=H.get(n[16:]) or P[n]['mejores'][0][1:]+[0];an0,g0,u,v,vu=x
        t0=[(u+(v-u)*i/N)%1 if v>=u+1 else u+(v-u)*i/max(N-1,1) for i in range(N)]
        ahora=np.mean([((F[i]-reduce_(puntos(pose(TIPO[k],an0,(anim(an0).n-1)*t0[i]),textura(k=='fire'),g0+vu*i/N))[0].ravel())**2).sum() for i in range(N)])
        # tramos: mismo movimiento seguido; instante y ángulo suavizados
        out=[];i=0
        while i<N:
            j=i
            while j+1<N and a_[j+1]==a_[i] and min((k_[j+1]-k_[j])%K,(k_[j]-k_[j+1])%K)<=3:j+=1
            kk=k_[i:j+1].astype(float);dk=(np.diff(kk)+K/2)%K-K/2;kk=suaviza(np.r_[kk[0],kk[0]+np.cumsum(dk)])
            ga=np.array([GI[z_] for z_ in g_[i:j+1]],float);dg=(np.diff(ga)+180)%360-180;ga=suaviza(np.r_[ga[0],ga[0]+np.cumsum(dg)])
            c0=B[a_[i],g_[i]];ciclo=((c0[0]-c0[-1])**2).sum()<1.6*max(((c0[1:]-c0[:-1])**2).sum(1).max(),4)      # ¿acaba como empieza?
            if not ciclo:      # el que no es un bucle no puede empezar por el final ni acabar por el principio
                m_=round((np.median(kk)-(K-1)/2)/K)*K;kk=np.clip(kk-m_,0,K-1)
            da_vuelta=kk.max()>K-1 or kk.min()<0
            for x_,y_ in zip(kk,ga):out.append([an[a_[i]],round(float(y_),1),round(float((x_/K)%1 if da_vuelta else x_/(K-1)),4),i])
            i=j+1
        R[n]=dict(ahora=round(float(ahora),1),nuevo=round(nuevo,1),vu=vu,cuadros=out)
    return R
if __name__=='__main__':
    S={}
    for p in json.load(open('tools/newer/pares.json')):S.setdefault(p.split('_')[3],[]).append(p)
    T_=[(k,l[i::2]) for k,l in S.items() for i in range(2)];R={}
    with Pool(10) as po:
        for r in po.imap_unordered(tipo,T_,chunksize=1):R.update(r)
    # se queda con el camino solo donde mejora; los giros completos y lo repasado a mano no se tocan
    o={}
    for n,r in R.items():
        if r['vu'] or re.search('stun|dead2|triple_jump2|slide_start|climb_start|climb_pole|_flip$|small_(caught|slide|groundpound_stop)$|remolino|transform|(big|fire|small|helice)_idle$|penguin_(idle|skid|ground_idle|hurt|swim_hold)$',n):continue
        if r['nuevo']<r['ahora']*(.8 if 'hold' in n else .92):o[n[16:]]=r['cuadros']
    json.dump(o,open('tools/newer/caminos.json','w'));print(len(o),'con camino')
    json.dump(R,open('D:/Temp/newer_prep/caminos_todo.json','w'))
    for n in sorted(R):
        r=R[n];print(n[16:],len(r['cuadros']),r['ahora'],'->',r['nuevo'],'GIRO' if r['vu'] else '',sorted({q[3]:q[0] for q in r['cuadros']}.items()))

# Flechitas naranjas de selección (esquinas) con la diagonal fina de la 5.0.0: escalones de medio píxel de juego
exec(open('menus.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
import glob
o=Image.new('RGB',(1700,360),(200,200,200))
for r,s in enumerate(('spr_nm_buttons_hover',)):
    L=[]
    for i,a in enumerate(fr(s)):
        A=np.zeros((a.height*2,a.width*2,4),'uint8');S=np.asarray(a);b=a.getbbox();u,n=np.unique(S[S[...,3]>200],axis=0,return_counts=True);c=u[n.argmax()]
        n=(b[2]-b[0])*2;x0,y0=b[0]*2,b[1]*2;ins=[3,1,1]
        for y in range(n):
            for x in range(n):
                if x+y<=n-1+1 and x>=(ins[y] if y<3 else 0) and not(x==n-1 and y>1) and not(y==n-1 and x>1):
                    if x+y<=n:A[y0+y,x0+x]=(255,255,255,255)   # blanca: el color (rojo a naranja) lo pone esquina_hover
        if i==0:print(s,a.size,b,c.tolist())
        h=Image.fromarray(A);L.append(h)
        if i<10:t=h.resize((160,160*h.height//h.width),0);o.paste(t,(i*170,r*175),t)
    guarda(s,L)
o.save('v7/esq.png')

# Ruedas del editor como en la 5.0.0: contorno fino del color de la rueda, sombra suave alrededor y en el círculo del
# centro, porción elegida con surco en los lados, y flechas de los lados más alargadas
exec(open('tarjeta5.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
yy,xx=np.mgrid[:276,:272];R=np.hypot(xx+.5-136,yy+.5-136);AN=np.arctan2(yy+.5-136,xx+.5-136)
RC=54;RG=134                          # radio del centro y de la rueda, en medios píxeles
def mez(a,b,t):return tuple(int(round(a[i]*(1-t)+b[i]*t)) for i in range(3))
def vivo(A):                          # color más saturado que manda
    P=A[A[...,3]==255][:,:3].astype(int);s=P[(P.max(1)-P.min(1))>95];return Counter(map(tuple,s)).most_common(1)[0][0] if len(s) else None
def claro(A):
    P=A[(A[...,3]==255)&(R>RC+8)&(R<RG-6)];return next(c for c,_ in Counter(map(tuple,P[:,:3].tolist())).most_common(4) if min(c)<250)
def blanco(A):return (A[...,3]==255)&(A[...,:3].min(-1)>250)
def osc(A,m,t):A[m,:3]=(A[m,:3]*(1-t)).astype('uint8')
def disco(A,viv,centro):
    cl=claro(A);w=blanco(A);O=np.zeros_like(A);base=R<=RG;O[base]=(*cl,255)
    d=(A[...,3]==255)&~w&base&(R>RC+1)&(R<RG-3)&(np.abs(A[...,:3].astype(int)-cl).max(-1)>14);O[d]=(*mez(cl,viv,.62),255)
    O[(R<=RG)&(R>RG-1.1)]=(*mez(viv,(0,0,0),.12),255)
    for r,a in((1,95),(2,45)):O[(R>RG+r-1)&(R<=RG+r)]=(0,0,0,a)
    b=(R>RG+1)&(yy>136)&(np.hypot(xx+.5-136,yy+.5-139)<=RG)&(O[...,3]<70);O[b]=(0,0,0,70)
    k=w&(R>RC)&(R<RG);O[k]=(255,255,255,255)
    if centro:pon_centro(O,A,viv)
    return O
SO=((1,.36),(2,.27),(3,.18),(4,.11),(5,.05))
def pon_centro(O,A,viv):
    for r,t in SO:osc(O,(R>RC+r-1)&(R<=RC+r),t)
    O[R<=RC]=(*viv,255);O[blanco(A)&(R<RC-6)]=(255,255,255,255)
def centro(A):
    v=vivo(A);O=np.zeros_like(A)
    for r,t in SO:O[(R>RC+r-1)&(R<=RC+r)]=(0,0,0,int(t*255))
    O[R<=RC]=(*v,255);O[blanco(A)&(R<RC-6)]=(255,255,255,255);return O
def porcion(A):
    v=vivo(A);m=(A[...,3]==255)&(R>RC)&(R<RG-6);c=np.arctan2(np.sin(AN[m]).mean(),np.cos(AN[m]).mean());D=np.angle(np.exp(1j*(AN-c)))
    f=(A[...,3]==255)&(R>98)&(R<126);a0,a1=D[f].min()-.012,D[f].max()+.012;O=np.zeros_like(A);z=(D>=a0)&(D<=a1)&(R>RC)&(R<=RG);fl=mez(v,(255,255,255),.14);O[z]=(*fl,255)
    d=np.minimum(np.abs(np.sin(D-a0))*R,np.abs(np.sin(a1-D))*R)
    osc(O,z&(d>2.4)&(d<=3.5),.24);osc(O,z&(d>3.5)&(d<=4.6),.13);osc(O,z&(d>4.6)&(d<=5.7),.06)
    O[z&(R>RG-1.1)]=(*mez(v,(0,0,0),.12),255)
    for r,t in SO:osc(O,z&(R>RC+r-1)&(R<=RC+r),t)
    O[blanco(A)&(R>RC)&(R<RG)]=(255,255,255,255);return O
if __name__=='__main__':
    V={}
    for n in('spr_panel_circle','spr_panel_circle_7','spr_rueda_sonidos'):
        L=[np.array(i.convert('RGBA')) for i in base(n)];V[n]=[vivo(A) for A in L];guarda(n,[Image.fromarray(disco(A,v,True)) for A,v in zip(L,V[n])])
    for n,p in(('spr_panel_circle_sin','spr_panel_circle'),('spr_panel_circle_7_sin','spr_panel_circle_7'),('spr_rueda_sonidos_sin','spr_rueda_sonidos')):
        L=[np.array(i.convert('RGBA')) for i in base(n)];guarda(n,[Image.fromarray(disco(A,v,False)) for A,v in zip(L,V[p])])
    for n in('spr_panel_circle_centro','spr_rueda_sonidos_centro'):guarda(n,[Image.fromarray(centro(np.array(i.convert('RGBA')))) for i in base(n)])
    for n in('spr_panel_circle_artilugios','spr_panel_circle_artilugios2','spr_panel_circle_enemigos','spr_panel_circle_enemigos2','spr_panel_circle_objetos','spr_panel_circle_superfiies','spr_rueda_sonidos_porcion'):
        guarda(n,[Image.fromarray(porcion(np.array(i.convert('RGBA')))) for i in base(n)])
    f=np.zeros((58,58,4),'uint8')
    for y in range(-15,16):
        a=int(round(19*max(0,abs(y)-.6)/14.4));b=25-{15:2,14:1}.get(abs(y),0);f[29+y,29-16+a:29-16+b]=(89,15,16,255)
    guarda('spr_next_before',[Image.fromarray(f),Image.fromarray(f[:,::-1])])
    # escenario: los colores de siempre (los del vídeo salen más chillones de la cuenta)
    c=np.array(Image.open('tit/esc.png'));q=[t for t,_ in Counter(map(tuple,np.array(Image.open('v7/bgs_0.png').convert('RGBA'))[...,:3].reshape(-1,3).tolist())).most_common(2)];q.sort(key=lambda t:t[2])
    g=(c[...,1]>c[...,2]);c[g,:3]=q[0];c[~g&(c[...,3]>0),:3]=q[1];Image.fromarray(c).save('ui/spr_card_bgs/0.png')
    o=Image.new('RGB',(1420,860),(150,170,180))
    def p(n,i,x,y,z=1):
        a=Image.open(f'ui/{n}/{i}.png').convert('RGBA');a=a.resize((a.width*z,a.height*z),0);o.paste(a,(x,y),a)
    p('spr_panel_circle_7',2,5,5,2);t=Image.open('ui/spr_panel_circle_7/2.png').convert('RGBA');t.alpha_composite(Image.open('ui/spr_panel_circle_enemigos2/3.png').convert('RGBA'));t=t.resize((544,552),0);o.paste(t,(5,5),t)
    p('spr_panel_circle',0,570,5);p('spr_panel_circle_superfiies',1,570,5);p('spr_panel_circle',1,850,5);p('spr_panel_circle_objetos',2,850,5);p('spr_panel_circle',3,1130,5);p('spr_panel_circle_artilugios',6,1130,5)
    p('spr_rueda_sonidos',0,570,285);p('spr_rueda_sonidos_porcion',0,570,285);p('spr_rueda_sonidos',4,850,285);p('spr_panel_circle_sin',0,1130,285)
    p('spr_next_before',0,570,580,4);p('spr_next_before',1,810,580,4);p('spr_card_bgs',0,1060,580,6);p('spr_panel_circle_centro',2,5,570)
    o.save('tit/r5.png')

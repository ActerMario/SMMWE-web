# Tercera pasada: ninguna animación con movimiento puede quedarse casi quieta.
#  - pingüino: su movimiento de Newer (P_*), a mano; solo se busca en qué instante empieza
#  - hélice y fuego: si salió quieta y la de Mario grande no, la de Mario grande
from emparejar import *
F='tools/newer/a_mano.json';o=json.load(open(F));R=json.load(open('tools/newer/pares.json'))
def act(n):return o.get(n) or R['spr_NSMBU_mario_'+n]['mejores'][0][1:]+[0]
quieta=lambda a:abs(a[3]-a[2])<.3 and not a[4]
# nombre: (animaciones, ángulos, 'b' bucle entero / 'u' una vez)
P={'walk':(['P_run'],[65],'b'),'run':(['P_b_dash'],[65],'b'),'runmax':(['P_b_dash2'],[65],'b'),'idle':(['P_wait'],[45,65],'b'),
 'jump1':(['P_jump'],[65],'b'),'ground_idle':(['jumped'],[65],'u'),'swim_kick':(['P_swim','P_paddle_1','P_paddle_2','swim_throw'],[65],'u'),
 'swim_shoot':(['swim_fire_at','swim_fire_at2'],[65],'u'),'slide_jump':(['P_slip_jump','P_slip_jump2'],[65],'u'),'walkhold':(['P_carry_walk'],[90,65],'b'),
 'swim_hold':(['swim_carry'],[65],'b'),'walkhome':(['P_door_walk'],[35],'u'),'walkpipes':(['P_low_walk'],[65],'u'),'skid_left':(['P_turned'],[240],'u'),
 'triple_jump0':(['2jump2'],[65],'b'),'triple_jump1':(['2jmp_c_1'],[65],'b'),'triple_jump3':(['2jmp_b_1'],[65],'b'),'hurt':(['dowB','dowF','hiped','P_hiped'],[65],'u')}
def busca(a):
    n,(an,gi,modo)=a;f=fr('spr_NSMBU_mario_penguin_'+n);Fz=np.array([reduce_(np.asarray(q))[0].ravel() for q in f]);N=len(f);i=np.arange(N);b=(9e9,)
    for x in an:
        q=anim(x).n-1
        for g in gi:
            B=np.array([reduce_(puntos(pose('PM',x,q*k/(K-1)),T,g))[0].ravel() for k in range(K)]);D=((Fz[:,None]-B[None])**2).sum(-1)
            for u in range(K):
                for v in ([u+K] if modo=='b' else range(K)):
                    if modo=='u' and abs(v-u)<5:continue
                    k=np.round(u+(v-u)*i/(N if modo=='b' else max(N-1,1))).astype(int)%K;c=float(D[i,k].mean())
                    if c<b[0]:b=(c,x,g,u/K if modo=='b' else u/(K-1),v/K if modo=='b' else v/(K-1),0)
    return 'penguin_'+n,b
if __name__=='__main__':
    with Pool(12) as po:
        for n,b in po.imap_unordered(busca,P.items()):print(n,act(n),'->',[round(b[0],1)]+list(b[1:]));o[n]=list(b[1:])
    o['penguin_skid']=['P_turn',-60,1.,.2,0]
    for g in('helice','fire'):
        for n in list(R):
            n=n[16:]
            if not n.startswith(g+'_'):continue
            b='big_'+n[len(g)+1:]
            if 'spr_NSMBU_mario_'+b in R and quieta(act(n)) and not quieta(act(b)):print('como grande',n,act(n),act(b));o[n]=act(b)
    json.dump(o,open(F,'w'),indent=0)
    for n in R:      # lo que sigue quieto aunque el original se mueva
        n=n[16:]
        if quieta(act(n)) and R['spr_NSMBU_mario_'+n]['n']>5:
            f=[reduce_(np.asarray(q))[0] for q in fr('spr_NSMBU_mario_'+n)];m=np.mean([((a-b)**2).sum() for a,b in zip(f,f[len(f)//2:])])
            if m>25:print('quieta',n,round(m),act(n))

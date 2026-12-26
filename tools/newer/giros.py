# Segunda búsqueda para los sprites que giran sobre sí mismos o llevan algo -> a_mano.json
# formato: nombre -> [animación, ángulo, inicio, fin, grados que gira en total]
from emparejar import *
RE=re.compile(r'_(airspin1?|spinjump|drill_spin|down_spin|down_spin_hold|hold\w*|spincrouch|acrouch|walkhold|crouch|slide_airspin|fly|fall|skid|skid_left|drill_spin_end)$')
YA=list(range(0,360,15));TT=[0,.17,.33,.5,.67,.83,1]
def candidatos(n):
    P='P_' if '_penguin_' in n else ''
    c=lambda *x:[a for a in x if a in A]
    if 'skid' in n:return c('turn','turned','Rturn','Rturned')
    if 'walkhold' in n:return c(P+'carry_walk',P+'carryP_walk','carry_walk')
    if 'hold' in n and 'spin' not in n:return c(P+'carry_wait',P+'carry_waitR',P+'carry_waitL',P+'carry_walk',P+'carry_throw',P+'carryP_wait','swim_carry')
    if 'hold' in n:return c(P+'carry_wait',P+'carry_walk',P+'carry_waitR')
    if n.endswith('_crouch'):return c(P+'stoop_start')
    if 'crouch' in n:return c(P+'stoop',P+'stoop_start',P+'hip_to_stoop','spin_low_st','spin_low_ed')
    if re.search('fly|down|fall|spin_end',n):return c('PL_spin_jump','spin_jump','spin_jump2','spin_jump3','spin_st','jumped','swim_wait','swim','wait')
    if 'slide' in n:return c('P_slip','P_slip_jump','shoot','shoot_slip')
    return c('spin_jump','spin_jump2','spin_jump3','spin_st','spin_end','spin_jump_end','PL_spin_jump','jump','jumped','Rjump','Rjumped','wait')
def giro(a):
    n,k=a;t=TIPO[k];F=np.array([reduce_(np.asarray(f))[0].ravel() for f in fr(n)]);N=len(F);i=np.arange(N);best=(9e9,)
    for an in candidatos(n):
        q=anim(an).n-1;B=[]
        for x in TT:
            ms=pose(t,an,q*x);B.append([reduce_(puntos(ms,textura(k=='fire'),g,14))[0].ravel() for g in YA])
        B=np.array(B);D=((F[:,None,None]-B[None])**2).sum(-1)
        for g0 in range(24):
            for v in(0,12,-12,24,-24,48,-48):      # media vuelta, una o dos vueltas
                y=(g0+np.round(v*i/(N if abs(v)>=24 else max(N-1,1)))).astype(int)%24
                for u in range(len(TT)):
                    for w in range(len(TT)) if 'acrouch' in n else range(u,len(TT)):
                        c=D[i,np.round(u+(w-u)*i/max(N-1,1)).astype(int),y].mean()+(1.5 if v else 0)
                        if c<best[0]:best=(float(c),an,YA[g0],TT[u],TT[w],v*15)
    return n[16:],best
if __name__=='__main__':
    R=json.load(open('tools/newer/pares.json'));S=[(n,n.split('_')[3]) for n in R if RE.search(n) and (len(sys.argv)<2 or re.search(sys.argv[1],n))];F_='tools/newer/a_mano.json';o=json.load(open(F_)) if os.path.exists(F_) else {}
    for n,_ in S:o.pop(n[16:],None)
    with Pool(14) as po:
        for n,b in po.imap_unordered(giro,S):
            v=R['spr_NSMBU_mario_'+n]['mejores'][0];ok=b[0]<v[0] or re.search('hold|_crouch$|acrouch',n);print(n,v[:3],[round(b[0],1)]+list(b[1:]),'' if ok else 'NO')
            if ok:o[n]=list(b[1:])
    for n in('hold_airspin','hold_spinjump','walkhold','hold','spinjump'):o['small_'+n]=o['big_'+n]      # al pequeño, lo del grande
    o['small_hold_jump_right']=o['big_hold_jump']
    m=lambda x:R['spr_NSMBU_mario_'+x]['mejores'][0][1:]+[0]
    o['helice_dead2']=m('big_dead2');o['penguin_dead1']=m('big_dead1');o['small_walkpipes']=m('big_walkpipes');o['small_skid_right']=m('big_skid_right')
    json.dump(o,open('tools/newer/a_mano.json','w'),indent=0)

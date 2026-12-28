# Los que no casan píxel a píxel: mismo enemigo con otro fotograma parecido; se ajusta por la caja del dibujo
import re
exec(open('deriva.py',encoding='utf8').read().split("if __name__")[0].replace("('spr','vn')","('spr','vn','nw')").replace("if 'NSMBU' in d","if 'NSMBU' in d or f=='nw'"))
N='koopa_res koopa_b_res koopa_red_b_res goomba_b_res goombrat_b_res bobomb_res bobomb_ready_res boo_res fireflower_res egg_res ninji_res star_res spike_res lakitu_res charginchuck_res buzzybeetle_res bumper_res pballon_res donut_res shell_drybones_res shell_empty_res grinder_res chainchomp_b_res hacha_res lava_lift_res skewer_res claw_res big_pplant_res billbanzai_red_res icicle_res icicle2_res floruga_res floruga_angry_res cap_res shoe_res bonybeetle_b_res broozer_res soplete_res spike_ball_b_res arrow_res'.split()
N=['spr_'+n for n in N]+['snw_spr_goomba_res','snw_spr_star_res']
SL={s:lee(s)[1] for s in HD};R=[];o=Image.new('RGBA',(1900,1100),(110,150,110,255));x=y=h=0
for s in N:
    L=lee(s)[1]
    if not L:print('no',s);continue
    raiz=s.replace('snw_','').replace('spr_','').replace('_res','').split('_')[0];pre='snw' if s.startswith('snw') else 'spr'
    k=len(L)-1 if len(L) in(1,2,4) else 3
    if len(L)>4:k=3
    a=L[k];b=bb(a)
    if b is None:continue
    c=a[b[1]:b[3],b[0]:b[2]];B=(9e9,)
    for s2,K in SL.items():
        if raiz not in s2 or not s2.startswith(pre):continue
        for j,q0 in enumerate(K):
            b2=bb(q0)
            if b2 is None:continue
            q=q0[b2[1]:b2[3],b2[0]:b2[2]]
            if abs(q.shape[0]-c.shape[0])>2 or abs(q.shape[1]-c.shape[1])>2:continue
            for t in(0,2):
                z=T[t](q);H,W=min(z.shape[0],c.shape[0]),min(z.shape[1],c.shape[1]);p=c[-H:,:W].astype(float);z=z[-H:,:W].astype(float)
                e=np.abs(p*(p[...,3:]/255)-z*(z[...,3:]/255)).mean()
                if e<B[0]:B=(e,s2,j,t,b2)
    if B[0]>99:print('nada',s,c.shape[:2]);continue
    e,s2,j,t,b2=B;h2=hdfull(s2,j,SL[s2][j].shape[1],SL[s2][j].shape[0])
    if h2 is None:print('sin2',s,s2);continue
    m=4;c2=T[t](h2[b2[1]*2+40-m:b2[3]*2+40+m,b2[0]*2+40-m:b2[2]*2+40+m]);O=Image.new('RGBA',(a.shape[1]*2,a.shape[0]*2));w2,H2=b2[2]-b2[0],b2[3]-b2[1]
    O.paste(Image.fromarray(c2.copy()),(b[0]*2-m+(b[2]-b[0]-w2),b[3]*2-H2*2-m));R.append((s,k,s2,j,round(float(e),1)))
    os.makedirs('v7/r2/'+s,exist_ok=True);O.save('v7/r2/%s/%d.png'%(s,k))
    for q in(Image.fromarray(a).resize(O.size,0),O):
        if x+q.width>1900:x=0;y+=h+6;h=0
        o.paste(q,(x,y),q);x+=q.width+2;h=max(h,q.height)
    x+=16
print(R);o.crop((0,0,1900,y+h+4)).save('v7/r2.png')

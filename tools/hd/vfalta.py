import sys,os
exec(open('hojainv.py',encoding='utf8').read().split("L=[a for a")[0])
V='D:/Neizan/SMMWE2/recursos_vene/sprites/';vl={s.lower():s for s in os.listdir(V)}
def ve(s):
    d=V+vl[s.lower()];return [Image.open(d+'/'+p).convert('RGBA') for p in sorted(os.listdir(d)) if p.endswith('.png')]
if __name__=='__main__':
    o=Image.new('RGB',(1900,1500),(110,150,110));d=ImageDraw.Draw(o);y=0
    for n in('cannon','cannon_red','explotion','fireball','mp1_snow','points','smoke_snowball','star','egg_bits','egg_red','spike_ball_part'):
        s='spr_NSMBU_'+n
        for k,F in((3,fr(s) if os.path.isdir(R2+s) else []),(2,ve(s))):
            x=0;h=0
            for q in F[:20]:
                q=q.resize((q.width*k,q.height*k),0)
                if q.height>150:q=q.resize((q.width*150//q.height,150))
                if x+q.width<1900:o.paste(q,(x,y+9),q)
                x+=q.width+4;h=max(h,q.height)
            d.text((0,y-1),n+(' nuestro' if k==3 else ' vene')+str(len(F))+str(F[0].size if F else ''),fill=(255,255,0));y+=h+10
    print(y);o.save('v7/vf.png')

# Intro y menú principal: letras oficiales de SMM2 (Play_Title_00), fondo, gorro, redes, botones y Mario. Después de mundo.py
exec(open('mundo.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
def letra(a,n):   # la letra oficial en el sitio exacto de la nuestra, a 4 por píxel y borde a píxel fino
    g=Image.open('efx2/o/Play_Title_Logo_%s_s.png'%n).convert('RGBA').getchannel('A');g=g.crop(g.point(lambda v:255 if v>100 else 0).getbbox());A=np.asarray(a);m=A[...,3]>127;ys,xs=np.nonzero(m);c=A[m][0]
    w,h=(xs.max()+1-xs.min())*4,(ys.max()+1-ys.min())*4;g=g.resize((w,h),Image.BOX).point(lambda v:255 if v>127 else 0);o=Image.new('RGBA',(a.width*4,a.height*4));o.paste(Image.new('RGBA',g.size,tuple(int(v) for v in c[:3])+(255,)),(int(xs.min())*4,int(ys.min())*4),g);return o
if __name__=='__main__':
    he=[]
    for s in('spr_letters','spr_letters_white'):guarda(s,[letra(a,n) for a,n in zip(fr(s),'MARIOKE')]);he.append(s)
    guarda('spr_letters_super',[letra(a,'Super') for a in fr('spr_letters_super')]);he.append('spr_letters_super')
    for s in('spr_gorro_navidad','spr_mario_intro2','spr_mario_intro_navidad','bg_lg','spr_goomba_intro','spr_thwomp_intro','spr_doorlock_anim','spr_doorlock_anim_key','spr_doorlock_unlock','spr_doorlock_unlock_close','spr_key','spr_settings_button_about','spr_btn_online'):
        if s in os.listdir(R2):guarda(s,[e4(a) for a in fr(s)]);he.append(s)
    for s in('spr_social','spr_social_hover'):
        L=[]
        for i,a in enumerate(fr(s)):
            A=np.asarray(a).copy();bc=A[1,7] if i!=5 else A[0,8];bl=(A[...,:3].min(2)>225)&(A[...,3]>200);q=e4(a)
            if i!=5:   # el círculo del fondo, perfecto
                X=np.array(q);u,n=np.unique(A[(A[...,3]>0)&~bl],axis=0,return_counts=True)
                if len(u):
                    f=u[n.argmax()];Y,Z=np.mgrid[:64,:64]+.5;D=np.hypot(Y-32,Z-32);w=(X[...,:3].min(2)>225)&(X[...,3]>200);X[~w]=0;X[(D<32)&~w]=f;q=Image.fromarray(X)
            L.append(q)
        guarda(s,L);he.append(s)
    for s in('spr_btn_invite','spr_settings_minibutton'):guarda(s,[panel(a) for a in fr(s)]);he.append(s)
    # WORLD ENGINE: el marco fino y las letras del juego a píxel fino
    L=[]
    for a in fr('spr_we'):L.append(e4(a))
    guarda('spr_we',L);he.append('spr_we')
    o=Image.new('RGB',(1900,1500),(110,110,110));x=y=h=0
    for s in he:
        for f in sorted(os.listdir('ui/'+s),key=lambda f:int(f[:-4]))[:8]:
            q=Image.open('ui/%s/%s'%(s,f)).convert('RGBA')
            if q.width>700:q=q.resize((q.width//2,q.height//2),0)
            if x+q.width>1900:x=0;y+=h+4;h=0
            o.paste(q,(x,y),q);x+=q.width+6;h=max(h,q.height)
    o.save('v7/ti.png')

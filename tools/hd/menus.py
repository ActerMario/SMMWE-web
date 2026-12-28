# El resto de los menús en HD: dibujos planos a píxel fino (x4), paneles redondeados y letras con la fuente buena. Después de pantalla.py
import sys,os,shutil
exec(open('fondos.py',encoding='utf8').read().split("if __name__=='__main__'")[0])
exec(open('hojainv.py',encoding='utf8').read().split("L=[a for a")[0].split('\n',2)[2])
from PIL import ImageFont
FT='C:/Program Files/Android/Android Studio/plugins/design-tools/resources/layoutlib/data/fonts/NotoSansCJK-Regular.ttc'
def guarda(s,L):
    shutil.rmtree('ui/'+s,ignore_errors=True);os.makedirs('ui/'+s)
    for i,a in enumerate(L):a.save('ui/%s/%d.png'%(s,i))
def e4(a):return epx(epx(a.convert('RGBA'))).convert('RGBA')
def texto(im,t,cx,cy,al,col,ancho=None,peso=500):   # al: alto de la mayúscula en píxeles del juego; im va a x4
    S=4;F=ImageFont.truetype(FT,round(al*4*S*1.36),index=2);F.set_variation_by_axes([peso]);b=F.getbbox(t,anchor='ls');cap=F.getbbox('H',anchor='ls');w=b[2]-b[0];q=Image.new('L',(w+S*4,(cap[3]-cap[1])*2));ImageDraw.Draw(q).text((S*2-b[0],int(q.height*.75)),t,font=F,fill=255,anchor='ls')
    z=min(1,ancho*4*S/w) if ancho else 1;q=q.resize((max(1,round(q.width*z/S)),q.height//S),Image.LANCZOS);c=Image.new('RGBA',q.size,tuple(col)+(255,));c.putalpha(q)
    px,py=round(cx*4-q.width/2),round(cy*4-(cap[3]-cap[1])/S);c=c.crop((max(0,-px),max(0,-py),c.width,c.height));im.alpha_composite(c,(max(0,px),max(0,py)))
def redondo(E,f=.62):   # botón redondo: fuera del dibujo del centro, cada distancia lleva un solo color
    A=np.array(E);ys,xs=np.nonzero(A[...,3]>100);x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1;R=(y1-y0)/2;cx,cy=(x0+x1)/2,(y0+y1)/2;Y,X=np.mgrid[:A.shape[0],:A.shape[1]]+.5;D=np.hypot(X-cx,Y-cy);k=D.astype(int);O=A.copy()
    for d in range(int(R*f),int(R*1.45)):
        m=k==d
        if not m.any():continue
        if d>=int(R):O[m]=0;continue
        u,n=np.unique(A[m],axis=0,return_counts=True);v=u[n.argmax()]
        if v[3]<100:v=O[k==d-1][0]
        O[m]=v
    return Image.fromarray(O)
def quita(a,m,c):   # borra lo marcado y devuelve su caja
    A=np.array(a);ys,xs=np.nonzero(m);A[m]=c;return Image.fromarray(A),(xs.min(),ys.min(),xs.max()+1,ys.max()+1)
PLANO='''spr_1up_no spr_DSM_cloud spr_DSM_exit spr_DSM_level spr_DSM_level_active spr_DSM_line2 spr_DSM_play spr_DSM_record spr_DSM_skiped spr_DSM_line1 spr_DSM_castle_peach spr_DSM_gametheme
spr_calendar spr_change_direction spr_condiciones_button_down spr_condiciones_button_up spr_controls_arrows spr_icono_infinito spr_marker_event1 spr_move_puentes
spr_nm_card_image spr_nm_mode_icon spr_nm_noentiendo spr_pausaicons spr_riel_aro spr_st_slider spr_superado_bg2 spr_sid_button_arrow spr_sid_search spr_zona_azul spr_zona_rojo spr_zona_verde
spr_move_ground3_move spr_move_semisolid spr_pad_3ds spr_pipes_move_drag spr_water_move spr_water_move_limit bg_leaderboards spr_bt_rename spr_cont_lives spr_firebar_move spr_button_speed_water spr_button_speed_water_selected spr_cond_icons_coins spr_bowser
spr_bg_panel spr_camino_flecha spr_arrow_block spr_cardtop_sounds spr_carita_no'''.split()
PANEL='''spr_aj_import_delete_textures_0 spr_aj_import_delete_textures_1 spr_aj_import_delete_textures_2 spr_window spr_window7 spr_window_water spr_windows_2 spr_windows_3 spr_windows_4 spr_windows_5 spr_riel_ventana spr_sid_inputs2 spr_lg spr_lg2 spr_lg3 spr_rename spr_create_account'''.split()
if __name__=='__main__':
    V=os.listdir(R2);he=[]
    for s in PLANO:
        if s in V:guarda(s,[e4(a) for a in fr(s)]);he.append(s)
    for s in PANEL:guarda(s,[panel(a) for a in fr(s)]);he.append(s)
    for s in('spr_keyleft_sm4j','spr_keyright_sm4j','spr_keydown_sm4j','spr_keyup_sm4j','spr_nkey_pause'):guarda(s,[redondo(e4(a),.62 if 'sm4j' in s else .6) for a in fr(s)]);he.append(s)
    C=fr('spr_nm_card_image');L=[]   # el cuadrado: el mismo paisaje, recortado del dibujo grande
    for a,c in zip(fr('spr_nm_tema_cuadrado'),C):
        A=np.asarray(a)[...,:3].astype(int);B=np.asarray(c)[...,:3].astype(int);x=min(range(c.width-a.width+1),key=lambda x:np.abs(A-B[:a.height,x:x+a.width]).mean());L.append(e4(c).crop((x*4,0,(x+a.width)*4,a.height*4)))
    guarda('spr_nm_tema_cuadrado',L);he.append('spr_nm_tema_cuadrado')
    a=fr('spr_marker_event1')[0];A=np.asarray(a).astype(int);m=A[...,:3].min(2)>200;m&=A[...,3]>200;m[:3]=0;m[-3:]=0;m[:,:4]=0;m[:,-4:]=0;b,c=quita(a,m,(240,0,0,255));A2=np.array(b);A2[m]=np.median(A[(A[...,0]>180)&(A[...,1]<80)],0).astype(int);q=e4(Image.fromarray(A2));texto(q,'!',(c[0]+c[2])/2,(c[1]+c[3])/2,7,(255,255,255),None,900);guarda('spr_marker_event1',[q])
    osc=lambda a:(np.asarray(a)[...,:3].astype(int).max(2)<125)&(np.asarray(a)[...,3]>200)
    for s,T in(('spr_controls_b','Arriba Abajo Izquierda Derecha Salto Correr Spin'.split()),('spr_controls_b2','Arriba Abajo Izquierda Derecha Jump Run Spin Restart'.split())):
        L=[]
        for a,t in zip(fr(s),T):
            m=osc(a);m[:,:4]=0;b,c=quita(a,m,(255,194,1,255));q=panel(b);q=Image.fromarray(np.repeat(np.repeat(np.asarray(q.convert('RGBA')),2,0),2,1));A=np.asarray(a.convert('RGBA'));l=np.nonzero(A[A.shape[0]//2,:,3]>200)[0][0];texto(q,t,(l+(77 if s[-1]=='2' else 77))/1-77/2 if 0 else (c[0]+c[2])/2,A.shape[0]/2-1.3,6.4,(89,15,16),72);L.append(q)
        guarda(s,L);he.append(s)
    a=fr('spr_change_view')[0];A=np.asarray(a).astype(int);m=(A[...,:3].min(2)>200);m[:,:81]=0;b,c=quita(a,m,(220,186,26,255));A2=np.array(b);A2[m]=A[4,150];b=Image.fromarray(A2);q=e4(b);texto(q,'Cambiar Vista',(c[0]+c[2])/2,(c[1]+c[3])/2,8,(255,255,255),c[2]-c[0]+4);Y,X=np.mgrid[:q.height,:q.width]+.5;A2=np.array(q);A2[(X<120)&(((X-120)/120)**2+(Y/136)**2>1)]=0;q=Image.fromarray(A2);guarda('spr_change_view',[q]);he.append('spr_change_view')
    L=[]
    for a in fr('spr_skip'):
        A=np.array(a);m=osc(a);m[:,:30]=0
        if A[4,45,0]>200:b,c=quita(a,m,tuple(int(v) for v in A[4,45]));q=e4(b);texto(q,'Skip!',(c[0]+c[2])/2,10,7.4,(89,15,16),30)
        else:q=e4(a)
        L.append(q)
    guarda('spr_skip',L);he.append('spr_skip')
    L=[]
    for a,t in zip(fr('spr_pausa_text'),('MENÚ DE PAUSA','PAUSE MENU','MENÚ DE PAUSA','MENU DI PAUSA','暂停菜单')):
        c=a.getbbox();q=Image.new('RGBA',(a.width*4,a.height*4));texto(q,t,(c[0]+c[2])/2,a.height/2+(.6 if 'Ú' in t else 0),6.4 if 'Ú' in t else 7.2,(255,255,255),c[2]-c[0]+2,800);L.append(q)
    guarda('spr_pausa_text',L);he.append('spr_pausa_text')
    for s,t in(('spr_nkey_a','a'),('spr_nkey_b','y'),('spr_nkey_z','R'),('spr_key_p_sm4j','P'),('spr_key_a_sm4j','A'),('spr_key_al_sm4j','AL'),('spr_key_br_sm4j','BR'),('spr_keyu_b_sm4j','B')):
        L=[]
        for a in fr(s):
            A=np.asarray(a).astype(int);v=A[...,3]>200;ys,xs=np.nonzero(v);x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1;base=A[y0+1,(x0+x1)//2];o=v&(np.abs(A[...,:3]-base[:3]).max(2)>110);r=(y1-y0)/2;cx=(x0+x1)/2 if t!='R' else 0
            if 'sm4j' in s:Y,X=np.mgrid[:A.shape[0],:A.shape[1]]+.5;o&=np.hypot(X-cx,Y-(y0+y1)/2)<r*(.62 if len(t)==1 else .72)
            col=np.median(A[o][:,:3],0).astype(int);b,c=quita(a,o,tuple(int(k) for k in base));q=e4(b);q=redondo(q,.62 if 'sm4j' in s else .5) if t!='R' else q;texto(q,t,(c[0]+c[2])/2,(y0+y1)/2+(0 if t not in'ay' else (1.2 if t=='a' else -.6)),(r*.62 if len(t)==1 else r*.5),tuple(int(k) for k in col),None,700);L.append(q)
        guarda(s,L);he.append(s)
    for k in range(3):
        s='spr_1stclear_%d'%k
        if s not in V:continue
        a=fr(s)[0];A=np.asarray(a);m=A[...,3]>100;m[:5]=0;m[-5:]=0;m[:,:4]=0;m[:,-4:]=0;col=np.median(A[m][:,:3],0).astype(int);b,c=quita(a,m,(0,0,0,0));q=e4(b);texto(q,'1st Clear!',24,8,6,tuple(int(v) for v in col),38,700);guarda(s,[q]);he.append(s)
    # iconos de los sonidos puestos en el nivel: los originales de SMM2
    src=open('sonidos.py',encoding='utf8').read();O=src[src.index("O='''")+5:src.index("'''.split()")].split();chi=src[src.index('def chico'):src.index("O='''")];exec(chi)
    A=fr('spr_image_sounds');L=[]
    if len(A)==len(O):
        for a,n in zip(A,O):
            im=Image.open('smm2ui/Lyt_E_P_SE_%s.png'%n).convert('RGBA');q=np.asarray(im)[...,3]>40;ys,xs=np.nonzero(q);im=im.crop((xs.min(),ys.min(),xs.max()+1,ys.max()+1));z=min(62/im.width,62/im.height);im=chico(im,round(im.width*z),round(im.height*z));c=Image.new('RGBA',(64,64));c.alpha_composite(im,((64-im.width)//2,(64-im.height)//2));L.append(c)
        guarda('spr_image_sounds',L);he.append('spr_image_sounds')
    import json;json.dump(he,open('menus.json','w'));print(len(he))
    o=Image.new('RGB',(1950,3900),(110,150,110));x=y=h=0
    for s in he:
        F=sorted(os.listdir('ui/'+s),key=lambda f:int(f[:-4]))
        for f in F[:15 if 'sounds' not in s else 47]:
            q=Image.open('ui/%s/%s'%(s,f)).convert('RGBA');z=min(1,170/q.height,420/q.width);q=q.resize((max(1,int(q.width*z)),max(1,int(q.height*z))))
            if x+q.width>1950:x=0;y+=h+3;h=0
            o.paste(q,(x,y),q);x+=q.width+4;h=max(h,q.height)
    o.crop((0,0,1950,1950)).save('v7/me0.png');o.crop((0,1950,1950,3900)).save('v7/me1.png')

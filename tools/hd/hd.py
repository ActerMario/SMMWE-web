# Capa HD: mete en el juego ya compilado gráficos y letras más grandes que su tamaño en el juego.
# python hd.py <carpeta del juego> <carpeta con spr/<sprite>/<fotograma>.png>
import sys,re,os,glob,json
import numpy as np
from PIL import Image,ImageDraw,ImageFont
OUT,SRC=sys.argv[1],sys.argv[2:]
if os.path.isdir('ui') and 'ui' not in SRC: SRC.append('ui')   # la interfaz del editor manda sobre las demás carpetas
JS=OUT+'/html5game/SMM_WE.js'
s=open(JS,encoding='utf8',newline='').read()
if '/*HD*/' in s: sys.exit('ya tiene HD')
FT='C:/Program Files/Android/Android Studio/plugins/design-tools/resources/layoutlib/data/fonts/NotoSansCJK-Regular.ttc'
P=2048
class Pag:
    def __init__(o): o.im=[];o.nueva()
    def nueva(o): o.im.append(Image.new('RGBA',(P,P)));o.x=o.y=2;o.h=0
    def pon(o,m):
        w,h=m.size
        if o.x+w+2>P: o.x=2;o.y+=o.h+4;o.h=0
        if o.y+h+2>P: o.nueva()
        x,y=o.x,o.y;o.im[-1].paste(m,(x,y));o.x+=w+4;o.h=max(o.h,h);return len(o.im)-1,x,y
def sangra(a,n=2):   # el color de los bordes sigue por la parte transparente (si no, al suavizar sale un filo oscuro)
    a=a.copy();v=a[...,3]>0
    for _ in range(n):
        acc=np.zeros(a.shape[:2]+(3,),int);c=np.zeros(a.shape[:2],int)
        for dy,dx in((0,1),(0,-1),(1,0),(-1,0)):
            r=np.roll(v,(dy,dx),(0,1));q=np.roll(a[...,:3],(dy,dx),(0,1));acc+=q*r[...,None];c+=r
        m=~v&(c>0);a[m,:3]=acc[m]//c[m][:,None];v=v|m
    return a
g=Pag();LET=set()
nm=lambda i:'hdl' if i in LET else 'hd'
mt=re.search(r'Textures: \[([^\]]*)\]',s);tex=re.findall(r'"([^"]+)"',mt[1]);T0=len(tex)
mp=re.search(r'TPageEntries: \[(.*?)\n?\s*\]',s,re.S);n0=len(re.findall(r'\btp:',mp[1]));E=[]
def tpe(x,y,w,h,xo,yo,cw,ch,ow,oh,p):
    E.append('{ x:%d, y:%d, w:%d, h:%d, XOffset:%g, YOffset:%g, CropWidth:%g, CropHeight:%g, ow:%d, oh:%d, tp:%d}'%(x,y,w,h,xo,yo,cw,ch,ow,oh,T0+p));return n0+len(E)-1
PAR=[];VIS={};cam=[]   # (inicio, fin, texto)
DIR={}
for S in SRC:
    for d in glob.glob(S+'/*/'):DIR[os.path.basename(d.rstrip('/\\'))]=d   # si se repite, vale la última
BUS={}
for m in re.finditer(r'pName: ?"(\w+)"(?=(?:(?!pName)[^{}])*?TPEntryIndex)',s):BUS.setdefault(m[1],m)
for d in sorted(DIR.values()):
    n=os.path.basename(d.rstrip('/\\'))
    m=BUS.get(n)   # el compilador no escribe el ancho o el alto cuando valen 16
    if not m: print('no está',n);continue
    t=s[m.end():s.index('TPEntryIndex',m.end())];ow,oh=(int(v[1]) if v else 16 for v in(re.search(r'\bwidth: (\d+)',t),re.search(r'\bheight: (\d+)',t)));q=re.compile(r'TPEntryIndex: \[([^\]]*)\]').search(s,m.end())
    ix=[int(v) for v in q[1].split(',')]
    J=json.load(open(d+'o.json')) if os.path.exists(d+'o.json') else None
    for f in sorted(glob.glob(d+'*.png')):
        i=int(os.path.basename(f)[:-4])
        if i>=len(ix):continue
        a=Image.open(f).convert('RGBA');kx,ky=(J['k'],)*2 if J else (a.width/ow,a.height/oh);dx,dy=(J['xo']-J['x2']/kx,J['yo']-J['y2']/ky) if J else (0,0);b=a.getchannel('A').getbbox()
        if not b:continue
        b=(max(0,b[0]-1),max(0,b[1]-1),min(a.width,b[2]+1),min(a.height,b[3]+1))
        c=Image.fromarray(sangra(np.array(a.crop(b))));q2=(c.size,c.tobytes());p,x,y=VIS[q2] if q2 in VIS else VIS.setdefault(q2,g.pon(c))
        v0=ix[i];ix[i]=tpe(x,y,c.width,c.height,b[0]/kx+dx,b[1]/ky+dy,c.width/kx,c.height/ky,ow,oh,p);PAR+=[ix[i],v0]
    cam.append((q.start(1),q.end(1),' '+', '.join(map(str,ix))))
# letras
def letra(nom,K,em,base):
    m=re.search(r'pName: "%s"'%nom,s);a=s.index('glyphs: [',m.end());b=re.compile(r'\n\s*\]').search(s,a).start();t=s[a:b]
    gl=[(int(x),) for x in re.findall(r'\{ i: (\d+), c: ',t)]
    F=ImageFont.truetype(FT,round(em*K),index=2);F.set_variation_by_axes([500])
    H=12*K;L=[]
    pg=Image.new('RGBA',(P,P),(255,255,255,0));X=Y=2
    for (i,) in gl:
        c=chr(i);adv=F.getlength(c);bb=F.getbbox(c,anchor='ls');l,r=min(0,bb[0])-1,max(adv,bb[2])+1;w=int(np.ceil(r-l))
        if X+w+2>P:X=2;Y+=H+8+4
        assert Y+H+12<P,'no caben'
        M=Image.new('L',(w,H+8));ImageDraw.Draw(M).text((-l,base*K),c,font=F,fill=255,anchor='ls')
        A=np.full((H+8,w,4),255,np.uint8);A[...,3]=np.array(M);pg.paste(Image.fromarray(A),(X,Y))
        L.append('{ i: %d, c: %s, x: %d, y: %d, w: %d, h: %d, shift: %.3f, offset: %.3f }'%(i,json.dumps(c,ensure_ascii=False),X,Y,w,H+8,adv,1+(l-1)/K));X+=w+4
    g.im.append(pg);p=len(g.im)-1;LET.add(p)
    e=tpe(0,0,P,P,0,0,P,P,P,P,p)
    h=s[m.end():a];h2=re.sub(r'TPageEntry: \d+','TPageEntry: %d'%e,h);h2=re.sub(r'scaleX: 1, scaleY: 1','scaleX: %g, scaleY: %g'%(1/K,1/K),h2);assert h2!=h
    cam.append((m.end(),b,h2+'std: {e:%s, glyphs: ['%re.search(r'TPageEntry: (\d+)',h)[1]+t[len('glyphs: ['):]+'\n]},\nglyphs: [\n'+',\n'.join(L)));print(nom,len(gl),'letras')
g.nueva()
for n in('fnt_web_main','fnt_web_legacy'): letra(n,4,9,11.75)
g2=[x for x in g.im];
import time;VZ=int(time.time());vz='?v=%d'%VZ   # nueva en cada montaje: si no, el navegador mezcla hojas viejas con código nuevo
cam.append((mt.start(),mt.end(),'/*HD*/'+mt[0][:-1].rstrip()+', '+', '.join('"%s_%d.png%s"'%(nm(i),i,vz) for i in range(len(g2)))+']'))
tb=[m.end() for m in re.finditer(r'\{MipsToGenerate: \d+\}',s)][-1];cam.append((tb,tb,',{MipsToGenerate: 0}'*len(g2)))
gi=s.index('TextureIDs: [',s.index('pName: "Default"',tb));ge=s.index(']',gi);cam.append((ge,ge,''.join(',%d'%(T0+i) for i in range(len(g2)))))
cam.append((mp.end(1),mp.end(1),',\n'+',\n'.join(E)))
for a,b,t in sorted(cam,reverse=True): s=s[:a]+t+s[b:]
# recortes: la zona pedida está en píxeles del juego, no de la textura
s,n=re.subn(r'(\w+)\((\w+),\s*(\w+)\+\2\.x,(\w+)\+\2\.y,(\w+),(\w+),',lambda m:'%s(%s,%s*(%s.w/%s.CropWidth||1)+%s.x,%s*(%s.h/%s.CropHeight||1)+%s.y,%s*(%s.w/%s.CropWidth||1),%s*(%s.h/%s.CropHeight||1),'%(m[1],m[2],m[3],m[2],m[2],m[2],m[4],m[2],m[2],m[2],m[5],m[2],m[2],m[6],m[2],m[2]),s)
# textos como en la 5.0.0
for x,y in(('return "AJUSTES"','return "Ajustes"'),('return "Efectos Especiales"','return "Efectos especiales"')):
    assert x in s or y in s,x
    s=s.replace(x,y)
print('recortes',n,'dibujos',len(E),'páginas',len(g2))
# alto de línea: lineHeight ya está en píxeles del juego, no se vuelve a escalar
s,n=re.subn(r'(return this\.\w+\*this\.\w+;\}else \{return this\.\w+)\*(this\.\w+);\}\};',r'\1*(\2==0.25?1:\2);}};',s);assert n==1,n
# interruptor (global.hd): cada dibujo HD guarda también el normal y se intercambian al momento
s,n=re.subn(r'(\w+\((\w+)\.TPageEntries\);)(?=for)',r'\1window.__hdE=\2.TPageEntries;',s);assert n==1,n
s,n=re.subn(r'this\.(\w+)=(\w+)\((\w+)\.TPageEntry\);',lambda m:m[0]+'if(%s.std)__hdF.push([this,"%s",%s,%s.std]);'%(m[3],m[1],m[2],m[3]),s);assert n>=1,n
# las copias (Newer, 3D World, Luigi) comparten el dibujo con el original: así el interruptor también las cambia
s,n=re.subn(r'(function sprite_assign\((?:(?!function ).)*?for\(var (\w+)=0;\2<(\w+)\.\w+;\2\+\+\)\{)var (\w+)=\3\.(\w+)\[\2\];var (\w+)=new \w+\(\);(\w+)\.\5\[\2\]=\6;(?:(?!function ).)*?\6\.texture=\4\.texture;\}',r'\1\7.\5[\2]=\3.\5[\2];}',s,flags=re.S);assert n==1,n
mf=re.search(r'this\.(\w+)=(\w+)\.scaleX;this\.(\w+)=\2\.scaleY;this\.glyphs',s)
s,n=re.subn(r'global\.gmlhd=([^;]*);',r'global.gmlhd=\1;__hdp(global.gmlhd);',s);print('interruptor',n,'sitios');assert n
s='''var __hdF=[],__hdV=1,__hdS=null,__hdT=%s;
function __hdp(v){v=v>0?1:0;var E=window.__hdE;if(!E||v===__hdV)return;__hdV=v;var i,o,T=__hdT;
if(!__hdS){__hdS=[];for(i=0;i<T.length;i+=2)__hdS.push(Object.assign({},E[T[i]]));
__hdF.forEach(function(f){var g=[];f[3].glyphs.forEach(function(q){g[q.c!==undefined?q.c.charCodeAt(0):q.i]=q});f.h=[f[0].glyphs,f[0][f[1]]];f.n=[g,f[2](f[3].e)]})}
for(i=0;i<T.length;i+=2){o=v?__hdS[i/2]:E[T[i+1]];if(o)Object.assign(E[T[i]],o)}
__hdF.forEach(function(f){var q=v?f.h:f.n;f[0].glyphs=q[0];f[0][f[1]]=q[1];f[0].%s=f[0].%s=v?0.25:1})}
'''%(json.dumps(PAR,separators=(',',':')),mf[1],mf[3])+s
# bordes suaves solo en las letras
s='''/*HD filtro*/(function(){var P=[window.WebGLRenderingContext,window.WebGL2RenderingContext];P.forEach(function(C){if(!C)return;C=C.prototype;var T=C.texImage2D,F=C.texParameteri;
C.texImage2D=function(){var i=arguments[arguments.length-1];T.apply(this,arguments);if(i&&i.src&&/\\/hdl_\\d+\\.png/.test(i.src)){var t=this.getParameter(this.TEXTURE_BINDING_2D);if(t){t.hd=1;F.call(this,this.TEXTURE_2D,this.TEXTURE_MAG_FILTER,this.LINEAR);F.call(this,this.TEXTURE_2D,this.TEXTURE_MIN_FILTER,this.LINEAR)}}};
C.texParameteri=function(a,b,c){if(c===this.NEAREST){var t=this.getParameter(this.TEXTURE_BINDING_2D);if(t&&t.hd)c=this.LINEAR}F.call(this,a,b,c)}})})();
'''+s
for i,m in enumerate(g2): m.save(OUT+'/html5game/%s_%d.png'%(nm(i),i),compress_level=6)
open(JS,'w',encoding='utf8',newline='').write(s)
I=open(OUT+'/index.html',encoding='utf8').read();I,n=re.subn(r'(SMM_WE\.js\?cachebust=)\d+',r'\g<1>%d'%VZ,I);assert n>=1;open(OUT+'/index.html','w',encoding='utf8',newline='').write(I)

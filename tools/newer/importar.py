# Mete en el proyecto lo ya dibujado de Newer (D:/Temp/newer_prep) como sprites snw_<nombre> y sonidos snw_<nombre>,
# y escribe scripts/scr_estilo_newer/lista. Se puede repetir: lo que ya existe se rehace.
# uso: importar.py [sprites|musica|lista] ...   (sin nada: todo)
import sys,os,re,glob,shutil,subprocess
sys.path[:0]=['tools/newer','tools']
from PIL import Image
import numpy as np
P='D:/Temp/newer_prep/';PRE='snw_'
_s=open('tools/importar_3dw.py',encoding='utf-8').read();_a=sys.argv;sys.argv=['x','-','-']
_s=_s[:_s.index('solo = set')].replace("z = zipfile.ZipFile(sys.argv[1])","").replace("nuevo = 's3dw_' + orig","nuevo = NOMBRE or ('snw_' + orig)").replace("os.path.abspath(__file__)","'%s/tools/x'"%os.getcwd().replace('\\','/'))
NOMBRE=None;exec(compile(_s,'importar_3dw','exec'),globals());sys.argv=_a
import uuid
def hacer(orig,imgs,nombre=None):
    global NOMBRE;NOMBRE=nombre;d=nombre or PRE+orig;shutil.rmtree('sprites/'+d,ignore_errors=True);crear(orig,imgs);NOMBRE=None;return d
def tiras(p):
    m=re.match(r'(.+)_Strip(\d+)$',os.path.basename(p)[:-4]);n=int(m.group(2));im=Image.open(p).convert('RGBA');w=im.width//n
    return m.group(1),[im.crop((k*w,0,k*w+w,im.height)) for k in range(n)]
def noche(im,c=(.50,.56,.86)):
    a=np.asarray(im).astype(float).copy();a[...,:3]*=c;return Image.fromarray(np.clip(a,0,255).astype(np.uint8))
def registrar(pares,tipo='sprites'):
    p='SMM_WE.yyp';y=open(p,encoding='utf8',newline='').read();nl='\r\n' if '\r\n' in y else '\n';n=0
    for orig,nuevo in pares:
        if '"name":"%s"'%nuevo in y:continue
        l='    {"id":{"name":"%s","path":"%s/%s/%s.yy",},},'%(orig,tipo,orig,orig);assert l in y,orig
        y=y.replace(l,l+nl+'    {"id":{"name":"%s","path":"%s/%s/%s.yy",},},'%(nuevo,tipo,nuevo,nuevo),1);n+=1
    open(p,'w',encoding='utf8',newline='').write(y);print(tipo,'registrados',n)
def marcar_ropa(n,f):
    # la prenda de cada píxel (de tiras_mario.py) en los 2 bits bajos de cada color, como tools/skin_marcar.py
    import skin_marcar as sk
    p=f'{P}mario_marcas/{n}.png'
    if not os.path.exists(p):print('sin marcas',n);return f
    m=np.asarray(Image.open(p));w=f[0].width;A=[np.asarray(q).astype(int).copy() for q in f];M=[m[:,i*w:i*w+w] for i in range(len(f))];T=np.array(sk.TONOS)
    for a,g in zip(A,M):a[...,:3]&=~3
    ref={}
    for g in range(1,6):
        v=np.concatenate([a[...,:3].max(-1)[(k==g)&(a[...,3]==255)] for a,k in zip(A,M)]);ref[g]=max(np.percentile(v,60),13) if len(v) else 255
    o=[]
    for a,k in zip(A,M):
        r=np.vectorize(ref.get)(np.where(k==0,1,k));t=np.abs(a[...,:3].max(-1)[...,None]/r[...,None]-T).argmin(-1);c=np.where((k>0)&(a[...,3]==255),k|(t<<3),0)
        for j in range(3):a[...,j]|=(c>>(2*j))&3
        o.append(Image.fromarray(a.astype(np.uint8)))
    return o
def sprites():
    R=[]
    for p in sorted(glob.glob(P+'spr_NSMBU_ground*_Strip*.png')):
        n,f=tiras(p);R.append((n,hacer(n,f)))
        if os.path.isdir(f'sprites/{n}_night'):R.append((n+'_night',hacer(n+'_night',[noche(q) for q in f])))
    for p in sorted(glob.glob(P+'mario/*_Strip*.png')):
        n,f=tiras(p)
        if os.path.isdir('sprites/'+n):R.append((n,hacer(n,marcar_ropa(n,f))))
    for p in sorted(glob.glob(P+'extra/*_Strip*.png')):
        n,f=tiras(p)
        if os.path.isdir('sprites/'+n):R.append((n,hacer(n,marcar_ropa(n,f) if '_mario_' in n else f)))
        else:print('no existe',n)
    for p in sorted(glob.glob(P+'fondos/*.png')):
        R.append(('bg_NSMBU_overworld_0',hacer('bg_NSMBU_overworld_0',[Image.open(p).convert('RGBA')],'bg_newer_'+os.path.basename(p)[:-4])))
    registrar(R);print('sprites',len(R))
MUS=dict(overworld='Main',underground='Underground',castle='Castle',underwater='Underwater',ghost='Ghost House',airship='Airship',forest='Jungle',sky='Sky City',desert='Desert',snow='Snow',autumn='Pumpkin',beach='Tropical',mountain='Mountain',volcano='Bowser Castle')
def tramo(p):
    # el bucle justo; si la entrada es larga (una parte de la canción que luego no se repite) se conserva
    from bucles import bucle
    s,L,q=bucle(p);return (0,s+L) if s>=12 else (s,L)
def medio(p):
    t=subprocess.run(['ffmpeg','-hide_banner','-i',p,'-af','volumedetect','-f','null','-'],capture_output=True,text=True).stderr;return float(re.search(r'mean_volume: (\S+)',t).group(1))
def musica():
    R=[]
    for k,f in MUS.items():
        o='snd_NSMBU_music_'+k;n=PRE+o;d='sounds/'+n;os.makedirs(d,exist_ok=True);s=open(f'sounds/{o}/{o}.yy',encoding='utf8').read()
        s=s.replace('"%Name":"'+o+'"','"%Name":"'+n+'"').replace('"name":"'+o+'"','"name":"'+n+'"');s=re.sub(r'"soundFile":"[^"]*"','"soundFile":"'+n+'"',s,count=1)
        open(f'{d}/{n}.yy','w',encoding='utf8').write(s);p=f'D:/Temp/newer_audio/{f}.ogg';ini,lar=tramo(p);vol=medio(f'sounds/{o}/{o}')-medio(p);print(n,ini,round(lar,2),round(vol,1))
        subprocess.run(['ffmpeg','-v','error','-y','-ss',str(ini),'-t',str(lar),'-i',p,'-map','0:a:0','-map_metadata','-1','-af',f'volume={vol:.1f}dB,alimiter=limit=0.95:level=0,afade=t=in:d=0.01,afade=t=out:st={lar-.01:.3f}:d=0.01','-ac','2','-c:a','libvorbis','-q:a','2','-f','ogg',f'{d}/{n}'],check=True);R.append((o,n))
    registrar(R,'sounds')
# Editor: Newer no tiene editor, así que suena la música de sus mapas (la misma canción con otros instrumentos en cada mundo)
# (las MapN de Newer son todas la misma canción con otros instrumentos: sonaban iguales; mejor la de cada entorno)
ED={k:MUS[k] for k in('overworld','underground','castle','volcano','ghost','airship','forest','sky','desert','snow','underwater','beach','autumn','mountain')}
def musica_editor():
    from multiprocessing.dummy import Pool
    def una(kf):
        k,f=kf;o='snd_NSMBU_editor_'+k;n=PRE+o;d='sounds/'+n;os.makedirs(d,exist_ok=True);s=open(f'sounds/{o}/{o}.yy',encoding='utf8').read()
        s=s.replace('"%Name":"'+o+'"','"%Name":"'+n+'"').replace('"name":"'+o+'"','"name":"'+n+'"');s=re.sub(r'"soundFile":"[^"]*"','"soundFile":"'+n+'"',s,count=1)
        open(f'{d}/{n}.yy','w',encoding='utf8').write(s);p=f'D:/Temp/newer_audio/{f}.ogg';ini,lar=tramo(p);so=re.search(r'"soundFile":"([^"]*)"',open(f'sounds/{o}/{o}.yy',encoding='utf8').read()).group(1);vol=medio(f'sounds/{o}/{so}')-medio(p)
        subprocess.run(['ffmpeg','-v','error','-y','-ss',str(ini),'-t',str(lar),'-i',p,'-map','0:a:0','-map_metadata','-1','-af',f'volume={vol:.1f}dB,alimiter=limit=0.95:level=0,afade=t=in:d=0.01,afade=t=out:st={lar-.01:.3f}:d=0.01','-ac','2','-c:a','libvorbis','-q:a','2','-f','ogg',f'{d}/{n}'],check=True);print(n,f,round(ini,2),round(lar,2),round(vol,1),flush=True);return o,n
    with Pool(4) as po:R=po.map(una,ED.items())
    registrar(R,'sounds')
def lista():
    T=sorted(os.path.basename(p)[4:] for p in glob.glob('sprites/snw_*'));ma=[t for t in T if '_mario_' in t];ot=[t for t in T if t not in ma]
    f=lambda n,l:f'function {n}() {{\n\treturn [\n'+',\n'.join('\t\t'+', '.join('"%s"'%x for x in l[i:i+4]) for i in range(0,len(l),4))+'\n\t]\n}\n'
    d='scripts/scr_newer_lista';os.makedirs(d,exist_ok=True)
    open(d+'/scr_newer_lista.gml','w',encoding='utf8').write('// Sprites con versión de Newer (snw_<nombre>). La escribe tools/newer/importar.py lista\n'+f('newer_lista',ot)+'\n'+f('newer_mario_lista',ma));print('lista',len(ot),len(ma))
if __name__=='__main__':
    for q in sys.argv[1:] or ['sprites','musica','lista']:globals()[q]()

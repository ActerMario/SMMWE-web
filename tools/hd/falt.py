import sys,os,re,io,zipfile,json
from PIL import Image,ImageDraw
sys.stdout.reconfigure(encoding='utf8')
z=zipfile.ZipFile('C:/Users/localuser/Downloads/SMM_WE 4.0.0.zip');N=set(z.namelist());R='SMM_WE-HD-main/SMM_WE-HD/sprites/'
OU='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-OpenWE/sprites/'
yy={}
for n in N:
    if n.startswith(R) and n.endswith('.yy'): yy[n[len(R):].split('/')[0]]=n
P=re.compile(r'button|_bt_|btn|menu|panel|card|settings|circle|gb_|guardabot|tabs|icon|cursor|hover|next|window|slider|scroll|robot|social|profile|header|expand|_nm_|_lb_|rename|input|loading|save|title|time|switch|lang|player$|_aj_|erase|dog|lupa|check|alert|noti|etiq',re.I)
no=re.compile(r'(^|_)(SMB2?|SMB3|SMW|NSMBU)(_|$)|mask|^s3dw|^snw|^sgl|^nw|^sfx|effect')
def fr(txt):
    return re.findall(r'"%Name":"([0-9a-f-]{36})"|"compositeImage":\{"FrameId":\{"name":"([0-9a-f-]{36})"',txt)
def ours(s):
    d=OU+s;t=open(d+'/'+s+'.yy',encoding='utf8').read()
    f=[x for x in re.findall(r'[0-9a-f]{8}-[0-9a-f-]{27}',t) if os.path.exists(d+'/'+x+'.png')];f=list(dict.fromkeys(f));return [Image.open(d+'/'+x+'.png').convert('RGBA') for x in f]
def hdf(s):
    d=os.path.dirname(yy[s]);t=z.read(yy[s]).decode('utf8','replace')
    f=list(dict.fromkeys(x for x in re.findall(r'[0-9a-f]{8}-[0-9a-f-]{27}',t) if d+'/'+x+'.png' in N));return [Image.open(io.BytesIO(z.read(d+'/'+x+'.png'))).convert('RGBA') for x in f]
if __name__=='__main__':
    S=[s for s in sorted(os.listdir(OU)) if P.search(s) and not no.search(s) and not os.path.isdir('spr/'+s) and s.startswith(('spr_','bg_'))]
    print(len(S));pag=[];im=None;x=y=h=0
    for s in S:
        try:o=ours(s)
        except Exception as e:continue
        H=hdf(s) if s in yy else []
        a=o[0];w=a.width*2;hh=a.height*2
        k=min(1,300/max(w,1),150/max(hh,1))
        W=int(max(w*k*2+14,len(s)*6.2+20));Q=int(hh*k)+16
        if im is None or x+W>1900:
            x=0;y+=h;h=0
        if im is None or y+Q>1900:
            im=Image.new('RGB',(1900,1900),(110,110,140));pag.append(im);x=y=h=0;D=ImageDraw.Draw(im)
        D.text((x+2,y),s[4:]+' %d/%d'%(len(o),len(H)),fill=(255,255,0))
        b=a.resize((max(1,int(w*k)),max(1,int(hh*k))),0);im.paste(b,(x+2,y+13),b)
        if H:
            c=H[0].resize((max(1,int(w*k)),max(1,int(hh*k))),1);im.paste(c,(x+8+int(w*k),y+13),c)
        x+=W;h=max(h,Q)
    for i,p in enumerate(pag):p.save('v5/falt_%d.png'%i)
    print(len(pag))

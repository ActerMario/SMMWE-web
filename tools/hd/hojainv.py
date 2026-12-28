import json,sys
sys.argv=['x'];exec(open('falt.py',encoding='utf8').read().split("if __name__")[0])
R2='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/'
def fr(s):
    t=open(R2+'%s/%s.yy'%(s,s),encoding='utf8').read();f=re.findall(r'"frames":\[(.*?)\n  \]',t,re.S)[0];return [Image.open(R2+s+'/'+n+'.png').convert('RGBA') for n in re.findall(r'"%Name":"([^"]+)"',f)]
L=[a for a in json.load(open('inv.json')) if not(a[0].startswith('bg_') and a[1]==512)]
W,H=1900,1900;o=Image.new('RGB',(W,H),(110,150,110));d=ImageDraw.Draw(o);x=y=h=0;pg=0;ix=[]
def sal():
    global o,d,x,y,h,pg
    o.save('v7/inv%d.png'%pg);pg+=1;o=Image.new('RGB',(W,H),(110,150,110));d=ImageDraw.Draw(o);x=y=h=0
L.sort(key=lambda a:(a[2]>40)+(a[2]>90))
for n,a in enumerate(L):
    try:q=fr(a[0])[0]
    except Exception as e:print(a[0],e);continue
    k=2 if q.width<=90 and q.height<=90 else 1;m=min(1,240/q.height);q=q.resize((max(1,int(q.width*k*m)),max(1,int(q.height*k*m))),0)
    w=max(q.width,24)+3
    if x+w>W:x=0;y+=h+3;h=0
    if y+q.height+11>H:sal()
    o.paste(q,(x,y+10),q);d.text((x,y-1),str(n),fill=(255,255,0));x+=w;h=max(h,q.height+10);ix.append((n,a[0],pg))
sal();json.dump(L,open('inv2.json','w'));print(pg,len(ix))

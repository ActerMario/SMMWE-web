import re,glob,os
s=open('D:/Temp/smmwe-out-hd/html5game/SMM_WE.js',encoding='utf8',newline='').read()
B={}
for m in re.finditer(r'pName: ?"(\w+)"(?=(?:(?!pName)[^{}])*?TPEntryIndex)',s):B.setdefault(m[1],m)
D={os.path.basename(d.rstrip('/\\')) for S in('spr','vn','fo','pi','nw','dv','ui') for d in glob.glob(S+'/*/')}
v={n for n in D if re.search(r'pName: ?"%s",\s*width: (\d+), height: (\d+),'%n,s)}
f=sorted(n for n in D if n in B and n not in v);print(len(D),'antes',len(v),'recuperados',len(f));print(' '.join(f));print('siguen sin estar',[n for n in D if n not in B])

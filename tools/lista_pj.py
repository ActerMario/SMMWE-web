# Rellena luigi_nsmbu_lista() con todos los sprites que tienen versión de Luigi, Toad o Toadette en algún estilo
import re,os
P=('slui_','sto_','stt_','s3dl_','s3dt_','s3de_','snl_','snt_')
N=sorted({d[len(p):] for d in os.listdir('sprites') for p in P if d.startswith(p)});N=[n for n in N if os.path.isdir('sprites/'+n)]
f='scripts/scr_luigi_nsmbu/scr_luigi_nsmbu.gml';s=open(f,encoding='utf8').read()
s,k=re.subn(r'(function luigi_nsmbu_lista\(\) \{\s*return \[\n).*?(\n\t\])',lambda m:m[1]+',\n'.join('\t\t"%s"'%n for n in N)+m[2],s,flags=re.S);assert k==1
open(f,'w',encoding='utf8',newline='\n').write(s);print(len(N))

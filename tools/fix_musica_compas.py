# Una canción que empieza por un segundo concreto (audio_play_sound + audio_sound_set_track_position) tarda en bajarse y
# descodificarse, y entraba tarde: 0,3-0,6 s fuera de compás. Aquí empieza sumando lo que tardó, como si ya sonara.
import re,sys
p=sys.argv[1];s=open(p,encoding='utf-8',errors='surrogateescape',newline='').read()
if '__pide' in s:print('compas: ya parcheado');sys.exit()
a=re.search(r'(\.prototype\.[\w$]+=function\(([\w$]+)\)\{if\(this\.[\w$]+===false\)return;const duration=audio_sound_length\(this\.[\w$]+\);\2=Math\.max\(0\.0,\2\);\2=Math\.min\(\2,duration\);if\(this\.paused===true\)\{[^}]*\}else \{this\.)([\w$]+)(=\2;if\(this\.([\w$]+)===null\))return;',s)
b=re.search(r'\.prototype\.start=function\(([\w$]+)\)\{(?=const [\w$]+=[\w$]+\.[\w$]+\(this\);const [\w$]+=\(this\.loopEnd>0\.0\))',s)
c=re.search(r'\.prototype\.play=function\(\)\{if\(g_WebAudioContext===null\)return;',s)
d=re.search(r'else if\(this\.([\w$]+)!==null\)\{(this\.\1\.onended=null;this\.\1\.loop=false;this\.\1\.stop\(0\);this\.\1\.disconnect\(\);)\}if\(this\.([\w$]+)!==null\)this\.\3\.disconnect\(\);',s)
e=re.search(r'this\.([\w$]+)=([\w$]+)\(g_WebAudioContext\);this\.[\w$]+=null;',s)
if not(a and b and c and d and e and e[1]==d[3]):print('compas: NO ENCONTRADO',bool(a),bool(b),bool(c),bool(d),bool(e));sys.exit(1)
# La canción que se para sigue sonando hasta que entra la nueva: al pararla se queda con su volumen (la voz estrena
# otro) y 0,08 s de cola; si otra canción pide empezar por un segundo concreto en ese momento, la alarga hasta entrar.
H,G='this.'+d[1],'this.'+d[3]
E=[(a.start(),a.end(),a[1]+a[3]+a[4]+'{this.__pide=performance.now();const __u=window.__musUlt;window.__musUlt=null;if(__u&&g_WebAudioContext.currentTime-__u.t<0.05){__u.s.stop(__u.t+6);this.__cola=__u.s;}return;}'),
   (b.end(),b.end(),'if(this.__cola){try{this.__cola.stop(0);}catch(_){}this.__cola=null;}if(this.__pide){const __q=(performance.now()-this.__pide)/1000;this.__pide=0;if(%s.duration>20)this.%s=(this.%s+__q)%%%s.duration;}'%(b[1],a[3],a[3],b[1])),(c.end(),c.end(),'this.__pide=0;'),
   (d.start(),d.end(),'else if(this.__cola){try{this.__cola.stop(0);}catch(_){}this.__cola=null;}else if('+H+'!==null&&'+H+'.buffer&&'+H+'.buffer.duration>20&&!this.paused&&'+G+'!==null){const __s='+H+',__g='+G+
    ',__t=g_WebAudioContext.currentTime;__s.onended=()=>{__s.disconnect();__g.disconnect();};__s.stop(__t+0.08);window.__musUlt={s:__s,t:__t};'+G+'='+e[2]+'(g_WebAudioContext);}'+d[0])]
for i,j,t in sorted(E,reverse=True):s=s[:i]+t+s[j:]
open(p,'w',encoding='utf-8',errors='surrogateescape',newline='').write(s);print('compas: parcheado')

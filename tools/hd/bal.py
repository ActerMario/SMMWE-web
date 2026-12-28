import sys,re
for p in sys.argv[1:]:
    s=open(p,encoding='utf8',newline='').read();i=s.index('function gml_Script_bal_paso(')
    m=re.compile(r'(var gml_x = gml_Script_raton_x\([^)]*\)), gml_t = clamp\(.*?26 \);').search(s,i,i+900)
    if not m:print('NO',s[i:i+400]);continue
    s=s[:m.start()]+m.group(1)+';global.gmlbal_d=(global.gmlbal_d||0)*0.75+(gml_x-global.gmlbal_x)*0.25;var gml_t = clamp(global.gmlbal_d*-9,-26,26);'+s[m.end():];open(p,'w',encoding='utf8',newline='').write(s);print('ok',p)

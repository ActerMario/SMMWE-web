import re,shutil
R='D:/Neizan/SMM_WE 3.5.1 Portable/'
def ed(p,f):
    s=open(p,encoding='utf8',newline='').read();c='\r\n' in s;s=f(s.replace('\r\n','\n'));open(p,'w',encoding='utf8',newline='').write(s.replace('\n','\r\n') if c else s)
def r(s,a,b,n=1):
    assert s.count(a)==n,(a,s.count(a));return s.replace(a,b)
for rp in('SMM-WE-HD/','SMM-WE-OpenWE/'):
    B=R+rp
    # 1. gira alrededor del centro del dibujo, no de la casilla
    ed(B+'scripts/scr_artilugios/scr_artilugios.gml',lambda s:r(s,'	var _x = (bbox_left + bbox_right) / 2, _y = (bbox_top + bbox_bottom) / 2\n	global.bal_on = true','''	var _x = (bbox_left + bbox_right) / 2, _y = (bbox_top + bbox_bottom) / 2
	// Cogido, el dibujo va con el ratón (x_draw) y no con la casilla: gira sobre su propio centro
	if (variable_instance_exists(id, "x_draw") && variable_instance_exists(id, "y_draw")) { _x += x_draw - x; _y += y_draw - y }
	global.bal_on = true'''))
    # 2. el nivel del título se descarga durante la intro
    ed(B+'extensions/WebImport/web_import.js',lambda s:s.rstrip()+'''

// Archivos incluidos que se van bajando antes de hacer falta (el motor los pide parando el juego)
var __precarga = {};
function web_precarga(archivo) {
	if (__precarga[archivo] !== undefined) return 1;
	__precarga[archivo] = "";
	fetch("html5game/" + archivo).then(function (r) { return r.ok ? r.text() : ""; })
		.then(function (t) { if (t) __precarga[archivo] = t; else delete __precarga[archivo]; })
		.catch(function () { delete __precarga[archivo]; });
	return 1;
}
function web_precarga_lee(archivo) { return __precarga[archivo] || ""; }
''')
    def yy(s):
        i=s.index('        {"$GMExtensionFunction":"","%Name":"web_open_url"');l=s[i:s.index('\n',i)+1]
        a=l.replace('web_open_url(url)','web_precarga(archivo)').replace('web_open_url','web_precarga')
        b=l.replace('web_open_url(url)','web_precarga_lee(archivo)').replace('web_open_url','web_precarga_lee')
        b=re.sub(r'"returnType":\d',r'"returnType":1',b);a=re.sub(r'"returnType":\d',r'"returnType":2',a);return s[:i]+a+b+s[i:]
    ed(B+'extensions/WebImport/WebImport.yy',yy)
    def an(s):
        s=r(s,'''	var _b = buffer_load(_archivo)
	if (_b < 0) return false;
	var _t = buffer_read(_b, buffer_text)
	buffer_delete(_b)
''','''	var _t = web_precarga_lee(_archivo)   // si ya se bajó (web_precarga), sin esperar
	if (_t == "")
	{
		var _b = buffer_load(_archivo)
		if (_b < 0) return false;
		_t = buffer_read(_b, buffer_text)
		buffer_delete(_b)
	}
''')
        return s.rstrip('\n')+'''
// Nivel que saldrá en el título (1-10; 11 y 12, un paisaje al azar): se elige antes para irlo bajando
function titulo_elegir() {
	global.titulo_n = irandom_range(1, 12)
	if (global.titulo_n <= 10) web_precarga("titulo_" + string(global.titulo_n) + ".swe")
}
'''
    ed(B+'scripts/scr_aniversario/scr_aniversario.gml',an)
    ed(B+'objects/obj_logo_c/Create_0.gml',lambda s:s.rstrip('\n')+'\ntitulo_elegir()   // baja ya el nivel del título (scr_aniversario)\n')
    ed(B+'objects/obj_load_guardabot/Other_4.gml',lambda s:r(s,'        var _n = irandom_range(1, 12)\n','        if (!variable_global_exists("titulo_n")) titulo_elegir()\n        var _n = global.titulo_n\n        titulo_elegir()   // el de la próxima vez\n'))
    # 3. borrar de las listas del motor sin recorrerlas a mano
    open(B+'tools/fix_listas.py','w',encoding='utf8',newline='\n').write(r'''# Las listas del motor buscan cada objeto recorriéndolas entera con ==: al empezar un nivel se borran
# miles de objetos y el juego se paraba medio segundo. Con objetos se busca con indexOf (nativo).
import re,sys
p=sys.argv[1];s=open(p,encoding='utf-8').read()
if '__listaPos' in s:print('listas: ya parcheado');sys.exit()
s,n=re.subn(r'for\(var (\w+)=0;\1<this\.(\w+)\.length;\1\+\+\)\{if\(this\.\2\[\1\]==(\w+)\)',r'for(var \1=__listaPos(this.\2,\3);\1<this.\2.length;\1++){if(this.\2[\1]==\3)',s)
s+='\nfunction __listaPos(l,o){if(typeof o!=="object"||o===null)return 0;var i=l.indexOf(o);return i<0?l.length:i;}\n'
open(p,'w',encoding='utf-8').write(s);print('listas: parcheado (%d)'%n)
''')
    ed(B+'tools/build.sh',lambda s:r(s,'python -I "$PROY/tools/fix_vista.py" "$JS"\n','python -I "$PROY/tools/fix_vista.py" "$JS"\npython -I "$PROY/tools/fix_listas.py" "$JS"\n'))

# En PC y Android GameMaker guarda la posición, la velocidad... de cada objeto con 32 bits; en HTML5, con 64.
# Las diferencias se van sumando y una partida en red entre web y nativo se desincroniza: la web redondea igual.
import sys, re
f = sys.argv[1]
s = open(f, encoding="utf8", errors="surrogateescape", newline="").read()
if "/*float32*/" in s:
    print("float32: ya parcheado"); sys.exit()
i = s.index(".prototype={get x(){"); j = s.index("set image_angle(", i) if "set image_angle(" in s[i:i + 60000] else i + 60000
t = s[i:j]
P = ("x y xstart ystart xprevious yprevious hspeed vspeed direction speed friction gravity gravity_direction image_index image_speed "
     "image_xscale image_yscale image_alpha").split()
n = 0
for p in P:
    t, k = re.subn(r"(set %s\((\w+)\)\{\2=)yyGetReal\(\2\);" % p, r"\1Math.fround(yyGetReal(\2));", t)
    n += k
    if not k: print("float32: sin", p)
s = s[:i] + "/*float32*/" .join([".prototype=", t[len(".prototype="):]]) + s[j:]
# velocidad <-> hspeed/vspeed, que escriben por dentro
h, v, d, sp = (re.search(r"get %s\(\)\{\s*return this\.(\w+);" % p, s[i:])[1] for p in ("hspeed", "vspeed", "direction", "speed"))
m = re.search(r"set hspeed\(\w+\)\{.*?this\.(\w+)\(\);\}", s[i:], re.S); g = re.search(r"set speed\(\w+\)\{.*?this\.(\w+)\(\);\}", s[i:], re.S)
R = "this.%s=Math.fround(this.%s);"
for fn, cs in ((m[1], (d, sp)), (g[1], (h, v))):
    q = re.search(r"\.prototype\.%s=function\(\)\{" % re.escape(fn), s)
    a = q.end(); z = 1; b = a
    while z:
        z += {"{": 1, "}": -1}.get(s[b], 0); b += 1
    s = s[:b - 1] + ";" + "".join(R % (c, c) for c in cs) + s[b - 1:]; n += 1
print("float32:", n, "cambios")
open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s)

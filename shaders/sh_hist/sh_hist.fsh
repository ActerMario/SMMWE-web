#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;             // con la media, en los móviles salen cosas negras o borrosas
#endif
// Luz de Super Mario Maker 2 (Env/Cmn_Quest): sol, relleno azul y cielo
uniform vec4 u_uv;                   // sitio de la tela en su textura
uniform vec3 u_m;                    // como se repite (0 se repite, 1 en espejo, 2 se queda en el borde) y si es la sombra
varying vec2 v_uv;
varying vec3 v_n;

float vuelta(float x, float m)
{
	if (m > 1.5) return clamp(x, 0.004, 0.996);
	if (m > 0.5) return clamp(1.0 - abs(mod(x, 2.0) - 1.0), 0.004, 0.996);
	return clamp(fract(x), 0.004, 0.996);
}

void main()
{
	vec4 t = texture2D(gm_BaseTexture, u_uv.xy + vec2(vuelta(v_uv.x, u_m.x), vuelta(v_uv.y, u_m.y)) * u_uv.zw);
	if (t.a < 0.43) discard;
	if (u_m.z > 0.5) { gl_FragColor = vec4(0.0, 0.0, 0.0, 0.6); return; }
	vec3 n = normalize(v_n);
	vec3 l = mix(vec3(0.14, 0.245, 0.28), vec3(0.175, 0.28, 0.336), n.y * 0.5 + 0.5);
	l += max(dot(n, vec3(0.9239, -0.3827, 0.0)), 0.0) * vec3(0.0, 0.1, 0.2);
	l *= 1.75;
	l += max(dot(n, vec3(-0.25, 0.866, 0.433)), 0.0) * vec3(2.0, 1.56, 1.462);
	gl_FragColor = vec4(min(t.rgb * pow(max(l, vec3(0.0001)), vec3(0.4545)), vec3(1.0)), 1.0);
}

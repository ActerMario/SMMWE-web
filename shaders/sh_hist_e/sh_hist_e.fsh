#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;             // con la media, en los móviles salen cosas negras o borrosas
#endif
// Luz de Super Mario Maker 2 (Env/Cmn_Quest) con sus mapas de luz: rojo el cielo que llega, verde el sol que llega
uniform vec4 u_ta;                   // sitio del atlas de telas en su textura
uniform vec4 u_tl;                   // y del de luz
uniform float u_m;                   // 0 sin castillo, 1 con el castillo entero
uniform sampler2D s_luz;
varying vec2 v_uv;
varying vec2 v_l;
varying vec3 v_n;
varying vec3 v_t;
varying float v_d;

float vuelta(float x, float m)
{
	if (m > 1.5) return clamp(x, 0.0, 1.0);
	if (m > 0.5) return 1.0 - abs(mod(x, 2.0) - 1.0);
	return fract(x);
}

void main()
{
	if (v_t.x > 99.5) { if (v_d > 2500.0) { gl_FragColor = vec4(v_uv, v_l.x, 1.0); return; } }
	vec4 t = vec4(v_uv, v_l.x, 1.0);
	float s = floor(v_t.x + 0.5);
	if (s < 99.5)
	{
		vec2 f = vec2(vuelta(v_uv.x, v_t.y), vuelta(v_uv.y, v_t.z)) * 0.980392 + 0.009804;
		float fi = floor(s / 10.0);
		t = texture2D(gm_BaseTexture, u_ta.xy + (vec2(s - fi * 10.0, fi) + f) * 0.0996094 * u_ta.zw);
	}
	if (v_l.x > 15.0)
	{
		if (v_d > 2500.0) { gl_FragColor = vec4(t.rgb, t.a * 0.8); return; }
		gl_FragColor = vec4(t.rgb * 0.6, t.a * (v_l.x - 20.0)); return;
	}
	if (t.a < 0.43) discard;
	vec2 b = vec2(1.0);
	if (v_l.x > 5.0) b = vec2(v_l.x - 10.0);
	else if (s < 99.5)
	{
		vec2 k = u_tl.xy + v_l * u_tl.zw;
		b = mix(texture2D(s_luz, k).rg, texture2D(s_luz, k + vec2(0.5 * u_tl.z, 0.0)).rg, u_m);
	}
	vec3 n = normalize(v_n);
	vec3 l = mix(vec3(0.14, 0.245, 0.28), vec3(0.175, 0.28, 0.336), n.y * 0.5 + 0.5);
	l += max(dot(n, vec3(0.9239, -0.3827, 0.0)), 0.0) * vec3(0.0, 0.1, 0.2);
	l = l * b.x * 1.75 + b.y * max(dot(n, vec3(-0.25, 0.866, 0.433)), 0.0) * vec3(2.0, 1.56, 1.462);
	vec3 c = min(t.rgb * pow(max(l, vec3(0.0001)), vec3(0.4545)), vec3(1.0));
	c = mix(c, vec3(0.2, 0.8, 0.82), clamp((v_d - 900.0) / 6000.0, 0.0, 0.55));
	gl_FragColor = vec4(c, 1.0);
}

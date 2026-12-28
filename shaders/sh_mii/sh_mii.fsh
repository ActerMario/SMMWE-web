// Mii en 3D: color de cada pieza
uniform vec4 u_c;                    // color y transparencia
uniform vec4 u_m;                    // 0 color, 1 cara, 2 dibujo (gorros), 3 línea de la nariz; corte del pelo (0 no, 1 plano, 2 flequillo), altura, inclinación
uniform vec4 u_uv;                   // sitio del dibujo en su textura
varying vec3 v_a;
varying vec3 v_b;
varying vec2 v_uv;
varying vec4 v_l;

void main()
{
	if (u_m.y > 0.5)
	{
		if (u_m.y < 1.5) { if (v_l.y > u_m.z + u_m.w * v_l.z) discard; }
		else if (v_l.z < 1.3 || abs(v_l.x) > 2.9 || v_l.y < 3.2 || v_l.y > 5.8) discard;
	}
	vec3 c = u_c.rgb;
	if (u_m.x > 2.5)
	{
		if (v_l.w < 0.2 || texture2D(gm_BaseTexture, u_uv.xy + clamp(v_uv, 0.004, 0.996) * u_uv.zw).r < 0.5) discard;
	}
	else if (u_m.x > 1.5) c = texture2D(gm_BaseTexture, u_uv.xy + clamp(fract(v_uv), 0.002, 0.998) * u_uv.zw).rgb;
	else if (u_m.x > 0.5)
	{
		if (v_uv.x > 0.0)
		{
			vec4 t = texture2D(gm_BaseTexture, u_uv.xy + clamp(v_uv, 0.002, 0.998) * u_uv.zw);
			c = c * (1.0 - t.a) + t.rgb;
		}
	}
	gl_FragColor = vec4(clamp(c * v_a + v_b, 0.0, 1.0), u_c.a);
}

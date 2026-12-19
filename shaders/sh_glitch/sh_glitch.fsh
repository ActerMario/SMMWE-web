// Tema glitch: separa un poco los colores siempre y, en los "fallos" (u_f > 0), desplaza franjas
// horizontales de la pantalla y pinta bloques sueltos en rosa y cian
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
uniform float u_t;    // tiempo (pasos)
uniform float u_f;    // fuerza del fallo, de 0 a 1
uniform vec2 u_px;    // tamaño de un píxel de la textura

float azar(float n) { return fract(sin(n) * 43758.5453); }

void main()
{
	vec2 uv = v_vTexcoord;
	float semilla = floor(u_t / 3.0);
	float banda = floor(uv.y * 30.0);
	if (azar(banda * 13.1 + semilla * 7.7) < 0.3 * u_f)
		uv.x += (azar(banda + semilla * 3.1) - 0.5) * 0.07 * u_f;
	uv = clamp(uv, vec2(0.0), vec2(1.0));
	float ab = u_px.x * (1.0 + 5.0 * u_f);
	vec4 c = texture2D(gm_BaseTexture, uv);
	c.r = texture2D(gm_BaseTexture, clamp(uv + vec2(ab, 0.0), vec2(0.0), vec2(1.0))).r;
	c.b = texture2D(gm_BaseTexture, clamp(uv - vec2(ab, 0.0), vec2(0.0), vec2(1.0))).b;
	vec2 blq = floor(uv * vec2(64.0, 36.0));
	float rb = azar(blq.x * 3.7 + blq.y * 91.3 + semilla * 1.3);
	if (rb < 0.015 * u_f)
	{
		vec3 col = vec3(1.0, 0.27, 0.78);
		if (azar(rb * 977.0) < 0.5) col = vec3(0.24, 0.9, 1.0);
		c.rgb = mix(c.rgb, col, 0.65);
	}
	// Trozos "corrompidos" (como una pantalla rota de verdad): enseñan otra parte de la pantalla con
	// rayas verticales y tono azulado
	vec2 tile = floor(uv * vec2(40.0, 45.0));
	float rt = azar(tile.x * 7.1 + tile.y * 31.7 + semilla * 2.9);
	if (rt < 0.12 * u_f * u_f)
	{
		vec2 otro = fract(uv + (vec2(azar(rt * 53.0), azar(rt * 97.0)) - 0.5) * 0.8);
		vec4 t2 = texture2D(gm_BaseTexture, otro);
		float lum = dot(t2.rgb, vec3(0.33));
		t2.rgb = mix(t2.rgb, vec3(0.3, 0.5, 1.0) * (0.4 + lum), 0.55);
		if (mod(floor(uv.x / u_px.x / 2.0), 2.0) < 0.5) t2.rgb *= 0.25;
		c = vec4(t2.rgb, 1.0);
	}
	gl_FragColor = v_vColour * c;
}

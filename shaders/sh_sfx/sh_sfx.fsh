// Efectos de la lupa de sonidos: cambia los colores de la pantalla (cada fila: rojo, verde, azul y suma) y, si
// hace falta, la ondula en círculos desde el centro
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
uniform vec4 u_r;
uniform vec4 u_g;
uniform vec4 u_b;
uniform vec4 u_onda;   // fuerza, fase, radio hasta el que llega, ancho / alto
uniform float u_baja;  // cuánto baja la imagen (temblor)

void main()
{
	vec2 uv = v_vTexcoord;
	uv.y -= u_baja;
	if (u_onda.x > 0.0)
	{
		vec2 d = (uv - 0.5) * vec2(u_onda.w, 1.0);
		float r = length(d) + 0.0001;
		float k = u_onda.x * sin(r * 48.0 - u_onda.y) * (1.0 - smoothstep(u_onda.z * 0.75, u_onda.z, r));
		uv += d / r * k / vec2(u_onda.w, 1.0);
	}
	uv = clamp(uv, vec2(0.001), vec2(0.999));
	vec4 c = vec4(texture2D(gm_BaseTexture, uv).rgb, 1.0);
	gl_FragColor = vec4(clamp(vec3(dot(c, u_r), dot(c, u_g), dot(c, u_b)), 0.0, 1.0), 1.0) * v_vColour;
}

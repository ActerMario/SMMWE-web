// Personajes del Modo Historia: mueve cada punto con sus huesos (hasta 3), lo gira y, para la sombra, lo aplasta en el suelo según el sol
attribute vec3 in_Position;
attribute vec2 in_TextureCoord0;
attribute vec2 in_TextureCoord1;     // huesos (b0 + b1*32 + b2*1024) y pesos (w0*255 + w1)
attribute vec2 in_TextureCoord2;     // normal (7 bits por eje)
uniform vec4 u_h[90];                // 30 huesos x 3 filas
uniform vec2 u_g;                    // giro: coseno y seno
uniform vec4 u_v;                    // sitio de los pies en el mundo y altura sobre el suelo
uniform vec4 u_c;                    // la cámara, como en sh_hist_e
uniform vec4 u_r;
uniform vec2 u_d;                    // lo que se mueve la tela (las pupilas)
uniform float u_s;                   // 1: la sombra
varying vec2 v_uv;
varying vec3 v_n;

void main()
{
	float q = in_TextureCoord2.x + 0.25;
	float nz = floor(q / 16384.0); q -= nz * 16384.0;
	float ny = floor(q / 128.0); q -= ny * 128.0;
	vec3 n = vec3(floor(q), ny, nz) / 63.0 - 1.0;
	float k = in_TextureCoord1.x + 0.25;
	float b2 = floor(k / 1024.0); k -= b2 * 1024.0;
	float b1 = floor(k / 32.0), b0 = floor(k - b1 * 32.0);
	float w0 = floor(in_TextureCoord1.y + 0.0005) / 255.0, w1 = max(0.0, in_TextureCoord1.y - floor(in_TextureCoord1.y + 0.0005));
	float w2 = max(0.0, 1.0 - w0 - w1);
	int i0 = int(b0 * 3.0 + 0.5), i1 = int(b1 * 3.0 + 0.5), i2 = int(b2 * 3.0 + 0.5);
	vec4 f0 = u_h[i0] * w0 + u_h[i1] * w1 + u_h[i2] * w2;
	vec4 f1 = u_h[i0 + 1] * w0 + u_h[i1 + 1] * w1 + u_h[i2 + 1] * w2;
	vec4 f2 = u_h[i0 + 2] * w0 + u_h[i1 + 2] * w1 + u_h[i2 + 2] * w2;
	vec4 o = vec4(in_Position, 1.0);
	vec3 p = vec3(dot(f0, o), dot(f1, o), dot(f2, o));
	n = vec3(dot(f0.xyz, n), dot(f1.xyz, n), dot(f2.xyz, n));
	p = vec3(p.x * u_g.x + p.z * u_g.y, p.y, p.z * u_g.x - p.x * u_g.y);
	v_n = vec3(n.x * u_g.x + n.z * u_g.y, n.y, n.z * u_g.x - n.x * u_g.y);
	p.y += u_v.w;
	if (u_s > 0.5) p = vec3(p.x + p.y * 0.2887, 0.4, p.z - p.y * 0.5);
	p += u_v.xyz - u_c.xyz;
	float d = p.y * u_r.y - p.z * u_r.x;
	float y = p.y * u_r.x + p.z * u_r.y;
	v_uv = in_TextureCoord0 + u_d;
	gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(u_r.z * d + p.x * u_c.w, u_r.w * d - y * u_c.w, 0.0, d);
	gl_Position.z = 1.005 * (d - 30.0 - 4.0 * u_s);
}

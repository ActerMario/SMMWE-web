// Mii en 3D: mueve cada punto con sus huesos (hasta 3), lo gira y le pone la luz de los Mii oficiales
attribute vec3 in_Position;
attribute vec2 in_TextureCoord0;
attribute vec2 in_TextureCoord1;     // huesos (b0 + b1*32 + b2*1024) y pesos (w0*255 + w1)
attribute vec2 in_TextureCoord2;     // normal (7 bits por eje) y brillo del borde
uniform vec4 u_h[60];                // 20 huesos x 3 filas
uniform vec3 u_e;                    // tamaño del cuerpo
uniform vec4 u_g;                    // giro: cos y sen (a los lados), cos y sen (arriba y abajo)
uniform vec4 u_v;                    // centro x, centro y, píxeles por unidad, altura del centro
uniform vec4 u_t;                    // sitio de la pieza y cuánto se mete la coronilla
uniform vec4 u_p;                    // tamaño de la pieza, hacia delante, luz (0 piel, 1 pelo, 2 ropa, 3 sin luz)
varying vec3 v_a;
varying vec3 v_b;
varying vec2 v_uv;
varying vec4 v_l;
varying vec3 v_c;                     // la luz de la piel, para la ropa que la deja ver
varying vec3 v_d;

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
	vec3 p = in_Position * u_p.x + u_t.xyz;
	p -= n * u_t.w * clamp(max((p.y - 4.6) / 1.2, -p.z), 0.0, 1.0);
	vec3 r = vec3(dot(f0.xyz, p), dot(f1.xyz, p), dot(f2.xyz, p));
	vec3 s = vec3(f0.w, f1.w, f2.w);
	float c = step(18.5, b0);
	p = mix(r * u_e, r, c) + s * u_e;
	n = vec3(dot(f0.xyz, n), dot(f1.xyz, n), dot(f2.xyz, n));
	p.y -= u_v.w;
	p = vec3(p.x * u_g.x + p.z * u_g.y, p.y, p.z * u_g.x - p.x * u_g.y);
	p = vec3(p.x, p.y * u_g.z - p.z * u_g.w, p.y * u_g.w + p.z * u_g.z);
	n = vec3(n.x * u_g.x + n.z * u_g.y, n.y, n.z * u_g.x - n.x * u_g.y);
	n = normalize(vec3(n.x, n.y * u_g.z - n.z * u_g.w, n.y * u_g.w + n.z * u_g.z));
	vec3 a = vec3(1.0), b = vec3(0.0);
	if (u_p.z < 0.5 || u_p.z > 3.5)
	{
		a = vec3(0.9845, 0.8157, 0.7729) + vec3(-0.0585, -0.0471, -0.0487)*n.x + vec3(0.0724, 0.0695, 0.1650)*n.y + vec3(0.1679, 0.2716, 0.2223)*n.z + vec3(-0.0137, -0.0196, -0.0179)*n.x*n.y + vec3(0.0539, 0.1268, 0.0764)*n.y*n.z + vec3(-0.0228, -0.0322, -0.0292)*n.x*n.z + vec3(0.0121, 0.0091, -0.0009)*(n.x*n.x-n.y*n.y) + vec3(0.0696, 0.0370, 0.0439)*(3.0*n.z*n.z-1.0);
		b = vec3(0.8979, 0.8127, 0.7191) + vec3(0.0094, 0.0059, 0.0060)*n.x + vec3(0.1753, 0.1864, 0.1711)*n.y + vec3(-1.3787, -1.2518, -1.1066)*n.z + vec3(-0.0015, 0.0005, 0.0001)*n.x*n.y + vec3(-0.1776, -0.1947, -0.1770)*n.y*n.z + vec3(-0.0117, -0.0066, -0.0071)*n.x*n.z + vec3(-0.0284, -0.0261, -0.0227)*(n.x*n.x-n.y*n.y) + vec3(0.2420, 0.2215, 0.1958)*(3.0*n.z*n.z-1.0);
	}
	v_c = a;
	v_d = b * in_TextureCoord2.y;
	if (u_p.z > 0.5 && (u_p.z < 2.5 || u_p.z > 3.5))
	{
		a = vec3(1.0734, 0.8443, 0.8170) + vec3(-0.0378, -0.0482, -0.0471)*n.x + vec3(0.0206, 0.1222, 0.1571)*n.y + vec3(-0.1618, 0.0582, -0.0144)*n.z + vec3(-0.0134, -0.0099, -0.0110)*n.x*n.y + vec3(0.1084, 0.0362, 0.0541)*n.y*n.z + vec3(-0.0414, -0.0209, -0.0224)*n.x*n.z + vec3(-0.0040, 0.0021, -0.0015)*(n.x*n.x-n.y*n.y) + vec3(0.1305, 0.0763, 0.0932)*(3.0*n.z*n.z-1.0);
		b = vec3(0.4408, 0.5566, 0.4852) + vec3(0.0085, 0.0205, 0.0177)*n.x + vec3(0.1491, 0.0959, 0.1026)*n.y + vec3(-0.6112, -0.8233, -0.7136)*n.z + vec3(-0.0008, -0.0066, -0.0049)*n.x*n.y + vec3(-0.1468, -0.0763, -0.0853)*n.y*n.z + vec3(-0.0200, -0.0357, -0.0320)*n.x*n.z + vec3(-0.0029, -0.0139, -0.0118)*(n.x*n.x-n.y*n.y) + vec3(0.0998, 0.1498, 0.1304)*(3.0*n.z*n.z-1.0);
		if (u_p.z > 1.5) { a *= 1.12; b *= 0.3; }
	}
	v_a = a;
	v_b = b * in_TextureCoord2.y;
	v_uv = in_TextureCoord0;
	v_l = vec4(in_Position, n.z);
	gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(u_v.x + p.x * u_v.z, u_v.y - p.y * u_v.z, 0.0, 1.0);
	gl_Position.z = (0.5 - (p.z + u_p.y) * 0.012) * gl_Position.w;
}

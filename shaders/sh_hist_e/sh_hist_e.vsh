// Modo Historia, la escena: la cámara de SMM2 (sitio, inclinación y ángulo) hecha a mano sobre la vista normal
attribute vec3 in_Position;
attribute vec2 in_TextureCoord0;     // tela
attribute vec2 in_TextureCoord1;     // sitio en el atlas de luz; 10-11: luz fija; 20-21: opacidad
attribute vec2 in_TextureCoord2;     // normal (7 bits por eje) y tela + cómo se repite
uniform vec4 u_c;                    // cámara: x, y, z y distancia focal en píxeles
uniform vec4 u_r;                    // coseno y seno de la inclinación, centro de la imagen
uniform vec4 u_a;                    // sitio y tamaño de la pieza
varying vec2 v_uv;
varying vec2 v_l;
varying vec3 v_n;
varying vec3 v_t;                    // casilla del atlas y modo
varying float v_d;

void main()
{
	float q = in_TextureCoord2.x + 0.25;
	float nz = floor(q / 16384.0); q -= nz * 16384.0;
	float ny = floor(q / 128.0); q -= ny * 128.0;
	v_n = vec3(floor(q), ny, nz) / 63.0 - 1.0;
	float s = in_TextureCoord2.y + 0.25;
	float wy = floor(s / 384.0); s -= wy * 384.0;
	float wx = floor(s / 128.0); s = floor(s - wx * 128.0);
	v_t = vec3(s, wx, wy);
	v_uv = in_TextureCoord0;
	v_l = in_TextureCoord1;
	vec3 p = in_Position * u_a.w + u_a.xyz - u_c.xyz;
	float d = p.y * u_r.y - p.z * u_r.x;
	float y = p.y * u_r.x + p.z * u_r.y;
	v_d = d;
	gl_Position = gm_Matrices[MATRIX_WORLD_VIEW_PROJECTION] * vec4(u_r.z * d + p.x * u_c.w, u_r.w * d - y * u_c.w, 0.0, d);
	gl_Position.z = 1.005 * (d - 30.0);
}

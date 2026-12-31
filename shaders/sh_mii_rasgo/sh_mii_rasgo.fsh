#ifdef GL_FRAGMENT_PRECISION_HIGH
precision highp float;             // con la media, en los moviles salen cosas negras o borrosas
#endif
// Rasgos de la cara: cada canal del dibujo es una parte (se les pone su color). Sale ya multiplicado por su transparencia
uniform vec3 u_r;
uniform vec3 u_g;
uniform vec3 u_b;
uniform float u_n;                   // 1: el dibujo tal cual, teñido
varying vec2 v_uv;
varying vec4 v_c;

void main()
{
	vec4 t = texture2D(gm_BaseTexture, v_uv);
	vec3 c = (u_n > 0.5) ? t.rgb * v_c.rgb : min(u_r * t.r + u_g * t.g + u_b * t.b, vec3(1.0));
	gl_FragColor = vec4(c * t.a, t.a);
}

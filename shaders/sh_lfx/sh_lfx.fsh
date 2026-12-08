// Distorsión de los fondos NSMBU (agua, castillo, desierto, volcán): el mismo cálculo que el
// filtro _filter_distort de la capa "lfx" de la 3.5.1, con la textura ef_warp repetida a mano.
varying vec2 v_vTexcoord;

uniform vec2 u_dim;
uniform sampler2D u_warp;
uniform vec4 u_uvs;
uniform vec2 u_off;
uniform float u_amt;

void main()
{
    vec2 dc = (v_vTexcoord * u_dim) / 128.0 + u_off;
    vec2 dv = texture2D(u_warp, mix(u_uvs.xy, u_uvs.zw, fract(dc))).rg;
    dv -= 0.50196;
    dv *= -2.0 * u_amt;
    dv /= u_dim;
    gl_FragColor = texture2D(gm_BaseTexture, v_vTexcoord + dv);
}

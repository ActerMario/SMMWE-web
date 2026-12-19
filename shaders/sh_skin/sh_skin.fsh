//
// Tu personaje del creador al jugar. Los sprites del personaje llevan marcada en los 2 bits más bajos de
// cada canal qué prenda es cada píxel (tools/skin_marcar.py):
//   código = r&3 | (g&3)<<2 | (b&3)<<4; grupo = código&7 (1 gorra, 2 camiseta, 3 peto, 4 zapatos,
//   5 piel, 6 pantalón); tono = código>>3 (lo claro u oscuro que es respecto al color normal)
//
varying vec2 v_vTexcoord;
varying vec4 v_vColour;

uniform vec4 u_gorra;  // rgb + a = 1 si se cambia
uniform vec4 u_cami;
uniform vec4 u_peto;
uniform vec4 u_zapa;
uniform vec4 u_piel;
uniform vec4 u_pant;
uniform float u_sin_gorra;  // 1: sin gorra (tema glitch): la gorra y lo que lleva dentro (emblema) es pelo
uniform vec4 u_pelo;
uniform vec2 u_tx;          // tamaño de un píxel de la textura

float grupo(vec2 uv)
{
    vec4 c = texture2D(gm_BaseTexture, uv);
    if (c.a < 0.99) return -1.0;
    vec3 b = floor(c.rgb * 255.0 + 0.5);
    return mod(mod(b.r, 4.0) + mod(b.g, 4.0) * 4.0 + mod(b.b, 4.0) * 16.0, 8.0);
}

// ¿Hay gorra a menos de 4 píxeles en esta dirección?
float hay_gorra(vec2 d)
{
    for (int k = 1; k <= 4; k++)
    {
        float g = grupo(v_vTexcoord + d * float(k));
        if (g > 0.5 && g < 1.5) return 1.0;
        if (g < -0.5) return 0.0;
    }
    return 0.0;
}

void main()
{
    vec4 c = texture2D(gm_BaseTexture, v_vTexcoord);
    vec4 sal = c;
    if (c.a > 0.99)
    {
        vec3 b = floor(c.rgb * 255.0 + 0.5);
        float cod = mod(b.r, 4.0) + mod(b.g, 4.0) * 4.0 + mod(b.b, 4.0) * 16.0;
        float gr = mod(cod, 8.0);
        float t = floor(cod / 8.0 + 0.001);
        vec4 obj = vec4(0.0);
        if (gr > 0.5 && gr < 1.5) obj = u_gorra;
        if (u_sin_gorra > 0.5)
        {
            if (gr > 0.5 && gr < 1.5) obj = u_pelo;
            // emblema de la gorra (sin marca, claro y rodeado de gorra)
            else if (gr < 0.5 && dot(c.rgb, vec3(0.3, 0.59, 0.11)) > 0.35)
            {
                float n = hay_gorra(vec2(u_tx.x, 0.0)) + hay_gorra(vec2(-u_tx.x, 0.0)) + hay_gorra(vec2(0.0, u_tx.y)) + hay_gorra(vec2(0.0, -u_tx.y));
                if (n > 2.5) { obj = u_pelo; t = 3.0; }
            }
        }
        else if (gr > 1.5 && gr < 2.5) obj = u_cami;
        else if (gr > 2.5 && gr < 3.5) obj = u_peto;
        else if (gr > 3.5 && gr < 4.5) obj = u_zapa;
        else if (gr > 4.5 && gr < 5.5) obj = u_piel;
        else if (gr > 5.5 && gr < 6.5) obj = u_pant;
        if (obj.a > 0.5)
        {
            // TONOS de skin_marcar.py: 0.3, 0.45, 0.6, 0.72, 0.84, 0.94, 1.04, 1.15
            float f = 0.3;
            if (t > 0.5) f = 0.45;
            if (t > 1.5) f = 0.6;
            if (t > 2.5) f = 0.72;
            if (t > 3.5) f = 0.84;
            if (t > 4.5) f = 0.94;
            if (t > 5.5) f = 1.04;
            if (t > 6.5) f = 1.15;
            sal.rgb = clamp(obj.rgb * f, 0.0, 1.0);
        }
    }
    gl_FragColor = v_vColour * sal;
}

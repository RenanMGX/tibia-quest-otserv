uniform float u_Time;
uniform sampler2D u_Tex0;
uniform vec4 u_Color;
varying vec2 v_TexCoord;

void main()
{
    vec4 col = texture2D(u_Tex0, v_TexCoord) * u_Color;
    if (col.a < 0.01)
        discard;

    float wave = sin((v_TexCoord.x + v_TexCoord.y) * 28.0 - u_Time * 3.0) * 0.5 + 0.5;
    float sheen = pow(wave, 3.0) * 0.24;
    gl_FragColor = vec4(clamp(col.rgb + vec3(1.0, 0.84, 0.38) * sheen, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0)), col.a);
}

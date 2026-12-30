uniform float u_Time;
uniform sampler2D u_Tex0;
uniform vec4 u_Color;
varying vec2 v_TexCoord;

void main()
{
    vec4 col = texture2D(u_Tex0, v_TexCoord) * u_Color;
    if (col.a < 0.01)
        discard;

    float pulse = sin(u_Time * 2.6 + (v_TexCoord.y - v_TexCoord.x) * 20.0) * 0.5 + 0.5;
    float aura = pow(pulse, 2.5) * 0.22;
    gl_FragColor = vec4(clamp(col.rgb + vec3(0.42, 0.68, 1.0) * aura, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0)), col.a);
}

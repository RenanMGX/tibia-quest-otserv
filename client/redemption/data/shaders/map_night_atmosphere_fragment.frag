varying vec2 v_TexCoord;
uniform vec4 u_Color;
uniform sampler2D u_Tex0;
uniform vec2 u_Resolution;

vec3 extractGlow(vec2 uv, vec3 colorScale)
{
    vec2 safeUv = clamp(uv, vec2(0.0005, 0.0005), vec2(0.9995, 0.9995));
    vec3 col = texture2D(u_Tex0, safeUv).rgb * colorScale;
    float luma = dot(col, vec3(0.299, 0.587, 0.114));
    return col * smoothstep(0.56, 0.94, luma);
}

void main()
{
    vec4 base = texture2D(u_Tex0, v_TexCoord) * u_Color;
    if (base.a < 0.01)
        discard;

    vec2 res = max(u_Resolution, vec2(800.0, 600.0));
    vec2 t1 = vec2(2.0, 2.0) / res;

    float luma = dot(base.rgb, vec3(0.299, 0.587, 0.114));
    vec3 coolDark = base.rgb * vec3(0.88, 0.93, 1.08);
    vec3 warmBright = base.rgb * vec3(1.06, 0.99, 0.88);
    vec3 graded = mix(coolDark, warmBright, smoothstep(0.18, 0.76, luma));

    vec3 glow = vec3(0.0, 0.0, 0.0);
    glow += extractGlow(v_TexCoord + vec2( t1.x, 0.0), u_Color.rgb) * 0.25;
    glow += extractGlow(v_TexCoord + vec2(-t1.x, 0.0), u_Color.rgb) * 0.25;
    glow += extractGlow(v_TexCoord + vec2(0.0,  t1.y), u_Color.rgb) * 0.25;
    glow += extractGlow(v_TexCoord + vec2(0.0, -t1.y), u_Color.rgb) * 0.25;

    vec3 finalCol = graded + glow * vec3(1.08, 0.96, 0.80) * 0.34;
    vec2 centered = v_TexCoord - vec2(0.5, 0.5);
    float vig = 1.0 - smoothstep(0.16, 0.52, dot(centered, centered)) * 0.14;

    gl_FragColor = vec4(clamp(finalCol * vig, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0)), base.a);
}

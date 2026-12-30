varying vec2 v_TexCoord;
uniform vec4 u_Color;
uniform sampler2D u_Tex0;
uniform vec2 u_Resolution;

vec3 extractGlow(vec2 uv, vec3 colorScale)
{
    vec2 safeUv = clamp(uv, vec2(0.0005, 0.0005), vec2(0.9995, 0.9995));
    vec3 col = texture2D(u_Tex0, safeUv).rgb * colorScale;
    float luma = dot(col, vec3(0.299, 0.587, 0.114));
    float mask = smoothstep(0.62, 0.96, luma);
    return col * mask;
}

void main()
{
    vec4 base = texture2D(u_Tex0, v_TexCoord) * u_Color;
    if (base.a < 0.01)
        discard;

    vec2 res = max(u_Resolution, vec2(800.0, 600.0));
    vec2 t1 = vec2(1.75, 1.75) / res;
    vec2 t2 = vec2(3.40, 3.40) / res;

    vec3 cN = texture2D(u_Tex0, clamp(v_TexCoord + vec2(0.0, -0.85 / res.y), vec2(0.0005, 0.0005), vec2(0.9995, 0.9995))).rgb * u_Color.rgb;
    vec3 cS = texture2D(u_Tex0, clamp(v_TexCoord + vec2(0.0,  0.85 / res.y), vec2(0.0005, 0.0005), vec2(0.9995, 0.9995))).rgb * u_Color.rgb;
    vec3 cE = texture2D(u_Tex0, clamp(v_TexCoord + vec2( 0.85 / res.x, 0.0), vec2(0.0005, 0.0005), vec2(0.9995, 0.9995))).rgb * u_Color.rgb;
    vec3 cW = texture2D(u_Tex0, clamp(v_TexCoord + vec2(-0.85 / res.x, 0.0), vec2(0.0005, 0.0005), vec2(0.9995, 0.9995))).rgb * u_Color.rgb;
    vec3 sharp = clamp(base.rgb + clamp(base.rgb - (cN + cS + cE + cW) * 0.25, vec3(-0.07, -0.07, -0.07), vec3(0.07, 0.07, 0.07)) * 0.35, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0));

    vec3 glow = vec3(0.0, 0.0, 0.0);
    glow += extractGlow(v_TexCoord + vec2( t1.x, 0.0), u_Color.rgb) * 0.16;
    glow += extractGlow(v_TexCoord + vec2(-t1.x, 0.0), u_Color.rgb) * 0.16;
    glow += extractGlow(v_TexCoord + vec2(0.0,  t1.y), u_Color.rgb) * 0.16;
    glow += extractGlow(v_TexCoord + vec2(0.0, -t1.y), u_Color.rgb) * 0.16;
    glow += extractGlow(v_TexCoord + vec2( t2.x,  t2.y), u_Color.rgb) * 0.09;
    glow += extractGlow(v_TexCoord + vec2(-t2.x,  t2.y), u_Color.rgb) * 0.09;
    glow += extractGlow(v_TexCoord + vec2( t2.x, -t2.y), u_Color.rgb) * 0.09;
    glow += extractGlow(v_TexCoord + vec2(-t2.x, -t2.y), u_Color.rgb) * 0.09;

    vec3 lit = sharp + glow * vec3(1.04, 0.98, 0.90) * 0.34;
    lit = lit / (vec3(1.0, 1.0, 1.0) + lit * 0.08);

    float luma = dot(lit, vec3(0.299, 0.587, 0.114));
    lit = mix(vec3(luma, luma, luma), lit, 1.08);

    vec2 centered = v_TexCoord - vec2(0.5, 0.5);
    float dist = dot(centered, centered);
    float vig = 1.0 - smoothstep(0.18, 0.52, dist) * 0.08;

    gl_FragColor = vec4(clamp(lit * vig, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0)), base.a);
}

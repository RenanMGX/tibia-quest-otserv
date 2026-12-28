varying vec2 v_TexCoord;
uniform vec4 u_Color;
uniform sampler2D u_Tex0;
uniform vec2 u_Resolution;
uniform float u_Time;

vec3 extractGlow(vec2 uv, vec3 colorScale)
{
    vec2 safeUv = clamp(uv, vec2(0.0005, 0.0005), vec2(0.9995, 0.9995));
    vec3 col = texture2D(u_Tex0, safeUv).rgb * colorScale;
    float luma = dot(col, vec3(0.299, 0.587, 0.114));
    return col * smoothstep(0.64, 0.96, luma);
}

void main()
{
    vec4 base = texture2D(u_Tex0, v_TexCoord) * u_Color;
    if (base.a < 0.01)
        discard;

    vec2 res = max(u_Resolution, vec2(800.0, 600.0));
    vec2 texel = vec2(1.0, 1.0) / res;

    // Detect clean water hues cleanly while ignoring pale UI/spell whites
    float blueExcess = base.b - max(base.r * 1.12, base.g * 1.03);
    float waterMask = clamp(blueExcess * 5.2, 0.0, 1.0) * smoothstep(0.16, 0.48, base.b) * (1.0 - smoothstep(0.74, 0.94, base.r));

    vec3 col = base.rgb;
    if (waterMask > 0.01)
    {
        vec2 p = v_TexCoord * res * 0.042;
        float w1 = sin(p.x * 1.35 + p.y * 0.75 + u_Time * 2.1);
        float w2 = cos(p.x * 0.85 - p.y * 1.45 - u_Time * 1.7);
        float caustic = pow(clamp((w1 * w2) * 0.5 + 0.5, 0.0, 1.0), 2.0);
        vec2 ripUv = clamp(v_TexCoord + vec2(w1, w2) * texel * (0.45 * waterMask), vec2(0.0005, 0.0005), vec2(0.9995, 0.9995));
        vec3 ripCol = texture2D(u_Tex0, ripUv).rgb * u_Color.rgb;
        col = mix(col, ripCol, 0.65 * waterMask) + vec3(0.10, 0.24, 0.34) * (caustic * 0.24 * waterMask);
    }

    vec2 t1 = texel * 1.8;
    vec3 glow = vec3(0.0, 0.0, 0.0);
    glow += extractGlow(v_TexCoord + vec2( t1.x, 0.0), u_Color.rgb) * 0.25;
    glow += extractGlow(v_TexCoord + vec2(-t1.x, 0.0), u_Color.rgb) * 0.25;
    glow += extractGlow(v_TexCoord + vec2(0.0,  t1.y), u_Color.rgb) * 0.25;
    glow += extractGlow(v_TexCoord + vec2(0.0, -t1.y), u_Color.rgb) * 0.25;

    col = col + glow * 0.28;
    col = col / (vec3(1.0, 1.0, 1.0) + col * 0.06);

    gl_FragColor = vec4(clamp(col, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0)), base.a);
}

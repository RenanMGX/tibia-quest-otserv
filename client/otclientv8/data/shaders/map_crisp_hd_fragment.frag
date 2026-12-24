varying vec2 v_TexCoord;
uniform vec4 u_Color;
uniform sampler2D u_Tex0;
uniform vec2 u_Resolution;

void main()
{
    vec4 base = texture2D(u_Tex0, v_TexCoord) * u_Color;
    if (base.a < 0.01)
        discard;

    vec2 res = max(u_Resolution, vec2(800.0, 600.0));
    vec2 texel = vec2(0.85, 0.85) / res;

    vec3 n = texture2D(u_Tex0, clamp(v_TexCoord + vec2(0.0, -texel.y), vec2(0.0005, 0.0005), vec2(0.9995, 0.9995))).rgb * u_Color.rgb;
    vec3 s = texture2D(u_Tex0, clamp(v_TexCoord + vec2(0.0,  texel.y), vec2(0.0005, 0.0005), vec2(0.9995, 0.9995))).rgb * u_Color.rgb;
    vec3 e = texture2D(u_Tex0, clamp(v_TexCoord + vec2( texel.x, 0.0), vec2(0.0005, 0.0005), vec2(0.9995, 0.9995))).rgb * u_Color.rgb;
    vec3 w = texture2D(u_Tex0, clamp(v_TexCoord + vec2(-texel.x, 0.0), vec2(0.0005, 0.0005), vec2(0.9995, 0.9995))).rgb * u_Color.rgb;

    vec3 avg = (n + s + e + w) * 0.25;
    vec3 detail = clamp(base.rgb - avg, vec3(-0.08, -0.08, -0.08), vec3(0.08, 0.08, 0.08));
    vec3 crisp = clamp(base.rgb + detail * 0.44, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0));

    float luma = dot(crisp, vec3(0.299, 0.587, 0.114));
    crisp = mix(vec3(luma, luma, luma), crisp, 1.07);
    crisp = clamp(crisp, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0));

    gl_FragColor = vec4(crisp, base.a);
}

uniform mat4 u_Color;
varying vec2 v_TexCoord;
varying vec2 v_TexCoord2;
uniform sampler2D u_Tex0;
uniform float u_Time;

void main()
{
    gl_FragColor = texture2D(u_Tex0, v_TexCoord);
    vec4 texcolor = texture2D(u_Tex0, v_TexCoord2);
    if (texcolor.r > 0.9) {
        gl_FragColor *= texcolor.g > 0.9 ? u_Color[0] : u_Color[1];
    } else if (texcolor.g > 0.9) {
        gl_FragColor *= u_Color[2];
    } else if (texcolor.b > 0.9) {
        gl_FragColor *= u_Color[3];
    }
    if (gl_FragColor.a < 0.01)
        discard;

    float pulse = sin(u_Time * 2.6 + (v_TexCoord.y - v_TexCoord.x) * 20.0) * 0.5 + 0.5;
    float aura = pow(pulse, 2.5) * 0.22;
    gl_FragColor.rgb = clamp(gl_FragColor.rgb + vec3(0.42, 0.68, 1.0) * aura, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0));
}

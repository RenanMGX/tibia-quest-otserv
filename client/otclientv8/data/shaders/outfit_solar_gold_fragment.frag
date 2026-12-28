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

    float wave = sin((v_TexCoord.x + v_TexCoord.y) * 28.0 - u_Time * 3.0) * 0.5 + 0.5;
    float sheen = pow(wave, 3.0) * 0.24;
    gl_FragColor.rgb = clamp(gl_FragColor.rgb + vec3(1.0, 0.84, 0.38) * sheen, vec3(0.0, 0.0, 0.0), vec3(1.0, 1.0, 1.0));
}

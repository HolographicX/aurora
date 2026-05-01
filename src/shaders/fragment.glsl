varying vec2 vUv;
uniform float uTime;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);

    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));

    vec2 u = f * f * (3.0 - 2.0 * f);

    return mix(a, b, u.x)
         + (c - a)* u.y * (1.0 - u.x)
         + (d - b)* u.x * u.y;
}

void main() {
    vec2 uv = vUv;

    // Horizontal motion instead of vertical
    float n = noise(vec2(uv.x * 0.5 + uTime * 0.2, uv.y * 10.0));

    // Vertical curtain bands
    float bands = sin(uv.x * 20.0 + uTime * 2.0) * 0.5 + 0.5;

    float mask = smoothstep(0.3, 0.7, n) * bands;

    // Fade near horizon
    float heightFade = smoothstep(0.0, 0.4, uv.y);
    mask *= heightFade;

    // Colors
    vec3 green = vec3(0.1, 1.0, 0.4);
    vec3 purple = vec3(0.6, 0.2, 1.0);
    vec3 red = vec3(1.0, 0.2, 0.2);

    vec3 color = mix(purple, green, smoothstep(0.2, 0.6, uv.y));
    color = mix(color, red, smoothstep(0.7, 1.0, uv.y));

    float alpha = mask * 0.8;

    gl_FragColor = vec4(color * alpha, alpha);
}
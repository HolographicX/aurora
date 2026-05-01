varying vec2 vUv;
uniform float uTime;
varying vec3 vWorldPos;

// Simple hash noise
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
    vUv = uv;

    vec3 pos = position;

    float n = noise(vec2(pos.x * 0.05, uTime * 0.2));

    // Subtle deformation
    pos.y += n * 2.0;

    vec4 worldPos = modelMatrix * vec4(position, 1.0);
    vWorldPos = worldPos.xyz;



    gl_Position = projectionMatrix * modelViewMatrix * vec4(pos, 1.0);
}
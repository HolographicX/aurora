varying vec3 vWorldPos;
uniform float uTime;

// noise + fbm (same as before)
float hash(vec2 p){
    return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453123);
}

float noise(vec2 p){
    vec2 i = floor(p);
    vec2 f = fract(p);

    float a = hash(i);
    float b = hash(i + vec2(1.0,0.0));
    float c = hash(i + vec2(0.0,1.0));
    float d = hash(i + vec2(1.0,1.0));

    vec2 u = f*f*(3.0-2.0*f);

    return mix(a,b,u.x)
        + (c-a)*u.y*(1.0-u.x)
        + (d-b)*u.x*u.y;
}

float fbm(vec2 p){
    float v = 0.0;
    float a = 0.5;

    for(int i=0;i<4;i++){
        v += a * noise(p);
        p *= 2.0;
        a *= 0.5;
    }
    return v;
}

void main(){

    vec3 p = normalize(vWorldPos);

    // magnetic distortion
    float field = fbm(vec2(p.x * 1.5, p.y * 8.0));
    p.x += field * 0.05;
    p.y += field * 0.02;

    // flow field
    vec2 flow = vec2(
        fbm(vec2(p.x * 1.5 + uTime * 0.2, p.y * 0.5)),
        fbm(vec2(p.y * 2.0, uTime * 0.1)) * 0.3
    );

    vec2 coords = vec2(
        p.x * 6.0,   // vertical bands
        p.y * 2.0    //  continuity
    ) + flow * vec2(0.3, 0.15);

    float mask = 0.0;

    // layered depth
    for(int i=0;i<3;i++){
        float fi = float(i);

        float scale = 1.0 + fi * 0.5;
        float speed = 0.1 + fi * 0.05;

        float layer = fbm(vec2(
            coords.x * scale + uTime * speed,
            coords.y * scale
        ));

        layer = smoothstep(0.4, 0.75, layer);
        mask += layer * (0.6 - fi * 0.15);
    }

    // spikes
    float spikes = pow(fbm(coords * 2.0 + uTime * 0.5), 3.0);
    mask += spikes * 0.6;

    // height fade
    float heightFade = smoothstep(-0.2, 0.7, p.y);
    heightFade = max(heightFade, 0.2);
    mask *= heightFade;

    // color
    vec3 green  = vec3(0.1,1.0,0.4);
    vec3 purple = vec3(0.6,0.2,1.0);
    vec3 red    = vec3(1.0,0.3,0.2);
    
    float h = p.y * 0.5 + 0.5;
    h = clamp(h, 0.0, 1.0);

    // center aurora band bias
    float auroraBand = smoothstep(0.1, 0.9, mask);

    vec3 color = green;

    // green strongest in active regions
    color = mix(color, green, auroraBand);

    // purple in mid-high transitions
    color = mix(color, purple, smoothstep(0.4, 0.7, h) * 0.8);

    // red in upper thin air
    color = mix(color, red, smoothstep(0.7, 1.0, h) * 0.9);
    
    float alpha = mask * 1.2;

    // sky glow
    vec3 sky = vec3(0.0);
    sky += color * mask * 0.3;
    sky += vec3(0.01,0.02,0.04)*(1.0 - p.y);

    vec3 finalColor = sky + color * alpha;

    gl_FragColor = vec4(finalColor, 1.0);
}
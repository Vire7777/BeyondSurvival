shader_type canvas_item;
render_mode unshaded;

uniform float left_shade = 0.82;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float dust(vec2 uv, float scale, float time, float speed) {
    vec2 p = uv * scale + vec2(-time * speed * 0.18, -time * speed);
    vec2 id = floor(p);
    vec2 f = fract(p);
    vec2 seed = vec2(hash(id), hash(id + vec2(43.2, 6.7)));
    float r = length(f - (seed * 0.65 + 0.175));
    return (1.0 - smoothstep(0.018, 0.068, r)) * step(0.72, hash(id + vec2(5.1, 3.8)));
}

void fragment() {
    vec2 p = UV;
    float left = left_shade * (1.0 - smoothstep(0.12, 0.72, p.x));
    float edge = smoothstep(0.15, 0.76, length((p - vec2(0.55, 0.5)) * vec2(0.85, 1.0)));
    float dim = clamp(0.19 + left + edge * 0.27, 0.0, 0.95);
    float ash = (dust(p * vec2(1.7, 1.0), 43.0, TIME, 0.41) * 0.22 + dust(p * vec2(1.7, 1.0), 25.0, TIME, 0.64) * 0.15) * smoothstep(0.05, 0.55, p.x);
    float a = dim + ash * (1.0 - dim);
    vec3 c = mix(vec3(0.025, 0.018, 0.013), vec3(0.65, 0.60, 0.53), ash / max(a, 0.001));
    COLOR = vec4(c, a);
}

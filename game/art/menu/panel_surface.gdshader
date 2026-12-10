shader_type canvas_item;
render_mode unshaded;

uniform bool paper = false;

float hash(vec2 p) {
	return fract(sin(dot(mod(p, 289.0), vec2(127.1, 311.7))) * 43758.5453);
}

float mottling(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 position = FRAGCOORD.xy;
	float grain = hash(floor(position));
	float stains = mottling(position / 45.0);
	float detail = mottling(position / 7.0);
	vec2 inset = min(UV, 1.0 - UV);
	float edge = 1.0 - smoothstep(0.0, 0.14, min(inset.x, inset.y));
	vec3 color;
	if (paper) {
		color = vec3(0.90, 0.82, 0.65) - vec3(0.27, 0.23, 0.16) * (0.36 * edge + 0.38 * stains);
		color += vec3(grain * 0.055 + detail * 0.045 - 0.045);
	} else {
		color = vec3(0.079, 0.061, 0.047) + vec3(0.074, 0.054, 0.037) * (stains * 0.53 + detail * 0.47);
		color += vec3((grain - 0.5) * 0.029 - edge * 0.019);
	}
	COLOR = vec4(color, 1.0);
}

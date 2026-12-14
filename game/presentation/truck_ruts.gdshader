shader_type canvas_item;
render_mode unshaded;

uniform float length_cells = 1.0;
uniform float driveway_gauge = 0.24;
uniform float road_gauge = 0.29;
uniform float wear = 0.6;
uniform vec2 fresh_range = vec2(-1.0, -1.0);
uniform sampler2D ash : filter_linear_mipmap, repeat_enable;
varying vec2 world_point;

void vertex() {
	world_point = VERTEX;
}

void fragment() {
	float along = UV.x;
	float across = UV.y;
	float gauge = mix(driveway_gauge, road_gauge, smoothstep(0.2, 1.05, along));
	float edge = min(smoothstep(0.0, 0.28, along), smoothstep(0.0, 1.25, length_cells - along));
	float variation = texture(ash, world_point / 93.0).r;
	float patches = texture(ash, world_point / 350.0 + vec2(0.27,0.12)).r;
	float wheel = abs(across) - gauge * 0.5;
	float scallop = (variation - 0.48) * 0.06 + sin(along * 121.0 + across * 19.0) * 0.004;
	float groove = 1.0 - smoothstep(0.015, 0.048, abs(wheel + scallop));
	float tread = 1.0 - smoothstep(0.36, 0.50, abs(fract(along / 0.068 + abs(wheel) * 5.2 + step(0.0, across) * 0.27) - 0.5));
	float shoulder = smoothstep(0.023, 0.038, wheel) * (1.0 - smoothstep(0.045, 0.067, wheel));
	float sweep = 1.0 - smoothstep(gauge * 0.5, gauge * 0.5 + 0.102, abs(across));
	float fresh = step(fresh_range.x, along) * step(along, fresh_range.y);
	float depth = clamp(wear + fresh * 0.17, 0.0, 1.0);
	float broken_ash = smoothstep(0.28, 0.56, variation);
	float compressed = groove * (0.17 + smoothstep(0.30, 0.58, patches) * 0.15 + tread * (0.10 + broken_ash * 0.23));
	float piled_ash = shoulder * (0.12 + broken_ash * 0.16);
	vec3 dark_ash = vec3(0.285, 0.256, 0.251) + variation * 0.085;
	vec3 light_ash = vec3(0.69, 0.61, 0.58);
	vec3 tint = mix(dark_ash, light_ash, piled_ash / max(0.001, compressed + piled_ash + sweep * 0.10));
	COLOR = vec4(tint, edge * depth * (compressed + piled_ash + sweep * 0.10));
}

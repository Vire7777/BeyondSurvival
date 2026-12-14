shader_type canvas_item;
render_mode unshaded;

uniform float ash_age;
varying vec4 stamp;

void vertex() {
	stamp = INSTANCE_CUSTOM;
}

void fragment() {
	// Two bytes preserve the timestamp in the Compatibility renderer.
	vec2 time_bytes = round(stamp.rg * 255.0);
	float birth = time_bytes.x + time_bytes.y / 256.0;
	float age = mod(ash_age - birth + 256.0, 256.0);
	float fade = pow(clamp(1.0 - age / 12.0, 0.0, 1.0), 1.65);
	vec2 toe = (UV - vec2(0.52, 0.32)) / vec2(0.38, 0.28);
	vec2 heel = (UV - vec2(0.47, 0.72)) / vec2(0.25, 0.19);
	float shape = min(length(toe), length(heel));
	float sole = 1.0 - smoothstep(0.67, 1.07, shape);
	float rim = smoothstep(0.60, 0.83, shape) * (1.0 - smoothstep(0.86, 1.12, shape));
	vec3 compacted = vec3(0.28, 0.25, 0.231);
	vec3 displaced = vec3(0.65, 0.60, 0.55);
	COLOR = vec4(mix(compacted, displaced, rim * 0.52), sole * fade * stamp.b * stamp.a);
}

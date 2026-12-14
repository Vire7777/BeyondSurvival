shader_type canvas_item;
render_mode unshaded;

uniform sampler2D ash : filter_linear_mipmap, repeat_enable;

void fragment() {
	vec3 old_ground = texture(TEXTURE, UV).rgb;
	vec2 surface_uv = UV * vec2(8.7, 5.8);
	vec2 tile = 1.0 - abs(fract(surface_uv * 0.5) * 2.0 - 1.0);
	vec3 surface = texture(ash, tile).rgb;
	float old_value = dot(old_ground, vec3(0.299, 0.587, 0.114));
	float scorch = clamp((old_value - 0.38) * 0.38, -0.11, 0.045);
	COLOR = vec4(surface + vec3(0.033, 0.038, 0.036) + scorch, 1.0);
}

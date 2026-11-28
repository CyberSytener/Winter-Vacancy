shader_type canvas_item;

void fragment() {
	vec4 sample_color = texture(TEXTURE, UV);
	float lightest_background = min(min(sample_color.r, sample_color.g), sample_color.b);
	float shape = 1.0 - smoothstep(0.86, 0.93, lightest_background);
	COLOR = vec4(sample_color.rgb, sample_color.a * shape);
}

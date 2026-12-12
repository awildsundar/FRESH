shader_type spatial;
render_mode unshaded, depth_draw_never, depth_test_disabled, fog_disabled;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform vec3 tint_color : source_color = vec3(1.0, 0.85, 0.7);
uniform float tint_strength : hint_range(0.0, 1.0) = 0.5;

void vertex() {
	// Lock the quad in clip space so it always covers the full screen
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

void fragment() {
	vec3 screen_col = texture(screen_texture, SCREEN_UV).rgb;
	vec3 tinted = screen_col * tint_color;
	ALBEDO = mix(screen_col, tinted, tint_strength);
}

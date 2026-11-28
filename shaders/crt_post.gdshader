shader_type canvas_item;
// Мягкий CRT: лёгкая бочка, чуть хроматики, едва заметные scanlines, виньетка.

uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform float curvature : hint_range(0.0, 0.2) = 0.025;
uniform float aberration : hint_range(0.0, 0.005) = 0.0007;
uniform float scanline_strength : hint_range(0.0, 0.5) = 0.04;
uniform float scanline_count = 360.0;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.22;

vec2 warp(vec2 uv) {
	vec2 c = uv * 2.0 - 1.0;
	c += c * dot(c, c) * curvature;
	return c * 0.5 + 0.5;
}

void fragment() {
	vec2 uv = warp(SCREEN_UV);
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		vec3 col;
		col.r = texture(screen_tex, uv + vec2(aberration, 0.0)).r;
		col.g = texture(screen_tex, uv).g;
		col.b = texture(screen_tex, uv - vec2(aberration, 0.0)).b;
		float scan = 1.0 - scanline_strength * (0.5 + 0.5 * sin(uv.y * scanline_count * 6.28318));
		float vig = 1.0 - vignette_strength * pow(length(SCREEN_UV - 0.5) * 1.4, 2.0);
		COLOR = vec4(col * scan * vig, 1.0);
	}
}

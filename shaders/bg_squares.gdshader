shader_type canvas_item;

uniform vec2 screen_size = vec2(640.0, 360.0);
uniform vec4 field_rect = vec4(16.0, 16.0, 608.0, 328.0);
uniform vec4 bg_color : source_color = vec4(0.11, 0.11, 0.31, 1.0);
uniform vec4 dot_color : source_color = vec4(0.07, 0.07, 0.21, 1.0);
uniform vec4 square_color : source_color = vec4(0.55, 0.55, 1.0, 1.0);
uniform float square_alpha : hint_range(0.0, 0.5) = 0.08;
uniform float square_scale = 1.0;
uniform float drift_speed = 3.0;
uniform float cell = 32.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 px = floor(UV * screen_size);
	vec3 col = bg_color.rgb;

	// парящие квадраты, 2 слоя
	float a = 0.0;
	for (int layer = 0; layer < 2; layer++) {
		float fl = float(layer);
		float cs = 72.0 + fl * 56.0;
		vec2 p = px + vec2(TIME * drift_speed * (1.0 - fl * 0.4), TIME * drift_speed * 0.6);
		vec2 id = floor(p / cs);
		vec2 local = (p / cs - id) * cs - cs * 0.5;
		float h1 = hash(id + fl * 17.0);
		float h2 = hash(id * 1.7 + 3.1 + fl);
		float h3 = hash(id * 2.3 + 9.7 + fl);
		float size = mix(5.0, 15.0, h1) * square_scale;
		float lim = max(cs * 0.5 - size * 1.45 - 1.0, 0.0);
		vec2 q = local - (vec2(h2, h3) - 0.5) * 2.0 * lim;
		float ang = h2 * 6.2831 + TIME * (h3 - 0.5) * 0.3;
		q = mat2(vec2(cos(ang), sin(ang)), vec2(-sin(ang), cos(ang))) * q;
		float inside = step(max(abs(q.x), abs(q.y)), size) * step(0.4, h1);
		a = max(a, inside * mix(0.5, 1.0, h3) * square_alpha);
	}
	col = mix(col, square_color.rgb, a);

	// ромбики сетки внутри поля
	vec2 fp = px - field_rect.xy;
	if (fp.x >= 0.0 && fp.y >= 0.0 && fp.x < field_rect.z && fp.y < field_rect.w) {
		vec2 c = mod(fp, cell) - cell * 0.5 + 0.5;
		if (abs(c.x) + abs(c.y) <= 2.0) {
			col = dot_color.rgb;
		}
	}
	COLOR = vec4(col, 1.0);
}

shader_type canvas_item;
// Экранная пикселизация. ColorRect на весь экран в CanvasLayer НИЖЕ CRT-слоя.
// Всё, что лежит под этим слоем (поле, объекты, дерево, текст), превращается в крупные пиксели.
// pixel_size считается в пикселях базового разрешения 640x360: 1 = родное, 2 = вдвое крупнее.
// Работает и при letterbox / нецелом масштабе окна (сетка привязана к ColorRect, а не к окну).

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec2 base_size = vec2(640.0, 360.0);
uniform float pixel_size : hint_range(1.0, 8.0) = 1.0;
uniform int color_steps : hint_range(0, 64) = 0;   // 0 = без постеризации
uniform float dither : hint_range(0.0, 1.0) = 0.0; // дизеринг Байера при постеризации

const int BAYER[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);

float bayer4(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	return float(BAYER[y * 4 + x]) / 16.0;
}

void fragment() {
	vec2 cells = base_size / pixel_size;
	vec2 cell_id = floor(UV * cells);
	vec2 snapped_uv = (cell_id + 0.5) / cells;
	vec2 d = snapped_uv - UV;
	// перевод сдвига из UV ColorRect в SCREEN_UV через производные
	vec2 k = vec2(max(abs(dFdx(UV.x)), 1e-6), max(abs(dFdy(UV.y)), 1e-6));
	vec2 suv = SCREEN_UV + d * SCREEN_PIXEL_SIZE / k;
	vec3 col = texture(screen_tex, suv).rgb;
	if (color_steps > 0) {
		float s = float(color_steps);
		col += (bayer4(cell_id) - 0.5) * dither / s;
		col = floor(col * s + 0.5) / s;
	}
	COLOR = vec4(col, 1.0);
}

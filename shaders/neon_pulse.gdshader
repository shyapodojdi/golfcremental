shader_type canvas_item;
// Вешается на любой нод, который рисует неон (мяч, лунка, бамперы).
// Умножает цвет в HDR (>1.0) -> Glow из WorldEnvironment даёт свечение.

uniform float intensity : hint_range(1.0, 4.0) = 1.2;
uniform float pulse_speed = 3.0;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.08;

void fragment() {
	float p = 1.0 + sin(TIME * pulse_speed) * pulse_amount;
	COLOR.rgb *= intensity * p;
}

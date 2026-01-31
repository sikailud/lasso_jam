shader_type canvas_item;

uniform float scroll_speed : hint_range(-5.0, 5.0) = -3.0;
uniform vec4 color_1 : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 color_2 : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float stripe_width : hint_range(0.1, 2.0) = 0.4;
uniform float twist_amount : hint_range(0.0, 10.0) = 1.6;

void fragment() {
  float pos = UV.x * 5.0;
  float scroll = TIME * scroll_speed;
  float pattern = pos * twist_amount + scroll;
  float stripe = sin(pattern * 6.28318) * 0.5 + 0.5;
  vec4 rope_color = mix(color_1, color_2, step(stripe_width, fract(stripe)));
  float edge = smoothstep(0.0, 0.2, UV.y) * smoothstep(1.0, 0.8, UV.y);
  rope_color.rgb *= 0.7 + edge * 0.3;
  COLOR = rope_color;
}

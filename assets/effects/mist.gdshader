shader_type canvas_item;
void fragment() {
	vec2 uv = vec2(fract(UV.x + TIME * 0.009), UV.y);
	COLOR = texture(TEXTURE, uv);
	COLOR.a *= smoothstep(0.0, 0.45, UV.y) * (1.0 - smoothstep(0.55, 1.0, UV.y));
}

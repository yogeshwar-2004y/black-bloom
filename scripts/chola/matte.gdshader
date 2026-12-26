shader_type canvas_item;

// Some movement frames have a residual light matte on translucent pixels.
void fragment() {
	vec3 raw = texture(TEXTURE, UV).rgb;
	COLOR.a *= 1.0 - smoothstep(0.79, 0.92, min(raw.r, min(raw.g,raw.b)));
}

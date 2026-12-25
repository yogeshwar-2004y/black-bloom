shader_type canvas_item;
varying vec4 ink;
void vertex(){
	ink = COLOR;
}
void fragment(){
	vec4 texel = texture(TEXTURE, UV);
	// Suppress the pale paper matte on the illustrated tree sheet.
	if (TEXTURE_PIXEL_SIZE.x < 0.01) {
		texel.a *= 1.0 - smoothstep(0.54,0.80,min(texel.r,min(texel.g,texel.b)));
	}
	COLOR = texel * ink;
}

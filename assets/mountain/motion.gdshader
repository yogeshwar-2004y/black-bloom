shader_type canvas_item;
void fragment(){
	if (textureSize(TEXTURE,0).x>600) {
		vec3 c=texture(TEXTURE,UV).rgb;
		COLOR.a*=1.-smoothstep(.73,.94,min(c.r,min(c.g,c.b)));
	}
}

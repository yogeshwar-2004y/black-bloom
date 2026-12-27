shader_type canvas_item;
uniform float breeze;
void vertex(){
	VERTEX.x+=breeze*sin(TIME*1.9+VERTEX.x*.01)*clamp(-VERTEX.y*.005,0.,1.);
}
void fragment(){
	vec4 src=texture(TEXTURE,UV);
	float warmth=src.r-src.b;
	float matte=1.-smoothstep(.15,.32,abs(warmth));
	COLOR.a*=1.-smoothstep(.42,.71,src.b)*matte;
}

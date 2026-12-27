shader_type canvas_item;
// Local moonlight along the opaque edge. Keep the original art and trail alpha.
uniform bool fight_light = false;
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
	vec4 tex = texture(TEXTURE,UV);
	if (fight_light) {
		vec2 d = vec2(length(dFdx(UV)),length(dFdy(UV))) * 3.4;
		float around = min(min(texture(TEXTURE,UV+vec2(d.x,0)).a,texture(TEXTURE,UV-vec2(d.x,0)).a),
			min(texture(TEXTURE,UV+vec2(0,d.y)).a,texture(TEXTURE,UV-vec2(0,d.y)).a));
		float edge = smoothstep(0.08,0.88,tex.a-around);
		vec3 lit = tex.rgb * 1.16 + vec3(.026,.045,.062);
		COLOR = vec4(mix(lit,vec3(.62,.98,1.),edge*.93),tex.a) * tint;
	}
}

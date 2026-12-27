shader_type canvas_item;
uniform float seed;
uniform float depth;
uniform vec2 uv_bounds;
varying vec4 modulate_tint;
void vertex(){ modulate_tint = COLOR; }
void fragment() {
	float t = (UV.y - uv_bounds.x) / (uv_bounds.y - uv_bounds.x);
	float edge = smoothstep(0.26, 0.93, t);
	float a = UV.x * 13.0 + seed;
	float fold = sin(a)*0.42 + sin(a*2.1+seed)*0.28 + sin(a*0.43)*0.3;
	vec2 uv = UV;
	uv.y += (uv_bounds.y-uv_bounds.x)*edge*fold*depth;
	vec4 rock = texture(TEXTURE, clamp(uv, vec2(0.,uv_bounds.x),vec2(1.,uv_bounds.y)));
	rock.a *= 1.0-smoothstep(0.985,1.0,(uv.y-uv_bounds.x)/(uv_bounds.y-uv_bounds.x));
	rock.rgb *= mix(vec3(1.),vec3(.64,.72,.83)+fold*.21,edge);
	COLOR = rock * modulate_tint;
}

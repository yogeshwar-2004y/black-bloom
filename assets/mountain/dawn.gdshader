shader_type canvas_item;
uniform float clock;
uniform float gale;
void fragment(){
	vec2 p=UV;
	float u=p.x+0.38*p.y+0.016*sin(clock*0.32);
	float beams=pow(.5+.27*cos(29.*u)+.23*cos(47.*u),3.);
	float mist=smoothstep(.3,.97,p.y+.06*sin(14.*p.x+clock*.45)+.025*cos(p.x*24.-clock*.72));
	float edge=smoothstep(.34,.75,length(p-.5));
	vec3 light=mix(vec3(1.,.88,.57),vec3(.53,.88,.97),gale);
	float alpha=beams*.14*(1.-p.y)+mist*.17;
	COLOR=vec4(mix(light,vec3(.025,.047,.085),edge),alpha+edge*.48);
}

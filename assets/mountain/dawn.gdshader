shader_type canvas_item;
uniform sampler2D landscape : hint_screen_texture, repeat_disable, filter_linear;
uniform float clock;
uniform float gale;
uniform float falls;
uniform float surface;
uniform float shrine;
uniform vec3 grade = vec3(1.);
void fragment(){
	vec2 p=SCREEN_UV;
	float t=clock;
	float u=p.x+.38*p.y+.016*sin(t*.32);
	float rays=pow(max(0.,.5+.27*cos(29.*u)+.23*cos(47.*u)),3.);
	float haze=smoothstep(.38,.96,p.y+.08*sin(14.*p.x+t*.45)+.025*cos(p.x*24.-t*.72));
	float edge=smoothstep(.33,.76,length(p-.5));
	vec2 q=p;
	q.x+=gale*.003*sin(47.*p.y-4.*t)*sin(16.*p.x+t);
	vec3 scene=texture(landscape,q).rgb;
	if(falls>0.){
		float white=smoothstep(.55,.88,min(scene.g,scene.b));
		float ribbons=sin(430.*p.x+sin(75.*p.y-9.*t))*sin(81.*p.y-12.*t+5.*cos(183.*p.x));
		scene+=white*falls*(.035*ribbons+.035*sin(118.*p.y-17.*t));
		float depth=p.y-surface;
		float ripples=sin(p.y*240.+4.*t+sin(p.x*42.+t))*cos(p.y*107.-t*3.);
		vec2 mirrored=vec2(p.x+.009*ripples,surface-depth*.64+.013*ripples);
		vec3 water=mix(texture(landscape,mirrored).rgb,vec3(.025,.23,.28),.36+depth*.9);
		water+=vec3(.43,.79,.87)*smoothstep(.75,1.,ripples)*.4;
		scene=mix(scene,water,falls*smoothstep(-.004,.006,depth+.002*ripples));
		scene+=falls*.15*exp(-abs(depth+.045*sin(p.x*15.+t))*17.);
	}
	vec3 glow=mix(vec3(1.,.86,.55),vec3(.47,.79,1.),gale);
	scene+=glow*(rays*.15*(1.-p.y)+.1*haze);
	scene+=shrine*vec3(.24,.103,.035)*exp(-5.*length(p-vec2(.59,.52)))*(.88+.12*sin(t*3.));
	COLOR=vec4(scene*grade*(1.-edge*.4),1.);
}

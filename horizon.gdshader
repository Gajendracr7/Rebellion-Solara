shader_type sky;
uniform float daylight=1.0;
uniform float storm=0.0;
uniform float altitude=0.13;
void sky(){
 vec3 d=EYEDIR;
 float h=max(d.y,0.);
 float r=distance(normalize(vec3(-.04,altitude,-1.)),d);
 vec3 top=mix(vec3(.27,.21,.48),vec3(.065,.37,.69),smoothstep(.1,.55,altitude));
 vec3 base=mix(vec3(1.,.58,.38),vec3(.96,.87,.73),smoothstep(.1,.55,altitude));
 vec3 col=mix(base,top,1.-exp(-h*6.4));
 col+=vec3(1.,.53,.18)*(.052/(.08+r)+1.4*(1.-smoothstep(.055,.057,r)));
 col=mix(vec3(.035,.045,.13)+.1*exp(-h*6.),col,daylight);
 COLOR=mix(col,vec3(.35,.42,.51)*(.25+.75*daylight),storm*.82);
}

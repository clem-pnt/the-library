shader_type canvas_item;
render_mode unshaded;
uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform float gain = 1.;
uniform float grain = .022;
uniform float threat = 0.;
uniform vec3 tear = vec3(0.);
void fragment() {
 vec2 uv=SCREEN_UV;
 vec2 p=uv-.5;
 float rim=smoothstep(.07,.55,dot(p,p));
 if(tear.z>0.){
  vec2 q=(uv-tear.xy)*vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,.56);
  float mask=1.-smoothstep(.028,.28,length(q));
  float wave=sin(q.y*154.+TIME*4.)+.4*sin(q.y*511.-TIME*5.);
  uv.x+=.014*wave*mask*tear.z;
 }
 vec3 base=texture(screen,uv).rgb;
 float luma=dot(base,vec3(.2126,.7152,.0722));
 vec3 grade=mix(base,vec3(luma),.13);
 grade*=mix(vec3(.74,.97,1.08),vec3(1.11,1.,.88),smoothstep(.07,.72,luma));
 grade=(grade-.16)*1.10+.16;
 float n=fract(52.982*fract(dot(FRAGCOORD.xy+floor(TIME*19.),vec2(.06711056,.00583715))));
 grade=grade*gain*(1.-rim*(.68+threat*.24))+(n-.5)*grain+vec3(.01,.014,.017);
 grade.r+=rim*threat*.22;
 COLOR=vec4(grade,1.);
}

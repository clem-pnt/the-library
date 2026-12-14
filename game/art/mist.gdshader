shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, depth_test_disabled, fog_disabled, shadows_disabled;
uniform sampler2D depth_map : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 tint : source_color;
uniform float density = 0.045;
// Integrate radial density 1-r² between camera, sphere entry and the first opaque surface.
void fragment(){
 vec3 ndc=vec3(SCREEN_UV,textureLod(depth_map,SCREEN_UV,0.).x)*2.-1.;
 vec4 surface=INV_PROJECTION_MATRIX*vec4(ndc,1.);
 vec3 p=surface.xyz/surface.w;
 mat4 inv_modelview=inverse(VIEW_MATRIX*MODEL_MATRIX);
 vec3 origin=inv_modelview[3].xyz;
 vec3 path=mat3(inv_modelview)*p;
 vec3 dir=normalize(path);
 float m=dot(-origin,dir);
 vec3 offset=origin+dir*m;
 float h2=max(0.,1.-dot(offset,offset));
 float h=sqrt(h2);
 float a=clamp(-m,-h,h);
 float b=clamp(length(path)-m,-h,h);
 float value=h2*(b-a)-(b*b*b-a*a*a)/3.;
 ALBEDO=tint;
 ALPHA=max(0.,density*value);
}

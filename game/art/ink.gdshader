shader_type spatial;
render_mode unshaded;
varying vec3 local;
void vertex() {
 local=VERTEX+MODEL_MATRIX[3].xyz;
 VERTEX.x+=.012*sin(local.y*9.+TIME*2.7+local.z);
}
void fragment() {
 float seam=sin(local.x*320.+local.z*15.+sin(local.y*4.+TIME*1.2));
 float scratches=pow(abs(seam),32.)*(.5+.5*sin(local.y*34.-TIME*3.));
 ALBEDO=vec3(.001,.002,.003)+vec3(.053,.081,.102)*scratches;
}

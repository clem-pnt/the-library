shader_type spatial;
uniform sampler2D finish_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bounce : filter_linear, repeat_disable;
uniform vec2 repeat_uv;
varying vec2 plan;
void vertex(){
 plan=(MODEL_MATRIX*vec4(VERTEX,1.)).xz/vec2(16.,24.)+.5;
}
void fragment(){
 ALBEDO=texture(finish_map,UV*repeat_uv).rgb;
 ROUGHNESS=.72;
 EMISSION=ALBEDO*texture(bounce,plan).rgb*.64;
}

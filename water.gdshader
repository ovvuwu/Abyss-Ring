shader_type canvas_item;
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
 vec2 coord=UV;
 float depth=smoothstep(0.855,0.97,coord.y);
 coord.x+=depth*(sin(coord.y*220.0+TIME*2.0)+0.4*sin(coord.y*360.0-TIME*3.2))*0.002;
 COLOR=texture(TEXTURE,coord)*tint;
}

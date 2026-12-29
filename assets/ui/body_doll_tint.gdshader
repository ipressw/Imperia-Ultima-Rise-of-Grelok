shader_type canvas_item;

uniform vec4 head_tint : source_color = vec4(0.45, 0.78, 0.42, 1.0);
uniform vec4 torso_tint : source_color = vec4(0.45, 0.78, 0.42, 1.0);
uniform vec4 larm_tint : source_color = vec4(0.45, 0.78, 0.42, 1.0);
uniform vec4 rarm_tint : source_color = vec4(0.45, 0.78, 0.42, 1.0);
uniform vec4 lleg_tint : source_color = vec4(0.45, 0.78, 0.42, 1.0);
uniform vec4 rleg_tint : source_color = vec4(0.45, 0.78, 0.42, 1.0);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	vec3 tint = torso_tint.rgb;
	if (UV.y < 0.20) {
		tint = head_tint.rgb;
	} else if (UV.y < 0.54) {
		if (UV.x < 0.34) {
			tint = larm_tint.rgb;
		} else if (UV.x > 0.66) {
			tint = rarm_tint.rgb;
		}
	} else if (UV.x < 0.50) {
		tint = lleg_tint.rgb;
	} else {
		tint = rleg_tint.rgb;
	}
	COLOR = vec4(tex.rgb * tint, tex.a);
}

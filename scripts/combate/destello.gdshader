shader_type canvas_item;
// Tiñe el sprite de un color sólido (blanco al recibir un golpe, verde al curarse...).

uniform float destello : hint_range(0.0, 1.0) = 0.0;
uniform vec4 color_destello : source_color = vec4(1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	c.rgb = mix(c.rgb, color_destello.rgb, destello);
	COLOR = c;
}

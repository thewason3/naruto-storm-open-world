shader_type spatial;
render_mode unshaded;

void fragment() {
	float edge = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec2 p = NORMAL.xy;
	float r = length(p);
	float angle = atan(p.y, p.x + 0.0001);
	float curl = angle * 4.0 + r * 17.0 - TIME * 14.0;
	float flow = sin(curl + 1.4 * sin(3.0 * angle - TIME * 7.0 + r * 9.0));
	float fine = sin(6.0 * angle - r * 31.0 + TIME * 10.0);
	float light = 0.42 * smoothstep(0.55, 1.0, flow) + 0.22 * smoothstep(0.86, 1.0, fine);
	light += pow(edge, 6.0) + 0.82 * pow(1.0-edge, 2.0);
	ALBEDO = mix(vec3(0.018, 0.32, 1.0), vec3(0.78, 1.0, 1.0), clamp(light, 0.0, 1.0));
}

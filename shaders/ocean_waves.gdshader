shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

group_uniforms Colori;
uniform vec3 deep_color : source_color = vec3(0.03, 0.12, 0.22);
uniform vec3 shallow_color : source_color = vec3(0.06, 0.34, 0.38);
uniform vec3 sunset_tint : source_color = vec3(0.95, 0.42, 0.38);
uniform vec3 foam_color : source_color = vec3(0.95, 0.88, 0.85);

group_uniforms Onde;
uniform float wave_speed : hint_range(0.0, 5.0) = 1.25;
uniform float wave_scale : hint_range(0.01, 2.0) = 0.22;
uniform float wave_height : hint_range(0.0, 2.0) = 0.38;
uniform float shore_x = 22.0;

varying vec3 v_world_pos;
varying float v_crest;

vec3 eval_wave(vec2 pos, vec2 dir, float freq, float amp, float speed, float t) {
	vec2 d = normalize(dir);
	float phase = dot(pos, d) * freq + t * speed;
	float s = sin(phase);
	float c = cos(phase);
	return vec3(s * amp, c * amp * freq * d.x, c * amp * freq * d.y);
}

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * wave_speed;

	vec3 w1 = eval_wave(world.xz, vec2(-1.0, 0.25), wave_scale * 1.0, wave_height * 0.55, 1.2, t);
	vec3 w2 = eval_wave(world.xz, vec2(-0.7, -0.65), wave_scale * 1.6, wave_height * 0.28, 1.7, t);
	vec3 w3 = eval_wave(world.xz, vec2(-0.4, 0.90), wave_scale * 2.8, wave_height * 0.14, 2.3, t);
	vec3 w4 = eval_wave(world.xz, vec2(0.30, -0.95), wave_scale * 4.5, wave_height * 0.06, 3.1, t);

	vec3 total = w1 + w2 + w3 + w4;

	float shore_dist = max(world.x - shore_x, 0.0);
	float shore_damp = smoothstep(0.0, 12.0, shore_dist);

	VERTEX.y += total.x * shore_damp;

	vec3 tangent = vec3(1.0, total.y * shore_damp, 0.0);
	vec3 binormal = vec3(0.0, total.z * shore_damp, 1.0);
	NORMAL = normalize(cross(binormal, tangent));

	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_crest = smoothstep(wave_height * 0.35, wave_height * 0.95, total.x);
}

void fragment() {
	float shore_dist = max(v_world_pos.x - shore_x, 0.0);
	float depth_factor = smoothstep(0.0, 35.0, shore_dist);
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);

	vec3 water_col = mix(shallow_color, deep_color, depth_factor);
	water_col = mix(water_col, sunset_tint, fresnel * 0.55);

	float shore_wave = sin(v_world_pos.z * 0.35 + TIME * 2.0) * 0.8;
	float shore_foam = 1.0 - smoothstep(0.0, 2.4 + shore_wave, shore_dist);
	float foam_mask = clamp(shore_foam * 0.85 + v_crest * 0.25, 0.0, 1.0);

	ALBEDO = mix(water_col, foam_color, foam_mask);
	ROUGHNESS = mix(0.07, 0.55, foam_mask);
	METALLIC = mix(0.15, 0.0, foam_mask);
	SPECULAR = 0.85;
}

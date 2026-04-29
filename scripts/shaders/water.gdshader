shader_type spatial;

render_mode specular_toon;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D DEPTH_TEXTURE : hint_depth_texture;
uniform float refraction_strength : hint_range(0.0, 0.1) = 0.1;
uniform float height_scale = 0.1;
uniform sampler2D noise;
uniform float noise_scale = 0.1;
uniform vec4 color: source_color = vec4(0.1, 0.3, 0.5, 0.8);
uniform float metallic: hint_range(0.0, 1.0) = 0.0;
uniform float roughness: hint_range(0.0, 1.0) = 0.01;
uniform float rim: hint_range(0.0, 1.0) = 0.2;
uniform float foam_width = 0.1;

varying vec2 texture_pos;

float wave(vec2 pos, float scale_xz, float scale_y, float pointiness) {
	vec2 new_pos = pos + (texture(noise, pos).x - 0.5);
	vec2 wave = abs(sin(scale_xz * new_pos));
	return pow(1.0 - pow(wave.x * wave.y, 0.65), pointiness) * scale_y;
}

float get_height(vec2 pos, float time) {
	float h = wave(pos + time * 0.05, 2.0, 0.5, 1.0);
	h += wave(pos - time * 0.01, 8.0, 0.2, 4.0);
	h += wave(pos - time * 0.15, 0.2, 1, 0.5);
	h += wave(vec2(pos.y - time * 0.01, pos.x + time * 0.01), 1, 0.5, 2.0);
	h += wave(vec2(pos.y + time * 0.01, pos.x - time * 0.01), 1, 0.5, 2.0);
	return h * height_scale;
}

void vertex() {
	// Called for every vertex the material is visible on.
	vec2 world_pos = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xz;
	texture_pos = VERTEX.xz * noise_scale;
	vec2 global_pos = world_pos + texture_pos;
	float h = get_height(global_pos, TIME);
	VERTEX.y += h;
	
	NORMAL = normalize(vec3(h - get_height(global_pos + vec2(0.1, 0.0), TIME), 0.1, h - get_height(global_pos + vec2(0.0, 0.1), TIME)));
}

float linear_depth(vec2 uv, mat4 inv_proj_mat, float depth) {
	vec3 ndc = vec3(uv * 2.0 - 1.0, depth);
	vec4 world = inv_proj_mat * vec4(ndc, 1.0);
	world.xyz /= world.w;
	return -world.z;
}

void fragment() {
	// Called for every pixel the material is visible on.
	float fresnel = sqrt(1.0 - dot(NORMAL, VIEW));
	//ALPHA = color.a;
	METALLIC = metallic;
	ROUGHNESS = clamp(roughness * (1.0 - fresnel), 0.0, 1.0);
	RIM = rim;
	
	vec2 distorted_uv = SCREEN_UV + get_height(texture_pos, TIME) * refraction_strength;
	vec3 refraction = texture(SCREEN_TEXTURE, distorted_uv).rgb;
	
	float depth_diff = linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX, texture(DEPTH_TEXTURE, SCREEN_UV).r) - linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX, FRAGCOORD.z);
	float foaminess = smoothstep(foam_width, 0.0, depth_diff);
	
	ALBEDO = mix(mix(color.rgb + (0.01 * fresnel), refraction, 1.0 - color.a), vec3(1.0, 1.0, 1.0), foaminess);
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}

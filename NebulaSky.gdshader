shader_type sky;
render_mode use_half_res_pass;

#include "res://addons/ShaderLib_v2_2_4/Artistic/Artistic.gdshaderinc"
#include "res://addons/ShaderLib_v2_2_4/UV/UV.gdshaderinc"

group_uniforms Stars;
uniform int star_layers = 2;
uniform float star_blend : hint_range(0.0, 1.0, 0.01) = 0.1;
uniform float star_blend_depth : hint_range(0.0, 1.0, 0.01) = 0.1;
uniform float flare_ratio : hint_range(0.0, 1.0, 0.01) = 0.1;
uniform float star_heigth = 7;
uniform float star_size = 10;
uniform float twinkle_speed = 0.2;
uniform float intensity = 0.4;
uniform vec3 nebula_color_adjust = vec3(1);
group_uniforms;

group_uniforms Nebula;
uniform sampler2D nebula_tex;
uniform sampler2D nebula_mask;
uniform float nebula_scale = 0.03;
uniform float nebula_blend : hint_range(0.0, 1.0, 0.01) = 0.05;
uniform float nebula_power = 1.1;
uniform int nebula_layers = 3;
uniform float lac = 0.1;
uniform float sp = 0.004;
uniform float hs = 0.05;
group_uniforms;

uniform float control = 0.0;

vec2 RandomVec2(vec2 seed) {
	seed = fract(seed * vec2(123.45, 784.29));
	seed += dot(seed, seed + 875.34);
	float x = fract(seed.x * 164.32);
	float y = fract(seed.y * 287.21);
	return vec2(x, y) * 2. - 1.; // vec2 from -1 to 1
}

float Star(vec2 uv, float flare) {
	float star = 0.01 / length(uv);
	float rays = max(0, 1. - abs(uv.x * uv.y) * 1000.) * star * flare;
	star += rays;
	return star * star * star;
}

float norm2range(float val, float mi, float ma) {
	return (val - mi) / (ma - mi);
}

vec3 StarLayer(vec2 uv) {
	vec2 grid_uv = fract(uv) - .5;
	vec2 grid_id = floor(uv);
	vec3 stars = vec3(0);

	for(int y = -1; y <= 1; y++) {
		for(int x = -1; x <= 1; x++) {
			vec2 offset = vec2(float(x), float(y));
			vec2 rv = RandomVec2(grid_id + offset);
			float rs = rv.x * .5 + .5;

			float size = rs * norm2range(control, 5.0, 10.0);
			float animated_size = (sin(TIME * size * norm2range(control, 0.2, 0.4)) * .45 + .55) * size;

			vec3 star_color = hue(vec3(1, 0, 0), rs, 1);
			star_color *= vec3(.5, .1, .5);

			stars += Star(grid_uv - offset - rv, smoothstep(norm2range(control, 5.0, 10.0) * (1. - norm2range(control, 0.1, 0.22)), norm2range(control, 5.0, 10.0), size)) * norm2range(control, 0.25, 0.45) * animated_size * star_color;
		}
	}
	return stars;
}

float Nebula(vec2 uv, vec2 speed) {
	float nebula = texture(nebula_tex, uv + speed).r;
	float mask = texture(nebula_mask, uv - (speed * 0.5)).r;
	nebula *= mask;
	nebula = pow(nebula, 1.8 - (control - 0.3));
	return nebula;
}

void sky() {
	float blend = smoothstep(star_blend, 1.0, abs(EYEDIR.y));
	float curve = pow(abs(EYEDIR.y), star_blend_depth);
	vec2 uv = EYEDIR.xz / curve * star_heigth;

	if(AT_HALF_RES_PASS) {
		for (float i = 1.; i <= float(star_layers); i++) {
			vec2 st = EYEDIR.xz / curve * star_heigth * i;
			st += RandomVec2(vec2(i, i * 34.0)) * i;
			st = rotate_uv(st, vec2(0), 170. * ceil(-EYEDIR.y * .5), true);
			COLOR += StarLayer(st) * blend;
		}

		if (control >= 0.) {
			vec4 nebula = vec4(0);
		float lacunarity = lac;
		float speed = sp;
		float hue_shift = 0.5;

		for (float i = 1.; i <= float(nebula_layers); i++) {
			vec2 st = uv * nebula_scale * lacunarity;
			st = rotate_uv(st, vec2(0.5), 124. * ceil(EYEDIR.y * .5), true);
			nebula += vec4(Nebula(st, vec2(TIME * speed * sin(mod(i, 2) - 0.5))));
			nebula.rgb *= hue(vec3(1, .1, .1), hue_shift * nebula.w * EYEDIR.x, 1);
			vec3 adjusted_nebula_color_mod = vec3(nebula_color_adjust.x * control * 2.6 - 0.6, nebula_color_adjust.y * 2.0 - 1.7 * (control - 0.4), nebula_color_adjust.z * 1.3 - (control - 0.4));
			nebula.rgb *= adjusted_nebula_color_mod;
			lacunarity *= 2.5;
			speed *= 1.002;
			hue_shift *= 1.865;
		}
		nebula.rgb *= smoothstep(0, 1.0 - 1.58 * (control - 0.4), abs(EYEDIR.y));
		FOG = nebula;
		}
	} else {
		COLOR = HALF_RES_COLOR.rgb;
	}
}

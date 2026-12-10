shader_type canvas_item;
// Filtro final opcional: curvatura leve, aberración cromática, líneas de barrido, viñeta y grano.

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform vec2 art_resolution = vec2(640.0, 360.0);
uniform float curvature = 0.025;
uniform float aberration = 0.0012;
uniform float scanlines = 0.10;
uniform float vignette = 0.45;
uniform float grain = 0.025;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 cc = uv - 0.5;
	uv += cc * dot(cc, cc) * curvature;
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else {
		vec3 col;
		col.r = texture(screen_tex, uv + vec2(aberration, 0.0)).r;
		col.g = texture(screen_tex, uv).g;
		col.b = texture(screen_tex, uv - vec2(aberration, 0.0)).b;
		float line = 0.5 + 0.5 * cos(uv.y * art_resolution.y * 6.2831853);
		col *= 1.0 - scanlines * line;
		col *= 1.0 - vignette * dot(cc, cc) * 1.6;
		col += (hash(uv * 800.0 + fract(TIME)) - 0.5) * grain;
		COLOR = vec4(col, 1.0);
	}
}

shader_type canvas_item;
// Fondo animado: paño de bar en penumbra, luz cálida de lámpara colgante y humo que se arremolina.
// Todo se cuantiza a la grilla de 640×360 y se tramea (dither Bayer) para que se vea pixel art.

uniform vec4 base_dark : source_color = vec4(0.035, 0.09, 0.07, 1.0);
uniform vec4 base_light : source_color = vec4(0.12, 0.31, 0.22, 1.0);
uniform vec4 smoke_color : source_color = vec4(0.35, 0.18, 0.43, 1.0);
uniform vec4 lamp_color : source_color = vec4(1.0, 0.75, 0.4, 1.0);
uniform vec2 resolution = vec2(640.0, 360.0);
uniform float intensity : hint_range(0.0, 3.0) = 1.0;
uniform float speed = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 4; i++) {
		v += amp * noise(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		amp *= 0.5;
	}
	return v;
}

float bayer4(vec2 px) {
	int x = int(mod(px.x, 4.0));
	int y = int(mod(px.y, 4.0));
	int idx = x + y * 4;
	int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return float(m[idx]) / 16.0;
}

void fragment() {
	vec2 px = floor(UV * resolution);
	vec2 p = px / resolution.y;
	float t = TIME * 0.035 * speed;

	// Luz de la lámpara (arriba al centro) y viñeta
	vec2 lamp = vec2(0.5 * resolution.x / resolution.y, -0.25);
	float light = smoothstep(1.55, 0.15, length(p - lamp));
	vec2 centered = UV - 0.5;
	float vig = 1.0 - dot(centered, centered) * 1.3;

	// Humo: fbm con deformación de dominio que gira despacio alrededor del centro
	vec2 c = p - vec2(0.88, 0.5);
	float ang = t * 0.6 + length(c) * 0.9;
	mat2 rot = mat2(vec2(cos(ang), -sin(ang)), vec2(sin(ang), cos(ang)));
	vec2 q = rot * c * 2.4 + vec2(t, -t * 0.7);
	float w = fbm(q + 1.6 * fbm(q * 1.3 + vec2(t * 2.0, 0.0)));
	float smoke = smoothstep(0.42, 0.9, w);

	vec3 col = mix(base_dark.rgb, base_light.rgb, light * vig);
	col = mix(col, smoke_color.rgb, smoke * 0.42 * intensity);
	col += lamp_color.rgb * light * light * 0.10;
	// Hebras de luz en el humo
	col += smoke_color.rgb * smoothstep(0.8, 0.95, w) * 0.25 * intensity;

	// Cuantizar con dither para que la paleta se vea pixelada
	float levels = 14.0;
	col = floor(col * levels + bayer4(px)) / levels;
	COLOR = vec4(col, 1.0);
}

shader_type canvas_item;
// Efectos sobre fichas y cartas: brillo dorado, reflejo de cristal, parpadeo de fuego,
// ficha anulada (gris) y destello blanco al puntuar.

uniform int effect = 0; // 0 nada, 1 oro, 2 cristal, 3 fuego, 4 brillo de carta (raro/legendario)
uniform float debuff : hint_range(0.0, 1.0) = 0.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform float seed = 0.0;
// Reflejo que sigue al mouse sobre las cartas (posición horizontal 0..1; negativo = apagado)
uniform float light = -1.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV) * COLOR;
	float t = TIME + seed;
	if (effect == 1) {
		float band = sin((UV.x * 0.6 + UV.y) * 7.0 - t * 2.2);
		c.rgb += vec3(1.0, 0.92, 0.6) * smoothstep(0.93, 1.0, band) * 0.55 * c.a;
	} else if (effect == 2) {
		float band = sin((UV.x + UV.y * 0.4) * 10.0 - t * 3.0);
		c.rgb += vec3(0.85, 0.97, 1.0) * smoothstep(0.9, 1.0, band) * 0.45 * c.a;
	} else if (effect == 3) {
		float flick = 0.5 + 0.5 * sin(t * 11.0 + UV.x * 18.0) * sin(t * 7.0 + UV.y * 9.0);
		c.rgb += vec3(1.0, 0.35, 0.05) * flick * smoothstep(0.55, 1.0, UV.y) * 0.22 * c.a;
	} else if (effect == 4) {
		float band = sin((UV.x - UV.y * 0.5) * 6.0 - t * 1.6);
		vec3 rainbow = 0.5 + 0.5 * cos(6.2831 * (UV.y + t * 0.1 + vec3(0.0, 0.33, 0.67)));
		c.rgb += rainbow * smoothstep(0.9, 1.0, band) * 0.35 * c.a;
	}
	if (light >= 0.0) {
		float d = abs(UV.x + (UV.y - 0.5) * 0.45 - light);
		c.rgb += vec3(1.0, 0.96, 0.82) * (1.0 - smoothstep(0.0, 0.13, d)) * 0.24 * c.a;
	}
	float gray = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	c.rgb = mix(c.rgb, vec3(gray) * 0.55, debuff);
	c.rgb = mix(c.rgb, vec3(1.0), flash * c.a);
	COLOR = c;
}

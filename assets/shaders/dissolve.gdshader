shader_type canvas_item;
// Transición entre pantallas: la imagen anterior se deshace con un tramado de Bayer 4x4
// que barre la pantalla en diagonal (de arriba a la izquierda hacia abajo a la derecha).

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float cell = 4.0;

const float BAYER[16] = {0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0};

void fragment() {
	ivec2 p = ivec2(mod(floor(FRAGCOORD.xy / cell), 4.0));
	float threshold = (BAYER[p.y * 4 + p.x] + 0.5) / 16.0;
	float sweep = UV.x * 0.55 + UV.y * 0.45;
	if (threshold < progress * 1.5 - sweep * 0.5) {
		discard;
	}
	COLOR = texture(TEXTURE, UV);
}

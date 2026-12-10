extends Amuleto
## ×3 Mult si la jugada es Capicúa o Capicúa Real.


func _init() -> void:
	id = "el_espejo"
	display_name = "El Espejo"
	description = "Si la jugada es Capicúa (o Real), ×3 Mult."
	price = 6


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] in [Scoring.Jugada.CAPICUA, Scoring.Jugada.CAPICUA_REAL]:
		result.times_mult(display_name, 3.0)

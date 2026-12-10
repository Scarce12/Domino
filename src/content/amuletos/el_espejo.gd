extends Amuleto
## Si la jugada es Capicúa (o Real), x3 Mult.


func _init() -> void:
	id = "el_espejo"
	display_name = "El Espejo"
	description = "Si la jugada es Capicúa (o Real), x3 Mult."
	price = 8
	rarity = 2


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] in [Scoring.Jugada.CAPICUA, Scoring.Jugada.CAPICUA_REAL]:
		result.times_mult(display_name, 3.0)

extends Amuleto
## Si la jugada es Capicúa Real, x5 Mult.


func _init() -> void:
	id = "el_domador"
	display_name = "El Domador"
	description = "Si la jugada es Capicúa Real, x5 Mult."
	price = 8
	rarity = 2


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.CAPICUA_REAL:
		result.times_mult(display_name, 5.0)

extends Amuleto
## Si la jugada es Doble, +8 Mult.


func _init() -> void:
	id = "fernet"
	display_name = "Fernet con Coca"
	description = "Si la jugada es Doble, +8 Mult."
	price = 4
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.DOBLE:
		result.add_mult(display_name, 8)

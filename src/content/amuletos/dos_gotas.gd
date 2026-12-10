extends Amuleto
## Si la jugada es Pareja, +8 Mult.


func _init() -> void:
	id = "dos_gotas"
	display_name = "Dos Gotas"
	description = "Si la jugada es Pareja, +8 Mult."
	price = 4
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["jugada"] == Scoring.Jugada.PAREJA:
		result.add_mult(display_name, 8)

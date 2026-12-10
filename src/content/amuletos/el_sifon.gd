extends Amuleto
## Si jugás exactamente 2 fichas, +25 Fichas.


func _init() -> void:
	id = "el_sifon"
	display_name = "El Sifón"
	description = "Si jugás exactamente 2 fichas, +25 Fichas."
	price = 4
	rarity = 0


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if ctx["placements"].size() == 2:
		result.add_chips(display_name, 25)

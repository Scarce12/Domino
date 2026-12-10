extends Amuleto


func _init() -> void:
	id = "mosqueteros"
	display_name = "Tres Mosqueteros"
	description = "Si jugás exactamente 3 fichas, +30 Fichas."
	price = 4
	rarity = 0

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if (ctx["placements"] as Array).size() == 3:
		result.add_chips(display_name, 30)

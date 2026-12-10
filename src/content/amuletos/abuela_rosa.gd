extends Amuleto
## Si jugás exactamente 1 ficha, x3 Mult.


func _init() -> void:
	id = "abuela_rosa"
	display_name = "Abuela Rosa"
	description = "Si jugás exactamente 1 ficha, x3 Mult."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	if (ctx["placements"] as Array).size() == 1:
		result.times_mult(display_name, 3.0)

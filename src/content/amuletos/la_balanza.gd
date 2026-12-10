extends Amuleto
## Si jugás en los dos extremos en el mismo turno, x1.5 Mult.


func _init() -> void:
	id = "la_balanza"
	display_name = "La Balanza"
	description = "Si jugás en los dos extremos en el mismo turno, x1.5 Mult."
	price = 6
	rarity = 1


func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var sides := {}
	for p in ctx["placements"]:
		sides[p.side] = true
	if sides.size() >= 2:
		result.times_mult(display_name, 1.5)

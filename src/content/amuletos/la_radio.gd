extends Amuleto


func _init() -> void:
	id = "la_radio"
	display_name = "La Radio"
	description = "Si jugás en los dos extremos en el mismo turno, +40 Fichas."
	price = 4
	rarity = 0

func on_play_scored(result: PlayResult, ctx: Dictionary) -> void:
	var sides := {}
	for p in ctx["placements"]:
		sides[p.side] = true
	if sides.size() == 2:
		result.add_chips(display_name, 40)

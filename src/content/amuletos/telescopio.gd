extends Amuleto


func _init() -> void:
	id = "telescopio"
	display_name = "El Telescopio"
	description = "La última ficha de cada turno puntúa dos veces."
	price = 8
	rarity = 2

func tile_repetitions(_tile: Tile, index: int, ctx: Dictionary) -> int:
	return 1 if index == (ctx["placements"] as Array).size() - 1 else 0

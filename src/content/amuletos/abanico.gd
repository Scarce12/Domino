extends Amuleto


func _init() -> void:
	id = "abanico"
	display_name = "El Abanico"
	description = "Si jugás 3 fichas o más, cada ficha da +2 Mult."
	price = 6
	rarity = 1

func on_tile_scored(result: PlayResult, _tile: Tile, ctx: Dictionary) -> void:
	if (ctx["placements"] as Array).size() >= 3:
		result.add_mult(display_name, 2)

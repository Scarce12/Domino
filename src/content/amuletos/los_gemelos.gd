extends Amuleto


func _init() -> void:
	id = "los_gemelos"
	display_name = "Los Gemelos"
	description = "Las fichas dobles puntúan dos veces."
	price = 7
	rarity = 1

func tile_repetitions(tile: Tile, _index: int, _ctx: Dictionary) -> int:
	return 1 if tile.is_double() else 0

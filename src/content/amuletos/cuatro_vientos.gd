extends Amuleto


func _init() -> void:
	id = "cuatro_vientos"
	display_name = "Cuatro Vientos"
	description = "+12 Fichas por cada mitad con un 4."
	price = 4
	rarity = 0

func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	var n := int(tile.a == 4) + int(tile.b == 4)
	if n > 0:
		result.add_chips(display_name, 12 * n)

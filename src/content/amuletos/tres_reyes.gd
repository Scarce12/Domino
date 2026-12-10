extends Amuleto


func _init() -> void:
	id = "tres_reyes"
	display_name = "Tres Reyes"
	description = "+2 Mult por cada mitad con un 3."
	price = 4
	rarity = 0

func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	var n := int(tile.a == 3) + int(tile.b == 3)
	if n > 0:
		result.add_mult(display_name, 2 * n)

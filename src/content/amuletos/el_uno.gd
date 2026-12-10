extends Amuleto


func _init() -> void:
	id = "el_uno"
	display_name = "El Uno"
	description = "+15 Fichas por cada mitad con un 1."
	price = 4
	rarity = 0

func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	var n := int(tile.a == 1) + int(tile.b == 1)
	if n > 0:
		result.add_chips(display_name, 15 * n)

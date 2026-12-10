extends Amuleto
## +15 Fichas por cada mitad en blanco.


func _init() -> void:
	id = "la_blanca"
	display_name = "La Blanca"
	description = "+15 Fichas por cada mitad en blanco."
	price = 4
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	var blanks := int(tile.a == 0) + int(tile.b == 0)
	if blanks > 0:
		result.add_chips(display_name, 15 * blanks)

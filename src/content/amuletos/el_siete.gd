extends Amuleto
## Cada ficha que suma exactamente 7 da +4 Mult.


func _init() -> void:
	id = "el_siete"
	display_name = "El Siete"
	description = "Cada ficha que suma exactamente 7 da +4 Mult."
	price = 5
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.pips() == 7:
		result.add_mult(display_name, 4)

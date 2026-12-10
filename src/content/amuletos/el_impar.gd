extends Amuleto
## Cada ficha cuya suma es impar da +2 Mult.


func _init() -> void:
	id = "el_impar"
	display_name = "El Impar"
	description = "Cada ficha cuya suma es impar da +2 Mult."
	price = 5
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.pips() % 2 == 1:
		result.add_mult(display_name, 2)

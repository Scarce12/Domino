extends Amuleto
## Cada ficha cuya suma es par da +12 Fichas.


func _init() -> void:
	id = "el_par"
	display_name = "El Par"
	description = "Cada ficha cuya suma es par da +12 Fichas."
	price = 4
	rarity = 0


func on_tile_scored(result: PlayResult, tile: Tile, _ctx: Dictionary) -> void:
	if tile.pips() % 2 == 0:
		result.add_chips(display_name, 12)

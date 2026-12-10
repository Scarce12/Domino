extends Amuleto
## Las fichas de Cristal puntúan dos veces.


func _init() -> void:
	id = "el_sastre"
	display_name = "El Sastre"
	description = "Las fichas de Cristal puntúan dos veces."
	price = 8
	rarity = 2


func tile_repetitions(tile: Tile, _index: int, _ctx: Dictionary) -> int:
	return 1 if tile.enhancement == Tile.Enhancement.GLASS else 0

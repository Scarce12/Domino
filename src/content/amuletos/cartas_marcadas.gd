extends Amuleto
## Las fichas con un 5 puntúan dos veces.


func _init() -> void:
	id = "cartas_marcadas"
	display_name = "Cartas Marcadas"
	description = "Las fichas con un 5 puntúan dos veces."
	price = 7
	rarity = 1


func tile_repetitions(tile: Tile, _index: int, _ctx: Dictionary) -> int:
	return 1 if tile.has(5) else 0

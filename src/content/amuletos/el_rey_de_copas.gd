extends Amuleto
## Todas las fichas puntúan dos veces.


func _init() -> void:
	id = "el_rey_de_copas"
	display_name = "El Rey de Copas"
	description = "Todas las fichas puntúan dos veces."
	price = 12
	rarity = 3


func tile_repetitions(_tile: Tile, _index: int, _ctx: Dictionary) -> int:
	return 1

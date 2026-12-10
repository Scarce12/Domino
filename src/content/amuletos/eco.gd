extends Amuleto
## La primera ficha de cada turno puntúa dos veces.


func _init() -> void:
	id = "eco"
	display_name = "Eco"
	description = "La primera ficha de cada turno puntúa dos veces."
	price = 9
	rarity = 2


func tile_repetitions(_tile: Tile, index: int, _ctx: Dictionary) -> int:
	return 1 if index == 0 else 0

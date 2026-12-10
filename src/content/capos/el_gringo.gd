extends Capo
## Las fichas con un 1 no puntúan.


func _init() -> void:
	id = "el_gringo"
	display_name = "El Gringo"
	description = "Las fichas con un 1 no puntúan."


func is_debuffed(tile: Tile) -> bool:
	return tile.has(1)

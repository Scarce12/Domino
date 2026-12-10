extends Capo
## Las fichas con un 6 no puntúan.


func _init() -> void:
	id = "la_viuda"
	display_name = "La Viuda"
	description = "Las fichas con un 6 no puntúan."


func is_debuffed(tile: Tile) -> bool:
	return tile.has(6)

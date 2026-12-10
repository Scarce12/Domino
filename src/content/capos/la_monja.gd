extends Capo
## Las fichas con una mitad en blanco no puntúan.


func _init() -> void:
	id = "la_monja"
	display_name = "La Monja"
	description = "Las fichas con una mitad en blanco no puntúan."


func is_debuffed(tile: Tile) -> bool:
	return tile.has(0)

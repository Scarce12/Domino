extends Capo
## Las fichas dobles no puntúan.


func _init() -> void:
	id = "el_mudo"
	display_name = "El Mudo"
	description = "Las fichas dobles no puntúan."


func is_debuffed(tile: Tile) -> bool:
	return tile.is_double()

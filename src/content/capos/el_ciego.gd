extends Capo
## Las fichas que suman más de 8 no puntúan.


func _init() -> void:
	id = "el_ciego"
	display_name = "El Ciego"
	description = "Las fichas que suman más de 8 no puntúan."


func is_debuffed(tile: Tile) -> bool:
	return tile.pips() > 8

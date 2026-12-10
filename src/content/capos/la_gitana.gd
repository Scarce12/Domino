extends Capo
## Las fichas cuyos puntos suman un número par no puntúan.


func _init() -> void:
	id = "la_gitana"
	display_name = "La Gitana"
	description = "Las fichas cuyos puntos suman un número par no puntúan."


func target_factor() -> float:
	return 0.85


func is_debuffed(tile: Tile) -> bool:
	return tile.pips() % 2 == 0

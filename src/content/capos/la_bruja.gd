extends Capo


func _init() -> void:
	id = "la_bruja"
	display_name = "La Bruja"
	description = "Las fichas cuyos puntos suman un número impar no puntúan."

func is_debuffed(tile: Tile) -> bool:
	return tile.pips() % 2 == 1

extends Capo
## El Mult base de cada jugada es la mitad.


func _init() -> void:
	id = "la_sombra"
	display_name = "La Sombra"
	description = "El Mult base de cada jugada es la mitad."


func modify_base(result: PlayResult) -> void:
	result.times_mult(display_name, 0.5)


func target_factor() -> float:
	return 0.85

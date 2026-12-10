extends Capo
## Las Fichas base de cada jugada valen la mitad.


func _init() -> void:
	id = "el_sordo"
	display_name = "El Sordo"
	description = "Las Fichas base de cada jugada valen la mitad."


func modify_base(result: PlayResult) -> void:
	result.add_chips(display_name, -floorf(result.chips / 2.0))

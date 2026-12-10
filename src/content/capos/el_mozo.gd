extends Capo


func _init() -> void:
	id = "el_mozo"
	display_name = "El Mozo"
	description = "Las fichas suman la mitad de sus puntos."

func tile_chip_factor() -> float:
	return 0.5

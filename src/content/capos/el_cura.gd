extends Capo


func _init() -> void:
	id = "el_cura"
	display_name = "El Cura"
	description = "Las mejoras de las fichas no hacen efecto."

func blocks_enhancements() -> bool:
	return true

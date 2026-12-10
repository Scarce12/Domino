extends Capo
## Solo se puede jugar en el extremo derecho.


func _init() -> void:
	id = "el_tuerto"
	display_name = "El Tuerto"
	description = "Solo se puede jugar en el extremo derecho."


func allowed_sides() -> Array[int]:
	return [Chain.Side.RIGHT]

extends Capo
## Solo se puede jugar en el extremo izquierdo.


func _init() -> void:
	id = "el_zurdo"
	display_name = "El Zurdo"
	description = "Solo se puede jugar en el extremo izquierdo."


func allowed_sides() -> Array[int]:
	return [Chain.Side.LEFT]

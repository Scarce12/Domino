extends Amuleto


func _init() -> void:
	id = "fenix"
	display_name = "La Fénix"
	description = "Si perdés una ronda, la volvés a jugar. La Fénix se quema en el intento."
	price = 12
	rarity = 3

## La lógica de revivir está en RunState.try_revive().

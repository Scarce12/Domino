extends Amuleto
## El tope de interés sube de $5 a $10.


func _init() -> void:
	id = "interes_compuesto"
	display_name = "Interés Compuesto"
	description = "El tope de interés sube de $5 a $10."
	price = 7
	rarity = 2


func interest_cap_bonus() -> int:
	return 5

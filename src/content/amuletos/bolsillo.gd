extends Amuleto
## +1 ficha en la mano.


func _init() -> void:
	id = "bolsillo"
	display_name = "Bolsillo Grande"
	description = "+1 ficha en la mano."
	price = 6
	rarity = 1


func modify_round(rs: RoundState) -> void:
	rs.hand_size += 1

extends Amuleto


func _init() -> void:
	id = "contrabandista"
	display_name = "El Contrabandista"
	description = "Todo en la tienda cuesta $1 menos."
	price = 6
	rarity = 1

func price_discount() -> int:
	return 1

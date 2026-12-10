extends Amuleto


func _init() -> void:
	id = "la_chancha"
	display_name = "La Chancha"
	description = "Gana +$2 de valor de venta cada ronda que ganás. Vendela cuando quieras cobrar."
	price = 5
	rarity = 0

func describe() -> String:
	return "%s %s" % [Lang.t(description), Lang.t("(ahora: vale $%d)") % (Shop.sell_value(self))]


func cash_out_lines(_rs: RoundState) -> Array[Dictionary]:
	state["saved"] = int(state.get("saved", 0)) + 2
	var none: Array[Dictionary] = []
	return none


func sell_bonus() -> int:
	return int(state.get("saved", 0))

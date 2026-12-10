extends Amuleto


func _init() -> void:
	id = "bandoneon"
	display_name = "El Bandoneón"
	description = "Gana +2 Mult cada vez que descartás."
	price = 6
	rarity = 1

func describe() -> String:
	return "%s %s" % [Lang.t(description), Lang.t("(ahora: +%d Mult)") % int(state.get("mult", 0))]


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var m := int(state.get("mult", 0))
	if m > 0:
		result.add_mult(display_name, m)


func on_discard(_tiles: Array[Tile], _rs: RoundState) -> void:
	state["mult"] = int(state.get("mult", 0)) + 2

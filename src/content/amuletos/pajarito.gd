extends Amuleto


func _init() -> void:
	id = "pajarito"
	display_name = "El Pajarito"
	description = "Gana +5 Fichas por cada ficha que descartás."
	price = 6
	rarity = 1

func describe() -> String:
	return "%s %s" % [Lang.t(description), Lang.t("(ahora: +%d Fichas)") % int(state.get("chips", 0))]


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var c := int(state.get("chips", 0))
	if c > 0:
		result.add_chips(display_name, c)


func on_discard(tiles: Array[Tile], _rs: RoundState) -> void:
	state["chips"] = int(state.get("chips", 0)) + 5 * tiles.size()

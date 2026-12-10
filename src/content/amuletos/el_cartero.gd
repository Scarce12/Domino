extends Amuleto
## Gana +1 Mult cada vez que jugás una Pareja.


func _init() -> void:
	id = "el_cartero"
	display_name = "El Cartero"
	description = "Gana +1 Mult cada vez que jugás una Pareja."
	price = 6
	rarity = 1


func describe() -> String:
	return "%s %s" % [Lang.t(description), Lang.t("(ahora: +%d Mult)") % int(state.get("m", 0))]


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var m := int(state.get("m", 0))
	if m > 0:
		result.add_mult(display_name, m)


func on_played(result: PlayResult, _ctx: Dictionary) -> void:
	if result.jugada == Scoring.Jugada.PAREJA:
		state["m"] = int(state.get("m", 0)) + 1

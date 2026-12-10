extends Amuleto
## Gana +8 Fichas por cada ficha doble que jugás.


func _init() -> void:
	id = "el_carpintero"
	display_name = "El Carpintero"
	description = "Gana +8 Fichas por cada ficha doble que jugás."
	price = 6
	rarity = 1


func describe() -> String:
	return "%s %s" % [Lang.t(description), Lang.t("(ahora: +%d Fichas)") % int(state.get("c", 0))]


func on_play_scored(result: PlayResult, _ctx: Dictionary) -> void:
	var c := int(state.get("c", 0))
	if c > 0:
		result.add_chips(display_name, c)


func on_played(_result: PlayResult, ctx: Dictionary) -> void:
	for p in ctx["placements"]:
		if p.tile.is_double():
			state["c"] = int(state.get("c", 0)) + 8

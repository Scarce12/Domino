class_name SaveGame
extends RefCounted
## Guarda y carga la run en curso (user://run.json). Se guarda al entrar a la tienda y al empezar
## cada ronda; si salís a mitad de una ronda, se retoma desde el principio de esa ronda (con la misma mano).

const PATH := "user://run.json"


static func save(run: RunState, phase: String) -> void:
	if run.is_over:
		clear()
		return
	var d := run.to_dict()
	d["phase"] = phase
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))


static func has_save() -> bool:
	return FileAccess.file_exists(PATH)


## Devuelve { "run": RunState, "phase": "round"|"shop" } o {} si no hay partida válida.
static func load_run() -> Dictionary:
	if not has_save():
		return {}
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return {}
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY or int(data.get("version", 0)) != RunState.SAVE_VERSION:
		return {}
	return {"run": RunState.from_dict(data), "phase": str(data.get("phase", "round"))}


static func clear() -> void:
	if has_save():
		DirAccess.remove_absolute(PATH)

extends SceneTree
## Ejecuta todas las suites. Uso:
## Godot_console.exe --headless --path . --script res://tests/run_tests.gd

const SUITES := [
	"res://tests/test_core.gd",
	"res://tests/test_scoring.gd",
	"res://tests/test_round.gd",
	"res://tests/test_run.gd",
	"res://tests/test_content.gd",
]


func _initialize() -> void:
	Catalog.locked = []  # los tests no dependen de los logros del perfil local
	TranslationServer.set_locale("es")
	var passed := 0
	var failed := 0
	for path in SUITES:
		var script: GDScript = load(path)
		for method in script.get_script_method_list():
			var name: String = method["name"]
			if not name.begins_with("test_"):
				continue
			var suite: TestCase = script.new()
			suite.call(name)
			if suite.failures.is_empty():
				passed += 1
			else:
				failed += 1
				for f in suite.failures:
					printerr("FALLA %s::%s: %s" % [path.get_file(), name, f])
	print("Tests: %d ok, %d con fallas" % [passed, failed])
	quit(1 if failed > 0 else 0)

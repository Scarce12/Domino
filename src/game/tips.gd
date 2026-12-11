class_name Tips
extends RefCounted
## Consejos para quien juega por primera vez. Cada uno aparece una sola vez en la vida del perfil
## y solo durante las primeras runs. Se pueden volver a ver desde Opciones.

const TEXTS := {
	"jugar": "Tocá fichas de tu mano que coincidan con una punta de la mesa (hasta 3 por turno) y apretá Jugar.",
	"jugada": "A la izquierda ves la jugada que estás armando y cuánto vale: Fichas x Mult. Dobles, tríos y escaleras multiplican más.",
	"objetivo": "Cada jugada suma al puntaje. Llegá al objetivo antes de quedarte sin turnos para ganarle al rival.",
	"descartar": "¿Mano mala? Marcá fichas con clic derecho y descartalas: vuelven al pozo y robás otras.",
	"tienda": "Los amuletos se quedan toda la run y suman Fichas o Mult. Buscá los que se potencian entre sí.",
	"capo": "Cada Capo cambia una regla del juego y la deja escrita en la pizarra. Armá tus jugadas pensando en ella.",
}

## Runs terminadas a partir de las cuales ya no se muestran consejos.
const MAX_RUNS := 3


static func pending(id: String) -> bool:
	return TEXTS.has(id) and not Profile.tips_seen.has(id) \
			and (Profile.tips_forced or int(Profile.stats.get("runs", 0)) < MAX_RUNS)


## Muestra el consejo `id` centrado horizontalmente en `at` (borde superior), dentro de `parent`.
## Es una franja ancha: texto a la izquierda y el botón a la derecha.
static func show(parent: Node, id: String, at: Vector2, width: float = 456.0) -> void:
	if not pending(id):
		return
	Profile.tips_seen.append(id)
	Profile.save_profile()
	for old in parent.get_tree().get_nodes_in_group("tip"):
		old.queue_free()
	# Capa propia: queda encima de la barra de amuletos y debajo de los menús y avisos
	var layer := CanvasLayer.new()
	layer.layer = 2
	layer.add_to_group("tip")
	var panel := UI.panel(Pal.CHARCOAL, 7, Pal.GOLD, 2)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	var v := VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 0)
	row.add_child(v)
	var title := UI.label("CONSEJO", UI.SMALL, Pal.GOLD_LIGHT)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(title)
	var body: String = TEXTS[id]
	if Touch.ENABLED and id == "descartar":
		body = "¿Mano mala? Mantené apretadas las fichas para marcarlas y descartalas: vuelven al pozo y robás otras."
	var text := UI.label(body, UI.SMALL, Pal.CHALK)
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(width - 86, 0)
	v.add_child(text)
	var ok := UI.button("Entendido", Pal.GRAY_DARK)
	ok.custom_minimum_size = Vector2(70, 0)
	ok.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ok.pressed.connect(func():
		Sfx.play("button")
		layer.queue_free())
	row.add_child(ok)
	parent.add_child(layer)
	layer.add_child(panel)
	panel.position = (at - Vector2(width / 2.0, 0)).round()
	panel.modulate.a = 0.0
	var tw := panel.create_tween()
	tw.tween_interval(0.25)
	tw.tween_property(panel, "modulate:a", 1.0, 0.25)
	tw.tween_interval(15.0)
	tw.tween_property(panel, "modulate:a", 0.0, 0.4)
	tw.tween_callback(layer.queue_free)
	Sfx.play("pick", 1.4, -8.0)


## Cierra el consejo que esté abierto (por ejemplo, cuando la persona ya hizo lo que pedía).
static func close(tree: SceneTree) -> void:
	for layer in tree.get_nodes_in_group("tip"):
		layer.remove_from_group("tip")
		if layer.get_child_count() == 0:
			layer.queue_free()
			continue
		var panel: Control = layer.get_child(0)
		var tw := panel.create_tween()
		tw.tween_property(panel, "modulate:a", 0.0, 0.2)
		tw.tween_callback(layer.queue_free)


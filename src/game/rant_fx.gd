class_name RantFx
extends RichTextEffect
## [borroso]...[/borroso]: letras que tiemblan y se desdibujan (lo que el Capo dice sin querer y tacha).

var bbcode := "borroso"


func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	var t := char_fx.elapsed_time * 18.0 + char_fx.relative_index * 1.7
	char_fx.offset = Vector2(roundf(sin(t) * 0.8), roundf(cos(t * 1.3) * 0.8))
	char_fx.color.a *= 0.55 + 0.25 * sin(t * 0.7)
	return true

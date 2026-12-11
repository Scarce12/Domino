extends Node
## Autoload "Settings": opciones del jugador, guardadas en user://settings.cfg.

signal changed

const PATH := "user://settings.cfg"

var master_volume := 0.8
var music_volume := 0.6
var sfx_volume := 0.8
var crt := true
var screen_shake := true
var game_speed := 1.0
var fullscreen := false
## Muestra el campo de semilla al empezar una partida (y "Repetir semilla" al terminar).
var seed_select := false
## Escalar solo por números enteros (píxeles idénticos, pero puede dejar bordes negros).
var pixel_perfect := false
## Tienda con el diseño anterior (una sola fila de cartas).
var shop_classic := false
## Cartas (amuletos, estampitas, tizas, sobres, pactos) con el diseño anterior.
var cards_classic := false
## Pantalla de inicio con el diseño anterior.
var title_classic := false
## "auto" (idioma del sistema) o uno de Lang.LOCALES.
var language := "auto"


func _ready() -> void:
	load_settings()
	apply()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	master_volume = cfg.get_value("audio", "master", master_volume)
	music_volume = cfg.get_value("audio", "music", music_volume)
	sfx_volume = cfg.get_value("audio", "sfx", sfx_volume)
	crt = cfg.get_value("video", "crt", crt)
	screen_shake = cfg.get_value("video", "shake", screen_shake)
	fullscreen = cfg.get_value("video", "fullscreen", fullscreen)
	game_speed = cfg.get_value("game", "speed", game_speed)
	language = cfg.get_value("game", "language", language)
	seed_select = cfg.get_value("game", "seed_select", seed_select)
	pixel_perfect = cfg.get_value("video", "pixel_perfect", pixel_perfect)
	shop_classic = cfg.get_value("game", "shop_classic", shop_classic)
	cards_classic = cfg.get_value("video", "cards_classic", cards_classic)
	title_classic = cfg.get_value("video", "title_classic", title_classic)


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("game", "language", language)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("video", "crt", crt)
	cfg.set_value("video", "shake", screen_shake)
	cfg.set_value("video", "fullscreen", fullscreen)
	cfg.set_value("game", "speed", game_speed)
	cfg.set_value("game", "seed_select", seed_select)
	cfg.set_value("video", "pixel_perfect", pixel_perfect)
	cfg.set_value("game", "shop_classic", shop_classic)
	cfg.set_value("video", "cards_classic", cards_classic)
	cfg.set_value("video", "title_classic", title_classic)
	cfg.save(PATH)


func apply() -> void:
	Sfx.set_volumes(master_volume, music_volume, sfx_volume)
	PixelArt.classic_cards = cards_classic
	TranslationServer.set_locale(Lang.resolve(language))
	if not Engine.is_editor_hint() and DisplayServer.get_name() != "headless":
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != mode:
			DisplayServer.window_set_mode(mode)
		get_tree().root.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER if pixel_perfect \
				else Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	changed.emit()


## Duración ajustada a la velocidad del juego.
func t(seconds: float) -> float:
	return seconds / maxf(game_speed, 0.1)

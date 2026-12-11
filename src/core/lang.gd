class_name Lang
extends RefCounted
## Traducciones: el texto en español es la clave (ver assets/i18n/textos.csv).
## Los Label y Button traducen solos su texto fijo; el texto armado con % pasa por Lang.t().

## "es" es el original (rioplatense, con voseo). "es_neutro" es el mismo idioma para Godot ("es"),
## pero con una traducción extra cargada encima que lo pasa a tuteo y saca el lunfardo
## (assets/i18n/neutro.csv, armado por tools/neutro_build.py).
const LOCALES := ["es", "es_neutro", "en", "pt_BR"]
const LOCALE_NAMES := {"es": "Español (Arg.)", "es_neutro": "Español (neutro)", "en": "English",
		"pt_BR": "Português"}
const NEUTRO_PATH := "res://assets/i18n/neutro.es.translation"

static var _neutro: Translation


static func t(s: String) -> String:
	return String(TranslationServer.translate(s))


## Idioma a usar: el elegido en Opciones, o el del sistema si es uno de los soportados.
static func resolve(choice: String) -> String:
	if choice == "es_neutro":
		return "es"
	if choice in LOCALES:
		return choice
	var os_locale := OS.get_locale()
	if os_locale.begins_with("pt"):
		return "pt_BR"
	if os_locale.begins_with("en"):
		return "en"
	return "es"


## Aplica el idioma elegido (incluido el español neutro).
static func apply(choice: String) -> void:
	if _neutro == null and ResourceLoader.exists(NEUTRO_PATH):
		_neutro = load(NEUTRO_PATH)
	if _neutro:
		TranslationServer.remove_translation(_neutro)
		if choice == "es_neutro":
			TranslationServer.add_translation(_neutro)
	var loc := resolve(choice)
	# Forzar el aviso de cambio de idioma aunque siga siendo "es" (para que los textos se rehagan)
	if TranslationServer.get_locale() == loc:
		TranslationServer.set_locale("en" if loc != "en" else "es")
	TranslationServer.set_locale(loc)

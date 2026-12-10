class_name Lang
extends RefCounted
## Traducciones: el texto en español es la clave (ver assets/i18n/textos.csv).
## Los Label y Button traducen solos su texto fijo; el texto armado con % pasa por Lang.t().

const LOCALES := ["es", "en", "pt_BR"]
const LOCALE_NAMES := {"es": "Español", "en": "English", "pt_BR": "Português"}


static func t(s: String) -> String:
	return String(TranslationServer.translate(s))


## Idioma a usar: el elegido en Opciones, o el del sistema si es uno de los soportados.
static func resolve(choice: String) -> String:
	if choice in LOCALES:
		return choice
	var os_locale := OS.get_locale()
	if os_locale.begins_with("pt"):
		return "pt_BR"
	if os_locale.begins_with("en"):
		return "en"
	return "es"

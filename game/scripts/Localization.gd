extends Node

# Traducciones español/inglés — a pedido del usuario ("por ahora solo
# español + inglés"; alemán/francés/chino quedan para una tanda futura, ver
# BITACORA). El resto del juego sigue teniendo texto escrito directo en
# GDScript (sin sistema de traducción central hasta ahora), así que esta
# primera tanda cubre las pantallas que un jugador nuevo ve más (pantalla de
# inicio, tutorial, barra superior, fila de piso, botones/avisos más
# comunes) — se va completando en tandas siguientes, string por string, sin
# tocar las que todavía no están acá (siguen en español directo).
#
# Uso: Localization.t("CLAVE") devuelve el texto en GameManager.language
# ("es" por default). Para strings con %s/%d, el llamador sigue aplicando
# el operador % como ya hacía antes (t() solo devuelve el formato crudo).

const STRINGS := {
	"splash_play": {"es": "Jugar", "en": "Play"},
	"close": {"es": "Cerrar", "en": "Close"},

	"tutorial_title": {"es": "¡Bienvenido a la mina!", "en": "Welcome to the mine!"},
	"tutorial_intro": {"es": "Tu mina todavía no produce sola — así la ponés a andar:", "en": "Your mine doesn't run on its own yet — here's how to get it going:"},
	"tutorial_step1": {"es": "Tocá \"Trabajar\" en el Piso 1 (más abajo, en la lista) para que el Minero empiece a picar — también podés tocar directamente al personaje.", "en": "Tap \"Work\" on Floor 1 (below, in the list) to get the Miner picking — you can also tap the character directly."},
	"tutorial_step2": {"es": "Mientras ese piso no tenga un potenciador instalado, vas a tener que ir tocando cada tanto para que no pare. Al juntar suficientes toques vas a poder \"Obtener potenciador\" — desde ahí ese piso trabaja solo, para siempre.", "en": "While that floor has no booster installed, you'll need to keep tapping every so often so it doesn't stop. Once you've tapped enough, you'll be able to \"Get booster\" — from then on that floor works on its own, forever."},
	"tutorial_step3": {"es": "Con el Dinero que ganes, subí el Nivel de cada piso (y el del Ascensorista/Recolector, tocando sus íconos arriba) para producir más rápido y en mayor cantidad.", "en": "With the Money you earn, level up each floor (and the Elevator Operator/Collector, by tapping their icons above) to produce faster and in bigger amounts."},
	"tutorial_ok": {"es": "¡Entendido!", "en": "Got it!"},

	"topbar_rate_manual": {"es": "toca cada trabajador para producir", "en": "tap each worker to produce"},
	"topbar_rate_auto": {"es": "%s/seg (automático)", "en": "%s/sec (automatic)"},

	"floor_locked": {"es": "Piso %d", "en": "Floor %d"},
	"floor_unlock": {"es": "Desbloquear (%s)", "en": "Unlock (%s)"},
	"floor_produce": {"es": "Piso %d — produce %s/seg", "en": "Floor %d — produces %s/sec"},
	"floor_level_btn": {"es": "Nivel %d", "en": "Level %d"},
	"floor_level_maxed": {"es": "Nivel máximo (%d)", "en": "Max level (%d)"},
	"work": {"es": "Trabajar", "en": "Work"},
	"get_booster": {"es": "Obtener potenciador", "en": "Get booster"},
	"claim": {"es": "Obtener", "en": "Claim"},
	"manual_mode": {"es": "manual", "en": "manual"},

	"level_up_buy": {"es": "Subir x%d — %s", "en": "Level up x%d — %s"},
	"level_up_short": {"es": "Te faltan %s", "en": "Need %s more"},

	"settings_language": {"es": "Idioma", "en": "Language"},
	"settings_title": {"es": "Ajustes", "en": "Settings"},
}


func t(key: String) -> String:
	if not STRINGS.has(key):
		return key
	var entry: Dictionary = STRINGS[key]
	var lang: String = GameManager.language
	return String(entry.get(lang, entry.get("es", key)))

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
	"cancel": {"es": "Cancelar", "en": "Cancel"},

	"tutorial_title": {"es": "¡Bienvenido a la mina!", "en": "Welcome to the mine!"},
	"tutorial_intro": {"es": "Tu mina todavía no produce sola — así la ponés a andar:", "en": "Your mine doesn't run on its own yet — here's how to get it going:"},
	"tutorial_step1": {"es": "Tocá \"Trabajar\" en el Piso 1 (más abajo, en la lista) para que el Minero empiece a picar — también podés tocar directamente al personaje.", "en": "Tap \"Work\" on Floor 1 (below, in the list) to get the Miner picking — you can also tap the character directly."},
	"tutorial_step2": {"es": "Con el Dinero que ganes, subí el Nivel de ese piso (botón \"Nivel N\"). Al llegar a Nivel 5 aparece un espacio vacío — tocalo para colocarle un potenciador, y desde ahí ese piso trabaja solo, para siempre.", "en": "Use the Money you earn to level up that floor (the \"Level N\" button). At Level 5 an empty slot appears — tap it to place a booster there, and from then on that floor works on its own, forever."},
	"tutorial_step3": {"es": "Lo mismo pasa con el Ascensorista y el Almacenero (tocá sus íconos arriba): mientras no lleguen a Nivel 10, tocalos para que trabajen a mano — al llegar a Nivel 10 también les aparece su espacio para el potenciador.", "en": "The same goes for the Elevator Operator and the Collector (tap their icons above): until they reach Level 10, tap them to work by hand — at Level 10 their own booster slot appears too."},
	"tutorial_ok": {"es": "¡Entendido!", "en": "Got it!"},
	"tutorial_next": {"es": "Siguiente", "en": "Next"},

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
	"potenciador_locked_tooltip": {"es": "Nivel %d/%d para desbloquear el potenciador", "en": "Level %d/%d to unlock the booster"},
	"potenciador_installed_tooltip": {"es": "Potenciador instalado — tocá para ver detalles", "en": "Booster installed — tap for details"},
	"manual_mode": {"es": "manual", "en": "manual"},

	"level_up_buy": {"es": "Subir x%d — %s", "en": "Level up x%d — %s"},
	"level_up_short": {"es": "Te faltan %s", "en": "Need %s more"},

	"settings_language": {"es": "Idioma", "en": "Language"},
	"settings_title": {"es": "Ajustes", "en": "Settings"},

	# ---------- Tanda 2 (continuación, ver BITACORA parte 97) ----------
	"role_minero": {"es": "Minero", "en": "Miner"},
	"role_ascensorista": {"es": "Ascensorista", "en": "Elevator Operator"},
	"role_recolector": {"es": "Recolector", "en": "Collector"},
	"role_level_title": {"es": "%s — Nivel %d", "en": "%s — Level %d"},

	"tooltip_continents": {"es": "Continentes", "en": "Continents"},
	"tooltip_events": {"es": "Eventos", "en": "Events"},
	"tooltip_remove_ads": {"es": "Quitar anuncios", "en": "Remove ads"},
	"tooltip_daily_chest": {"es": "Cofre diario", "en": "Daily chest"},
	"tooltip_nav_up": {"es": "Ir arriba (Piso 0)", "en": "Go up (Floor 0)"},
	"tooltip_nav_down": {"es": "Ir al piso actual", "en": "Go to current floor"},
	"tooltip_achievements": {"es": "Logros y misiones diarias", "en": "Achievements & daily missions"},
	"tooltip_vein_found": {"es": "¡Veta encontrada!", "en": "Vein found!"},
	"tooltip_booster_stash": {"es": "Almacén de potenciadores", "en": "Booster stash"},
	"tooltip_map_back": {"es": "Volver al mapa completo", "en": "Back to full map"},
	"tooltip_zoom_out": {"es": "Alejar", "en": "Zoom out"},
	"tooltip_zoom_in": {"es": "Acercar", "en": "Zoom in"},
	"tooltip_change_booster": {"es": "%s — cambiar potenciador", "en": "%s — change booster"},
	"tooltip_view_change_booster": {"es": "%s — ver estado / cambiar potenciador", "en": "%s — view status / change booster"},
	"tooltip_continents_pending": {"es": "Continentes — tenés %s esperando en otras minas", "en": "Continents — you have %s waiting in other mines"},
	"tooltip_event_active": {"es": "Evento: %s", "en": "Event: %s"},

	"prestige_title": {"es": "Prestigio", "en": "Prestige"},
	"choose_mine_title": {"es": "Elegir mina", "en": "Choose mine"},
	"reset_confirm_title": {"es": "¿Restablecer partida?", "en": "Reset progress?"},
	"wheel_title": {"es": "Rueda de bonus", "en": "Bonus wheel"},
	"event_title": {"es": "Evento", "en": "Event"},
	"minigame_title": {"es": "Minijuego: Memoria de minerales", "en": "Minigame: Mineral Memory"},

	"settings_sound": {"es": "Sonido: %s", "en": "Sound: %s"},
	"settings_music": {"es": "Música: %s", "en": "Music: %s"},
	"settings_on": {"es": "Activado", "en": "On"},
	"settings_off": {"es": "Desactivado", "en": "Off"},
	"settings_reset_desc": {"es": "Restablecer partida: borra todo el progreso (dinero, minas, pisos, potenciadores) y arranca de cero. Las compras (Quitar anuncios / PREMIUM) no se pierden.", "en": "Reset progress: erases all progress (money, mines, floors, boosters) and starts from zero. Purchases (Remove ads / PREMIUM) are not lost."},
	"settings_reset_btn": {"es": "Restablecer partida", "en": "Reset progress"},
	"reset_warn": {"es": "Esto borra TODO el progreso de la partida — no se puede deshacer.", "en": "This erases ALL of your progress — it cannot be undone."},
	"reset_confirm_btn": {"es": "Sí, borrar todo y empezar de nuevo", "en": "Yes, erase everything and start over"},

	"skins_intro": {"es": "Cambiá el traje de cada personaje. Las skins baratas duran 15 días; la Diamante es para siempre y da un bono de producción permanente.", "en": "Change each character's outfit. Cheap skins last 15 days; the Diamond one is forever and gives a permanent production bonus."},
	"skins_default_look": {"es": "Look de siempre", "en": "Default look"},
	"skins_buy": {"es": "Comprar $%.2f", "en": "Buy $%.2f"},
	"skins_equip": {"es": "Equipar", "en": "Equip"},
	"skins_activate_effect": {"es": "Activar efecto", "en": "Activate effect"},
	"skins_effect_active": {"es": "Efecto activo", "en": "Effect active"},
	"skins_cosmetic_only": {"es": "Solo cosmética", "en": "Cosmetic only"},
	"skins_effect_desc": {"es": "+%d%% velocidad por %d min (activable)", "en": "+%d%% speed for %d min (activatable)"},
	"skins_permanent_desc": {"es": "+%d%% de producción PERMANENTE mientras esté puesta — no hace falta activarla", "en": "+%d%% PERMANENT production while equipped — no need to activate it"},
	"skins_duration_notice": {"es": "Dura %d días desde la compra", "en": "Lasts %d days after purchase"},
	"skins_permanent_notice": {"es": "¡Para siempre, nunca vence!", "en": "Forever, never expires!"},
	"skins_expires_in": {"es": "Vence en %d día(s)", "en": "Expires in %d day(s)"},
	"pets_intro": {"es": "Colocá una mascota en la mina — cada una da un beneficio PERMANENTE distinto mientras esté puesta. Se compran con Cristales (la moneda de Prestigio).", "en": "Place a pet in the mine — each one gives a different PERMANENT benefit while equipped. They're bought with Crystals (the Prestige currency)."},
	"pets_default_look": {"es": "Sin mascota", "en": "No pet"},
	"pets_buy": {"es": "Comprar %d Cristales", "en": "Buy %d Crystals"},
	"pets_bonus_production": {"es": "+%d%% a TODA la producción, para siempre", "en": "+%d%% to ALL production, forever"},
	"pets_bonus_offline": {"es": "+%d%% a lo que ganás por Ganancia Offline", "en": "+%d%% to your Offline Earnings"},
	"pets_bonus_discount": {"es": "-%d%% al costo de desbloquear pisos", "en": "-%d%% off the cost of unlocking floors"},
	"pets_bonus_ad_bonus": {"es": "+%d%% al premio de \"¡Veta encontrada!\"", "en": "+%d%% to the \"Vein found!\" ad bonus reward"},

	# ---------- Logros y misiones diarias (parte 103) ----------
	"crystals_word": {"es": "Cristales", "en": "Crystals"},
	"daily_missions_title": {"es": "Misiones diarias", "en": "Daily missions"},
	"daily_missions_reset_in": {"es": "Se reinician en %s.", "en": "Resets in %s."},
	"mission_claim_btn": {"es": "Reclamar", "en": "Claim"},
	"mission_claimed_btn": {"es": "Reclamado", "en": "Claimed"},
	"mission_pending_btn": {"es": "Falta", "en": "Not yet"},
	"achievements_title": {"es": "Logros (%d/%d)", "en": "Achievements (%d/%d)"},
	"achievements_permanent_note": {"es": "Permanentes — ni prestigiar ni restablecer la partida los saca.", "en": "Permanent — neither prestiging nor resetting the game removes them."},
	"achievements_unlocked_header": {"es": "Conseguidos", "en": "Unlocked"},
	"achievements_locked_header": {"es": "Por conseguir", "en": "To unlock"},
	"achievement_unlocked_label": {"es": "¡Conseguido!", "en": "Unlocked!"},
	"achievement_unlock_notification": {"es": "🏆 Logro: %s (+%s)", "en": "🏆 Achievement: %s (+%s)"},

	"mission_manual_taps_name": {"es": "Manos a la obra", "en": "Hands on deck"},
	"mission_manual_taps_desc": {"es": "Trabajá a mano (Minero/Ascensorista/Recolector) 15 veces", "en": "Work by hand (Miner/Elevator Operator/Collector) 15 times"},
	"mission_potenciadores_name": {"es": "Buscador de potenciadores", "en": "Booster hunter"},
	"mission_potenciadores_desc": {"es": "Conseguí 1 potenciador (piso, rol, o comprado)", "en": "Get 1 booster (floor, role, or bought)"},
	"mission_level_ups_name": {"es": "Mejorando todo", "en": "Upgrading everything"},
	"mission_level_ups_desc": {"es": "Subí de Nivel un piso 3 veces", "en": "Level up a floor 3 times"},

	"ach_floors_5_name": {"es": "Picapiedra", "en": "Stonebreaker"},
	"ach_floors_5_desc": {"es": "Desbloqueá 5 pisos en total (sumando todas las minas y prestigios)", "en": "Unlock 5 floors in total (across all mines and prestiges)"},
	"ach_floors_25_name": {"es": "Excavador", "en": "Excavator"},
	"ach_floors_25_desc": {"es": "Desbloqueá 25 pisos en total", "en": "Unlock 25 floors in total"},
	"ach_floors_100_name": {"es": "Topo incansable", "en": "Tireless mole"},
	"ach_floors_100_desc": {"es": "Desbloqueá 100 pisos en total", "en": "Unlock 100 floors in total"},
	"ach_level_50_name": {"es": "Especialista", "en": "Specialist"},
	"ach_level_50_desc": {"es": "Subí un piso a Nivel 50", "en": "Level up a floor to Level 50"},
	"ach_level_100_name": {"es": "Maestro minero", "en": "Master miner"},
	"ach_level_100_desc": {"es": "Subí un piso a Nivel 100", "en": "Level up a floor to Level 100"},
	"ach_prestige_1_name": {"es": "Primer renacer", "en": "First rebirth"},
	"ach_prestige_1_desc": {"es": "Prestigiá por primera vez", "en": "Prestige for the first time"},
	"ach_prestige_5_name": {"es": "Veterano", "en": "Veteran"},
	"ach_prestige_5_desc": {"es": "Prestigiá 5 veces", "en": "Prestige 5 times"},
	"ach_prestige_20_name": {"es": "Leyenda de la mina", "en": "Legend of the mine"},
	"ach_prestige_20_desc": {"es": "Prestigiá 20 veces", "en": "Prestige 20 times"},
	"ach_pot_1_name": {"es": "Primer potenciador", "en": "First booster"},
	"ach_pot_1_desc": {"es": "Conseguí tu primer potenciador", "en": "Get your first booster"},
	"ach_pot_10_name": {"es": "Coleccionista", "en": "Collector"},
	"ach_pot_10_desc": {"es": "Conseguí 10 potenciadores en total", "en": "Get 10 boosters in total"},
	"ach_mines_3_name": {"es": "Explorador", "en": "Explorer"},
	"ach_mines_3_desc": {"es": "Desbloqueá 3 minas distintas", "en": "Unlock 3 different mines"},
	"ach_mines_all_c1_name": {"es": "Dueño del Continente 1", "en": "Owner of Continent 1"},
	"ach_mines_all_c1_desc": {"es": "Desbloqueá las 5 minas del Continente 1", "en": "Unlock all 5 mines of Continent 1"},
	"ach_continent_2_name": {"es": "Nuevo continente", "en": "New continent"},
	"ach_continent_2_desc": {"es": "Desbloqueá el Continente 2", "en": "Unlock Continent 2"},
	"ach_money_1m_name": {"es": "Primer millón", "en": "First million"},
	"ach_money_1m_desc": {"es": "Ganá 1.000.000 de Dinero en total (de toda la partida)", "en": "Earn 1,000,000 Money in total (across the whole game)"},
	"ach_money_1b_name": {"es": "Magnate", "en": "Tycoon"},
	"ach_money_1b_desc": {"es": "Ganá 1.000.000.000 de Dinero en total", "en": "Earn 1,000,000,000 Money in total"},

	"skin_minero_plata_name": {"es": "Minero Plateado", "en": "Silver Miner"},
	"skin_minero_esmeralda_name": {"es": "Minero Esmeralda", "en": "Emerald Miner"},
	"skin_minero_diamante_name": {"es": "Minero Diamante", "en": "Diamond Miner"},
	"skin_ascensorista_plata_name": {"es": "Ascensorista Plateado", "en": "Silver Elevator Operator"},
	"skin_ascensorista_esmeralda_name": {"es": "Ascensorista Esmeralda", "en": "Emerald Elevator Operator"},
	"skin_ascensorista_diamante_name": {"es": "Ascensorista Diamante", "en": "Diamond Elevator Operator"},
	"skin_recolector_plata_name": {"es": "Recolector Plateado", "en": "Silver Collector"},
	"skin_recolector_esmeralda_name": {"es": "Recolector Esmeralda", "en": "Emerald Collector"},
	"skin_recolector_diamante_name": {"es": "Recolector Diamante", "en": "Diamond Collector"},
}


func t(key: String) -> String:
	if not STRINGS.has(key):
		return key
	var entry: Dictionary = STRINGS[key]
	var lang: String = GameManager.language
	return String(entry.get(lang, entry.get("es", key)))

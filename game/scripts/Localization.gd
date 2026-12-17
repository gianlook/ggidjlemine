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
	"tutorial_step4": {"es": "Abajo del todo hay más secciones (Prestigio, Minas, PREMIUM, Skins, Mascota, Eventos...) — los puntitos rojos te muestran cuáles todavía no abriste. Si en algún momento te perdés, Ajustes ⚙️ tiene una Guía con todo explicado.", "en": "Further down there are more sections (Prestige, Mines, PREMIUM, Skins, Pet, Events...) — the red dots show you which ones you haven't opened yet. If you ever get lost, Settings ⚙️ has a Guide that explains everything."},
	"tutorial_ok": {"es": "¡Entendido!", "en": "Got it!"},
	"tutorial_next": {"es": "Siguiente", "en": "Next"},

	"topbar_rate_manual": {"es": "toca cada trabajador para producir", "en": "tap each worker to produce"},
	"topbar_rate_auto": {"es": "%s/seg (automático)", "en": "%s/sec (automatic)"},

	"floor_locked": {"es": "Piso %d", "en": "Floor %d"},
	"floor_unlock": {"es": "Desbloquear (%s)", "en": "Unlock (%s)"},
	"floor_level_btn": {"es": "Nivel %d", "en": "Level %d"},
	"floor_number_label": {"es": "Piso %d", "en": "Floor %d"},
	"floor_rate_per_sec": {"es": "%s/seg", "en": "%s/sec"},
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
	# Fase 12 (parte 109): el emoji 🏆 se veía como un cuadradito roto (la
	# fuente por defecto de Godot no tiene glifos de emoji a color) — se saca
	# el emoji y se deja el texto solo, igual que ya se hace en el resto de
	# los textos del juego (que usan íconos de verdad, no emojis, para esto).
	"achievement_unlock_notification": {"es": "Logro: %s (+%s)", "en": "Achievement: %s (+%s)"},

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

	# ---------- Minas y Continentes (parte 104) ----------
	"mine_carbon_name": {"es": "Mina de Carbón", "en": "Coal Mine"},
	"mine_carbon_material": {"es": "Carbón", "en": "Coal"},
	"mine_cobre_name": {"es": "Mina de Cobre", "en": "Copper Mine"},
	"mine_cobre_material": {"es": "Cobre", "en": "Copper"},
	"mine_plata_name": {"es": "Mina de Plata", "en": "Silver Mine"},
	"mine_plata_material": {"es": "Plata", "en": "Silver"},
	"mine_oro_name": {"es": "Mina de Oro", "en": "Gold Mine"},
	"mine_oro_material": {"es": "Oro", "en": "Gold"},
	"mine_diamante_name": {"es": "Mina de Diamante", "en": "Diamond Mine"},
	"mine_diamante_material": {"es": "Diamante", "en": "Diamond"},
	"mine_esmeralda_name": {"es": "Mina de Esmeralda", "en": "Emerald Mine"},
	"mine_esmeralda_material": {"es": "Esmeralda", "en": "Emerald"},
	"mine_rubi_name": {"es": "Mina de Rubí", "en": "Ruby Mine"},
	"mine_rubi_material": {"es": "Rubí", "en": "Ruby"},
	"mine_zafiro_name": {"es": "Mina de Zafiro", "en": "Sapphire Mine"},
	"mine_zafiro_material": {"es": "Zafiro", "en": "Sapphire"},
	"mine_amatista_name": {"es": "Mina de Amatista", "en": "Amethyst Mine"},
	"mine_amatista_material": {"es": "Amatista", "en": "Amethyst"},
	"mine_topacio_name": {"es": "Mina de Topacio", "en": "Topaz Mine"},
	"mine_topacio_material": {"es": "Topacio", "en": "Topaz"},
	"mine_platino_name": {"es": "Mina de Platino", "en": "Platinum Mine"},
	"mine_platino_material": {"es": "Platino", "en": "Platinum"},
	"mine_titanio_name": {"es": "Mina de Titanio", "en": "Titanium Mine"},
	"mine_titanio_material": {"es": "Titanio", "en": "Titanium"},
	"mine_mercurio_name": {"es": "Mina de Mercurio", "en": "Mercury Mine"},
	"mine_mercurio_material": {"es": "Mercurio", "en": "Mercury"},
	"mine_uranio_name": {"es": "Mina de Uranio", "en": "Uranium Mine"},
	"mine_uranio_material": {"es": "Uranio", "en": "Uranium"},
	"mine_paladio_name": {"es": "Mina de Paladio", "en": "Palladium Mine"},
	"mine_paladio_material": {"es": "Paladio", "en": "Palladium"},
	"mine_cuarzo_name": {"es": "Mina de Cuarzo", "en": "Quartz Mine"},
	"mine_cuarzo_material": {"es": "Cuarzo", "en": "Quartz"},
	"mine_opalo_name": {"es": "Mina de Ópalo", "en": "Opal Mine"},
	"mine_opalo_material": {"es": "Ópalo", "en": "Opal"},
	"mine_jade_name": {"es": "Mina de Jade", "en": "Jade Mine"},
	"mine_jade_material": {"es": "Jade", "en": "Jade"},
	"mine_turquesa_name": {"es": "Mina de Turquesa", "en": "Turquoise Mine"},
	"mine_turquesa_material": {"es": "Turquesa", "en": "Turquoise"},
	"mine_obsidiana_name": {"es": "Mina de Obsidiana", "en": "Obsidian Mine"},
	"mine_obsidiana_material": {"es": "Obsidiana", "en": "Obsidian"},
	"mine_meteorito_name": {"es": "Mina del Meteorito", "en": "Meteorite Mine"},
	"mine_meteorito_material": {"es": "Meteorito", "en": "Meteorite"},
	"mine_estrella_name": {"es": "Mina de la Estrella", "en": "Star Mine"},
	"mine_estrella_material": {"es": "Estrella", "en": "Star"},
	"mine_nebulosa_name": {"es": "Mina de la Nebulosa", "en": "Nebula Mine"},
	"mine_nebulosa_material": {"es": "Nebulosa", "en": "Nebula"},
	"mine_cometa_name": {"es": "Mina del Cometa", "en": "Comet Mine"},
	"mine_cometa_material": {"es": "Cometa", "en": "Comet"},
	"mine_supernova_name": {"es": "Mina de la Supernova", "en": "Supernova Mine"},
	"mine_supernova_material": {"es": "Supernova", "en": "Supernova"},

	"continent_1_name": {"es": "Continente 1", "en": "Continent 1"},
	"continent_2_name": {"es": "Continente 2", "en": "Continent 2"},
	"continent_3_name": {"es": "Continente 3", "en": "Continent 3"},
	"continent_4_name": {"es": "Continente 4", "en": "Continent 4"},
	"continent_5_name": {"es": "Continente 5", "en": "Continent 5"},

	"tooltip_mine_prefix": {"es": "Mina: %s", "en": "Mine: %s"},
	"mine_btn_enter": {"es": "Entrar", "en": "Enter"},
	"mine_btn_locked": {"es": "Bloqueada", "en": "Locked"},
	"mine_popup_btn_active": {"es": "Activa", "en": "Active"},
	"continent_map_btn_playing": {"es": "Jugando", "en": "Playing"},

	"choose_mine_intro": {"es": "Cada mina tiene su propio progreso de pisos — el Dinero y los Cristales son compartidos entre todas.", "en": "Each mine has its own floor progress — Money and Crystals are shared across all of them."},
	"mine_speed_note": {"es": " (velocidad x%.2f)", "en": " (speed x%.2f)"},
	"buff_descuento": {"es": "Descuento", "en": "Discount"},
	"buff_velocidad": {"es": "Velocidad", "en": "Speed"},
	"buff_efecto_minero": {"es": "Efecto Minero", "en": "Miner Effect"},
	"buff_efecto_ascensorista": {"es": "Efecto Ascensorista", "en": "Elevator Operator Effect"},
	"buff_efecto_recolector": {"es": "Efecto Recolector", "en": "Collector Effect"},
	"active_buffs_prefix": {"es": "Activo: ", "en": "Active: "},
	"active_buffs_prefix_role": {"es": "Activo ahora: ", "en": "Active now: "},
	"mine_row_playing_now": {"es": "%s (jugando ahora)%s", "en": "%s (playing now)%s"},
	"mine_row_locked_note": {"es": "%s%s — se desbloquea prestigiando la mina anterior", "en": "%s%s — unlocks by prestiging the previous mine"},

	"prestige_bonus_current": {"es": "Bono permanente actual: +%.0f%% de producción en toda la mina.", "en": "Current permanent bonus: +%.0f%% production across the whole mine."},
	"prestige_explain": {"es": "Prestigiar reinicia la mina (pisos, roles, potenciadores y el dinero de esta corrida) a cambio de Cristales — que quedan para siempre y suben el bono permanente de arriba. Solo tiene sentido cuando ya tenés la mina 100% automatizada.", "en": "Prestiging resets the mine (floors, roles, boosters and this run's money) in exchange for Crystals — which stay forever and raise the permanent bonus above. It's only worth it once your mine is 100% automated."},
	"prestige_status_not_automatic": {"es": "Todavía falta automatizar toda la mina para poder prestigiar.", "en": "You still need to fully automate the mine before you can prestige."},
	"prestige_status_not_enough": {"es": "Todavía no acumulaste suficiente producción total para ganar ni 1 Cristal. Seguí jugando un poco más.", "en": "You haven't earned enough total production yet to get even 1 Crystal. Keep playing a bit more."},
	"prestige_status_will_earn": {"es": "Vas a ganar %d Cristales.", "en": "You're about to earn %d Crystals."},
	"prestige_status_also_unlocks": {"es": " También desbloqueás %s.", "en": " You'll also unlock %s."},
	"prestige_confirm_btn": {"es": "Prestigiar ahora (+%d Cristales)", "en": "Prestige now (+%d Crystals)"},

	"continent_map_title": {"es": "Mapa de Continentes", "en": "Continent Map"},
	# Fase 12 (parte 109): mismo bug de emoji roto (🗺) que achievement_unlock_
	# notification — ahora el ícono de verdad (ICON_GLOBE) va en btn.icon, ver
	# _build_continent_map_layer.
	"continent_map_back_btn": {"es": "Mapa", "en": "Map"},
	"continent_map_hint": {"es": "Tocá una isla para entrar", "en": "Tap an island to enter"},
	"continent_map_progress_overview": {"es": "%d/%d minas desbloqueadas", "en": "%d/%d mines unlocked"},
	"continent_map_progress_detail": {"es": "%d/%d minas", "en": "%d/%d mines"},
	"continent_map_minigame_prompt": {"es": "¡Completaste las %d minas! Jugá el minijuego para desbloquear el siguiente continente.", "en": "You completed all %d mines! Play the minigame to unlock the next continent."},
	"minigame_btn_label": {"es": "Minijuego", "en": "Minigame"},

	"memory_game_intro": {"es": "Encontrá los %d pares de símbolos iguales, con máximo %d errores. Premio: %s Cristales.", "en": "Find the %d matching pairs of symbols, with a maximum of %d mistakes. Prize: %s Crystals."},
	"memory_game_start_btn": {"es": "Jugar", "en": "Play"},
	"memory_game_won": {"es": "¡Ganaste! Te llevás %s Cristales.", "en": "You won! You get %s Crystals."},
	"memory_game_lost": {"es": "Se acabaron los intentos — probá de nuevo.", "en": "Out of tries — try again."},
	"memory_game_again_btn": {"es": "Jugar de nuevo", "en": "Play again"},
	"memory_game_mistakes_status": {"es": "Errores: %d/%d", "en": "Mistakes: %d/%d"},
	"memory_game_continue_btn": {"es": "Continuar", "en": "Continue"},
	"memory_game_quit_btn": {"es": "Salir del minijuego", "en": "Quit minigame"},

	# Fase 11 (parte 108) — Guía / Cómo jugar: a pedido del usuario, un
	# resumen de TODO el juego siempre accesible (Ajustes → Guía), para el
	# jugador que no se acuerda para qué sirve tal o cual ícono.
	"guide_title": {"es": "Guía — Cómo jugar", "en": "Guide — How to play"},
	# Fase 12 (parte 109): mismo bug de emoji roto (📖) — sacado.
	"settings_guide_btn": {"es": "Guía — Cómo jugar", "en": "Guide — How to play"},
	"guide_intro": {"es": "Un repaso rápido de cada parte del juego. Podés volver acá cuando quieras desde Ajustes.", "en": "A quick rundown of every part of the game. You can come back here anytime from Settings."},
	"guide_section_floors_title": {"es": "Pisos y Minero", "en": "Floors and Miner"},
	"guide_section_floors_desc": {"es": "Cada piso tiene un Minero. Tocá \"Trabajar\" (o al personaje) para picar a mano y ganar Dinero. Con ese Dinero subís el Nivel del piso — cuanto más alto, más produce.", "en": "Each floor has a Miner. Tap \"Work\" (or the character) to mine by hand and earn Money. Use that Money to level up the floor — the higher the level, the more it produces."},
	"guide_section_roles_title": {"es": "Ascensorista y Almacenero", "en": "Elevator Operator and Collector"},
	"guide_section_roles_desc": {"es": "El Ascensorista sube el Dinero de cada piso, y el Almacenero lo deposita. Mientras no tengan Nivel, hay que tocarlos a mano (arriba de la pantalla) para que trabajen, igual que un Minero.", "en": "The Elevator Operator carries the Money up from each floor, and the Collector deposits it. Until they're leveled up, tap them by hand (at the top of the screen) to get them working, just like a Miner."},
	"guide_section_potenciadores_title": {"es": "Potenciadores (automatización)", "en": "Boosters (automation)"},
	"guide_section_potenciadores_desc": {"es": "Al llegar a cierto Nivel (Piso: 5. Ascensorista/Almacenero: 10) aparece un espacio vacío — tocalo para colocar un potenciador. Desde ese momento, ese piso o rol trabaja solo para siempre, sin que lo toques.", "en": "At a certain Level (Floor: 5. Elevator Operator/Collector: 10) an empty slot appears — tap it to place a booster. From then on, that floor or role works on its own forever, without you tapping it."},
	"guide_section_prestige_title": {"es": "Prestigio (ícono del cristal)", "en": "Prestige (crystal icon)"},
	"guide_section_prestige_desc": {"es": "Cuando toda la mina ya está automatizada, Prestigiar la reinicia a cambio de Cristales permanentes, que suben un bono para siempre. Conviene hacerlo cuando el progreso se sienta lento.", "en": "Once the whole mine is fully automated, Prestiging resets it in exchange for permanent Crystals, which raise a bonus forever. It's worth doing once progress starts to feel slow."},
	"guide_section_mines_title": {"es": "Minas y Continentes", "en": "Mines and Continents"},
	"guide_section_mines_desc": {"es": "Hay varias minas para desbloquear (ícono de flechas) agrupadas en Continentes (ícono del globo). Cada mina tiene su propio progreso de pisos, pero el Dinero y los Cristales son compartidos entre todas.", "en": "There are several mines to unlock (swap-arrows icon) grouped into Continents (globe icon). Each mine has its own floor progress, but Money and Crystals are shared across all of them."},
	"guide_section_achievements_title": {"es": "Logros y Misiones diarias", "en": "Achievements and Daily Missions"},
	"guide_section_achievements_desc": {"es": "El trofeo arriba de la pantalla abre los Logros (premios permanentes por hitos) y las Misiones diarias (se reinician cada día, dan Cristales o Dinero al completarlas).", "en": "The trophy icon at the top opens Achievements (permanent rewards for milestones) and Daily Missions (reset every day, give Crystals or Money when completed)."},
	"guide_section_skins_pets_title": {"es": "Skins y Mascota", "en": "Skins and Pet"},
	"guide_section_skins_pets_desc": {"es": "Las Skins cambian el aspecto de tus trabajadores (algunas también dan un efecto extra). La Mascota se compra con Cristales y da un bono permanente mientras esté puesta.", "en": "Skins change how your workers look (some also give an extra effect). The Pet is bought with Crystals and gives a permanent bonus while equipped."},
	"guide_section_premium_title": {"es": "PREMIUM", "en": "PREMIUM"},
	"guide_section_premium_desc": {"es": "Una suscripción opcional con bonos extra todo el tiempo que esté activa (producción, sin anuncios, etc.).", "en": "An optional subscription with extra bonuses for as long as it's active (production, no ads, etc.)."},
	"guide_section_boost_title": {"es": "Potenciar / Fueguito", "en": "Boost / Fire boost"},
	"guide_section_boost_desc": {"es": "El botón grande y verde de abajo (\"Potenciar\") da x2 a la ganancia por un rato — es gratis, simulando ver un anuncio. \"Fueguito\" aparece después de desbloquear los 5 Continentes y hace lo mismo pero en todos a la vez.", "en": "The big green button at the bottom (\"Boost\") gives x2 earnings for a while — it's free, simulating watching an ad. \"Fire boost\" appears after unlocking all 5 Continents and does the same across all of them at once."},
	"guide_section_events_title": {"es": "Eventos y Rueda de bonus", "en": "Events and Bonus Wheel"},
	"guide_section_events_desc": {"es": "El ícono de destello (abajo) muestra el evento temporal activo, si hay alguno. La Rueda de bonus (arriba) da un giro gratis por día con premios variados.", "en": "The sparkle icon (bottom) shows the current temporary event, if there is one. The Bonus Wheel (top) gives one free spin per day with varied prizes."},

	# Fase 13 (parte 110) — aviso al llegar al Nivel que desbloquea el espacio
	# de potenciador de un piso/rol (ver GameManager.floor_potenciador_
	# unlocked/role_potenciador_unlocked), a pedido del usuario.
	"floor_potenciador_unlocked_msg": {"es": "¡Piso %d llegó a Nivel %d! Ya podés colocarle un potenciador para que trabaje solo.", "en": "Floor %d reached Level %d! You can now place a booster so it works on its own."},
	"role_potenciador_unlocked_msg": {"es": "¡%s llegó a Nivel %d! Ya podés colocarle un potenciador para que trabaje solo.", "en": "%s reached Level %d! You can now place a booster so it works on its own."},

	# Fase 14 (parte 111) — plan de simplificación de botones: Tienda
	# (Evento+PREMIUM+Skins+Mascota) y Recompensas (Logros+Misiones+Rueda).
	"tooltip_tienda": {"es": "Tienda", "en": "Shop"},
	"tienda_title": {"es": "Tienda", "en": "Shop"},
	"tienda_section_event": {"es": "Evento", "en": "Event"},
	"tienda_section_skins": {"es": "Skins", "en": "Skins"},
	"tienda_section_pets": {"es": "Mascota", "en": "Pet"},
	"tooltip_recompensas": {"es": "Recompensas", "en": "Rewards"},
	"recompensas_title": {"es": "Recompensas", "en": "Rewards"},
	"recompensas_section_wheel": {"es": "Rueda de bonus", "en": "Bonus wheel"},

	# Fase 15 (parte 112) — minijuego nuevo "Carrera de Pico".
	"recompensas_section_tap_rush": {"es": "Carrera de Pico", "en": "Pickaxe Rush"},
	"tap_rush_title": {"es": "Carrera de Pico", "en": "Pickaxe Rush"},
	"tap_rush_open_btn": {"es": "Jugar", "en": "Play"},
	"tap_rush_intro": {"es": "Picá lo que cae antes de que llegue al piso — tenés %d segundos. Cada uno vale %s Cristales (los de Cristal valen el triple).", "en": "Tap what falls before it hits the ground — you have %d seconds. Each one is worth %s Crystals (crystal ones are worth triple)."},
	"tap_rush_start_btn": {"es": "Empezar", "en": "Start"},
	"tap_rush_again_btn": {"es": "Jugar de nuevo", "en": "Play again"},
	"tap_rush_score": {"es": "Puntos: %d", "en": "Score: %d"},
	"tap_rush_result": {"es": "¡Agarraste %d! Ganaste %s Cristales.", "en": "You caught %d! You won %s Crystals."},
}


func t(key: String) -> String:
	if not STRINGS.has(key):
		return key
	var entry: Dictionary = STRINGS[key]
	var lang: String = GameManager.language
	return String(entry.get(lang, entry.get("es", key)))

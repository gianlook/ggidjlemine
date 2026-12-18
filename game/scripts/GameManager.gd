extends Node

# ============================================================
# Mina Wiki Idle — GameManager (prototipo Fase 2, sin arte final)
# Contiene todo el estado y las reglas del juego.
# Todos los valores marcados como "placeholder" son de prueba,
# se ajustan más adelante jugando (balance real).
# ============================================================

signal state_changed

# Se emite al desbloquear un logro nuevo (ver _check_achievements()) — Main.gd
# la usa para mostrar un aviso flotante en el momento, además de la lista
# completa en el popup de Logros.
signal achievement_unlocked(achievement_id)

# Fase 13 (parte 110) — a pedido del usuario: cuando un piso/rol llega por
# primera vez al Nivel que desbloquea su espacio de potenciador, un aviso
# flotante lo explica en el momento (antes esto solo se explicaba una vez, de
# forma abstracta, en el tutorial inicial). Se emiten exactamente en el
# cruce del umbral (ver level_up_floor/level_up_floor_multi/level_up_role/
# level_up_role_multi), nunca de nuevo para ese mismo piso/rol.
signal floor_potenciador_unlocked(floor_index)
signal role_potenciador_unlocked(role_name)

# Fase 16 (parte 118) — Álbum de minerales: se emite cada vez que aparece un
# mineral nuevo al azar (ver _tick_mineral_find/_grant_random_mineral),
# repetido o no — Main.gd lo usa para el aviso flotante en el momento.
signal mineral_found(mineral_id, is_new)

# Fase 16 (parte 120) — Nivel de cuenta: se emite cada vez que sube de Nivel
# (puede subir más de uno de una sola vez, ver _add_account_xp) — Main.gd lo
# usa para el aviso flotante en el momento.
signal account_level_up(new_level)

# ---------- Configuración de los pisos de la mina (Minero) ----------
const NUM_FLOORS := 30
const FLOOR_PRODUCTION_GROWTH := 4.5      # cada piso produce ~4.5x el anterior
const FLOOR_COST_GROWTH := 1.65           # cada piso cuesta más desbloquear que el anterior
const FLOOR_1_BASE_PRODUCTION := 1.0      # placeholder
const FLOOR_1_UNLOCK_COST := 10.0         # placeholder

# ---------- Ascensorista / Recolector (capacidad base) ----------
const ELEVATOR_BASE_CAPACITY := 5.0       # placeholder, unidades/seg
const COLLECTOR_BASE_CAPACITY := 5.0      # placeholder, unidades/seg
const MANUAL_TAP_SECONDS := 1.0           # cada toque manual equivale a "1 seg" de trabajo

# ---------- Combo de toques manuales ----------
# Premia tocar seguido (Minero/Ascensorista/Recolector, siempre que estén en
# modo manual) con un multiplicador temporal — sin esto, una vez que un rol
# tiene todo automatizado no hay ninguna razón para seguir tocando a mano, y
# antes de eso tocar rápido o lento daba exactamente lo mismo. Se resetea
# solo si el jugador deja pasar más de MANUAL_COMBO_WINDOW_SECONDS sin tocar.
const MANUAL_COMBO_WINDOW_SECONDS := 2.0
const MANUAL_COMBO_MAX_STEPS := 20
const MANUAL_COMBO_BONUS_PER_STEP := 0.02  # +2% por escalón, hasta +40% al tope

var manual_combo_steps: int = 0
var _manual_combo_last_tap_unix: float = 0.0

# ---------- Nivel de piso (sube gastando Dinero, hasta un tope) ----------
# A pedido del usuario: antes lo único que "subía" por piso era tap_level, un
# contador de 0 a 5 que solo servía para habilitar UN potenciador y ahí se
# quedaba — no había ninguna razón para seguir jugando ese piso después. Este
# "Nivel" es aparte: sube el propio "production" del piso cada vez que se
# compra con Dinero (más caro cada nivel), y le da al jugador un motivo
# permanente para seguir jugando y ganando más — hasta FLOOR_MAX_LEVEL (a
# pedido del usuario, que lo quería como un tope real y no solo algo tan caro
# que en la práctica no se pudiera superar).
const FLOOR_LEVEL_COST_BASE_MULT := 0.6    # nivel 2 cuesta 60% del costo de desbloqueo del piso
const FLOOR_LEVEL_COST_GROWTH := 1.15      # cada nivel siguiente cuesta 15% más que el anterior
const FLOOR_LEVEL_PRODUCTION_GROWTH := 1.10 # cada nivel multiplica x1.10 la producción del piso
const FLOOR_MAX_LEVEL := 1000

# ---------- Nivel de Ascensorista/Recolector (mismo sistema que el de piso,
# hasta el mismo tope FLOOR_MAX_LEVEL) ----------
# A pedido del usuario: "el ascensorista no tiene niveles... así debería
# empezar también con un nivel pequeño y subir hasta 1000, y en los niveles
# altos que recoja más rápido y mayor cantidad". Antes su capacidad
# (ELEVATOR_BASE_CAPACITY/COLLECTOR_BASE_CAPACITY) era un número fijo
# ("placeholder" según su propio comentario) que no subía nunca — con hasta
# 30 pisos sumando producción, ese número fijo terminaba siendo un cuello de
# botella real apenas la mina avanzaba. ROLE_LEVEL_CAPACITY_GROWTH es un poco
# más alto que FLOOR_LEVEL_PRODUCTION_GROWTH (1.10) a propósito: un solo rol
# tiene que poder seguirle el ritmo a la SUMA de hasta 30 pisos, no a uno
# solo, así que necesita crecer más rápido por nivel para no quedarse atrás
# ("básate en esa proporción", como pidió el usuario). El costo usa la misma
# curva que los pisos (FLOOR_LEVEL_COST_GROWTH), con un costo base propio
# porque Ascensorista/Recolector no tienen "unlock_cost" (no se desbloquean,
# ya vienen con la mina).
const ROLE_LEVEL_COST_BASE := 40.0
const ROLE_LEVEL_COST_GROWTH := FLOOR_LEVEL_COST_GROWTH
const ROLE_LEVEL_CAPACITY_GROWTH := 1.13

# ---------- Automatización: Nivel necesario para habilitar el espacio de potenciador ----------
# A pedido del usuario: antes esto dependía de tocar manualmente un número
# fijo de veces (tap_level, ver más abajo); ahora depende del NIVEL real del
# piso/rol (el mismo sistema 1-1000 de level_up_floor()/level_up_role()) —
# "hasta que ese piso llegue a nivel 5... el ascensorista/almacenero a nivel
# 10, ahí recién se activa su potenciador". Mientras tanto se sigue
# trabajando a mano (tap_floor()/tap_role()), que no cambió.
const FLOOR_POTENCIADOR_LEVEL_REQUIRED := 5
const ROLE_POTENCIADOR_LEVEL_REQUIRED := 10

# ---------- Potenciadores: sorteo al obtener uno ----------
# Probabilidades por nivel (de más raro a más común). Deben sumar 100.
const POTENCIADOR_LEVEL_CHANCES := [
	{"level": 5, "chance": 1.0},
	{"level": 4, "chance": 3.0},
	{"level": 3, "chance": 16.0},
	{"level": 2, "chance": 30.0},
	{"level": 1, "chance": 50.0},
]
# El tipo (descuento / velocidad / efecto) sale al azar en partes iguales (placeholder).
const POTENCIADOR_TYPES := ["descuento", "velocidad", "efecto"]

# Duración y fuerza del efecto según el nivel del potenciador (igual para los 3 tipos).
const POTENCIADOR_LEVELS := {
	1: {"duration": 2.0 * 60.0, "pct": 50.0},
	2: {"duration": 10.0 * 60.0, "pct": 60.0},
	3: {"duration": 15.0 * 60.0, "pct": 65.0},
	4: {"duration": 20.0 * 60.0, "pct": 75.0},
	5: {"duration": 30.0 * 60.0, "pct": 85.0},
}

# Costo en Dinero para comprar un potenciador al azar desde el almacén.
const POTENCIADOR_BUY_COST := 200.0       # placeholder

# ---------- Skins de personaje (Minero/Ascensorista/Recolector) ----------
# A pedido del usuario: pensadas para venderse por menos de $1 (y alguna un
# poco más cara con un efecto), como otra forma de monetización aparte de
# PREMIUM/quitar anuncios. El cobro real todavía no se puede procesar (mismo
# caso que ads_removed/premium_active — falta la pasarela de pago real), así
# que por ahora la compra queda simulada (ver buy_skin_simulated()). Las
# texturas de cada skin NO viven acá (GameManager no importa recursos
# visuales) — están en Main.gd, CHARACTER_SKIN_TEXTURES, usando estas mismas
# claves.
#
# A pedido del usuario (Fase 3 de 4 del plan de jugabilidad, parte 100): las
# skins baratas (Plateada/Esmeralda) ya NO son para siempre — duran
# "duration_days" desde la compra (ver skin_expiry/buy_skin_simulated/
# _check_skins_expiry más abajo). La skin cara (Diamante, US$15.99+) es
# PERMANENTE (sin "duration_days") y mucho más poderosa: en vez del efecto
# temporal de 15 minutos que hay que reactivar, da un bono de producción
# PERMANENTE mientras esté puesta ("permanent_pct", ver
# skin_permanent_multiplier() — no hace falta activarlo nunca).
# "name" es una CLAVE de Localization.gd (Localization.t(...)), no texto
# directo — convertido en la parte 103 (i18n de Logros/Misiones diarias/
# nombres de skins).
const SKINS := {
	"minero_plata": {"role": "minero", "name": "skin_minero_plata_name", "price_usd": 0.99, "duration_days": 15},
	"minero_esmeralda": {"role": "minero", "name": "skin_minero_esmeralda_name", "price_usd": 1.99, "effect_pct": 20.0, "effect_minutes": 15.0, "duration_days": 15},
	"minero_diamante": {"role": "minero", "name": "skin_minero_diamante_name", "price_usd": 15.99, "permanent_pct": 50.0},
	"ascensorista_plata": {"role": "ascensorista", "name": "skin_ascensorista_plata_name", "price_usd": 0.99, "duration_days": 15},
	"ascensorista_esmeralda": {"role": "ascensorista", "name": "skin_ascensorista_esmeralda_name", "price_usd": 1.99, "effect_pct": 20.0, "effect_minutes": 15.0, "duration_days": 15},
	"ascensorista_diamante": {"role": "ascensorista", "name": "skin_ascensorista_diamante_name", "price_usd": 15.99, "permanent_pct": 50.0},
	"recolector_plata": {"role": "recolector", "name": "skin_recolector_plata_name", "price_usd": 0.99, "duration_days": 15},
	"recolector_esmeralda": {"role": "recolector", "name": "skin_recolector_esmeralda_name", "price_usd": 1.99, "effect_pct": 20.0, "effect_minutes": 15.0, "duration_days": 15},
	"recolector_diamante": {"role": "recolector", "name": "skin_recolector_diamante_name", "price_usd": 15.99, "permanent_pct": 50.0},
}

# ---------- Mascotas (Fase 9, Fase 4 de 4 del plan de jugabilidad) ----------
# A pedido del usuario: "la mina también tenga la opción de colocar una
# mascota, y que esa mascota también tenga beneficios" — a diferencia de las
# skins (dinero real), las mascotas se compran con Cristales (la moneda de
# Prestigio, ver PRESTIGE_PCT_PER_CRYSTAL más abajo), para darle otro uso a
# prestigiar aparte del bono de producción. Solo una puede estar colocada a
# la vez ("active_pet", "" = ninguna) — cada una da un beneficio PERMANENTE
# distinto mientras esté puesta:
# - Topo: +% a TODA la producción (igual que un potenciador de Efecto, pero
#   permanente y sin importar el rol).
# - Búho: +% a lo que se gana por Ganancia Offline (la propia y la de las
#   minas no activas pendientes de reclamar).
# - Zorro: -% al costo de desbloquear pisos (se combina con el descuento de
#   PREMIUM, ver floor_unlock_discount_multiplier()).
# - Canario: +% al premio de la bonificación por anuncio ("¡Veta
#   encontrada!") — históricamente se usaban canarios en las minas reales
#   para detectar peligro, de ahí la referencia temática.
const PETS := {
	"topo": {"name": "Topo Minero", "price_crystals": 8, "bonus_type": "production", "bonus_pct": 10.0},
	"buho": {"name": "Búho Vigía", "price_crystals": 12, "bonus_type": "offline", "bonus_pct": 30.0},
	"zorro": {"name": "Zorro Astuto", "price_crystals": 15, "bonus_type": "discount", "bonus_pct": 12.0},
	"canario": {"name": "Canario Minero", "price_crystals": 10, "bonus_type": "ad_bonus", "bonus_pct": 40.0},
}

# ---------- Anuncio recompensado (simulado en esta fase) ----------
const AD_BOOST_MULTIPLIER := 2.0
const AD_BOOST_DURATION := 30.0 * 60.0    # 30 minutos

# ---------- "Fueguito": mega-boost de fin de juego (todos los Continentes) ----------
# A pedido del usuario: un segundo boost x2, independiente de "Potenciar"
# (así que se pueden tener los dos activos a la vez, dando x4), reservado
# para cuando ya se desbloquearon los 5 Continentes — ver all_continents_
# unlocked()/activate_mega_boost(). Como current_multiplier() ya se usa en
# TODA la producción (la mina activa Y el cálculo de ganancia offline
# pendiente de las demás, ver _offline_rate_per_second_for_mine), este boost
# termina afectando "todos los continentes" de verdad, sin tocar nada más.
const MEGA_BOOST_MULTIPLIER := 2.0
const MEGA_BOOST_DURATION := 30.0 * 60.0  # 30 minutos

# ---------- Bonificación por anuncio ("¡Veta encontrada!") ----------
# Cada 90 a 120 segundos (al azar, para que no se sienta mecánico) aparece un
# ícono del Minero tocable en la escena por 7 segundos — si lo tocás a tiempo,
# podés ver un anuncio (simulado, ver nota junto a ad_boost_active) y llevarte
# de una sola vez lo que la mina produciría en 3 a 10 minutos (al azar).
# Frecuencia ajustada a pedido del usuario: originalmente pidió cada 30
# segundos, pero eso violaría las políticas de anuncios de Google Play
# ("no interrumpir en exceso" / no incentivar clics compulsivos) — 90-120s es
# lo que se acordó en el chat antes de implementar esto.
const AD_BONUS_MIN_INTERVAL_SECONDS := 90.0
const AD_BONUS_MAX_INTERVAL_SECONDS := 120.0
const AD_BONUS_VISIBLE_SECONDS := 7.0
const AD_BONUS_MIN_MINUTES := 3.0
const AD_BONUS_MAX_MINUTES := 10.0

# ---------- Cofre diario ----------
# Regalo gratis, una vez cada 24hs (no hace falta ver ningún anuncio). El
# premio es un % de lo ganado hasta ahora (con un piso mínimo) en vez de un
# número fijo, para que siga siendo relevante tanto al principio como bien
# avanzada la partida, sin tener que re-balancearlo a mano cada tanto.
const DAILY_CHEST_COOLDOWN_SECONDS := 24.0 * 3600.0
const DAILY_CHEST_MONEY_PCT := 5.0        # % de total_money_earned
const DAILY_CHEST_MONEY_MIN := 25.0       # piso para que valga la pena incluso recién empezando

# ---------- Racha de regreso (Fase 15, parte 113) ----------
# A pedido del usuario, plan de jugabilidad/retención: premiar volver todos
# los días, no solo "hay algo nuevo cada 24hs" (eso ya lo cubre el cofre
# diario). Mismo criterio de ventana móvil de 24hs para poder reclamar de
# nuevo; si pasan 48hs SIN reclamar, la racha se corta y vuelve a Día 1 (no
# hay penalidad más allá de perder la racha — nunca se le quita nada ya
# ganado). Ciclo de 7 días, premio creciente, después vuelve a empezar.
const LOGIN_STREAK_COOLDOWN_SECONDS := 24.0 * 3600.0
const LOGIN_STREAK_BREAK_SECONDS := 48.0 * 3600.0
const LOGIN_STREAK_CYCLE_DAYS := 7
const LOGIN_STREAK_REWARDS := [2.0, 3.0, 4.0, 5.0, 7.0, 10.0, 15.0]

# ---------- Misiones diarias ----------
# 3 misiones fijas (no sorteadas) que se reinician cada 24hs, mismo criterio
# de "ventana móvil" que el cofre diario — pero acá hace falta reiniciar
# también el PROGRESO acumulado, no solo el "ya lo reclamé" (ver
# _check_daily_missions_reset(), llamada antes de leer o tocar cualquier
# cosa relacionada). Los 3 premian acciones manuales/activas (no esperar a
# que la producción automática suba sola), para darle más sentido a entrar
# a jugar seguido.
const DAILY_MISSION_COOLDOWN_SECONDS := 24.0 * 3600.0
# "name"/"desc" son CLAVES de Localization.gd (Localization.t(...)), no texto
# directo — convertido en la parte 103 (i18n de Logros/Misiones diarias).
const DAILY_MISSIONS := [
	{"id": "manual_taps", "name": "mission_manual_taps_name", "desc": "mission_manual_taps_desc", "target": 15, "reward": 5.0},
	{"id": "potenciadores", "name": "mission_potenciadores_name", "desc": "mission_potenciadores_desc", "target": 1, "reward": 10.0},
	{"id": "level_ups", "name": "mission_level_ups_name", "desc": "mission_level_ups_desc", "target": 3, "reward": 10.0},
]

var daily_missions_cycle_start: float = 0.0
var daily_mission_progress: Dictionary = {"manual_taps": 0, "potenciadores": 0, "level_ups": 0}
var daily_mission_claimed: Dictionary = {"manual_taps": false, "potenciadores": false, "level_ups": false}

# ---------- Logros ----------
# A diferencia del progreso de partida (Dinero, pisos, minas — todo eso se
# puede perder prestigiando o restableciendo la partida), los logros son
# permanentes: una vez conseguidos, quedan — ni un prestigio ni "Restablecer
# partida" los saca (por eso varios de sus contadores son contadores de vida
# entera aparte, que nunca bajan: ver lifetime_money_earned/
# total_floors_unlocked_count/max_floor_level_ever/prestige_count/
# total_potenciadores_collected más abajo, todos distintos de sus
# equivalentes "de la partida actual" que sí se resetean).
# "name"/"desc" son CLAVES de Localization.gd (Localization.t(...)), no texto
# directo — convertido en la parte 103 (i18n de Logros/Misiones diarias).
const ACHIEVEMENTS := [
	{"id": "floors_5", "name": "ach_floors_5_name", "desc": "ach_floors_5_desc", "type": "floors_unlocked_total", "value": 5, "reward": 5.0},
	{"id": "floors_25", "name": "ach_floors_25_name", "desc": "ach_floors_25_desc", "type": "floors_unlocked_total", "value": 25, "reward": 15.0},
	{"id": "floors_100", "name": "ach_floors_100_name", "desc": "ach_floors_100_desc", "type": "floors_unlocked_total", "value": 100, "reward": 40.0},
	{"id": "level_50", "name": "ach_level_50_name", "desc": "ach_level_50_desc", "type": "max_floor_level", "value": 50, "reward": 10.0},
	{"id": "level_100", "name": "ach_level_100_name", "desc": "ach_level_100_desc", "type": "max_floor_level", "value": 100, "reward": 25.0},
	{"id": "prestige_1", "name": "ach_prestige_1_name", "desc": "ach_prestige_1_desc", "type": "prestige_count", "value": 1, "reward": 10.0},
	{"id": "prestige_5", "name": "ach_prestige_5_name", "desc": "ach_prestige_5_desc", "type": "prestige_count", "value": 5, "reward": 25.0},
	{"id": "prestige_20", "name": "ach_prestige_20_name", "desc": "ach_prestige_20_desc", "type": "prestige_count", "value": 20, "reward": 60.0},
	{"id": "pot_1", "name": "ach_pot_1_name", "desc": "ach_pot_1_desc", "type": "potenciadores_collected", "value": 1, "reward": 5.0},
	{"id": "pot_10", "name": "ach_pot_10_name", "desc": "ach_pot_10_desc", "type": "potenciadores_collected", "value": 10, "reward": 20.0},
	{"id": "mines_3", "name": "ach_mines_3_name", "desc": "ach_mines_3_desc", "type": "mines_unlocked_count", "value": 3, "reward": 15.0},
	{"id": "mines_all_c1", "name": "ach_mines_all_c1_name", "desc": "ach_mines_all_c1_desc", "type": "mines_unlocked_count", "value": 5, "reward": 30.0},
	{"id": "continent_2", "name": "ach_continent_2_name", "desc": "ach_continent_2_desc", "type": "continents_unlocked_count", "value": 2, "reward": 40.0},
	{"id": "money_1m", "name": "ach_money_1m_name", "desc": "ach_money_1m_desc", "type": "lifetime_money_earned", "value": 1000000.0, "reward": 10.0},
	{"id": "money_1b", "name": "ach_money_1b_name", "desc": "ach_money_1b_desc", "type": "lifetime_money_earned", "value": 1000000000.0, "reward": 35.0},

	# Fase 15 (parte 113) — a pedido del usuario, plan de jugabilidad/
	# retención: "más Logros de largo plazo". Mismos 7 "type" que ya existían
	# (ver achievement_metric más arriba) — pura ampliación de contenido,
	# llenando huecos entre los que ya había y sumando metas de fin de
	# partida (Nivel 1000, las 25 minas, los 5 Continentes).
	{"id": "money_1k", "name": "ach_money_1k_name", "desc": "ach_money_1k_desc", "type": "lifetime_money_earned", "value": 1000.0, "reward": 3.0},
	{"id": "floors_10", "name": "ach_floors_10_name", "desc": "ach_floors_10_desc", "type": "floors_unlocked_total", "value": 10, "reward": 8.0},
	{"id": "floors_50", "name": "ach_floors_50_name", "desc": "ach_floors_50_desc", "type": "floors_unlocked_total", "value": 50, "reward": 25.0},
	{"id": "floors_200", "name": "ach_floors_200_name", "desc": "ach_floors_200_desc", "type": "floors_unlocked_total", "value": 200, "reward": 60.0},
	{"id": "floors_400", "name": "ach_floors_400_name", "desc": "ach_floors_400_desc", "type": "floors_unlocked_total", "value": 400, "reward": 100.0},
	{"id": "level_250", "name": "ach_level_250_name", "desc": "ach_level_250_desc", "type": "max_floor_level", "value": 250, "reward": 45.0},
	{"id": "level_500", "name": "ach_level_500_name", "desc": "ach_level_500_desc", "type": "max_floor_level", "value": 500, "reward": 80.0},
	{"id": "level_1000", "name": "ach_level_1000_name", "desc": "ach_level_1000_desc", "type": "max_floor_level", "value": 1000, "reward": 150.0},
	{"id": "prestige_50", "name": "ach_prestige_50_name", "desc": "ach_prestige_50_desc", "type": "prestige_count", "value": 50, "reward": 100.0},
	{"id": "prestige_100", "name": "ach_prestige_100_name", "desc": "ach_prestige_100_desc", "type": "prestige_count", "value": 100, "reward": 200.0},
	{"id": "pot_25", "name": "ach_pot_25_name", "desc": "ach_pot_25_desc", "type": "potenciadores_collected", "value": 25, "reward": 35.0},
	{"id": "pot_50", "name": "ach_pot_50_name", "desc": "ach_pot_50_desc", "type": "potenciadores_collected", "value": 50, "reward": 60.0},
	{"id": "pot_100", "name": "ach_pot_100_name", "desc": "ach_pot_100_desc", "type": "potenciadores_collected", "value": 100, "reward": 120.0},
	{"id": "mines_10", "name": "ach_mines_10_name", "desc": "ach_mines_10_desc", "type": "mines_unlocked_count", "value": 10, "reward": 70.0},
	{"id": "mines_25", "name": "ach_mines_25_name", "desc": "ach_mines_25_desc", "type": "mines_unlocked_count", "value": 25, "reward": 150.0},
	{"id": "continent_5", "name": "ach_continent_5_name", "desc": "ach_continent_5_desc", "type": "continents_unlocked_count", "value": 5, "reward": 200.0},
	{"id": "money_1t", "name": "ach_money_1t_name", "desc": "ach_money_1t_desc", "type": "lifetime_money_earned", "value": 1000000000000.0, "reward": 70.0},
	{"id": "money_1qa", "name": "ach_money_1qa_name", "desc": "ach_money_1qa_desc", "type": "lifetime_money_earned", "value": 1000000000000000.0, "reward": 180.0},
]

var unlocked_achievements: Array = []
var lifetime_money_earned: float = 0.0
var total_floors_unlocked_count: int = 0
var max_floor_level_ever: int = 1
var prestige_count: int = 0
var total_potenciadores_collected: int = 0
var _achievement_check_accum: float = 0.0

# ---------- Rueda de bonus ----------
# Distinta de la bonificación por anuncio ("¡Veta encontrada!", arriba — esa
# aparece sola cada 90-120s): esta la pide el jugador cuando quiere, tocando
# el ícono de la rueda. Un giro gratis por día (mismo criterio que el cofre
# diario) + giros extra viendo un anuncio (simulado, ver nota junto a
# ad_boost_active), con SU PROPIO enfriamiento de 10 minutos entre giros por
# anuncio — para que no termine reemplazando a la bonificación por anuncio
# como el loop principal de "ver anuncios" del juego.
const WHEEL_FREE_COOLDOWN_SECONDS := 24.0 * 3600.0
const WHEEL_AD_COOLDOWN_SECONDS := 10.0 * 60.0

# Cada premio: "money_minutes" (lo que la mina produciría en N minutos —
# mismo criterio que mine_potential_rate() en la bonificación por anuncio,
# así el premio vale la pena desde el principio) o "crystals" (Cristales
# directos, la moneda de Prestigio). "chance" de cada uno suma 100 entre
# todos. El ORDEN importa: el dibujo de la rueda (wheel_dial.svg, ver
# _fill_wheel_popup en Main.gd) tiene sus 8 franjas en este mismo orden,
# empezando arriba y en sentido horario.
const WHEEL_PRIZES := [
	{"type": "money_minutes", "value": 1.0, "chance": 28.0},
	{"type": "money_minutes", "value": 2.0, "chance": 22.0},
	{"type": "crystals", "value": 1.0, "chance": 18.0},
	{"type": "money_minutes", "value": 4.0, "chance": 14.0},
	{"type": "crystals", "value": 2.0, "chance": 8.0},
	{"type": "money_minutes", "value": 8.0, "chance": 6.0},
	{"type": "crystals", "value": 5.0, "chance": 2.5},
	{"type": "money_minutes", "value": 20.0, "chance": 1.5},
]

const SAVE_PATH := "user://mina_wiki_idle_save.json"
const AUTOSAVE_INTERVAL := 10.0

# ---------- Ganancia inactiva (offline) ----------
# Tope de horas que se pagan de una sola vez al volver a abrir el juego —
# sin esto, dejar el juego cerrado una semana pagaría una semana entera de
# golpe, lo cual rompe el balance. Es un valor típico de juegos idle.
const OFFLINE_EARNINGS_CAP_SECONDS := 8.0 * 3600.0
const OFFLINE_EARNINGS_MIN_SECONDS := 30.0  # por debajo de esto ni se avisa (recién cerró y volvió a abrir)

# ---------- Prestigio ----------
# Según el GDD: al "agotar" la mina (acá: tenerla 100% automatizada), se puede
# reiniciar su progreso a cambio de Cristales — moneda de prestigio que da un
# bono PERMANENTE de producción, y se mantiene entre reinicios.
const PRESTIGE_MONEY_PER_CRYSTAL := 1000000.0  # placeholder, se ajusta jugando
const PRESTIGE_PCT_PER_CRYSTAL := 2.0          # +2% de producción global por cristal

# Beneficios de la suscripción PREMIUM ($2.99 USD/mes) mientras esté activa —
# ver premium_active más arriba y premium_production_multiplier()/
# premium_discount_multiplier() más abajo.
const PREMIUM_PRICE_USD := 2.99
const PREMIUM_PRODUCTION_BONUS_PCT := 20.0      # +20% de producción en toda la mina
const PREMIUM_UNLOCK_DISCOUNT_PCT := 15.0       # -15% extra al desbloquear pisos

const SUFFIXES := ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc",
	"UDc", "DDc", "TDc", "QaDc", "QiDc", "SxDc", "SpDc", "OcDc", "NoDc"]

const ROLE_ORDER := ["minero", "ascensorista", "recolector"]

# ---------- Minas (Fase 4) ----------
# Las 3 minas del MVP (GDD sección 5). Se desbloquean en orden: cada una se
# habilita al prestigiar la anterior por primera vez. Comparten Dinero,
# Cristales e inventario — lo que NO comparten es el progreso de pisos/roles
# de cada una (eso se guarda por separado, ver mine_states).
#
# "speed" ya no sube parejo en toda la lista: a pedido del usuario, DENTRO de
# cada continente la PRIMERA mina arranca relativamente lenta y las
# siguientes 4 son cada vez más rápidas (no solo "un poco" — un salto grande),
# para que cambiar de mina dentro del propio continente se sienta como una
# mejora real y dé más ganas de seguir jugando/viendo anuncios en vez de
# quedarse en la primera para siempre. Fórmula: speed = base_del_continente *
# [1.0, 1.8, 2.8, 4.2, 6.0] (ese segundo factor es siempre el mismo, para las
# 5 minas de CUALQUIER continente); el "base" de cada continente sube x1.7
# respecto al anterior, para que el salto ENTRE continentes también se note.
# "name"/"material" son CLAVES de Localization.gd (Localization.t(...)), no
# texto directo — convertido en la parte 104 (i18n de minas/Continentes).
# "material" es el nombre SOLO del mineral (sin "Mina de"/"Mina del"/"Mina de
# la"), para el tooltip corto del ícono de Mina en la barra de abajo (ver
# Main.gd) — antes se armaba recortando el prefijo español a mano
# (`"Mina de Carbón".trim_prefix("Mina de ")`), lo que rompía apenas el
# nombre completo pasó a venir en inglés (ahí el prefijo ya no es "Mina de ").
const MINES := [
	# Continente 1 (base 1.0)
	{"id": "carbon", "name": "mine_carbon_name", "material": "mine_carbon_material", "speed": 1.0},
	{"id": "cobre", "name": "mine_cobre_name", "material": "mine_cobre_material", "speed": 1.8},
	{"id": "plata", "name": "mine_plata_name", "material": "mine_plata_material", "speed": 2.8},
	{"id": "oro", "name": "mine_oro_name", "material": "mine_oro_material", "speed": 4.2},
	{"id": "diamante", "name": "mine_diamante_name", "material": "mine_diamante_material", "speed": 6.0},
	# Continente 2 (base 1.7)
	{"id": "esmeralda", "name": "mine_esmeralda_name", "material": "mine_esmeralda_material", "speed": 1.7},
	{"id": "rubi", "name": "mine_rubi_name", "material": "mine_rubi_material", "speed": 3.06},
	{"id": "zafiro", "name": "mine_zafiro_name", "material": "mine_zafiro_material", "speed": 4.76},
	{"id": "amatista", "name": "mine_amatista_name", "material": "mine_amatista_material", "speed": 7.14},
	{"id": "topacio", "name": "mine_topacio_name", "material": "mine_topacio_material", "speed": 10.2},
	# Continente 3 — metales raros (base 2.9)
	{"id": "platino", "name": "mine_platino_name", "material": "mine_platino_material", "speed": 2.9},
	{"id": "titanio", "name": "mine_titanio_name", "material": "mine_titanio_material", "speed": 5.22},
	{"id": "mercurio", "name": "mine_mercurio_name", "material": "mine_mercurio_material", "speed": 8.12},
	{"id": "uranio", "name": "mine_uranio_name", "material": "mine_uranio_material", "speed": 12.18},
	{"id": "paladio", "name": "mine_paladio_name", "material": "mine_paladio_material", "speed": 17.4},
	# Continente 4 — cristales (base 4.9)
	{"id": "cuarzo", "name": "mine_cuarzo_name", "material": "mine_cuarzo_material", "speed": 4.9},
	{"id": "opalo", "name": "mine_opalo_name", "material": "mine_opalo_material", "speed": 8.82},
	{"id": "jade", "name": "mine_jade_name", "material": "mine_jade_material", "speed": 13.72},
	{"id": "turquesa", "name": "mine_turquesa_name", "material": "mine_turquesa_material", "speed": 20.58},
	{"id": "obsidiana", "name": "mine_obsidiana_name", "material": "mine_obsidiana_material", "speed": 29.4},
	# Continente 5 — cósmico/legendario (base 8.3)
	{"id": "meteorito", "name": "mine_meteorito_name", "material": "mine_meteorito_material", "speed": 8.3},
	{"id": "estrella", "name": "mine_estrella_name", "material": "mine_estrella_material", "speed": 14.94},
	{"id": "nebulosa", "name": "mine_nebulosa_name", "material": "mine_nebulosa_material", "speed": 23.24},
	{"id": "cometa", "name": "mine_cometa_name", "material": "mine_cometa_material", "speed": 34.86},
	{"id": "supernova", "name": "mine_supernova_name", "material": "mine_supernova_material", "speed": 49.8},
]

# ---------- Continentes (Fase 6) ----------
# 5 continentes de 5 minas cada uno, a pedido del usuario. Pasar del última
# mina de un continente al primero del siguiente YA NO es automático al
# prestigiar (ver do_prestige()/continents_unlocked más abajo) — recién se
# desbloquea ganando el minijuego correspondiente (ver
# unlock_next_continent_via_minigame(), llamado al ganar en Main.gd). El
# Continente 1 siempre está disponible desde el principio.
# "name" es una CLAVE de Localization.gd, igual que en MINES más arriba.
const CONTINENTS := [
	{"id": "continente_1", "name": "continent_1_name", "mine_indices": [0, 1, 2, 3, 4]},
	{"id": "continente_2", "name": "continent_2_name", "mine_indices": [5, 6, 7, 8, 9]},
	{"id": "continente_3", "name": "continent_3_name", "mine_indices": [10, 11, 12, 13, 14]},
	{"id": "continente_4", "name": "continent_4_name", "mine_indices": [15, 16, 17, 18, 19]},
	{"id": "continente_5", "name": "continent_5_name", "mine_indices": [20, 21, 22, 23, 24]},
]

# continents_unlocked[0] siempre true (Continente 1, desde el principio).
# continents_unlocked[c] para c>0 se pone true recién al ganar el minijuego
# de desbloqueo (ver unlock_next_continent_via_minigame()) — mientras tanto,
# aunque el jugador ya haya prestigiado toda la mina anterior, la primera
# mina de ese continente se queda bloqueada en vez de desbloquearse sola.
var continents_unlocked: Array = [true]

# ---------- Eventos de temporada (Fase 6) ----------
# Prueba de concepto con Halloween nomás — el resto de las temporadas
# (Navidad, Verano, Invierno, Otoño) se agregan más adelante con el mismo
# mecanismo, una vez confirmado que este primero funciona bien. A diferencia
# de un evento rotativo cada 4 días, este usa una fecha real de calendario
# (mes/día, sin año — se repite todos los años solo), porque tiene sentido
# que Halloween caiga en la fecha real.
const EVENTS := [
	{
		"id": "halloween",
		"name": "Evento de Halloween",
		"skin": "halloween",
		"start_month": 10, "start_day": 20,
		"end_month": 11, "end_day": 2,
	},
	# Fase 16 (parte 121) — plan de jugabilidad, "eventos más variados": el
	# único evento de antes (Halloween) solo daba una skin — estos 3 nuevos
	# no tienen skin propia (no hay arte nuevo todavía para sus temas), pero
	# SÍ dan un bonus de producción automático mientras duran + un regalo de
	# Cristales de una sola vez, para que haya algo especial corriendo varias
	# veces al año y no solo en Halloween.
	{
		"id": "fin_de_ano",
		"name": "event_fin_de_ano_name",
		"skin": "",
		"bonus_pct": 20.0,
		"crystals_reward": 10.0,
		"start_month": 12, "start_day": 20,
		"end_month": 1, "end_day": 2,
	},
	{
		"id": "dia_del_minero",
		"name": "event_dia_del_minero_name",
		"skin": "",
		"bonus_pct": 15.0,
		"crystals_reward": 8.0,
		"start_month": 3, "start_day": 10,
		"end_month": 3, "end_day": 17,
	},
	{
		"id": "aniversario",
		"name": "event_aniversario_name",
		"skin": "",
		"bonus_pct": 15.0,
		"crystals_reward": 8.0,
		"start_month": 6, "start_day": 1,
		"end_month": 6, "end_day": 10,
	},
]

var claimed_event_crystal_ids: Array = []

func event_bonus_multiplier() -> float:
	var ev := current_event()
	if ev.is_empty():
		return 1.0
	return 1.0 + float(ev.get("bonus_pct", 0.0)) / 100.0

func claim_event_crystals() -> float:
	var ev := current_event()
	if ev.is_empty():
		return 0.0
	var reward: float = float(ev.get("crystals_reward", 0.0))
	if reward <= 0.0 or claimed_event_crystal_ids.has(ev["id"]):
		return 0.0
	claimed_event_crystal_ids.append(ev["id"])
	grant_crystals(reward)
	return reward

# ---------- Estado ----------
var money: float = 0.0

# Total histórico ganado en esta "corrida" de la mina — a diferencia de
# `money`, nunca baja al gastar. Sirve de base para calcular el prestigio
# (cuánto se produjo en total, no cuánto queda sin gastar).
var total_money_earned: float = 0.0

# Moneda de prestigio (Cristales). No se pierde al reiniciar la mina — es lo
# que se conserva a propósito.
var crystals: float = 0.0

var floors: Array = []

# Mina activa en este momento (índice en MINES). `floors`/`roles`/
# `buffer_minero`/`buffer_ascensorista` de arriba SIEMPRE reflejan la mina
# activa — el resto de las minas quedan "congeladas" (no producen) mientras
# no son la activa, guardadas acá. null = todavía no se jugó esa mina.
var current_mine: int = 0
# Se llena en _ready() según MINES.size() — dejarlo fijo en 3 elementos acá
# (como estaba antes de agregar Oro/Diamante) rompía la asignación directa
# por índice (mines_unlocked[3] = ...) en cuanto hubiera una 4ª o 5ª mina.
var mines_unlocked: Array = []
var mine_states: Array = [null, null, null]

# Ascensorista y Recolector: un solo rol cada uno (no tienen pisos propios),
# pero una vez automatizados atienden a los pisos de la mina completa.
var roles: Dictionary = {
	"ascensorista": {"tap_level": 0, "level": 1, "automated": false, "potenciador": null},
	"recolector": {"tap_level": 0, "level": 1, "automated": false, "potenciador": null},
}

# Almacén de potenciadores ganados (en pisos/roles) o comprados/conseguidos por anuncio,
# todavía sin usar. Cada ítem: {"type": "descuento"|"velocidad"|"efecto", "level": 1-5, "role": String o ""}
var inventory: Array = []

# Skins de personaje compradas (ver SKINS más arriba) y cuál está puesta en
# cada rol ahora mismo ("" = ninguna, usa el look de siempre).
var skins_owned: Array = []
var equipped_skin: Dictionary = {"minero": "", "ascensorista": "", "recolector": ""}

# skin_id -> hora Unix (Time.get_unix_time_from_system()) en la que vence.
# Solo tienen entrada acá las skins con "duration_days" en SKINS (las
# Diamante, permanentes, nunca entran) — ver buy_skin_simulated()/
# _check_skins_expiry()/skin_seconds_left().
var skin_expiry: Dictionary = {}

# Mascotas (ver PETS más arriba) compradas con Cristales y cuál está colocada
# en la mina ahora mismo ("" = ninguna). Son permanentes (no vencen, a
# diferencia de las skins baratas).
var pets_owned: Array = []
var active_pet: String = ""

# Buffs activos en este momento. Claves: "descuento", "velocidad",
# "efecto_minero", "efecto_ascensorista", "efecto_recolector".
var active_buffs: Dictionary = {}

var buffer_minero: float = 0.0        # material extraído esperando al ascensorista
var buffer_ascensorista: float = 0.0  # material arriba esperando al recolector

var ad_boost_active: bool = false
var ad_boost_seconds_left: float = 0.0

var mega_boost_active: bool = false
var mega_boost_seconds_left: float = 0.0

# Ver "---------- Bonificación por anuncio ----------" más arriba.
# `ad_bonus_available` = true mientras el ícono está tocable en pantalla ahora
# mismo; `ad_bonus_minutes` es cuántos minutos de producción vale ESTA
# ronda (se sortea una sola vez al aparecer, no cada vez que se calcula el
# premio, para que el número no cambie mientras el jugador mira el popup).
var ad_bonus_available: bool = false
var ad_bonus_seconds_left: float = 0.0
var ad_bonus_next_in: float = 0.0
var ad_bonus_minutes: float = 0.0

# Momento (Unix, segundos) del último cofre diario reclamado. 0.0 = todavía
# nunca se abrió uno, así que el primero está disponible apenas se juega por
# primera vez, sin tener que esperar 24hs.
var daily_chest_last_claim: float = 0.0
# login_streak_count: cuántos días SEGUIDOS lleva reclamados (0 = nunca
# reclamó ninguno todavía). login_streak_last_claim: mismo criterio que
# daily_chest_last_claim (0.0 = nunca reclamada).
var login_streak_count: int = 0
var login_streak_last_claim: float = 0.0

# Mismo criterio que daily_chest_last_claim (0.0 = nunca girada, así el
# primer giro gratis está disponible apenas se juega por primera vez).
var wheel_last_free_spin: float = 0.0
var wheel_last_ad_spin: float = 0.0

# Tutorial de bienvenida (texto, ver Main.gd _maybe_show_tutorial) — a pedido
# del usuario: un jugador nuevo no entendía bien por dónde empezar (no hay
# potenciador instalado todavía, hay que tocar "Trabajar"/al Minero a mano).
# Se muestra UNA sola vez por partida; esta bandera queda guardada para que
# no vuelva a aparecer en partidas ya empezadas ni en la próxima sesión.
var tutorial_seen: bool = false

# Fase 11 (parte 108) — plan de mejoras de jugabilidad/explicación: el
# tutorial de bienvenida solo cubre Pisos/Ascensorista/Recolector, pero el
# juego tiene varias secciones más (Prestigio, Mina, PREMIUM, Skins,
# Mascota, Evento) que un jugador nuevo puede no notar que existen. Cada una
# prende un puntito rojo en su ícono hasta la primera vez que se abre (ver
# _add_discovery_dot en Main.gd), igual que ya se hacía con Logros/
# Continentes pero para "nunca la abrí" en vez de "hay algo para reclamar".
var feature_discovered: Dictionary = {
	"prestige": false,
	"mine": false,
	"tienda": false,
}


func mark_feature_discovered(key: String) -> void:
	if not feature_discovered.get(key, true):
		feature_discovered[key] = true
		state_changed.emit()

# Compra única real ("quitar anuncios", $20 USD) — el cobro real todavía no
# se puede procesar (falta el export a Android + la cuenta de Google Play
# con Billing configurado), así que por ahora esto queda "cableado" pero
# solo se puede activar de forma simulada, para probar el resto del sistema.
var ads_removed: bool = false

# Suscripción PREMIUM ($2.99 USD/mes) — mismo caso que ads_removed: el cobro
# recurrente real todavía no se puede procesar, así que por ahora solo se
# puede activar de forma simulada. Ver PREMIUM_PRODUCTION_BONUS_PCT /
# PREMIUM_UNLOCK_DISCOUNT_PCT más abajo para lo que otorga mientras está
# activa, y activate_premium_simulated()/debug_reset_premium().
var premium_active: bool = false

# Preferencias de sonido/música (ver SoundManager.gd) — guardadas acá, junto
# con el resto del progreso, para no tener que armar un segundo archivo de
# guardado solo para esto.
var sfx_muted: bool = false
var music_muted: bool = false

# Idioma (ver Localization.gd) — guardado acá junto con el resto de las
# preferencias, mismo motivo que sfx_muted/music_muted de arriba. "es" o
# "en" por ahora (alemán/francés/chino quedan para una tanda futura). El
# default para una partida GENUINAMENTE NUEVA es "en" — a pedido del
# usuario, el tutorial (lo primero que ve un jugador nuevo) tiene que verse
# "principalmente en inglés". Una partida vieja sin este campo guardado
# (ver load_game) sigue arrancando en "es" para no cambiarle el idioma a
# alguien que ya venía jugando en español.
var language: String = "en"

# Skins de temporada ganadas (quedan para siempre, aunque termine el
# evento) y cuál está puesta ahora mismo ("" = ninguna, aspecto normal).
var unlocked_skins: Array = []
var active_skin: String = ""

# Resultado del último cálculo de ganancia inactiva (se llena en load_game(),
# lo lee Main.gd una sola vez al arrancar para mostrarlo en la pantalla de
# inicio). No se guarda en el archivo — es solo para avisar esta vez.
var last_offline_earnings: float = 0.0
var last_offline_seconds: float = 0.0

# Ganancia offline pendiente de reclamar, por mina (clave = str(mine_index),
# nunca incluye la mina activa) — se reclama a mano desde el mapa de
# Continentes, por eso SÍ se guarda en el archivo (ver save_game()/load_game()).
var pending_mine_offline_earnings: Dictionary = {}

var _autosave_accum: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_init_floors()
	_init_active_buffs()
	_init_mines_unlocked()
	_init_continents_unlocked()
	load_game()
	ad_bonus_next_in = _rng.randf_range(AD_BONUS_MIN_INTERVAL_SECONDS, AD_BONUS_MAX_INTERVAL_SECONDS)
	mineral_find_next_in = _rng.randf_range(MINERAL_FIND_MIN_INTERVAL_SECONDS, MINERAL_FIND_MAX_INTERVAL_SECONDS)


func _init_mines_unlocked() -> void:
	mines_unlocked = []
	for i in range(MINES.size()):
		mines_unlocked.append(i == 0)


func _init_continents_unlocked() -> void:
	continents_unlocked = []
	for i in range(CONTINENTS.size()):
		continents_unlocked.append(i == 0)


func _init_floors() -> void:
	floors.clear()
	var prod := FLOOR_1_BASE_PRODUCTION
	var cost := FLOOR_1_UNLOCK_COST
	for i in range(NUM_FLOORS):
		floors.append({
			"unlocked": i == 0,
			"production": prod,
			"unlock_cost": cost,
			"tap_level": 0,
			"level": 1,
			"automated": false,
			"potenciador": null,
		})
		prod *= FLOOR_PRODUCTION_GROWTH
		cost *= FLOOR_COST_GROWTH


func _init_active_buffs() -> void:
	var keys := ["descuento", "velocidad", "efecto_minero", "efecto_ascensorista", "efecto_recolector"]
	for key in keys:
		active_buffs[key] = {"active": false, "pct": 0.0, "seconds_left": 0.0}


func _process(delta: float) -> void:
	_tick_ad_boost(delta)
	_tick_mega_boost(delta)
	_tick_ad_bonus(delta)
	_tick_mineral_find(delta)
	_tick_active_buffs(delta)
	_decay_manual_combo_if_expired()

	# ---- Minero: cada piso automatizado produce solo; los demás necesitan toque manual ----
	# NOTA: esta producción pasiva NO emite "state_changed" a propósito — pasa hasta
	# 60 veces por segundo y si reconstruyera toda la interfaz cada vez, le rompería
	# los clics a los botones de pisos/almacén (se destruyen y recrean a mitad del toque).
	# La UI lee `money`/`buffer_*` directamente en su propio _process() para mostrarlos
	# en vivo, sin necesidad de este evento.
	var produced := 0.0
	for f in floors:
		if f["unlocked"] and f.get("automated", false):
			produced += floor_effective_production(f) * floor_installed_multiplier(f)
	if produced > 0.0:
		buffer_minero += produced * _speed_and_effect_multiplier("minero") * delta

	# ---- Ascensorista ----
	if roles["ascensorista"].get("automated", false):
		var move: float = min(buffer_minero, elevator_capacity_per_second() * delta)
		if move > 0.0:
			buffer_minero -= move
			buffer_ascensorista += move

	# ---- Recolector ----
	if roles["recolector"].get("automated", false):
		var convert: float = min(buffer_ascensorista, collector_capacity_per_second() * delta)
		if convert > 0.0:
			buffer_ascensorista -= convert
			_add_money(convert * current_multiplier())

	_autosave_accum += delta
	if _autosave_accum >= AUTOSAVE_INTERVAL:
		_autosave_accum = 0.0
		save_game()

	# Una vez por segundo alcanza — son logros que dependen de contadores que
	# crecen poco a poco (ej. lifetime_money_earned, que sube cada frame con
	# la producción automática), no hace falta revisarlos en cada uno de los
	# hasta 60 cuadros por segundo.
	_achievement_check_accum += delta
	if _achievement_check_accum >= 1.0:
		_achievement_check_accum = 0.0
		_check_achievements()
		_check_skins_expiry()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


func _tick_ad_boost(delta: float) -> void:
	if ad_boost_active:
		ad_boost_seconds_left -= delta
		if ad_boost_seconds_left <= 0.0:
			ad_boost_active = false
			emit_signal("state_changed")


func _tick_mega_boost(delta: float) -> void:
	if mega_boost_active:
		mega_boost_seconds_left -= delta
		if mega_boost_seconds_left <= 0.0:
			mega_boost_active = false
			emit_signal("state_changed")


# NOTA: al igual que la producción pasiva de más abajo, esto tampoco emite
# "state_changed" en cada tick — Main.gd revisa `ad_bonus_available` en su
# propio _process() (ver _refresh_labels) para que el ícono aparezca/
# desaparezca sin reconstruir toda la interfaz 60 veces por segundo.
func _tick_ad_bonus(delta: float) -> void:
	if ad_bonus_available:
		ad_bonus_seconds_left -= delta
		if ad_bonus_seconds_left <= 0.0:
			ad_bonus_available = false
			ad_bonus_next_in = _rng.randf_range(AD_BONUS_MIN_INTERVAL_SECONDS, AD_BONUS_MAX_INTERVAL_SECONDS)
	else:
		ad_bonus_next_in -= delta
		if ad_bonus_next_in <= 0.0:
			ad_bonus_available = true
			ad_bonus_seconds_left = AD_BONUS_VISIBLE_SECONDS
			ad_bonus_minutes = _rng.randf_range(AD_BONUS_MIN_MINUTES, AD_BONUS_MAX_MINUTES)


func _tick_active_buffs(delta: float) -> void:
	for key in active_buffs.keys():
		var buff: Dictionary = active_buffs[key]
		if buff["active"]:
			buff["seconds_left"] -= delta
			if buff["seconds_left"] <= 0.0:
				buff["active"] = false
				buff["seconds_left"] = 0.0
				emit_signal("state_changed")


# ---------- Multiplicadores (afectados por los potenciadores activos) ----------

func global_speed_multiplier() -> float:
	var buff: Dictionary = active_buffs["velocidad"]
	return 1.0 + buff["pct"] / 100.0 if buff["active"] else 1.0


func role_effect_multiplier(role_name: String) -> float:
	var key := "efecto_" + role_name
	if not active_buffs.has(key):
		return 1.0
	var buff: Dictionary = active_buffs[key]
	return 1.0 + buff["pct"] / 100.0 if buff["active"] else 1.0


func floor_unlock_discount_multiplier() -> float:
	var buff: Dictionary = active_buffs["descuento"]
	var base: float = 1.0 - buff["pct"] / 100.0 if buff["active"] else 1.0
	return base * premium_discount_multiplier() * pet_discount_multiplier() * research_unlock_discount_multiplier()


func _speed_and_effect_multiplier(role_name: String) -> float:
	return global_speed_multiplier() * role_effect_multiplier(role_name) * prestige_multiplier() * current_mine_speed_multiplier() * premium_production_multiplier() * skin_permanent_multiplier(role_name) * pet_production_multiplier() * research_production_multiplier() * mineral_album_bonus_multiplier() * event_bonus_multiplier() * chrono_mine_speed_multiplier()


# ---------- Beneficios de PREMIUM ----------

func premium_production_multiplier() -> float:
	return 1.0 + PREMIUM_PRODUCTION_BONUS_PCT / 100.0 if premium_active else 1.0


func premium_discount_multiplier() -> float:
	return 1.0 - PREMIUM_UNLOCK_DISCOUNT_PCT / 100.0 if premium_active else 1.0


# Punto único para saber si hay que ocultar publicidad — por la compra única
# de $20 (ads_removed) O porque PREMIUM ya la incluye. Usar esto en vez de
# leer ads_removed directo en cualquier lugar que decida mostrar/ocultar
# anuncios.
func ads_are_removed() -> bool:
	return ads_removed or premium_active


# Bono permanente por Cristales — a diferencia de los potenciadores, nunca
# se vence ni se pierde (solo crece al prestigiar de nuevo). El nodo
# "Instinto de prestigio" del árbol de Investigación (ver research_prestige_
# bonus_pct) suma un % fijo más, aparte del que ya dan los Cristales.
func prestige_multiplier() -> float:
	return 1.0 + (crystals * PRESTIGE_PCT_PER_CRYSTAL + research_prestige_bonus_pct()) / 100.0


# Punto único para regalar Cristales (ej. premio de un minijuego) — no pasa
# por prestigiar, así que no reinicia nada.
func grant_crystals(amount: float) -> void:
	crystals += amount
	emit_signal("state_changed")


# Cada mina tiene su propia velocidad base (las primeras minas son más
# lentas, las que se desbloquean después son más rápidas) — así prestigiar
# y avanzar a la mina siguiente se siente como una mejora real, no solo un
# reinicio con otro color.
func current_mine_speed_multiplier() -> float:
	if current_mine < 0 or current_mine >= MINES.size():
		return 1.0
	return MINES[current_mine].get("speed", 1.0)


# Bono PERMANENTE del potenciador instalado en un piso (no confundir con los
# buffs temporales de arriba). Solo los potenciadores de tipo "efecto" dan
# bono al instalarse; si no hay ninguno, o es de otro tipo, no suma nada.
func floor_installed_multiplier(f: Dictionary) -> float:
	var pot = f.get("potenciador")
	if pot == null or typeof(pot) != TYPE_DICTIONARY or pot.get("type") != "efecto":
		return 1.0
	var table: Dictionary = POTENCIADOR_LEVELS[int(pot["level"])]
	return 1.0 + table["pct"] / 100.0


# Lo mismo que floor_installed_multiplier() pero para Ascensorista/Recolector,
# que tienen un solo potenciador instalado (no uno por piso).
func role_installed_multiplier(role_name: String) -> float:
	if not roles.has(role_name):
		return 1.0
	var pot = roles[role_name].get("potenciador")
	if pot == null or typeof(pot) != TYPE_DICTIONARY or pot.get("type") != "efecto":
		return 1.0
	var table: Dictionary = POTENCIADOR_LEVELS[int(pot["level"])]
	return 1.0 + table["pct"] / 100.0


# ---------- Producción ----------

func total_miner_production_per_second() -> float:
	var total := 0.0
	for f in floors:
		if f["unlocked"] and f.get("automated", false):
			total += floor_effective_production(f) * floor_installed_multiplier(f)
	return total * _speed_and_effect_multiplier("minero")


func elevator_capacity_per_second() -> float:
	var level: int = int(roles["ascensorista"].get("level", 1))
	return ELEVATOR_BASE_CAPACITY * pow(ROLE_LEVEL_CAPACITY_GROWTH, level - 1) * role_installed_multiplier("ascensorista") * _speed_and_effect_multiplier("ascensorista")


func collector_capacity_per_second() -> float:
	var level: int = int(roles["recolector"].get("level", 1))
	return COLLECTOR_BASE_CAPACITY * pow(ROLE_LEVEL_CAPACITY_GROWTH, level - 1) * role_installed_multiplier("recolector") * _speed_and_effect_multiplier("recolector")


func current_multiplier() -> float:
	var mult: float = AD_BOOST_MULTIPLIER if ad_boost_active else 1.0
	if mega_boost_active:
		mult *= MEGA_BOOST_MULTIPLIER
	return mult


# Único punto por donde entra dinero — así `total_money_earned` (base del
# prestigio) queda siempre correcto sin tener que acordarse de sumarlo
# manualmente en cada lugar donde se gana plata.
func _add_money(amount: float) -> void:
	money += amount
	total_money_earned += amount
	lifetime_money_earned += amount


func estimated_rate_per_second() -> float:
	if not is_fully_automatic():
		return 0.0
	var bottleneck: float = min(total_miner_production_per_second(), min(elevator_capacity_per_second(), collector_capacity_per_second()))
	return bottleneck * current_multiplier()


# Cuánto PODRÍA producir la mina por segundo si todos los pisos desbloqueados
# estuvieran trabajando a la vez — a diferencia de estimated_rate_per_second(),
# NO exige que esté 100% automatizada. Se usa para el premio de la
# bonificación por anuncio: así vale la pena desde el principio, no solo
# después de automatizar todo.
func mine_potential_rate() -> float:
	var total := 0.0
	for f in floors:
		if f["unlocked"]:
			total += floor_effective_production(f)
	return total * _speed_and_effect_multiplier("minero") * current_multiplier()


func is_fully_automatic() -> bool:
	for f in floors:
		if f["unlocked"] and not f.get("automated", false):
			return false
	return roles["ascensorista"].get("automated", false) and roles["recolector"].get("automated", false)


# ---------- Acciones del jugador: trabajo manual ----------

func manual_combo_multiplier() -> float:
	return 1.0 + float(manual_combo_steps) * MANUAL_COMBO_BONUS_PER_STEP


# Se llama desde CUALQUIER toque manual real (tap_floor/tap_role), antes de
# calcular lo que produce ESE mismo toque — así el toque que sube el combo ya
# se beneficia del nuevo escalón, en vez de recién notarse en el siguiente.
func _register_manual_tap() -> void:
	var now := Time.get_unix_time_from_system()
	if _manual_combo_last_tap_unix > 0.0 and (now - _manual_combo_last_tap_unix) > MANUAL_COMBO_WINDOW_SECONDS:
		manual_combo_steps = 0
	manual_combo_steps = mini(manual_combo_steps + 1, MANUAL_COMBO_MAX_STEPS)
	_manual_combo_last_tap_unix = now


# Cuánto falta para que el combo actual se venza por inactividad — lo usa
# _decay_manual_combo_if_expired() más abajo (llamado cada cuadro desde
# _process()) para apagarlo solo, sin esperar al próximo toque.
func manual_combo_seconds_left() -> float:
	if manual_combo_steps <= 0:
		return 0.0
	var elapsed: float = Time.get_unix_time_from_system() - _manual_combo_last_tap_unix
	return max(0.0, MANUAL_COMBO_WINDOW_SECONDS - elapsed)


func _decay_manual_combo_if_expired() -> void:
	if manual_combo_steps > 0 and manual_combo_seconds_left() <= 0.0:
		manual_combo_steps = 0


# Minero: cada piso se toca individualmente. El toque produce material Y suma
# un "clic" al contador de ese piso (hasta que se habilite su casilla de potenciador).
# Devuelve cuánto material se produjo con este toque — lo usa Main.gd para
# mostrar un "+N" flotante al tocar (nada más, no afecta la lógica).
func tap_floor(index: int) -> float:
	if index < 0 or index >= floors.size():
		return 0.0
	var f: Dictionary = floors[index]
	if not f["unlocked"] or f.get("automated", false):
		return 0.0
	f["tap_level"] = int(f.get("tap_level", 0)) + 1
	_register_manual_tap()
	_register_daily_mission_progress("manual_taps")
	var produced: float = floor_effective_production(f) * _speed_and_effect_multiplier("minero") * MANUAL_TAP_SECONDS * manual_combo_multiplier()
	buffer_minero += produced
	emit_signal("state_changed")
	return produced


# Producción real del piso AHORA MISMO, con su Nivel ya aplicado — este es el
# número que hay que usar en cualquier lado que antes leía floors[i]["production"]
# directo (ese campo sigue siendo la base del piso, sin el Nivel).
func floor_effective_production(f: Dictionary) -> float:
	var level: int = int(f.get("level", 1))
	return f["production"] * pow(FLOOR_LEVEL_PRODUCTION_GROWTH, level - 1)


func floor_level_up_cost(index: int) -> float:
	if index < 0 or index >= floors.size():
		return 0.0
	var f: Dictionary = floors[index]
	var level: int = int(f.get("level", 1))
	if level >= FLOOR_MAX_LEVEL:
		return 0.0
	return f["unlock_cost"] * FLOOR_LEVEL_COST_BASE_MULT * pow(FLOOR_LEVEL_COST_GROWTH, level - 1)


# Si ya llegó a FLOOR_MAX_LEVEL, no hay más nada que comprar en ese piso (ver
# floor_level_up_cost/_build_floor_qty_selector_row, que usan esto para
# mostrar "Nivel máximo" en vez de un costo/selector de cantidad).
func floor_is_level_maxed(index: int) -> bool:
	if index < 0 or index >= floors.size():
		return false
	return int(floors[index].get("level", 1)) >= FLOOR_MAX_LEVEL


# Sube el Nivel del piso en 1, gastando Dinero (no Cristales) — el costo sube
# solo, no hace falta desbloquear nada más para poder subir de nivel un piso
# ya desbloqueado, esté automatizado o no. No hace nada si ya está en
# FLOOR_MAX_LEVEL.
func level_up_floor(index: int) -> bool:
	if index < 0 or index >= floors.size():
		return false
	var f: Dictionary = floors[index]
	if not f["unlocked"]:
		return false
	if int(f.get("level", 1)) >= FLOOR_MAX_LEVEL:
		return false
	var cost := floor_level_up_cost(index)
	if money < cost:
		return false
	money -= cost
	var old_level: int = int(f.get("level", 1))
	f["level"] = old_level + 1
	max_floor_level_ever = max(max_floor_level_ever, int(f["level"]))
	if old_level < FLOOR_POTENCIADOR_LEVEL_REQUIRED and int(f["level"]) >= FLOOR_POTENCIADOR_LEVEL_REQUIRED:
		emit_signal("floor_potenciador_unlocked", index)
	_register_daily_mission_progress("level_ups")
	_check_achievements()
	emit_signal("state_changed")
	return true


# Costo total de comprar `count` niveles SEGUIDOS a partir del nivel actual
# del piso (para el selector x1/x10/x50/Max del popup de Nivel) — suma de la
# serie geométrica de floor_level_up_cost (razón FLOOR_LEVEL_COST_GROWTH),
# en vez de sumar un bucle de `count` potencias cada vez que se pinta el
# popup (con Max pudiendo ser miles de niveles de golpe).
func floor_bulk_level_cost(index: int, count: int) -> float:
	if count <= 0:
		return 0.0
	var first_cost := floor_level_up_cost(index)
	if is_equal_approx(FLOOR_LEVEL_COST_GROWTH, 1.0):
		return first_cost * count
	return first_cost * (pow(FLOOR_LEVEL_COST_GROWTH, count) - 1.0) / (FLOOR_LEVEL_COST_GROWTH - 1.0)


# Cuántos niveles seguidos alcanza a comprar con `budget` (el Dinero actual
# si no se pasa nada) — usado tanto por "Max" como para saber cuántos entran
# con el Dinero de ahora al elegir x10/x50 (si no alcanzan los `count`
# pedidos, se compran los que sí entran, ver level_up_floor_multi).
func floor_max_affordable_levels(index: int, budget: float = -1.0) -> int:
	if index < 0 or index >= floors.size():
		return 0
	var f: Dictionary = floors[index]
	if not f["unlocked"]:
		return 0
	var level: int = int(f.get("level", 1))
	var room_to_cap: int = FLOOR_MAX_LEVEL - level
	if room_to_cap <= 0:
		return 0
	var cash: float = budget if budget >= 0.0 else money
	var first_cost := floor_level_up_cost(index)
	if first_cost <= 0.0 or cash < first_cost:
		return 0
	# Despeja "n" de cash >= first_cost * (growth^n - 1) / (growth - 1) con
	# logaritmos (en vez de ir sumando de a uno, que con saldos enormes podría
	# ser un bucle larguísimo) y después ajusta +-1 por el redondeo de floats.
	var ratio: float = cash * (FLOOR_LEVEL_COST_GROWTH - 1.0) / first_cost + 1.0
	var n := int(floor(log(ratio) / log(FLOOR_LEVEL_COST_GROWTH)))
	n = max(n, 1)
	n = min(n, room_to_cap)
	while n > 0 and floor_bulk_level_cost(index, n) > cash:
		n -= 1
	while n < room_to_cap and floor_bulk_level_cost(index, n + 1) <= cash:
		n += 1
	return n


# Sube de nivel varias veces de una — si el Dinero no alcanza para los
# `count` pedidos, compra los que sí entran (igual que "Max"). Devuelve
# cuántos niveles se compraron de verdad (0 si no alcanzó ni para uno).
func level_up_floor_multi(index: int, count: int) -> int:
	if index < 0 or index >= floors.size() or count <= 0:
		return 0
	var f: Dictionary = floors[index]
	if not f["unlocked"]:
		return 0
	var actual: int = min(count, floor_max_affordable_levels(index))
	if actual <= 0:
		return 0
	money -= floor_bulk_level_cost(index, actual)
	var old_level: int = int(f.get("level", 1))
	f["level"] = old_level + actual
	max_floor_level_ever = max(max_floor_level_ever, int(f["level"]))
	if old_level < FLOOR_POTENCIADOR_LEVEL_REQUIRED and int(f["level"]) >= FLOOR_POTENCIADOR_LEVEL_REQUIRED:
		emit_signal("floor_potenciador_unlocked", index)
	_register_daily_mission_progress("level_ups", actual)
	_check_achievements()
	emit_signal("state_changed")
	return actual


# ---------- Nivel de Ascensorista/Recolector — mismas funciones que las de
# piso de más arriba (floor_level_up_cost/level_up_floor/etc.), adaptadas a
# `roles[role_name]` en vez de `floors[index]` (ver ROLE_LEVEL_COST_BASE más
# arriba para el porqué de las constantes propias).
func role_level_up_cost(role_name: String) -> float:
	if not roles.has(role_name):
		return 0.0
	var level: int = int(roles[role_name].get("level", 1))
	if level >= FLOOR_MAX_LEVEL:
		return 0.0
	return ROLE_LEVEL_COST_BASE * pow(ROLE_LEVEL_COST_GROWTH, level - 1)


func role_is_level_maxed(role_name: String) -> bool:
	if not roles.has(role_name):
		return false
	return int(roles[role_name].get("level", 1)) >= FLOOR_MAX_LEVEL


func level_up_role(role_name: String) -> bool:
	if not roles.has(role_name):
		return false
	var role: Dictionary = roles[role_name]
	if int(role.get("level", 1)) >= FLOOR_MAX_LEVEL:
		return false
	var cost := role_level_up_cost(role_name)
	if money < cost:
		return false
	money -= cost
	var old_level: int = int(role.get("level", 1))
	role["level"] = old_level + 1
	if old_level < ROLE_POTENCIADOR_LEVEL_REQUIRED and int(role["level"]) >= ROLE_POTENCIADOR_LEVEL_REQUIRED:
		emit_signal("role_potenciador_unlocked", role_name)
	_register_daily_mission_progress("level_ups")
	_check_achievements()
	emit_signal("state_changed")
	return true


func role_bulk_level_cost(role_name: String, count: int) -> float:
	if count <= 0:
		return 0.0
	var first_cost := role_level_up_cost(role_name)
	if is_equal_approx(ROLE_LEVEL_COST_GROWTH, 1.0):
		return first_cost * count
	return first_cost * (pow(ROLE_LEVEL_COST_GROWTH, count) - 1.0) / (ROLE_LEVEL_COST_GROWTH - 1.0)


func role_max_affordable_levels(role_name: String, budget: float = -1.0) -> int:
	if not roles.has(role_name):
		return 0
	var level: int = int(roles[role_name].get("level", 1))
	var room_to_cap: int = FLOOR_MAX_LEVEL - level
	if room_to_cap <= 0:
		return 0
	var cash: float = budget if budget >= 0.0 else money
	var first_cost := role_level_up_cost(role_name)
	if first_cost <= 0.0 or cash < first_cost:
		return 0
	var ratio: float = cash * (ROLE_LEVEL_COST_GROWTH - 1.0) / first_cost + 1.0
	var n := int(floor(log(ratio) / log(ROLE_LEVEL_COST_GROWTH)))
	n = max(n, 1)
	n = min(n, room_to_cap)
	while n > 0 and role_bulk_level_cost(role_name, n) > cash:
		n -= 1
	while n < room_to_cap and role_bulk_level_cost(role_name, n + 1) <= cash:
		n += 1
	return n


func level_up_role_multi(role_name: String, count: int) -> int:
	if not roles.has(role_name) or count <= 0:
		return 0
	var actual: int = min(count, role_max_affordable_levels(role_name))
	if actual <= 0:
		return 0
	money -= role_bulk_level_cost(role_name, actual)
	var old_level: int = int(roles[role_name].get("level", 1))
	roles[role_name]["level"] = old_level + actual
	if old_level < ROLE_POTENCIADOR_LEVEL_REQUIRED and int(roles[role_name]["level"]) >= ROLE_POTENCIADOR_LEVEL_REQUIRED:
		emit_signal("role_potenciador_unlocked", role_name)
	_register_daily_mission_progress("level_ups", actual)
	_check_achievements()
	emit_signal("state_changed")
	return actual


# Cuántos Mineros trabajando a la vez le corresponden a un piso, según su
# Nivel — a pedido del usuario: arranca con 1 solo, y se van sumando más a
# medida que el piso sube de Nivel, hasta un máximo de 6 en nivel 200 (no hay
# más de 6 aunque el Nivel siga subiendo después de eso). Es puramente visual
# (no cambia la producción real, que ya sube con el Nivel vía
# floor_effective_production/FLOOR_LEVEL_PRODUCTION_GROWTH) — más Mineros en
# pantalla es la forma de "mostrar" que ese piso ya está en un Nivel alto.
func floor_miner_count(level: int) -> int:
	if level >= 200:
		return 6
	if level >= 100:
		return 5
	if level >= 50:
		return 4
	if level >= 25:
		return 3
	if level >= 10:
		return 2
	return 1


# Ascensorista / Recolector: un solo rol, sin pisos. Devuelve cuánto se
# movió (Ascensorista, en unidades de material) o ganó (Recolector, en
# Dinero) con este toque — mismo motivo que en tap_floor().
func tap_role(role_name: String) -> float:
	if role_name == "minero":
		return 0.0  # el Minero se trabaja piso por piso con tap_floor()
	var role: Dictionary = roles[role_name]
	if role.get("automated", false):
		return 0.0
	role["tap_level"] = int(role.get("tap_level", 0)) + 1
	_register_manual_tap()
	_register_daily_mission_progress("manual_taps")
	var combo_mult := manual_combo_multiplier()
	var result := 0.0
	match role_name:
		"ascensorista":
			var move: float = min(buffer_minero, elevator_capacity_per_second() * MANUAL_TAP_SECONDS * combo_mult)
			buffer_minero -= move
			buffer_ascensorista += move
			result = move
		"recolector":
			var convert: float = min(buffer_ascensorista, collector_capacity_per_second() * MANUAL_TAP_SECONDS * combo_mult)
			buffer_ascensorista -= convert
			var gained := convert * current_multiplier()
			_add_money(gained)
			result = gained
	emit_signal("state_changed")
	return result


# ---------- Sorteo y obtención de potenciadores ----------

func _roll_potenciador_level() -> int:
	var r: float = _rng.randf() * 100.0
	var acc := 0.0
	for entry in POTENCIADOR_LEVEL_CHANCES:
		acc += entry["chance"]
		if r < acc:
			return entry["level"]
	return 1


func _roll_potenciador(source_role: String) -> Dictionary:
	var level := _roll_potenciador_level()
	var type: String = POTENCIADOR_TYPES[_rng.randi() % POTENCIADOR_TYPES.size()]
	var role_for_effect := ""
	if type == "efecto":
		role_for_effect = source_role if source_role != "" else ROLE_ORDER[_rng.randi() % ROLE_ORDER.size()]
	total_potenciadores_collected += 1
	_register_daily_mission_progress("potenciadores")
	_check_achievements()
	return {"type": type, "level": level, "role": role_for_effect}


# Si el piso ya llegó al Nivel que hace falta para que aparezca su espacio
# de potenciador (vacío hasta ese momento) — ver FLOOR_POTENCIADOR_LEVEL_
# REQUIRED más arriba. Lo usa Main.gd para decidir qué mostrar en la fila.
func floor_potenciador_slot_unlocked(index: int) -> bool:
	if index < 0 or index >= floors.size():
		return false
	return int(floors[index].get("level", 1)) >= FLOOR_POTENCIADOR_LEVEL_REQUIRED


func role_potenciador_slot_unlocked(role_name: String) -> bool:
	if not roles.has(role_name):
		return false
	return int(roles[role_name].get("level", 1)) >= ROLE_POTENCIADOR_LEVEL_REQUIRED


# Se llama al tocar el espacio de potenciador (antes "Obtener potenciador")
# de un piso del Minero, una vez que ya llegó a su Nivel requerido.
func claim_floor_potenciador(index: int) -> bool:
	if index < 0 or index >= floors.size():
		return false
	var f: Dictionary = floors[index]
	if f.get("potenciador") != null:
		return false
	if not floor_potenciador_slot_unlocked(index):
		return false
	var pot := _roll_potenciador("minero")
	f["potenciador"] = pot
	f["automated"] = true
	inventory.append(pot.duplicate())
	emit_signal("state_changed")
	return true


# Se llama al tocar el espacio de potenciador de Ascensorista o Recolector,
# una vez que ya llegó a su Nivel requerido.
func claim_role_potenciador(role_name: String) -> bool:
	if role_name == "minero" or not roles.has(role_name):
		return false
	var role: Dictionary = roles[role_name]
	if role.get("potenciador") != null:
		return false
	if not role_potenciador_slot_unlocked(role_name):
		return false
	var pot := _roll_potenciador(role_name)
	role["potenciador"] = pot
	role["automated"] = true
	inventory.append(pot.duplicate())
	emit_signal("state_changed")
	return true


# ---------- Almacén de potenciadores ----------

func buy_potenciador() -> bool:
	if money < POTENCIADOR_BUY_COST:
		return false
	money -= POTENCIADOR_BUY_COST
	inventory.append(_roll_potenciador(""))
	emit_signal("state_changed")
	return true


func use_potenciador(inventory_index: int) -> bool:
	if inventory_index < 0 or inventory_index >= inventory.size():
		return false
	var pot: Dictionary = inventory[inventory_index]
	var key: String = pot["type"]
	if key == "efecto":
		key = "efecto_" + String(pot["role"])
	if not active_buffs.has(key):
		return false
	var table: Dictionary = POTENCIADOR_LEVELS[int(pot["level"])]
	active_buffs[key] = {"active": true, "pct": table["pct"], "seconds_left": table["duration"]}
	inventory.remove_at(inventory_index)
	emit_signal("state_changed")
	return true


# ---------- Skins de personaje (ver SKINS más arriba) ----------

func skin_owned(skin_id: String) -> bool:
	return skins_owned.has(skin_id)


# Compra simulada — mismo caso que activate_premium_simulated()/ads_removed:
# el cobro real todavía no se puede procesar (falta la pasarela de pago),
# así que por ahora esto queda "cableado" pero solo se puede activar de
# forma simulada, para probar el resto del sistema. Cuando haya pasarela
# real, esta misma función es la que hay que llamar al confirmarse el pago.
func buy_skin_simulated(skin_id: String) -> bool:
	if not SKINS.has(skin_id) or skin_owned(skin_id):
		return false
	skins_owned.append(skin_id)
	var skin: Dictionary = SKINS[skin_id]
	if skin.has("duration_days"):
		skin_expiry[skin_id] = Time.get_unix_time_from_system() + float(skin["duration_days"]) * 86400.0
	emit_signal("state_changed")
	save_game()
	return true


# -1.0 = permanente (sin "duration_days" en SKINS, o nunca se compró). Si ya
# venció pero _check_skins_expiry() todavía no corrió este frame, devuelve 0.0
# en vez de un número negativo.
func skin_seconds_left(skin_id: String) -> float:
	if not skin_expiry.has(skin_id):
		return -1.0
	return max(0.0, skin_expiry[skin_id] - Time.get_unix_time_from_system())


# Revisa las skins con vencimiento (las Diamante, sin "duration_days", nunca
# entran acá) y les quita la propiedad al jugador cuando se cumplen sus
# "duration_days" desde la compra — mismo criterio que PREMIUM/anuncios
# simulados: en esta fase no hay pasarela de pago real, pero el vencimiento en
# sí ya funciona igual que lo haría con una compra real. Si la skin vencida
# estaba puesta en algún rol, ese rol vuelve al look de siempre.
func _check_skins_expiry() -> void:
	var now: float = Time.get_unix_time_from_system()
	var expired: Array = []
	for skin_id in skin_expiry.keys():
		if now >= skin_expiry[skin_id]:
			expired.append(skin_id)
	if expired.is_empty():
		return
	for skin_id in expired:
		skins_owned.erase(skin_id)
		skin_expiry.erase(skin_id)
		for role_name in equipped_skin.keys():
			if equipped_skin[role_name] == skin_id:
				equipped_skin[role_name] = ""
	emit_signal("state_changed")
	save_game()


# Bono PERMANENTE de producción de la skin Diamante puesta en ese rol (si hay
# una) — a diferencia de activate_skin_effect() (temporal, hay que
# reactivarlo), este aplica siempre mientras la skin esté equipada, sin
# ningún temporizador. Ver SKINS[...]["permanent_pct"].
func skin_permanent_multiplier(role_name: String) -> float:
	var equipped: String = equipped_skin.get(role_name, "")
	if equipped == "" or not SKINS.has(equipped):
		return 1.0
	var skin: Dictionary = SKINS[equipped]
	if not skin.has("permanent_pct"):
		return 1.0
	return 1.0 + skin["permanent_pct"] / 100.0


# ---------- Mascotas (ver PETS más arriba) ----------

func pet_owned(pet_id: String) -> bool:
	return pets_owned.has(pet_id)


# A diferencia de las skins (dinero real, todavía simulado), las mascotas se
# pagan con Cristales de verdad — el descuento sale de la partida ya mismo,
# no hace falta ninguna pasarela de pago.
func buy_pet(pet_id: String) -> bool:
	if not PETS.has(pet_id) or pet_owned(pet_id):
		return false
	var price: float = PETS[pet_id]["price_crystals"]
	if crystals < price:
		return false
	crystals -= price
	pets_owned.append(pet_id)
	emit_signal("state_changed")
	save_game()
	return true


# pet_id == "" quita la mascota puesta (vuelve a "sin mascota").
func set_active_pet(pet_id: String) -> bool:
	if pet_id != "" and not pet_owned(pet_id):
		return false
	active_pet = pet_id
	emit_signal("state_changed")
	save_game()
	return true


func _active_pet_bonus_pct(bonus_type: String) -> float:
	if active_pet == "" or not PETS.has(active_pet):
		return 0.0
	var pet: Dictionary = PETS[active_pet]
	if pet.get("bonus_type") != bonus_type:
		return 0.0
	return pet["bonus_pct"]


# Topo: bono PERMANENTE a TODA la producción (los dos roles, mina activa Y
# ganancia offline de las demás — se suma en _speed_and_effect_multiplier()/
# _speed_and_effect_multiplier_for_mine()).
func pet_production_multiplier() -> float:
	return 1.0 + _active_pet_bonus_pct("production") / 100.0


# Búho: bono a lo que se gana por Ganancia Offline (propia y de las minas no
# activas pendientes de reclamar — ver _apply_offline_earnings()/
# _compute_pending_mine_offline_earnings()).
func pet_offline_multiplier() -> float:
	return 1.0 + _active_pet_bonus_pct("offline") / 100.0


# Zorro: descuento extra al desbloquear pisos, se combina con el de PREMIUM
# (ver floor_unlock_discount_multiplier()).
func pet_discount_multiplier() -> float:
	return 1.0 - _active_pet_bonus_pct("discount") / 100.0


# Canario: bono al premio de la bonificación por anuncio ("¡Veta
# encontrada!", ver claim_ad_bonus()).
func pet_ad_bonus_multiplier() -> float:
	return 1.0 + _active_pet_bonus_pct("ad_bonus") / 100.0


func equip_skin(skin_id: String) -> bool:
	if not SKINS.has(skin_id) or not skin_owned(skin_id):
		return false
	var role: String = SKINS[skin_id]["role"]
	equipped_skin[role] = skin_id
	emit_signal("state_changed")
	return true


func unequip_skin(role_name: String) -> void:
	if not equipped_skin.has(role_name):
		return
	equipped_skin[role_name] = ""
	emit_signal("state_changed")


# Activa el bono de velocidad temporal de una skin comprada que tenga uno
# (ver SKINS[...]["effect_pct"]/["effect_minutes"]) — reusa el mismo
# active_buffs["efecto_<rol>"] que ya usan los potenciadores de Efecto, en
# vez de armar un sistema de buffs aparte solo para esto.
func activate_skin_effect(skin_id: String) -> bool:
	if not SKINS.has(skin_id) or not skin_owned(skin_id):
		return false
	var skin: Dictionary = SKINS[skin_id]
	if not skin.has("effect_pct"):
		return false
	var role: String = skin["role"]
	var key := "efecto_" + role
	if not active_buffs.has(key):
		return false
	active_buffs[key] = {"active": true, "pct": skin["effect_pct"], "seconds_left": skin["effect_minutes"] * 60.0}
	emit_signal("state_changed")
	return true


# Reemplaza el potenciador instalado en un piso por uno del almacén (el que
# tenía antes se pierde). Solo potenciadores de tipo "efecto" del Minero
# aplican acá — son los únicos con un bono permanente atado a un piso.
func install_floor_potenciador(floor_index: int, inventory_index: int) -> bool:
	if floor_index < 0 or floor_index >= floors.size():
		return false
	if inventory_index < 0 or inventory_index >= inventory.size():
		return false
	var f: Dictionary = floors[floor_index]
	if not f.get("automated", false):
		return false
	var pot: Dictionary = inventory[inventory_index]
	if pot["type"] != "efecto" or String(pot.get("role", "")) != "minero":
		return false
	inventory.remove_at(inventory_index)
	f["potenciador"] = pot
	emit_signal("state_changed")
	return true


# Lo mismo que install_floor_potenciador() pero para Ascensorista/Recolector.
func install_role_potenciador(role_name: String, inventory_index: int) -> bool:
	if role_name == "minero" or not roles.has(role_name):
		return false
	if inventory_index < 0 or inventory_index >= inventory.size():
		return false
	var role: Dictionary = roles[role_name]
	if not role.get("automated", false):
		return false
	var pot: Dictionary = inventory[inventory_index]
	if pot["type"] != "efecto" or String(pot.get("role", "")) != role_name:
		return false
	inventory.remove_at(inventory_index)
	role["potenciador"] = pot
	emit_signal("state_changed")
	return true


# Saca el potenciador instalado en un piso (sin reemplazo). El piso sigue
# automático — solo se pierde el bono permanente que daba ese potenciador.
func uninstall_floor_potenciador(floor_index: int) -> bool:
	if floor_index < 0 or floor_index >= floors.size():
		return false
	if floors[floor_index].get("potenciador") == null:
		return false
	floors[floor_index]["potenciador"] = null
	emit_signal("state_changed")
	return true


func uninstall_role_potenciador(role_name: String) -> bool:
	if role_name == "minero" or not roles.has(role_name):
		return false
	if roles[role_name].get("potenciador") == null:
		return false
	roles[role_name]["potenciador"] = null
	emit_signal("state_changed")
	return true


func potenciador_label(pot: Dictionary) -> String:
	var names := {"descuento": "Descuento", "velocidad": "Velocidad", "efecto": "Efecto"}
	var role_names := {"minero": "Minero", "ascensorista": "Ascensorista", "recolector": "Recolector"}
	var base: String = "%s Nv.%d" % [names.get(pot["type"], pot["type"]), int(pot["level"])]
	if pot["type"] == "efecto" and String(pot.get("role", "")) != "":
		base += " (%s)" % role_names.get(pot["role"], pot["role"])
	return base


# ---------- Pisos ----------

func unlock_floor(index: int) -> bool:
	if index < 0 or index >= floors.size():
		return false
	if floors[index]["unlocked"]:
		return false
	if index > 0 and not floors[index - 1]["unlocked"]:
		return false
	var cost: float = floors[index]["unlock_cost"] * floor_unlock_discount_multiplier()
	if money < cost:
		return false
	money -= cost
	floors[index]["unlocked"] = true
	total_floors_unlocked_count += 1
	_add_account_xp(ACCOUNT_XP_PER_FLOOR_UNLOCK)
	_check_achievements()
	emit_signal("state_changed")
	return true


func activate_ad_boost() -> void:
	ad_boost_active = true
	ad_boost_seconds_left = AD_BOOST_DURATION
	emit_signal("state_changed")


func all_continents_unlocked() -> bool:
	for c in range(CONTINENTS.size()):
		if c >= continents_unlocked.size() or not continents_unlocked[c]:
			return false
	return true


# El "fueguito" — ver nota junto a MEGA_BOOST_MULTIPLIER más arriba. Es
# independiente de activate_ad_boost(): si ya estaba "Potenciar" activo,
# esto SUMA otro x2 encima (current_multiplier() multiplica los dos).
func activate_mega_boost() -> void:
	if not all_continents_unlocked():
		return
	mega_boost_active = true
	mega_boost_seconds_left = MEGA_BOOST_DURATION
	emit_signal("state_changed")


func can_claim_daily_chest() -> bool:
	return Time.get_unix_time_from_system() - daily_chest_last_claim >= DAILY_CHEST_COOLDOWN_SECONDS


func daily_chest_seconds_left() -> float:
	return max(0.0, DAILY_CHEST_COOLDOWN_SECONDS - (Time.get_unix_time_from_system() - daily_chest_last_claim))


# Cuánto daría el cofre AHORA MISMO si se abriera — separado de
# claim_daily_chest() para poder mostrarlo en el popup antes de tocar "Abrir".
func daily_chest_reward_amount() -> float:
	return max(DAILY_CHEST_MONEY_MIN, total_money_earned * DAILY_CHEST_MONEY_PCT / 100.0)


func claim_daily_chest() -> float:
	if not can_claim_daily_chest():
		return 0.0
	var reward := daily_chest_reward_amount()
	_add_money(reward)
	daily_chest_last_claim = Time.get_unix_time_from_system()
	emit_signal("state_changed")
	return reward


func can_claim_login_streak() -> bool:
	return Time.get_unix_time_from_system() - login_streak_last_claim >= LOGIN_STREAK_COOLDOWN_SECONDS


func login_streak_seconds_left() -> float:
	return max(0.0, LOGIN_STREAK_COOLDOWN_SECONDS - (Time.get_unix_time_from_system() - login_streak_last_claim))


# Si ya se cortó la racha (nunca reclamó, o pasaron 48hs sin reclamar),
# reclamar ahora arranca de nuevo en el Día 1 — esto es lo que ve el
# jugador en el popup ANTES de tocar el botón, así que está separado de
# claim_login_streak() (que además actualiza el estado de verdad).
func login_streak_next_day() -> int:
	var now := Time.get_unix_time_from_system()
	if login_streak_last_claim <= 0.0 or now - login_streak_last_claim >= LOGIN_STREAK_BREAK_SECONDS:
		return 1
	return (login_streak_count % LOGIN_STREAK_CYCLE_DAYS) + 1


func login_streak_reward_for_day(day: int) -> float:
	return LOGIN_STREAK_REWARDS[clampi(day - 1, 0, LOGIN_STREAK_REWARDS.size() - 1)]


func claim_login_streak() -> float:
	if not can_claim_login_streak():
		return 0.0
	var now := Time.get_unix_time_from_system()
	if login_streak_last_claim <= 0.0 or now - login_streak_last_claim >= LOGIN_STREAK_BREAK_SECONDS:
		login_streak_count = 0
	login_streak_count += 1
	login_streak_last_claim = now
	var day: int = ((login_streak_count - 1) % LOGIN_STREAK_CYCLE_DAYS) + 1
	var reward: float = login_streak_reward_for_day(day)
	grant_crystals(reward)
	emit_signal("state_changed")
	return reward


# ---------- Misiones diarias ----------

# Si ya pasaron 24hs desde que arrancó el ciclo actual, lo reinicia (progreso
# Y reclamos en cero) — a diferencia del cofre diario, acá hace falta volver
# el PROGRESO a cero también, no solo permitir reclamar de nuevo. Se llama
# antes de leer o modificar cualquier cosa relacionada (progreso, reclamo,
# segundos restantes), así nunca hace falta un timer aparte para detectarlo.
func _check_daily_missions_reset() -> void:
	var now := Time.get_unix_time_from_system()
	if daily_missions_cycle_start <= 0.0:
		daily_missions_cycle_start = now
		return
	if now - daily_missions_cycle_start >= DAILY_MISSION_COOLDOWN_SECONDS:
		daily_missions_cycle_start = now
		for key in daily_mission_progress.keys():
			daily_mission_progress[key] = 0
		for key in daily_mission_claimed.keys():
			daily_mission_claimed[key] = false


func daily_missions_seconds_left() -> float:
	_check_daily_missions_reset()
	return max(0.0, DAILY_MISSION_COOLDOWN_SECONDS - (Time.get_unix_time_from_system() - daily_missions_cycle_start))


func _register_daily_mission_progress(key: String, amount: int = 1) -> void:
	_check_daily_missions_reset()
	if not daily_mission_progress.has(key):
		return
	daily_mission_progress[key] += amount


func daily_mission_by_id(id: String) -> Dictionary:
	for m in DAILY_MISSIONS:
		if m["id"] == id:
			return m
	return {}


func can_claim_daily_mission(id: String) -> bool:
	_check_daily_missions_reset()
	if daily_mission_claimed.get(id, true):
		return false
	var m := daily_mission_by_id(id)
	if m.is_empty():
		return false
	return int(daily_mission_progress.get(id, 0)) >= int(m["target"])


func claim_daily_mission(id: String) -> float:
	if not can_claim_daily_mission(id):
		return 0.0
	var m := daily_mission_by_id(id)
	daily_mission_claimed[id] = true
	var reward: float = m["reward"]
	grant_crystals(reward)
	return reward


# ---------- Logros ----------

func achievement_by_id(id: String) -> Dictionary:
	for a in ACHIEVEMENTS:
		if a["id"] == id:
			return a
	return {}


func achievement_metric(type: String) -> float:
	match type:
		"floors_unlocked_total":
			return float(total_floors_unlocked_count)
		"max_floor_level":
			return float(max_floor_level_ever)
		"prestige_count":
			return float(prestige_count)
		"potenciadores_collected":
			return float(total_potenciadores_collected)
		"mines_unlocked_count":
			var n := 0
			for b in mines_unlocked:
				if b:
					n += 1
			return float(n)
		"continents_unlocked_count":
			var n := 0
			for b in continents_unlocked:
				if b:
					n += 1
			return float(n)
		"lifetime_money_earned":
			return lifetime_money_earned
	return 0.0


# Revisa todos los logros y desbloquea (con su premio de Cristales) los que
# recién ahora se cumplen — barato de llamar seguido (son puras comparaciones
# numéricas), así que se llama una vez por segundo desde _process() en vez de
# tener que acordarse de llamarla a mano desde cada acción que podría cumplir
# uno (prestigiar, desbloquear un piso, conseguir un potenciador, etc.).
func _check_achievements() -> void:
	for a in ACHIEVEMENTS:
		var id: String = a["id"]
		if unlocked_achievements.has(id):
			continue
		if achievement_metric(a["type"]) >= float(a["value"]):
			unlocked_achievements.append(id)
			crystals += float(a["reward"])
			# Fase 16 (parte 114) — cada Logro también da 1 Punto de
			# Investigación (ver RESEARCH_TREE más abajo), aparte de los
			# Cristales de siempre.
			research_points += 1
			# Fase 16 (parte 120) — también suma al Nivel de cuenta (ver
			# _add_account_xp más abajo).
			_add_account_xp(ACCOUNT_XP_PER_ACHIEVEMENT)
			emit_signal("achievement_unlocked", id)
			emit_signal("state_changed")


# ---------- Puntos de Investigación / árbol de mejoras permanentes ----------
# Fase 16 (parte 114) — a pedido del usuario, plan de jugabilidad/retención
# (inspirado en los "Research Points" de Idle Miner Tycoon): una segunda
# moneda, ganada 1 por cada Logro desbloqueado (ver _check_achievements más
# arriba), gastada en un arbolito chico de 6 mejoras PERMANENTES — nunca se
# vencen ni se pierden, a diferencia de los potenciadores. Es LINEAL a
# propósito (hay que comprar el nodo N-1 antes que el N): con solo 6 nodos,
# una ramificación de verdad sería más complejidad de UI que valor real.
const RESEARCH_TREE := [
	{"id": "picos", "name": "research_picos_name", "desc": "research_picos_desc", "cost": 1, "effect": "production_pct", "value": 2.0},
	{"id": "poleas", "name": "research_poleas_name", "desc": "research_poleas_desc", "cost": 2, "effect": "production_pct", "value": 3.0},
	{"id": "carretillas", "name": "research_carretillas_name", "desc": "research_carretillas_desc", "cost": 3, "effect": "production_pct", "value": 3.0},
	{"id": "ojo_mineral", "name": "research_ojo_mineral_name", "desc": "research_ojo_mineral_desc", "cost": 4, "effect": "unlock_discount_pct", "value": 3.0},
	{"id": "memoria_mina", "name": "research_memoria_mina_name", "desc": "research_memoria_mina_desc", "cost": 5, "effect": "offline_cap_pct", "value": 50.0},
	{"id": "instinto_prestigio", "name": "research_instinto_prestigio_name", "desc": "research_instinto_prestigio_desc", "cost": 6, "effect": "prestige_bonus_pct", "value": 5.0},
]

var research_points: int = 0
var research_unlocked: Array = []   # ids de RESEARCH_TREE ya comprados


func can_unlock_research_node(index: int) -> bool:
	if index < 0 or index >= RESEARCH_TREE.size():
		return false
	var node: Dictionary = RESEARCH_TREE[index]
	if research_unlocked.has(node["id"]):
		return false
	if index > 0 and not research_unlocked.has(RESEARCH_TREE[index - 1]["id"]):
		return false
	return research_points >= int(node["cost"])


func unlock_research_node(index: int) -> bool:
	if not can_unlock_research_node(index):
		return false
	var node: Dictionary = RESEARCH_TREE[index]
	research_points -= int(node["cost"])
	research_unlocked.append(node["id"])
	_add_account_xp(ACCOUNT_XP_PER_RESEARCH_NODE)
	emit_signal("state_changed")
	return true


func _research_effect_sum(effect: String) -> float:
	var total := 0.0
	for node in RESEARCH_TREE:
		if research_unlocked.has(node["id"]) and node["effect"] == effect:
			total += float(node["value"])
	return total


func research_production_multiplier() -> float:
	return 1.0 + _research_effect_sum("production_pct") / 100.0


func research_unlock_discount_multiplier() -> float:
	return 1.0 - _research_effect_sum("unlock_discount_pct") / 100.0


func research_offline_cap_multiplier() -> float:
	return 1.0 + _research_effect_sum("offline_cap_pct") / 100.0


func research_prestige_bonus_pct() -> float:
	return _research_effect_sum("prestige_bonus_pct")


# ---------- Expedición ----------
# Fase 16 (parte 115) — plan de jugabilidad/retención (ítem 2, inspirado en
# las "Expeditions" de Idle Miner Tycoon): mandar a un Minero explorador por
# horas, con un premio en Dinero al volver, mayor al que hubiera dado la
# mina sola en ese tiempo (ver `mine_potential_rate()`, ya usado por la
# bonificación de "¡Veta encontrada!") — así vale la pena incluso sin tener
# la mina 100% automatizada. El premio se calcula una sola vez AL EMPEZAR
# (instantánea de la tasa de producción de ese momento), no al reclamar, para
# que subir de Nivel mientras el explorador está afuera no cambie las reglas
# a mitad de camino.
const EXPEDITION_OPTIONS := [
	{"hours": 2.0, "bonus": 1.15},
	{"hours": 4.0, "bonus": 1.3},
	{"hours": 8.0, "bonus": 1.5},
]

var expedition_active: bool = false
var expedition_start_time: float = 0.0
var expedition_duration_seconds: float = 0.0
var expedition_reward: float = 0.0

func can_start_expedition() -> bool:
	return not expedition_active

func start_expedition(option_index: int) -> bool:
	if not can_start_expedition():
		return false
	if option_index < 0 or option_index >= EXPEDITION_OPTIONS.size():
		return false
	var opt: Dictionary = EXPEDITION_OPTIONS[option_index]
	var duration: float = float(opt["hours"]) * 3600.0
	var rate: float = mine_potential_rate()
	expedition_active = true
	expedition_start_time = Time.get_unix_time_from_system()
	expedition_duration_seconds = duration
	expedition_reward = rate * duration * float(opt["bonus"])
	emit_signal("state_changed")
	return true

func expedition_seconds_left() -> float:
	if not expedition_active:
		return 0.0
	var elapsed: float = Time.get_unix_time_from_system() - expedition_start_time
	return max(0.0, expedition_duration_seconds - elapsed)

func expedition_progress() -> float:
	if not expedition_active or expedition_duration_seconds <= 0.0:
		return 0.0
	var elapsed: float = Time.get_unix_time_from_system() - expedition_start_time
	return clamp(elapsed / expedition_duration_seconds, 0.0, 1.0)

func can_claim_expedition() -> bool:
	return expedition_active and expedition_seconds_left() <= 0.0

func claim_expedition() -> float:
	if not can_claim_expedition():
		return 0.0
	var reward: float = expedition_reward
	_add_money(reward)
	expedition_active = false
	expedition_start_time = 0.0
	expedition_duration_seconds = 0.0
	expedition_reward = 0.0
	emit_signal("state_changed")
	return reward


# ---------- Álbum de minerales ----------
# Fase 16 (parte 118) — plan de jugabilidad/retención, último ítem: una
# colección de 20 minerales (4 por rareza), que van apareciendo solos de a
# uno, al azar, cada tanto (mismo criterio de timer que "¡Veta encontrada!",
# pero un intervalo propio y más seguido, ya que acá el premio es la
# colección en sí, no Dinero). Un repetido da un puñado de Cristales de
# consuelo en vez de nada. Completar el álbum entero da un bonus PERMANENTE
# de producción — otra meta de largo plazo, distinta del árbol de
# Investigación (ese se compra con Puntos, este se completa con suerte/tiempo).
const MINERAL_RARITIES := {
	"comun": {"color": Color(0.65, 0.65, 0.65), "weight": 50.0},
	"poco_comun": {"color": Color(0.35, 0.75, 0.40), "weight": 28.0},
	"raro": {"color": Color(0.30, 0.55, 0.95), "weight": 14.0},
	"epico": {"color": Color(0.68, 0.38, 0.92), "weight": 6.0},
	"legendario": {"color": Color(1.0, 0.75, 0.2), "weight": 2.0},
}

const MINERALS := [
	{"id": "carbon", "name": "mineral_carbon_name", "rarity": "comun"},
	{"id": "cuarzo", "name": "mineral_cuarzo_name", "rarity": "comun"},
	{"id": "pirita", "name": "mineral_pirita_name", "rarity": "comun"},
	{"id": "hierro", "name": "mineral_hierro_name", "rarity": "comun"},
	{"id": "cobre", "name": "mineral_cobre_name", "rarity": "poco_comun"},
	{"id": "plata", "name": "mineral_plata_name", "rarity": "poco_comun"},
	{"id": "malaquita", "name": "mineral_malaquita_name", "rarity": "poco_comun"},
	{"id": "turquesa", "name": "mineral_turquesa_name", "rarity": "poco_comun"},
	{"id": "amatista", "name": "mineral_amatista_name", "rarity": "raro"},
	{"id": "topacio", "name": "mineral_topacio_name", "rarity": "raro"},
	{"id": "aguamarina", "name": "mineral_aguamarina_name", "rarity": "raro"},
	{"id": "granate", "name": "mineral_granate_name", "rarity": "raro"},
	{"id": "zafiro", "name": "mineral_zafiro_name", "rarity": "epico"},
	{"id": "esmeralda", "name": "mineral_esmeralda_name", "rarity": "epico"},
	{"id": "rubi", "name": "mineral_rubi_name", "rarity": "epico"},
	{"id": "oro", "name": "mineral_oro_name", "rarity": "epico"},
	{"id": "diamante", "name": "mineral_diamante_name", "rarity": "legendario"},
	{"id": "opalo_fuego", "name": "mineral_opalo_fuego_name", "rarity": "legendario"},
	{"id": "cristal_estelar", "name": "mineral_cristal_estelar_name", "rarity": "legendario"},
	{"id": "nucleo_mina", "name": "mineral_nucleo_mina_name", "rarity": "legendario"},
]

const MINERAL_FIND_MIN_INTERVAL_SECONDS := 50.0
const MINERAL_FIND_MAX_INTERVAL_SECONDS := 90.0
const MINERAL_DUPLICATE_CRYSTALS := 1.0
const MINERAL_ALBUM_COMPLETE_BONUS_PCT := 25.0

var minerals_collected: Array = []
var mineral_find_next_in: float = 0.0

func _tick_mineral_find(delta: float) -> void:
	mineral_find_next_in -= delta
	if mineral_find_next_in <= 0.0:
		mineral_find_next_in = _rng.randf_range(MINERAL_FIND_MIN_INTERVAL_SECONDS, MINERAL_FIND_MAX_INTERVAL_SECONDS)
		_grant_random_mineral()

func _roll_random_mineral_id() -> String:
	var total_weight := 0.0
	for rarity in MINERAL_RARITIES.keys():
		total_weight += float(MINERAL_RARITIES[rarity]["weight"])
	var roll: float = _rng.randf_range(0.0, total_weight)
	var chosen_rarity := "comun"
	var acc := 0.0
	for rarity in MINERAL_RARITIES.keys():
		acc += float(MINERAL_RARITIES[rarity]["weight"])
		if roll <= acc:
			chosen_rarity = rarity
			break
	var candidates: Array = []
	for m in MINERALS:
		if m["rarity"] == chosen_rarity:
			candidates.append(m["id"])
	return candidates[_rng.randi() % candidates.size()]

func _grant_random_mineral() -> void:
	var id: String = _roll_random_mineral_id()
	var is_new: bool = not minerals_collected.has(id)
	if is_new:
		minerals_collected.append(id)
		_add_account_xp(ACCOUNT_XP_PER_MINERAL_NEW)
	else:
		grant_crystals(MINERAL_DUPLICATE_CRYSTALS)
	emit_signal("mineral_found", id, is_new)
	emit_signal("state_changed")

func mineral_by_id(id: String) -> Dictionary:
	for m in MINERALS:
		if m["id"] == id:
			return m
	return {}

func mineral_album_complete() -> bool:
	return minerals_collected.size() >= MINERALS.size()

func mineral_album_bonus_multiplier() -> float:
	return 1.0 + (MINERAL_ALBUM_COMPLETE_BONUS_PCT / 100.0 if mineral_album_complete() else 0.0)


# ---------- Tres cofres ----------
# Fase 16 (parte 119) — plan de jugabilidad/retención: tercer minijuego de
# azar ("3 cofres, 1 con premio grande"), distinto de la Rueda de bonus (esa
# ya existe) y de Carrera de Pico (ese es de reflejos, no de azar puro). Sin
# enfriamiento, jugable las veces que quiera — mismo criterio que el
# minijuego de memoria y Carrera de Pico, que tampoco lo tienen.
const THREE_CHESTS_SMALL_CRYSTALS := 1.0
const THREE_CHESTS_BIG_CRYSTALS := 5.0

func play_three_chests(chosen_index: int) -> Dictionary:
	var big_index: int = _rng.randi() % 3
	var reward: float = THREE_CHESTS_BIG_CRYSTALS if chosen_index == big_index else THREE_CHESTS_SMALL_CRYSTALS
	grant_crystals(reward)
	return {"big_index": big_index, "reward": reward}


# ---------- Nivel de cuenta ----------
# Fase 16 (parte 120) — plan de jugabilidad/retención, último ítem: un Nivel
# de cuenta del JUGADOR, separado del Nivel de cada piso/rol — resume el
# progreso general (Logros, pisos desbloqueados, prestigios, nodos de
# Investigación, minerales nuevos) en un solo número, con un título
# cosmético que cambia en ciertos umbrales y un puñado de Cristales de
# regalo en cada Nivel nuevo. La curva de XP necesaria es cuadrática (cada
# Nivel pide un poco más que el anterior, sin volverse imposible).
const ACCOUNT_XP_PER_ACHIEVEMENT := 10.0
const ACCOUNT_XP_PER_FLOOR_UNLOCK := 5.0
const ACCOUNT_XP_PER_PRESTIGE := 100.0
const ACCOUNT_XP_PER_RESEARCH_NODE := 20.0
const ACCOUNT_XP_PER_MINERAL_NEW := 15.0
const ACCOUNT_XP_PER_LEVEL_BASE := 50.0
const ACCOUNT_LEVEL_UP_CRYSTALS := 2.0

const ACCOUNT_LEVEL_TITLES := [
	{"level": 1, "title": "account_title_novato"},
	{"level": 5, "title": "account_title_capataz"},
	{"level": 15, "title": "account_title_jefe_mina"},
	{"level": 30, "title": "account_title_leyenda"},
]

var account_xp: float = 0.0

# XP acumulada (no por Nivel suelto) necesaria para HABER LLEGADO a
# `level` — level 1 siempre es 0 (se arranca en Nivel 1).
func account_xp_for_level(level: int) -> float:
	if level <= 1:
		return 0.0
	var n: float = float(level - 1)
	return ACCOUNT_XP_PER_LEVEL_BASE * n * (n + 1.0) / 2.0

func account_level() -> int:
	var lvl := 1
	while account_xp_for_level(lvl + 1) <= account_xp:
		lvl += 1
	return lvl

func account_level_progress() -> float:
	var lvl := account_level()
	var cur_floor: float = account_xp_for_level(lvl)
	var next_floor: float = account_xp_for_level(lvl + 1)
	if next_floor <= cur_floor:
		return 1.0
	return clamp((account_xp - cur_floor) / (next_floor - cur_floor), 0.0, 1.0)

func account_title() -> String:
	var lvl := account_level()
	var best := "account_title_novato"
	for t in ACCOUNT_LEVEL_TITLES:
		if lvl >= int(t["level"]):
			best = t["title"]
	return best

func _add_account_xp(amount: float) -> void:
	if amount <= 0.0:
		return
	var old_level: int = account_level()
	account_xp += amount
	var new_level: int = account_level()
	if new_level > old_level:
		grant_crystals(float(new_level - old_level) * ACCOUNT_LEVEL_UP_CRYSTALS)
		emit_signal("account_level_up", new_level)


# ---------- Mina cronometrada ----------
# Fase 16 (parte 122) — último ítem del plan de jugabilidad/retención
# (inspirado en "Chrono Mine" de Idle Miner Tycoon, pero sin backend ni
# tabla de posiciones online — acá el "récord" es PERSONAL, guardado local):
# una ronda corta a velocidad x3, el puntaje es cuánto Dinero se ganó de
# verdad en esos segundos (Main.gd mide la diferencia de total_money_earned
# antes/después). Superar el récord personal da Cristales de premio.
const CHRONO_MINE_DURATION_SECONDS := 20.0
const CHRONO_MINE_SPEED_MULTIPLIER := 3.0
const CHRONO_MINE_RECORD_BONUS_CRYSTALS := 3.0

var chrono_mode_active: bool = false
var chrono_best_score: float = 0.0

func chrono_mine_speed_multiplier() -> float:
	return CHRONO_MINE_SPEED_MULTIPLIER if chrono_mode_active else 1.0

func start_chrono_mine() -> void:
	chrono_mode_active = true
	emit_signal("state_changed")

# `score` = Dinero ganado durante la ronda (ver _run_chrono_mine_round en
# Main.gd). Devuelve si fue récord nuevo, el puntaje y el récord actual.
func end_chrono_mine(score: float) -> Dictionary:
	chrono_mode_active = false
	var is_record: bool = score > chrono_best_score
	if is_record:
		chrono_best_score = score
		grant_crystals(CHRONO_MINE_RECORD_BONUS_CRYSTALS)
	emit_signal("state_changed")
	return {"is_record": is_record, "score": score, "best": chrono_best_score}


# ---------- Rueda de bonus ----------

func can_spin_wheel_free() -> bool:
	return Time.get_unix_time_from_system() - wheel_last_free_spin >= WHEEL_FREE_COOLDOWN_SECONDS


func wheel_free_spin_seconds_left() -> float:
	return max(0.0, WHEEL_FREE_COOLDOWN_SECONDS - (Time.get_unix_time_from_system() - wheel_last_free_spin))


func can_spin_wheel_ad() -> bool:
	return Time.get_unix_time_from_system() - wheel_last_ad_spin >= WHEEL_AD_COOLDOWN_SECONDS


func wheel_ad_spin_seconds_left() -> float:
	return max(0.0, WHEEL_AD_COOLDOWN_SECONDS - (Time.get_unix_time_from_system() - wheel_last_ad_spin))


# Sorteo con pesos ("chance") de WHEEL_PRIZES — mismo patrón que
# _roll_potenciador_level() más abajo.
func _roll_wheel_prize_index() -> int:
	var r: float = _rng.randf() * 100.0
	var acc := 0.0
	for i in range(WHEEL_PRIZES.size()):
		acc += WHEEL_PRIZES[i]["chance"]
		if r < acc:
			return i
	return WHEEL_PRIZES.size() - 1


# Sortea el premio y marca el enfriamiento YA (para que un segundo toque
# rápido no vuelva a sortear) — pero todavía NO lo entrega: eso lo hace
# claim_wheel_prize() después, una vez que termina de girar la animación en
# Main.gd, para que el Dinero/Cristales no salten antes de que la rueda
# "muestre" en qué franja cayó. Devuelve el índice en WHEEL_PRIZES, o -1 si
# el giro gratis todavía no corresponde.
func spin_wheel_free() -> int:
	if not can_spin_wheel_free():
		return -1
	wheel_last_free_spin = Time.get_unix_time_from_system()
	var idx := _roll_wheel_prize_index()
	emit_signal("state_changed")
	return idx


# Mismo patrón que spin_wheel_free() pero para los giros extra viendo un
# anuncio (simulado, ver nota junto a ad_boost_active) — su propio
# enfriamiento de 10 minutos, independiente del giro gratis diario.
func spin_wheel_ad() -> int:
	if not can_spin_wheel_ad():
		return -1
	wheel_last_ad_spin = Time.get_unix_time_from_system()
	var idx := _roll_wheel_prize_index()
	emit_signal("state_changed")
	return idx


# Entrega de verdad el premio ya sorteado por spin_wheel_free()/spin_wheel_ad()
# — devuelve el monto otorgado (Dinero o Cristales, según el tipo) para que
# Main.gd lo muestre en el resultado ("¡Ganaste X!").
func claim_wheel_prize(index: int) -> float:
	if index < 0 or index >= WHEEL_PRIZES.size():
		return 0.0
	var prize: Dictionary = WHEEL_PRIZES[index]
	if prize["type"] == "crystals":
		grant_crystals(prize["value"])
		emit_signal("state_changed")
		return prize["value"]
	var reward: float = mine_potential_rate() * prize["value"] * 60.0
	_add_money(reward)
	emit_signal("state_changed")
	return reward


# Reclama la bonificación por anuncio ("¡Veta encontrada!") — el anuncio real
# todavía no está conectado (simulado, ver nota junto a ad_boost_active), así
# que esto se llama directo al tocar "Ver anuncio y reclamar" en el popup.
# `bonus_multiplier` (Fase 16, parte 117) — el mini-desafío de toques
# rápidos de Main.gd lo pasa en 2.0 si el jugador llega a la meta de toques,
# para duplicar el premio; 1.0 (default) es el reclamo de siempre.
func claim_ad_bonus(bonus_multiplier: float = 1.0) -> float:
	if not ad_bonus_available:
		return 0.0
	var reward: float = mine_potential_rate() * ad_bonus_minutes * 60.0 * pet_ad_bonus_multiplier() * bonus_multiplier
	_add_money(reward)
	ad_bonus_available = false
	ad_bonus_next_in = _rng.randf_range(AD_BONUS_MIN_INTERVAL_SECONDS, AD_BONUS_MAX_INTERVAL_SECONDS)
	emit_signal("state_changed")
	return reward


# "Compra" simulada de quitar anuncios (sin cobro real — ver nota junto a
# ads_removed más arriba). Cuando se conecte el pago real de Google Play,
# esta misma función es la que hay que llamar al confirmarse la compra.
func buy_remove_ads_simulated() -> void:
	ads_removed = true
	emit_signal("state_changed")


# Solo para probar: deshace la simulación de arriba. No existe un botón
# equivalente para una compra real (esas no se deshacen desde el juego).
func debug_reset_remove_ads() -> void:
	ads_removed = false
	emit_signal("state_changed")


# "Suscripción" simulada a PREMIUM (sin cobro real — ver nota junto a
# premium_active más arriba). Cuando se conecte el cobro recurrente real de
# Google Play, esta misma función es la que hay que llamar al confirmarse
# el primer pago (y en cada renovación exitosa).
func activate_premium_simulated() -> void:
	premium_active = true
	emit_signal("state_changed")


# Solo para probar: deshace la simulación de arriba (equivale a que venciera
# la suscripción sin renovarse).
func debug_reset_premium() -> void:
	premium_active = false
	emit_signal("state_changed")


func mark_tutorial_seen() -> void:
	tutorial_seen = true
	save_game()


func set_language(lang: String) -> void:
	if lang != "es" and lang != "en":
		return
	language = lang
	emit_signal("state_changed")
	save_game()


# Botón "Restablecer partida" del popup de Ajustes — vuelve todo el progreso
# de juego a cero (dinero, cristales, minas, pisos, roles, inventario, skins)
# y borra el archivo de guardado. Las compras (ads_removed/premium_active) NO
# se tocan — son compras reales/simuladas, no progreso de la partida, perderlas
# al reiniciar no tendría sentido.
func reset_progress() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	money = 0.0
	total_money_earned = 0.0
	crystals = 0.0
	inventory = []
	unlocked_skins = []
	active_skin = ""
	current_mine = 0
	_init_mines_unlocked()
	_init_continents_unlocked()
	mine_states = []
	for i in range(MINES.size()):
		mine_states.append(null)
	_load_mine_state(current_mine)
	pending_mine_offline_earnings = {}
	_init_active_buffs()
	emit_signal("state_changed")


# ---------- Eventos de temporada ----------

# El evento activo AHORA MISMO (según la fecha real), o un Dictionary vacío
# si no hay ninguno corriendo.
func current_event() -> Dictionary:
	var d := Time.get_date_dict_from_system()
	for ev in EVENTS:
		if _date_in_range(d["month"], d["day"], ev["start_month"], ev["start_day"], ev["end_month"], ev["end_day"]):
			return ev
	return {}


func _date_in_range(m: int, day: int, start_m: int, start_d: int, end_m: int, end_d: int) -> bool:
	var val := m * 100 + day
	var start := start_m * 100 + start_d
	var end := end_m * 100 + end_d
	if start <= end:
		return val >= start and val <= end
	# El rango cruza fin de año (ej. de diciembre a enero).
	return val >= start or val <= end


# Se queda para siempre (no hace falta que el evento siga corriendo para
# poder seguir usándola después).
func claim_event_skin() -> bool:
	var ev := current_event()
	if ev.is_empty():
		return false
	var skin_id: String = ev["skin"]
	if not unlocked_skins.has(skin_id):
		unlocked_skins.append(skin_id)
	emit_signal("state_changed")
	return true


# skin_id = "" para volver al aspecto normal.
func set_active_skin(skin_id: String) -> bool:
	if skin_id != "" and not unlocked_skins.has(skin_id):
		return false
	active_skin = skin_id
	emit_signal("state_changed")
	return true


# ---------- Minas ----------

func can_switch_to_mine(index: int) -> bool:
	return index >= 0 and index < MINES.size() and index < mines_unlocked.size() and mines_unlocked[index]


# Cambia la mina activa: guarda el progreso de la mina actual (pisos, roles,
# buffers) y carga el de la nueva (o la inicializa vacía, si es la primera
# vez que se entra a esa mina). Dinero, Cristales e inventario no cambian —
# son compartidos entre las 3 minas.
func switch_mine(new_index: int) -> bool:
	if new_index == current_mine or not can_switch_to_mine(new_index):
		return false
	_save_current_mine_state()
	current_mine = new_index
	_load_mine_state(current_mine)
	emit_signal("state_changed")
	return true


func _save_current_mine_state() -> void:
	while mine_states.size() <= current_mine:
		mine_states.append(null)
	mine_states[current_mine] = {
		"floors": floors.duplicate(true),
		"roles": roles.duplicate(true),
		"buffer_minero": buffer_minero,
		"buffer_ascensorista": buffer_ascensorista,
	}


func _load_mine_state(index: int) -> void:
	var st = mine_states[index] if index < mine_states.size() else null
	if typeof(st) == TYPE_DICTIONARY:
		_apply_mine_state_dict(st)
	else:
		_init_floors()
		roles = {
			"ascensorista": {"tap_level": 0, "level": 1, "automated": false, "potenciador": null},
			"recolector": {"tap_level": 0, "level": 1, "automated": false, "potenciador": null},
		}
		buffer_minero = 0.0
		buffer_ascensorista = 0.0


# Aplica un estado guardado (de una mina, o del formato viejo de una sola
# mina) a las variables "en vivo" floors/roles/buffer_*. Con valores por
# defecto para cualquier campo faltante, igual que hacía load_game() antes.
func _apply_mine_state_dict(state: Dictionary) -> void:
	_init_floors()
	if state.has("floors"):
		var saved_floors: Array = state["floors"]
		for i in range(min(saved_floors.size(), floors.size())):
			var sf: Dictionary = saved_floors[i]
			floors[i]["unlocked"] = sf.get("unlocked", floors[i]["unlocked"])
			floors[i]["tap_level"] = sf.get("tap_level", 0)
			floors[i]["level"] = sf.get("level", 1)
			floors[i]["automated"] = sf.get("automated", false)
			floors[i]["potenciador"] = sf.get("potenciador", null)

	roles = {
		"ascensorista": {"tap_level": 0, "level": 1, "automated": false, "potenciador": null},
		"recolector": {"tap_level": 0, "level": 1, "automated": false, "potenciador": null},
	}
	if state.has("roles"):
		var saved_roles: Dictionary = state["roles"]
		for role_name in roles.keys():
			if saved_roles.has(role_name):
				var sr: Dictionary = saved_roles[role_name]
				roles[role_name]["tap_level"] = sr.get("tap_level", 0)
				roles[role_name]["level"] = sr.get("level", 1)
				roles[role_name]["automated"] = sr.get("automated", false)
				roles[role_name]["potenciador"] = sr.get("potenciador", null)

	buffer_minero = state.get("buffer_minero", 0.0)
	buffer_ascensorista = state.get("buffer_ascensorista", 0.0)


# ---------- Prestigio ----------

# Cuántos Cristales se ganarían prestigiando AHORA MISMO, sin hacerlo todavía
# (para mostrarlo en la interfaz antes de que el jugador confirme).
func prestige_potential_crystals() -> int:
	return int(floor(sqrt(total_money_earned / PRESTIGE_MONEY_PER_CRYSTAL)))


# "Agotada" = 100% automatizada. Recién ahí tiene sentido reiniciarla:
# antes de eso, reiniciar solo haría perder progreso sin ganar nada útil.
func can_prestige() -> bool:
	return is_fully_automatic() and prestige_potential_crystals() >= 1


# Reinicia la mina ACTIVA (pisos, roles, inventario, buffs, dinero de esta
# corrida) y entrega los Cristales ganados, que quedan para siempre como
# bono permanente de producción (ver prestige_multiplier()). Si hay una
# mina siguiente en la lista, prestigiar la desbloquea (GDD: "cada una se
# desbloquea al completar cierto progreso en la anterior").
func do_prestige() -> bool:
	if not can_prestige():
		return false
	crystals += prestige_potential_crystals()
	prestige_count += 1
	_add_account_xp(ACCOUNT_XP_PER_PRESTIGE)

	money = 0.0
	total_money_earned = 0.0
	inventory.clear()
	ad_boost_active = false
	ad_boost_seconds_left = 0.0
	_init_active_buffs()
	_init_floors()
	buffer_minero = 0.0
	buffer_ascensorista = 0.0
	roles = {
		"ascensorista": {"tap_level": 0, "level": 1, "automated": false, "potenciador": null},
		"recolector": {"tap_level": 0, "level": 1, "automated": false, "potenciador": null},
	}

	var next_mine := current_mine + 1
	if next_mine < MINES.size() and next_mine < mines_unlocked.size() and not _is_locked_continent_gate(next_mine):
		mines_unlocked[next_mine] = true

	_check_achievements()
	emit_signal("state_changed")
	return true


# true si "mine_index" es la PRIMERA mina de un continente que todavía no se
# desbloqueó con su minijuego (ver continents_unlocked/
# unlock_next_continent_via_minigame()) — en ese caso, prestigiar la mina
# anterior YA NO la desbloquea sola; el jugador tiene que ir al popup de
# Continentes y ganar el minijuego primero. El Continente 1 nunca cuenta acá
# (continents_unlocked[0] siempre es true).
func _is_locked_continent_gate(mine_index: int) -> bool:
	for c in range(1, CONTINENTS.size()):
		var indices: Array = CONTINENTS[c]["mine_indices"]
		if not indices.is_empty() and indices[0] == mine_index:
			return c >= continents_unlocked.size() or not continents_unlocked[c]
	return false


# Se llama al ganar el minijuego de desbloqueo (ver Main.gd
# _resolve_memory_flip()). Busca el primer continente todavía bloqueado cuyo
# continente anterior ya esté completo (todas sus minas desbloqueadas) y lo
# desbloquea — así el popup del minijuego no necesita saber de antemano
# "cuál" continente es, alcanza con que GameManager lo infiera solo.
func unlock_next_continent_via_minigame() -> bool:
	for c in range(1, CONTINENTS.size()):
		if c < continents_unlocked.size() and continents_unlocked[c]:
			continue
		var prev_indices: Array = CONTINENTS[c - 1]["mine_indices"]
		var prev_completed := true
		for mi in prev_indices:
			if mi >= mines_unlocked.size() or not mines_unlocked[mi]:
				prev_completed = false
				break
		if not prev_completed:
			continue
		while continents_unlocked.size() <= c:
			continents_unlocked.append(false)
		continents_unlocked[c] = true
		var first_mine: int = CONTINENTS[c]["mine_indices"][0]
		if first_mine < mines_unlocked.size():
			mines_unlocked[first_mine] = true
		_check_achievements()
		emit_signal("state_changed")
		return true
	return false


# ---------- Formato de números grandes (90.4as -> aquí 90.4K, etc.) ----------

func format_number(n: float) -> String:
	if n < 1000.0:
		return "%.1f" % n
	var magnitude := 0
	var value := n
	while value >= 1000.0 and magnitude < SUFFIXES.size() - 1:
		value /= 1000.0
		magnitude += 1
	if magnitude >= SUFFIXES.size() - 1 and value >= 1000.0:
		return "%.2e" % n
	return "%.2f%s" % [value, SUFFIXES[magnitude]]


# Cuántos "escalones" de 1000 tiene un número (0 para menos de mil, 1 para
# K, 2 para M, etc.) — mismo cálculo que format_number pero exponiendo solo
# el escalón, no el texto. Lo usa Main.gd para colorear los números "+N"
# flotantes según qué tan grandes son (ver _spawn_floating_text), sin
# duplicar la cuenta de magnitud en los dos lados.
func number_magnitude(n: float) -> int:
	if n < 1000.0:
		return 0
	var magnitude := 0
	var value := n
	while value >= 1000.0 and magnitude < SUFFIXES.size() - 1:
		value /= 1000.0
		magnitude += 1
	return magnitude


func format_seconds(total_seconds: float) -> String:
	var s: int = max(0, int(ceil(total_seconds)))
	var m: int = s / 60
	var rem: int = s % 60
	return "%d:%02d" % [m, rem]


# ---------- Guardado local (para no perder progreso al cerrar la app) ----------

func save_game() -> void:
	_save_current_mine_state()
	var data := {
		"money": money,
		"total_money_earned": total_money_earned,
		"crystals": crystals,
		"current_mine": current_mine,
		"mines_unlocked": mines_unlocked,
		"continents_unlocked": continents_unlocked,
		"mine_states": mine_states,
		"inventory": inventory,
		"active_buffs": active_buffs,
		"ads_removed": ads_removed,
		"tutorial_seen": tutorial_seen,
		"feature_discovered": feature_discovered,
		"skins_owned": skins_owned,
		"skin_expiry": skin_expiry,
		"equipped_skin": equipped_skin,
		"pets_owned": pets_owned,
		"active_pet": active_pet,
		"premium_active": premium_active,
		"sfx_muted": sfx_muted,
		"music_muted": music_muted,
		"language": language,
		"daily_chest_last_claim": daily_chest_last_claim,
		"login_streak_count": login_streak_count,
		"login_streak_last_claim": login_streak_last_claim,
		"research_points": research_points,
		"research_unlocked": research_unlocked,
		"expedition_active": expedition_active,
		"expedition_start_time": expedition_start_time,
		"expedition_duration_seconds": expedition_duration_seconds,
		"expedition_reward": expedition_reward,
		"minerals_collected": minerals_collected,
		"account_xp": account_xp,
		"claimed_event_crystal_ids": claimed_event_crystal_ids,
		"chrono_best_score": chrono_best_score,
		"wheel_last_free_spin": wheel_last_free_spin,
		"wheel_last_ad_spin": wheel_last_ad_spin,
		"unlocked_skins": unlocked_skins,
		"active_skin": active_skin,
		"unlocked_achievements": unlocked_achievements,
		"lifetime_money_earned": lifetime_money_earned,
		"total_floors_unlocked_count": total_floors_unlocked_count,
		"max_floor_level_ever": max_floor_level_ever,
		"prestige_count": prestige_count,
		"total_potenciadores_collected": total_potenciadores_collected,
		"daily_missions_cycle_start": daily_missions_cycle_start,
		"daily_mission_progress": daily_mission_progress,
		"daily_mission_claimed": daily_mission_claimed,
		"pending_mine_offline_earnings": pending_mine_offline_earnings,
		"last_save_time": Time.get_unix_time_from_system(),
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return
	var content := f.get_as_text()
	f.close()
	var parsed = JSON.parse_string(content)
	if typeof(parsed) != TYPE_DICTIONARY:
		return

	money = parsed.get("money", money)
	total_money_earned = parsed.get("total_money_earned", money)
	crystals = parsed.get("crystals", 0.0)
	inventory = parsed.get("inventory", [])
	ads_removed = parsed.get("ads_removed", false)
	# Si el campo no existía todavía en el guardado (partida de antes de que
	# se agregara el tutorial), no hay que mostrárselo a alguien que ya venía
	# jugando — se infiere "ya visto" si hay plata ganada en total.
	tutorial_seen = parsed.get("tutorial_seen", parsed.get("total_money_earned", 0.0) > 0.0)
	# Mismo criterio que tutorial_seen: si la partida ya venía de antes de que
	# existiera este sistema, no tiene sentido mostrarle puntitos de "nunca lo
	# abriste" a alguien que ya lleva rato jugando.
	var saved_discovered = parsed.get("feature_discovered", null)
	if typeof(saved_discovered) == TYPE_DICTIONARY:
		for key in feature_discovered.keys():
			feature_discovered[key] = bool(saved_discovered.get(key, tutorial_seen))
	else:
		for key in feature_discovered.keys():
			feature_discovered[key] = tutorial_seen
	skins_owned = parsed.get("skins_owned", [])
	skin_expiry = parsed.get("skin_expiry", {})
	equipped_skin = parsed.get("equipped_skin", {"minero": "", "ascensorista": "", "recolector": ""})
	pets_owned = parsed.get("pets_owned", [])
	active_pet = parsed.get("active_pet", "")
	premium_active = parsed.get("premium_active", false)
	sfx_muted = parsed.get("sfx_muted", false)
	music_muted = parsed.get("music_muted", false)
	language = parsed.get("language", "es")
	daily_chest_last_claim = parsed.get("daily_chest_last_claim", 0.0)
	login_streak_count = int(parsed.get("login_streak_count", 0))
	login_streak_last_claim = parsed.get("login_streak_last_claim", 0.0)
	research_points = int(parsed.get("research_points", 0))
	var saved_research_unlocked = parsed.get("research_unlocked", [])
	if typeof(saved_research_unlocked) == TYPE_ARRAY:
		research_unlocked = saved_research_unlocked.duplicate()
	expedition_active = bool(parsed.get("expedition_active", false))
	expedition_start_time = parsed.get("expedition_start_time", 0.0)
	expedition_duration_seconds = parsed.get("expedition_duration_seconds", 0.0)
	expedition_reward = parsed.get("expedition_reward", 0.0)
	var saved_minerals_collected = parsed.get("minerals_collected", [])
	if typeof(saved_minerals_collected) == TYPE_ARRAY:
		minerals_collected = saved_minerals_collected.duplicate()
	account_xp = parsed.get("account_xp", 0.0)
	var saved_claimed_event_ids = parsed.get("claimed_event_crystal_ids", [])
	if typeof(saved_claimed_event_ids) == TYPE_ARRAY:
		claimed_event_crystal_ids = saved_claimed_event_ids.duplicate()
	chrono_best_score = parsed.get("chrono_best_score", 0.0)
	wheel_last_free_spin = parsed.get("wheel_last_free_spin", 0.0)
	wheel_last_ad_spin = parsed.get("wheel_last_ad_spin", 0.0)
	unlocked_skins = parsed.get("unlocked_skins", [])
	active_skin = parsed.get("active_skin", "")
	unlocked_achievements = parsed.get("unlocked_achievements", [])
	lifetime_money_earned = parsed.get("lifetime_money_earned", total_money_earned)
	total_floors_unlocked_count = int(parsed.get("total_floors_unlocked_count", 0))
	max_floor_level_ever = int(parsed.get("max_floor_level_ever", 1))
	prestige_count = int(parsed.get("prestige_count", 0))
	total_potenciadores_collected = int(parsed.get("total_potenciadores_collected", 0))
	daily_missions_cycle_start = parsed.get("daily_missions_cycle_start", 0.0)
	var saved_mission_progress = parsed.get("daily_mission_progress", {})
	if typeof(saved_mission_progress) == TYPE_DICTIONARY:
		for key in daily_mission_progress.keys():
			daily_mission_progress[key] = int(saved_mission_progress.get(key, 0))
	var saved_mission_claimed = parsed.get("daily_mission_claimed", {})
	if typeof(saved_mission_claimed) == TYPE_DICTIONARY:
		for key in daily_mission_claimed.keys():
			daily_mission_claimed[key] = bool(saved_mission_claimed.get(key, false))
	var saved_pending_offline = parsed.get("pending_mine_offline_earnings", {})
	if typeof(saved_pending_offline) == TYPE_DICTIONARY:
		pending_mine_offline_earnings = saved_pending_offline.duplicate(true)

	if parsed.has("mine_states"):
		# Guardado nuevo (multi-mina).
		current_mine = clampi(int(parsed.get("current_mine", 0)), 0, MINES.size() - 1)
		var saved_unlocked: Array = parsed.get("mines_unlocked", [true])
		for i in range(MINES.size()):
			mines_unlocked[i] = i == 0 or (i < saved_unlocked.size() and saved_unlocked[i])
		var saved_continents: Array = parsed.get("continents_unlocked", [true])
		for c in range(CONTINENTS.size()):
			continents_unlocked[c] = c == 0 or (c < saved_continents.size() and saved_continents[c])
		var saved_states: Array = parsed["mine_states"]
		mine_states = []
		for i in range(MINES.size()):
			mine_states.append(saved_states[i] if i < saved_states.size() else null)
		_load_mine_state(current_mine)
	else:
		# Guardado viejo (una sola mina, de antes de que existiera este
		# sistema) — se migra como el progreso de la mina 0 (Carbón).
		current_mine = 0
		_apply_mine_state_dict(parsed)

	if parsed.has("active_buffs"):
		var saved_buffs: Dictionary = parsed["active_buffs"]
		for key in active_buffs.keys():
			if saved_buffs.has(key):
				active_buffs[key] = saved_buffs[key]

	_check_skins_expiry()
	_apply_offline_earnings(parsed.get("last_save_time", 0.0))


# ---------- Ganancia offline de las minas NO activas ----------
# Todo lo de abajo es una versión "parametrizada" (recibe mine_index/floors/
# roles en vez de leer las variables en vivo current_mine/floors/roles) de
# _speed_and_effect_multiplier()/floor_installed_multiplier()/
# role_installed_multiplier()/is_fully_automatic()/estimated_rate_per_second()
# de más arriba — se duplica la lógica a propósito en vez de agregarle
# parámetros a esas funciones, para no arriesgar ningún cambio en el cálculo
# ya probado de la mina activa.

func _speed_and_effect_multiplier_for_mine(role_name: String, mine_index: int) -> float:
	var mine_speed: float = 1.0
	if mine_index >= 0 and mine_index < MINES.size():
		mine_speed = MINES[mine_index].get("speed", 1.0)
	return global_speed_multiplier() * role_effect_multiplier(role_name) * prestige_multiplier() * mine_speed * premium_production_multiplier() * skin_permanent_multiplier(role_name) * pet_production_multiplier()


# Mismo cálculo que floor_installed_multiplier()/role_installed_multiplier(),
# pero recibe el Dictionary (piso o rol) directo — sirve para los dos casos.
func _potenciador_installed_mult(d: Dictionary) -> float:
	var pot = d.get("potenciador")
	if pot == null or typeof(pot) != TYPE_DICTIONARY or pot.get("type") != "efecto":
		return 1.0
	var table: Dictionary = POTENCIADOR_LEVELS[int(pot["level"])]
	return 1.0 + table["pct"] / 100.0


# Igual que estimated_rate_per_second(), pero para una mina guardada (no la
# activa): recibe su array de pisos y su Dictionary de roles tal como quedó
# en mine_states[mine_index].
func _offline_rate_per_second_for_mine(floors_arr: Array, roles_dict: Dictionary, mine_index: int) -> float:
	for f in floors_arr:
		if f["unlocked"] and not f.get("automated", false):
			return 0.0
	if not (roles_dict.has("ascensorista") and roles_dict["ascensorista"].get("automated", false)):
		return 0.0
	if not (roles_dict.has("recolector") and roles_dict["recolector"].get("automated", false)):
		return 0.0

	var miner_total := 0.0
	for f in floors_arr:
		if f["unlocked"] and f.get("automated", false):
			miner_total += floor_effective_production(f) * _potenciador_installed_mult(f)
	miner_total *= _speed_and_effect_multiplier_for_mine("minero", mine_index)

	var elevator_level: int = int(roles_dict["ascensorista"].get("level", 1))
	var collector_level: int = int(roles_dict["recolector"].get("level", 1))
	var elevator_rate: float = ELEVATOR_BASE_CAPACITY * pow(ROLE_LEVEL_CAPACITY_GROWTH, elevator_level - 1) * _potenciador_installed_mult(roles_dict["ascensorista"]) * _speed_and_effect_multiplier_for_mine("ascensorista", mine_index)
	var collector_rate: float = COLLECTOR_BASE_CAPACITY * pow(ROLE_LEVEL_CAPACITY_GROWTH, collector_level - 1) * _potenciador_installed_mult(roles_dict["recolector"]) * _speed_and_effect_multiplier_for_mine("recolector", mine_index)

	return min(miner_total, min(elevator_rate, collector_rate)) * current_multiplier()


# Suma, a pending_mine_offline_earnings, lo que cada mina desbloqueada (que
# no sea la activa) produjo durante `elapsed` segundos offline — queda ahí
# hasta que el jugador la reclame a mano (ver claim_mine_offline_earnings()).
func _compute_pending_mine_offline_earnings(elapsed: float) -> void:
	for i in range(MINES.size()):
		if i == current_mine:
			continue
		if i >= mine_states.size() or i >= mines_unlocked.size() or not mines_unlocked[i]:
			continue
		var st = mine_states[i]
		if typeof(st) != TYPE_DICTIONARY:
			continue
		var floors_arr: Array = st.get("floors", [])
		var roles_dict: Dictionary = st.get("roles", {})
		var rate := _offline_rate_per_second_for_mine(floors_arr, roles_dict, i)
		if rate <= 0.0:
			continue
		var key := str(i)
		var prev: float = pending_mine_offline_earnings.get(key, 0.0)
		pending_mine_offline_earnings[key] = prev + rate * elapsed * pet_offline_multiplier()


# Cuánto tiene pendiente de reclamar una mina (0.0 si no hay nada).
func mine_offline_earnings_pending(mine_index: int) -> float:
	return pending_mine_offline_earnings.get(str(mine_index), 0.0)


# Para la insignia del botón de Continentes (ver Main.gd) — avisa que hay
# algo para reclamar sin tener que abrir el mapa a mirar mina por mina.
func has_any_pending_mine_offline_earnings() -> bool:
	for key in pending_mine_offline_earnings.keys():
		if float(pending_mine_offline_earnings[key]) > 0.0:
			return true
	return false


func total_pending_mine_offline_earnings() -> float:
	var total := 0.0
	for key in pending_mine_offline_earnings.keys():
		total += float(pending_mine_offline_earnings[key])
	return total


# El jugador reclama, a mano, la ganancia offline pendiente de una mina
# desbloqueada que no es la activa — usado desde el mapa de Continentes.
# Devuelve cuánto se acreditó (0.0 si no había nada pendiente).
func claim_mine_offline_earnings(mine_index: int) -> float:
	var key := str(mine_index)
	var amount: float = pending_mine_offline_earnings.get(key, 0.0)
	pending_mine_offline_earnings.erase(key)
	if amount > 0.0:
		_add_money(amount)
		emit_signal("state_changed")
	return amount


# Calcula cuánto tiempo pasó desde el último guardado y lo cobra de una sola
# vez, como si el juego hubiera estado corriendo solo (respeta el mismo
# "cuello de botella" que ya limita la producción en vivo). Primero descuenta
# ese tiempo de los potenciadores activos — si ya se habrían vencido estando
# offline, no siguen sumando cuando volvés.
func _apply_offline_earnings(last_save_time: float) -> void:
	last_offline_earnings = 0.0
	last_offline_seconds = 0.0
	if last_save_time <= 0.0:
		return
	var now := Time.get_unix_time_from_system()
	var elapsed: float = now - last_save_time
	if elapsed < OFFLINE_EARNINGS_MIN_SECONDS:
		return
	elapsed = min(elapsed, OFFLINE_EARNINGS_CAP_SECONDS * research_offline_cap_multiplier())

	for key in active_buffs.keys():
		var buff: Dictionary = active_buffs[key]
		if buff["active"]:
			buff["seconds_left"] -= elapsed
			if buff["seconds_left"] <= 0.0:
				buff["active"] = false
				buff["seconds_left"] = 0.0

	# Las DEMÁS minas desbloqueadas (no la activa) no se acreditan solas —
	# quedan pendientes de reclamar a mano (ver claim_mine_offline_earnings(),
	# el mapa de Continentes en Main.gd). Se calcula ANTES del "return"
	# siguiente a propósito: que la mina activa no esté 100% automatizada no
	# tiene nada que ver con el estado de las demás.
	_compute_pending_mine_offline_earnings(elapsed)

	if not is_fully_automatic():
		return
	var earnings: float = estimated_rate_per_second() * elapsed * pet_offline_multiplier()
	if earnings > 0.0:
		_add_money(earnings)
		last_offline_earnings = earnings
		last_offline_seconds = elapsed

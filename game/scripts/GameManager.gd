extends Node

# ============================================================
# Mina Wiki Idle — GameManager (prototipo Fase 1, sin arte final)
# Contiene todo el estado y las reglas del juego.
# Todos los valores marcados como "placeholder" son de prueba,
# se ajustan más adelante jugando (balance real).
# ============================================================

signal state_changed

# ---------- Configuración de los 50 pisos de la mina ----------
const NUM_FLOORS := 50
const FLOOR_PRODUCTION_GROWTH := 4.5      # cada piso produce ~4.5x el anterior
const FLOOR_COST_GROWTH := 1.65           # cada piso cuesta más desbloquear que el anterior
const FLOOR_1_BASE_PRODUCTION := 1.0      # placeholder
const FLOOR_1_UNLOCK_COST := 10.0         # placeholder

# ---------- Potenciadores (5 niveles, uno por rol) ----------
const POTENCIADOR_MAX_LEVEL := 5
const POTENCIADOR_BASE_COST := 50.0       # placeholder
const POTENCIADOR_COST_GROWTH := 3.0      # placeholder
const POTENCIADOR_MULT_PER_LEVEL := 1.5   # placeholder

# ---------- Ascensorista / Recolector (capacidad base) ----------
const ELEVATOR_BASE_CAPACITY := 5.0       # placeholder, unidades/seg
const COLLECTOR_BASE_CAPACITY := 5.0      # placeholder, unidades/seg
const MANUAL_TAP_SECONDS := 1.0           # cada toque manual equivale a "1 seg" de trabajo

# ---------- Anuncio recompensado (simulado en esta fase) ----------
const AD_BOOST_MULTIPLIER := 2.0
const AD_BOOST_DURATION := 30.0 * 60.0    # 30 minutos

const SAVE_PATH := "user://mina_wiki_idle_save.json"
const AUTOSAVE_INTERVAL := 10.0

const SUFFIXES := ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc",
	"UDc", "DDc", "TDc", "QaDc", "QiDc", "SxDc", "SpDc", "OcDc", "NoDc"]

# ---------- Estado ----------
var money: float = 0.0
var floors: Array = []
var roles: Dictionary = {
	"minero": {"level": 1},
	"ascensorista": {"level": 1},
	"recolector": {"level": 1},
}

var buffer_minero: float = 0.0        # material extraído esperando al ascensorista
var buffer_ascensorista: float = 0.0  # material arriba esperando al recolector

var ad_boost_active: bool = false
var ad_boost_seconds_left: float = 0.0

var _autosave_accum: float = 0.0


func _ready() -> void:
	_init_floors()
	load_game()


func _init_floors() -> void:
	floors.clear()
	var prod := FLOOR_1_BASE_PRODUCTION
	var cost := FLOOR_1_UNLOCK_COST
	for i in range(NUM_FLOORS):
		floors.append({
			"unlocked": i == 0,
			"production": prod,
			"unlock_cost": cost,
		})
		prod *= FLOOR_PRODUCTION_GROWTH
		cost *= FLOOR_COST_GROWTH


func _process(delta: float) -> void:
	if ad_boost_active:
		ad_boost_seconds_left -= delta
		if ad_boost_seconds_left <= 0.0:
			ad_boost_active = false
			emit_signal("state_changed")

	var changed := false

	if roles["minero"]["level"] >= POTENCIADOR_MAX_LEVEL:
		buffer_minero += total_miner_production_per_second() * delta
		changed = true

	if roles["ascensorista"]["level"] >= POTENCIADOR_MAX_LEVEL:
		var move: float = min(buffer_minero, elevator_capacity_per_second() * delta)
		if move > 0.0:
			buffer_minero -= move
			buffer_ascensorista += move
			changed = true

	if roles["recolector"]["level"] >= POTENCIADOR_MAX_LEVEL:
		var convert: float = min(buffer_ascensorista, collector_capacity_per_second() * delta)
		if convert > 0.0:
			buffer_ascensorista -= convert
			money += convert * current_multiplier()
			changed = true

	if changed:
		emit_signal("state_changed")

	_autosave_accum += delta
	if _autosave_accum >= AUTOSAVE_INTERVAL:
		_autosave_accum = 0.0
		save_game()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


# ---------- Producción ----------

func total_miner_production_per_second() -> float:
	var total := 0.0
	for f in floors:
		if f["unlocked"]:
			total += f["production"]
	return total * role_multiplier("minero")


func elevator_capacity_per_second() -> float:
	return ELEVATOR_BASE_CAPACITY * role_multiplier("ascensorista")


func collector_capacity_per_second() -> float:
	return COLLECTOR_BASE_CAPACITY * role_multiplier("recolector")


func role_multiplier(role_name: String) -> float:
	var level = roles[role_name]["level"]
	return pow(POTENCIADOR_MULT_PER_LEVEL, level - 1)


func current_multiplier() -> float:
	return AD_BOOST_MULTIPLIER if ad_boost_active else 1.0


func estimated_rate_per_second() -> float:
	if roles["minero"]["level"] < POTENCIADOR_MAX_LEVEL:
		return 0.0
	if roles["ascensorista"]["level"] < POTENCIADOR_MAX_LEVEL:
		return 0.0
	if roles["recolector"]["level"] < POTENCIADOR_MAX_LEVEL:
		return 0.0
	var bottleneck: float = min(total_miner_production_per_second(), min(elevator_capacity_per_second(), collector_capacity_per_second()))
	return bottleneck * current_multiplier()


func is_fully_automatic() -> bool:
	return roles["minero"]["level"] >= POTENCIADOR_MAX_LEVEL \
		and roles["ascensorista"]["level"] >= POTENCIADOR_MAX_LEVEL \
		and roles["recolector"]["level"] >= POTENCIADOR_MAX_LEVEL


# ---------- Acciones del jugador ----------

func tap_role(role_name: String) -> void:
	match role_name:
		"minero":
			if roles["minero"]["level"] < POTENCIADOR_MAX_LEVEL:
				buffer_minero += total_miner_production_per_second() * MANUAL_TAP_SECONDS
				emit_signal("state_changed")
		"ascensorista":
			if roles["ascensorista"]["level"] < POTENCIADOR_MAX_LEVEL:
				var move: float = min(buffer_minero, elevator_capacity_per_second() * MANUAL_TAP_SECONDS)
				buffer_minero -= move
				buffer_ascensorista += move
				emit_signal("state_changed")
		"recolector":
			if roles["recolector"]["level"] < POTENCIADOR_MAX_LEVEL:
				var convert: float = min(buffer_ascensorista, collector_capacity_per_second() * MANUAL_TAP_SECONDS)
				buffer_ascensorista -= convert
				money += convert * current_multiplier()
				emit_signal("state_changed")


func potenciador_upgrade_cost(role_name: String) -> float:
	var level = roles[role_name]["level"]
	return POTENCIADOR_BASE_COST * pow(POTENCIADOR_COST_GROWTH, level - 1)


func upgrade_role(role_name: String) -> bool:
	var role: Dictionary = roles[role_name]
	if role["level"] >= POTENCIADOR_MAX_LEVEL:
		return false
	var cost := potenciador_upgrade_cost(role_name)
	if money < cost:
		return false
	money -= cost
	role["level"] += 1
	emit_signal("state_changed")
	return true


func unlock_floor(index: int) -> bool:
	if index < 0 or index >= floors.size():
		return false
	if floors[index]["unlocked"]:
		return false
	if index > 0 and not floors[index - 1]["unlocked"]:
		return false
	var cost: float = floors[index]["unlock_cost"]
	if money < cost:
		return false
	money -= cost
	floors[index]["unlocked"] = true
	emit_signal("state_changed")
	return true


func activate_ad_boost() -> void:
	ad_boost_active = true
	ad_boost_seconds_left = AD_BOOST_DURATION
	emit_signal("state_changed")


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


# ---------- Guardado local (para no perder progreso al cerrar la app) ----------

func save_game() -> void:
	var data := {
		"money": money,
		"floors": floors,
		"roles": roles,
		"buffer_minero": buffer_minero,
		"buffer_ascensorista": buffer_ascensorista,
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
	buffer_minero = parsed.get("buffer_minero", 0.0)
	buffer_ascensorista = parsed.get("buffer_ascensorista", 0.0)
	if parsed.has("floors"):
		floors = parsed["floors"]
	if parsed.has("roles"):
		roles = parsed["roles"]

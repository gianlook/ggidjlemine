extends Control

# ============================================================
# Mina Wiki Idle — Main (prototipo Fase 1, UI "gray-box")
# Toda la interfaz se arma por código (sin diseño gráfico final)
# para poder validar la mecánica antes de invertir en arte.
# ============================================================

const ROLE_NAMES := {
	"minero": "Minero",
	"ascensorista": "Ascensorista",
	"recolector": "Recolector",
}
const ROLE_ICONS := {
	"minero": "⛏",
	"ascensorista": "🛗",
	"recolector": "📦",
}
const ROLE_ORDER := ["minero", "ascensorista", "recolector"]

var money_label: Label
var rate_label: Label
var ad_boost_button: Button

var role_status_labels: Dictionary = {}
var role_upgrade_buttons: Dictionary = {}
var role_work_buttons: Dictionary = {}

var floors_container: VBoxContainer


func _ready() -> void:
	_build_ui()
	GameManager.state_changed.connect(_refresh_ui)
	_refresh_ui()


func _process(_delta: float) -> void:
	_refresh_ui()


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 48)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	margin.add_child(root)

	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 16)
	money_label = Label.new()
	money_label.text = "Dinero: 0"
	money_label.add_theme_font_size_override("font_size", 22)
	rate_label = Label.new()
	rate_label.text = "modo manual"
	hud.add_child(money_label)
	hud.add_child(rate_label)
	root.add_child(hud)

	ad_boost_button = Button.new()
	ad_boost_button.text = "📺 Ver anuncio (simulado): x2 ganancia 30 min"
	ad_boost_button.pressed.connect(func(): GameManager.activate_ad_boost())
	root.add_child(ad_boost_button)

	for role_name in ROLE_ORDER:
		root.add_child(HSeparator.new())
		root.add_child(_build_role_panel(role_name))
		if role_name == "minero":
			root.add_child(_build_floors_section())


func _build_role_panel(role_name: String) -> VBoxContainer:
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 6)

	var title := Label.new()
	title.text = "%s %s" % [ROLE_ICONS[role_name], ROLE_NAMES[role_name]]
	title.add_theme_font_size_override("font_size", 20)
	panel.add_child(title)

	var status := Label.new()
	role_status_labels[role_name] = status
	panel.add_child(status)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)

	var upgrade_btn := Button.new()
	upgrade_btn.pressed.connect(func(): GameManager.upgrade_role(role_name))
	role_upgrade_buttons[role_name] = upgrade_btn
	buttons.add_child(upgrade_btn)

	var work_btn := Button.new()
	work_btn.text = "%s Trabajar" % ROLE_ICONS[role_name]
	work_btn.pressed.connect(func(): GameManager.tap_role(role_name))
	role_work_buttons[role_name] = work_btn
	buttons.add_child(work_btn)

	panel.add_child(buttons)
	return panel


func _build_floors_section() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 220)
	floors_container = VBoxContainer.new()
	floors_container.add_theme_constant_override("separation", 4)
	floors_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(floors_container)
	return scroll


func _refresh_ui() -> void:
	money_label.text = "Dinero: %s" % GameManager.format_number(GameManager.money)

	if GameManager.is_fully_automatic():
		var rate: float = GameManager.estimated_rate_per_second()
		rate_label.text = "%s/seg (automático)" % GameManager.format_number(rate)
	else:
		rate_label.text = "modo manual — toca 'Trabajar' en cada rol"

	if GameManager.ad_boost_active:
		ad_boost_button.text = "⚡ x2 activo (%ds restantes)" % int(GameManager.ad_boost_seconds_left)
		ad_boost_button.disabled = true
	else:
		ad_boost_button.text = "📺 Ver anuncio (simulado): x2 ganancia 30 min"
		ad_boost_button.disabled = false

	for role_name in ROLE_ORDER:
		var level = GameManager.roles[role_name]["level"]
		var level_i := int(level)
		var status: Label = role_status_labels[role_name]
		var upgrade_btn: Button = role_upgrade_buttons[role_name]
		var work_btn: Button = role_work_buttons[role_name]

		if level_i >= GameManager.POTENCIADOR_MAX_LEVEL:
			status.text = "Nivel %d/%d — ¡Automático!" % [level_i, GameManager.POTENCIADOR_MAX_LEVEL]
			work_btn.visible = false
			upgrade_btn.text = "Nivel máximo"
			upgrade_btn.disabled = true
		else:
			var cost: float = GameManager.potenciador_upgrade_cost(role_name)
			status.text = "Nivel %d/%d — modo manual (toca 'Trabajar')" % [level_i, GameManager.POTENCIADOR_MAX_LEVEL]
			work_btn.visible = true
			upgrade_btn.text = "Mejorar potenciador (costo: %s)" % GameManager.format_number(cost)
			upgrade_btn.disabled = GameManager.money < cost

	_refresh_floors()


func _refresh_floors() -> void:
	for child in floors_container.get_children():
		child.queue_free()

	var floors: Array = GameManager.floors
	var last_unlocked := -1
	for i in range(floors.size()):
		if floors[i]["unlocked"]:
			last_unlocked = i

	# Por rendimiento en celulares, no se listan los 50 pisos a la vez:
	# se muestran los últimos desbloqueados + el próximo a desbloquear.
	var start_i: int = max(0, last_unlocked - 2)
	var end_i: int = min(floors.size() - 1, last_unlocked + 1)

	for i in range(start_i, end_i + 1):
		var f = floors[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		var label := Label.new()
		if f["unlocked"]:
			label.text = "Piso %d — produce %s/seg" % [i + 1, GameManager.format_number(f["production"])]
		else:
			label.text = "Piso %d — bloqueado" % (i + 1)
		row.add_child(label)

		if not f["unlocked"]:
			var unlock_btn := Button.new()
			unlock_btn.text = "Desbloquear (%s)" % GameManager.format_number(f["unlock_cost"])
			unlock_btn.disabled = GameManager.money < f["unlock_cost"]
			var idx := i
			unlock_btn.pressed.connect(func(): GameManager.unlock_floor(idx))
			row.add_child(unlock_btn)

		floors_container.add_child(row)

extends Control

# ============================================================
# Mina Wiki Idle — Main (prototipo Fase 2, UI "gray-box")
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
const SINGLE_ROLE_ORDER := ["ascensorista", "recolector"]

# ---------- Arte (Fase 2) ----------
const TEX_MINERO := preload("res://assets/characters/minero.svg")
const TEX_ASCENSORISTA := preload("res://assets/characters/ascensorista.svg")
const TEX_RECOLECTOR := preload("res://assets/characters/recolector.svg")
const TEX_BANNER := preload("res://assets/mine/entrance_banner.svg")
const TEX_FLOOR_LOCKED := preload("res://assets/mine/floor_locked.svg")
const TEX_FLOOR_MANUAL := preload("res://assets/mine/floor_manual.svg")
const TEX_FLOOR_AUTO := preload("res://assets/mine/floor_auto.svg")
const ROLE_TEXTURES := {
	"minero": TEX_MINERO,
	"ascensorista": TEX_ASCENSORISTA,
	"recolector": TEX_RECOLECTOR,
}

var money_label: Label
var rate_label: Label
var ad_boost_button: Button
var buffs_label: Label

var role_status_labels: Dictionary = {}
var role_action_buttons: Dictionary = {}

var floors_container: VBoxContainer
var inventory_container: VBoxContainer
var buy_potenciador_button: Button
var watch_ad_potenciador_button: Button

# Reconstruir pisos/almacén en cada frame (60/seg) rompe los clics: el botón se
# destruye y se vuelve a crear a mitad del toque. Por eso esa reconstrucción
# "pesada" solo pasa cuando hay una acción real (señal state_changed) o, como
# respaldo, una vez por segundo — nunca en cada frame.
const STRUCTURE_REFRESH_INTERVAL := 1.0
var _structure_refresh_accum: float = 0.0


func _ready() -> void:
	_build_ui()
	GameManager.state_changed.connect(_refresh_ui)
	_refresh_ui()


func _process(delta: float) -> void:
	_refresh_labels()
	_structure_refresh_accum += delta
	if _structure_refresh_accum >= STRUCTURE_REFRESH_INTERVAL:
		_structure_refresh_accum = 0.0
		_refresh_ui()


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_top", 48)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_child(scroll)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(root)

	var hud_wrap := Control.new()
	hud_wrap.custom_minimum_size = Vector2(0, 130)
	root.add_child(hud_wrap)

	var banner := TextureRect.new()
	banner.texture = TEX_BANNER
	banner.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner.stretch_mode = TextureRect.STRETCH_SCALE
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hud_wrap.add_child(banner)

	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 16)
	hud.anchor_left = 0.0
	hud.anchor_right = 1.0
	hud.anchor_top = 0.62
	hud.anchor_bottom = 1.0
	hud.offset_left = 16
	hud.offset_right = -16
	money_label = Label.new()
	money_label.text = "Dinero: 0"
	money_label.add_theme_font_size_override("font_size", 22)
	rate_label = Label.new()
	rate_label.text = "modo manual"
	hud.add_child(money_label)
	hud.add_child(rate_label)
	hud_wrap.add_child(hud)

	buffs_label = Label.new()
	buffs_label.text = ""
	buffs_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	root.add_child(buffs_label)

	ad_boost_button = Button.new()
	ad_boost_button.text = "📺 Ver anuncio (simulado): x2 ganancia 30 min"
	ad_boost_button.pressed.connect(func(): GameManager.activate_ad_boost())
	root.add_child(ad_boost_button)

	root.add_child(HSeparator.new())
	root.add_child(_build_inventory_section())

	root.add_child(HSeparator.new())
	root.add_child(_build_role_panel("minero"))
	root.add_child(_build_floors_section())

	for role_name in SINGLE_ROLE_ORDER:
		root.add_child(HSeparator.new())
		root.add_child(_build_role_panel(role_name))


func _build_inventory_section() -> VBoxContainer:
	var section := VBoxContainer.new()
	section.add_theme_constant_override("separation", 6)

	var title := Label.new()
	title.text = "🎒 Almacén de potenciadores"
	title.add_theme_font_size_override("font_size", 20)
	section.add_child(title)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)

	buy_potenciador_button = Button.new()
	buy_potenciador_button.pressed.connect(func(): GameManager.buy_potenciador())
	buttons.add_child(buy_potenciador_button)

	watch_ad_potenciador_button = Button.new()
	watch_ad_potenciador_button.text = "📺 Ver anuncio → potenciador (próximamente)"
	watch_ad_potenciador_button.disabled = true
	buttons.add_child(watch_ad_potenciador_button)

	section.add_child(buttons)

	inventory_container = VBoxContainer.new()
	inventory_container.add_theme_constant_override("separation", 4)
	section.add_child(inventory_container)

	return section


func _build_role_panel(role_name: String) -> VBoxContainer:
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 6)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)

	var icon := TextureRect.new()
	icon.texture = ROLE_TEXTURES[role_name]
	icon.custom_minimum_size = Vector2(56, 61)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	header.add_child(icon)

	var title := Label.new()
	title.text = "%s %s" % [ROLE_ICONS[role_name], ROLE_NAMES[role_name]]
	title.add_theme_font_size_override("font_size", 20)
	header.add_child(title)

	panel.add_child(header)

	var status := Label.new()
	role_status_labels[role_name] = status
	panel.add_child(status)

	if role_name != "minero":
		var action_btn := Button.new()
		role_action_buttons[role_name] = action_btn
		panel.add_child(action_btn)

	return panel


func _build_floors_section() -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 260)
	floors_container = VBoxContainer.new()
	floors_container.add_theme_constant_override("separation", 4)
	floors_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(floors_container)
	return scroll


# Actualización liviana: solo cambia texto/estado de botones que ya existen
# (nunca crea ni destruye nodos), así que es segura de llamar en cada frame
# sin arriesgar que se pierda un clic en curso.
func _refresh_labels() -> void:
	money_label.text = "Dinero: %s" % GameManager.format_number(GameManager.money)

	if GameManager.is_fully_automatic():
		var rate: float = GameManager.estimated_rate_per_second()
		rate_label.text = "%s/seg (automático)" % GameManager.format_number(rate)
	else:
		rate_label.text = "toca cada trabajador para producir"

	buffs_label.text = _active_buffs_summary()

	if GameManager.ad_boost_active:
		ad_boost_button.text = "⚡ x2 activo (%s restantes)" % GameManager.format_seconds(GameManager.ad_boost_seconds_left)
		ad_boost_button.disabled = true
	else:
		ad_boost_button.text = "📺 Ver anuncio (simulado): x2 ganancia 30 min"
		ad_boost_button.disabled = false

	buy_potenciador_button.text = "🎲 Comprar potenciador al azar (costo: %s)" % GameManager.format_number(GameManager.POTENCIADOR_BUY_COST)
	buy_potenciador_button.disabled = GameManager.money < GameManager.POTENCIADOR_BUY_COST


# Actualización pesada: reconstruye las listas (pisos, almacén). Solo se llama
# ante una acción real del jugador (señal state_changed) o, como respaldo, una
# vez por segundo desde _process() — nunca en cada frame.
func _refresh_ui() -> void:
	_refresh_labels()
	_refresh_inventory()
	_refresh_minero_panel()

	for role_name in SINGLE_ROLE_ORDER:
		_refresh_single_role_panel(role_name)

	_refresh_floors()


func _active_buffs_summary() -> String:
	var parts: Array = []
	var display_names := {
		"descuento": "💸 Descuento",
		"velocidad": "⚡ Velocidad",
		"efecto_minero": "✖️ Efecto Minero",
		"efecto_ascensorista": "✖️ Efecto Ascensorista",
		"efecto_recolector": "✖️ Efecto Recolector",
	}
	for key in ["descuento", "velocidad", "efecto_minero", "efecto_ascensorista", "efecto_recolector"]:
		var buff: Dictionary = GameManager.active_buffs[key]
		if buff["active"]:
			parts.append("%s +%d%% (%s)" % [display_names[key], int(buff["pct"]), GameManager.format_seconds(buff["seconds_left"])])
	if parts.is_empty():
		return ""
	return "Activo: " + " · ".join(parts)


func _refresh_inventory() -> void:
	for child in inventory_container.get_children():
		child.queue_free()

	if GameManager.inventory.is_empty():
		var empty_label := Label.new()
		empty_label.text = "(vacío — conseguí potenciadores trabajando los pisos, o comprando arriba)"
		empty_label.modulate = Color(1, 1, 1, 0.6)
		inventory_container.add_child(empty_label)
		return

	for i in range(GameManager.inventory.size()):
		var pot: Dictionary = GameManager.inventory[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		var label := Label.new()
		label.text = "✨ %s" % GameManager.potenciador_label(pot)
		row.add_child(label)

		var use_btn := Button.new()
		use_btn.text = "Usar"
		var idx := i
		use_btn.pressed.connect(func(): GameManager.use_potenciador(idx))
		row.add_child(use_btn)

		inventory_container.add_child(row)


func _refresh_minero_panel() -> void:
	var status: Label = role_status_labels["minero"]
	var unlocked_count := 0
	var automated_count := 0
	for f in GameManager.floors:
		if f["unlocked"]:
			unlocked_count += 1
			if f.get("automated", false):
				automated_count += 1
	status.text = "%d/%d pisos automatizados — toca un piso para trabajarlo" % [automated_count, unlocked_count]


func _refresh_single_role_panel(role_name: String) -> void:
	var role: Dictionary = GameManager.roles[role_name]
	var status: Label = role_status_labels[role_name]
	var action_btn: Button = role_action_buttons[role_name]

	if role.get("automated", false):
		var pot: Dictionary = role.get("potenciador", {})
		status.text = "✅ Automático — %s" % GameManager.potenciador_label(pot)
		action_btn.visible = false
		return

	action_btn.visible = true
	var tap_level: int = int(role.get("tap_level", 0))
	var threshold: int = GameManager.ROLE_POTENCIADOR_THRESHOLD

	if tap_level >= threshold:
		status.text = "Nivel %d — ¡listo para obtener potenciador!" % tap_level
		action_btn.text = "🎁 Obtener potenciador"
		_reconnect_button(action_btn, func(): GameManager.claim_role_potenciador(role_name))
	else:
		status.text = "Nivel %d/%d — modo manual (toca 'Trabajar')" % [tap_level, threshold]
		action_btn.text = "%s Trabajar" % ROLE_ICONS[role_name]
		_reconnect_button(action_btn, func(): GameManager.tap_role(role_name))


func _reconnect_button(btn: Button, callable: Callable) -> void:
	for c in btn.pressed.get_connections():
		btn.pressed.disconnect(c["callable"])
	btn.pressed.connect(callable)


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
	var start_i: int = max(0, last_unlocked - 4)
	var end_i: int = min(floors.size() - 1, last_unlocked + 1)

	for i in range(start_i, end_i + 1):
		floors_container.add_child(_build_floor_row(i))


func _build_floor_row(i: int) -> Control:
	var f: Dictionary = GameManager.floors[i]

	var row := Control.new()
	row.custom_minimum_size = Vector2(0, 96)

	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	row.add_child(bg)

	# Tarjeta semitransparente para que el texto se lea bien encima del fondo
	# ilustrado, sin importar qué parte de la roca/personaje quede detrás.
	var content := Control.new()
	content.anchor_left = 0.28
	content.anchor_right = 1.0
	content.anchor_top = 0.08
	content.anchor_bottom = 0.92
	content.offset_right = -10
	row.add_child(content)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.078, 0.063, 0.051, 0.55)
	sb.corner_radius_top_left = 10
	sb.corner_radius_top_right = 10
	sb.corner_radius_bottom_left = 10
	sb.corner_radius_bottom_right = 10
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6

	var text_panel := PanelContainer.new()
	text_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	text_panel.add_theme_stylebox_override("panel", sb)
	content.add_child(text_panel)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 4)
	inner.alignment = BoxContainer.ALIGNMENT_CENTER
	text_panel.add_child(inner)

	var label := Label.new()
	# Sin esto, un texto largo (ej. "Piso 10 — produce 756.68K/seg — Velocidad Nv.1")
	# le pide a los contenedores un ancho enorme sin envolver, y termina empujando
	# TODA la pantalla más ancha que los 420px fijos (se ve todo corrido/con scroll).
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.custom_minimum_size = Vector2(200, 0)

	if not f["unlocked"]:
		bg.texture = TEX_FLOOR_LOCKED
		label.text = "Piso %d — bloqueado" % (i + 1)
		inner.add_child(label)
		var unlock_btn := Button.new()
		unlock_btn.text = "Desbloquear (%s)" % GameManager.format_number(f["unlock_cost"] * GameManager.floor_unlock_discount_multiplier())
		unlock_btn.disabled = GameManager.money < f["unlock_cost"] * GameManager.floor_unlock_discount_multiplier()
		var idx := i
		unlock_btn.pressed.connect(func(): GameManager.unlock_floor(idx))
		inner.add_child(unlock_btn)
		return row

	if f.get("automated", false):
		bg.texture = TEX_FLOOR_AUTO
		var pot: Dictionary = f.get("potenciador", {})
		label.text = "Piso %d — produce %s/seg — ✅ %s" % [i + 1, GameManager.format_number(f["production"]), GameManager.potenciador_label(pot)]
		inner.add_child(label)
		return row

	bg.texture = TEX_FLOOR_MANUAL
	var tap_level: int = int(f.get("tap_level", 0))
	var threshold: int = GameManager.FLOOR_POTENCIADOR_THRESHOLD
	label.text = "Piso %d — produce %s/seg — nivel %d" % [i + 1, GameManager.format_number(f["production"]), tap_level]
	inner.add_child(label)

	if tap_level >= threshold:
		var claim_btn := Button.new()
		claim_btn.text = "🎁 Obtener potenciador"
		var idx2 := i
		claim_btn.pressed.connect(func(): GameManager.claim_floor_potenciador(idx2))
		inner.add_child(claim_btn)
	else:
		var work_btn := Button.new()
		work_btn.text = "⛏ Trabajar"
		var idx3 := i
		work_btn.pressed.connect(func(): GameManager.tap_floor(idx3))
		inner.add_child(work_btn)

	return row

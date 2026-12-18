extends Control

# ============================================================
# Mina Wiki Idle — Main (prototipo Fase 2, UI "gray-box")
# Toda la interfaz se arma por código (sin diseño gráfico final)
# para poder validar la mecánica antes de invertir en arte.
# ============================================================

const SINGLE_ROLE_ORDER := ["ascensorista", "recolector"]

# ---------- Arte (Fase 2) ----------
const TEX_MINERO := preload("res://assets/characters/minero.svg")
const TEX_ASCENSORISTA := preload("res://assets/characters/ascensorista.svg")
const TEX_RECOLECTOR := preload("res://assets/characters/recolector.svg")
const TEX_SPLASH := preload("res://assets/mine/splash_art.svg")
# Grietas/vetas de roca compartidas entre los 26 temas de mina — plan de
# 100+ mejoras, categoría C (con arte nuevo). Un solo overlay en vez de
# editar cada floor_empty.svg por separado, ver _build_floor_row.
const TEX_FLOOR_CRACKS := preload("res://assets/mine/floor_cracks_overlay.svg")
# Vagoneta decorativa para pisos de Nivel alto — plan de 100+ mejoras,
# categoría C (con arte nuevo), ver _build_floor_row.
const TEX_ORE_CART := preload("res://assets/mine/ore_cart.svg")
# Valla de superficie junto al camino del Recolector — plan de 100+ mejoras,
# categoría C (con arte nuevo), ver _build_floors_section/piso0_layer.
const TEX_SURFACE_FENCE := preload("res://assets/panels/surface_fence.svg")
# Variantes por bioma — plan de 100+ mejoras, categoría F. Los 25
# floor_empty.svg de MINE_PALETTES comparten la misma geometría y solo
# cambian de paleta de color; para que se note una diferencia real entre
# "familias" de mina (sin tener que rehacer cada uno de los 25 fondos a
# mano) se agrega UN overlay compartido por familia, elegido según el tema
# activo (ver BIOME_FAMILY_BY_MINE_ID/BIOME_OVERLAY_BY_FAMILY, _build_floor_row).
const TEX_BIOME_METAL := preload("res://assets/mine/biome_metal_overlay.svg")
const TEX_BIOME_GEM := preload("res://assets/mine/biome_gem_overlay.svg")
const TEX_BIOME_RARE := preload("res://assets/mine/biome_rare_overlay.svg")
const TEX_BIOME_COSMIC := preload("res://assets/mine/biome_cosmic_overlay.svg")
const BIOME_OVERLAY_BY_FAMILY := {
	"metal": TEX_BIOME_METAL,
	"gema": TEX_BIOME_GEM,
	"rara": TEX_BIOME_RARE,
	"cosmico": TEX_BIOME_COSMIC,
}
const BIOME_FAMILY_BY_MINE_ID := {
	"cobre": "metal", "plata": "metal", "oro": "metal", "platino": "metal",
	"titanio": "metal", "paladio": "metal", "mercurio": "metal",
	"esmeralda": "gema", "rubi": "gema", "zafiro": "gema", "amatista": "gema",
	"topacio": "gema", "cuarzo": "gema", "opalo": "gema", "jade": "gema",
	"turquesa": "gema",
	"diamante": "rara", "obsidiana": "rara", "uranio": "rara",
	"meteorito": "cosmico", "estrella": "cosmico", "nebulosa": "cosmico",
	"cometa": "cosmico", "supernova": "cosmico",
}
# Fase 16 (parte 124) — plan de inmersión, "más variación visual por
# bioma": además del overlay de arriba, el color de las motitas de polvo y
# los destellos de mineral (ver _add_floor_dust_motes/_add_floor_ore_glints)
# ahora cambia por familia — para que cada bioma se sienta distinto no solo
# en el fondo, también en el ambiente que flota encima.
const BIOME_ACCENT_COLOR_BY_FAMILY := {
	"": Color(0.95, 0.9, 0.75),
	"metal": Color(0.95, 0.75, 0.50),
	"gema": Color(0.88, 0.55, 0.95),
	"rara": Color(0.65, 0.95, 0.88),
	"cosmico": Color(0.62, 0.65, 1.0),
}

func _current_biome_accent_color() -> Color:
	var family: String = BIOME_FAMILY_BY_MINE_ID.get(_current_mine_id(), "")
	return BIOME_ACCENT_COLOR_BY_FAMILY.get(family, BIOME_ACCENT_COLOR_BY_FAMILY[""])
# Sombra ovalada a los pies de Minero/Ascensorista/Recolector — a pedido del
# usuario de que la mina se vea "más realista": sin esto los personajes
# flotaban sobre el piso sin apoyo visual. Se agrega como hijo del propio
# sprite (no un nodo hermano aparte) para que siga el Tween de posición de su
# padre automáticamente, sin tener que animarla por separado.
const TEX_GROUND_SHADOW := preload("res://assets/characters/ground_shadow.svg")
const TEX_LAMP_GLOW := preload("res://assets/characters/lamp_glow.svg")
# Saco de mineral al hombro del Minero — a pedido del usuario, para que se
# note cuándo ya recolectó material y lo está llevando de vuelta (no solo
# picando). Se agrega como hijo del propio sprite del Minero (ver
# _build_floor_row) y su visibilidad se alterna en _update_miner_bob, igual
# que el resto de ese ciclo de animación.
const TEX_ORE_SACK := preload("res://assets/characters/ore_sack.svg")
# Jaula del Ascensorista — propuesta de realismo que eligió el usuario ("pozo
# con vigas + jaula completa"). Hija del propio elevator_sprite (igual que la
# sombra/el saco) para seguir su Tween de posición sin animación propia.
const TEX_ELEVATOR_CAGE := preload("res://assets/characters/elevator_cage.svg")
const TEX_CAGE_LANTERN := preload("res://assets/characters/cage_lantern.svg")

# Paleta de fondo/ambiente por mina (Fase 4 — sistema de minas múltiples).
# El arte de los personajes (Minero/Ascensorista/Recolector) es el mismo en
# las 3, solo cambia el entorno — así se mantiene "la misma línea de estilo"
# que pide el GDD, con mucho menos arte nuevo por mina.
const MINE_PALETTES := {
	"carbon": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/floor_auto_fx.svg"),
	},
	"cobre": {
		"banner": preload("res://assets/mine/copper/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/copper/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/copper/floor_auto_fx.svg"),
	},
	"plata": {
		"banner": preload("res://assets/mine/silver/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/silver/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/silver/floor_auto_fx.svg"),
	},
	"oro": {
		"banner": preload("res://assets/mine/gold/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/gold/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/gold/floor_auto_fx.svg"),
	},
	"diamante": {
		"banner": preload("res://assets/mine/diamond/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/diamond/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/diamond/floor_auto_fx.svg"),
	},
	# El "banner" no se usa en ningún lado (ver _mine_tex() más abajo, solo
	# lee floor_empty/floor_auto_fx) — queda desde antes de que se sacara el
	# cartel de entrada (Fase 6 parte 30). Reutiliza el de carbón en vez de
	# sumar un archivo nuevo que ninguna pantalla llega a mostrar.
	"esmeralda": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/esmeralda/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/esmeralda/floor_auto_fx.svg"),
	},
	"rubi": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/rubi/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/rubi/floor_auto_fx.svg"),
	},
	"zafiro": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/zafiro/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/zafiro/floor_auto_fx.svg"),
	},
	"amatista": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/amatista/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/amatista/floor_auto_fx.svg"),
	},
	"topacio": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/topacio/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/topacio/floor_auto_fx.svg"),
	},
	"platino": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/platino/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/platino/floor_auto_fx.svg"),
	},
	"titanio": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/titanio/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/titanio/floor_auto_fx.svg"),
	},
	"mercurio": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/mercurio/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/mercurio/floor_auto_fx.svg"),
	},
	"uranio": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/uranio/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/uranio/floor_auto_fx.svg"),
	},
	"paladio": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/paladio/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/paladio/floor_auto_fx.svg"),
	},
	"cuarzo": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/cuarzo/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/cuarzo/floor_auto_fx.svg"),
	},
	"opalo": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/opalo/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/opalo/floor_auto_fx.svg"),
	},
	"jade": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/jade/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/jade/floor_auto_fx.svg"),
	},
	"turquesa": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/turquesa/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/turquesa/floor_auto_fx.svg"),
	},
	"obsidiana": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/obsidiana/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/obsidiana/floor_auto_fx.svg"),
	},
	"meteorito": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/meteorito/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/meteorito/floor_auto_fx.svg"),
	},
	"estrella": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/estrella/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/estrella/floor_auto_fx.svg"),
	},
	"nebulosa": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/nebulosa/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/nebulosa/floor_auto_fx.svg"),
	},
	"cometa": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/cometa/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/cometa/floor_auto_fx.svg"),
	},
	"supernova": {
		"banner": preload("res://assets/mine/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/supernova/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/supernova/floor_auto_fx.svg"),
	},
}
const ROLE_TEXTURES := {
	"minero": TEX_MINERO,
	"ascensorista": TEX_ASCENSORISTA,
	"recolector": TEX_RECOLECTOR,
}

# Texturas de las skins de personaje (ver GameManager.SKINS/equipped_skin) —
# "CHARACTER_" en el nombre a propósito, para no confundirse con
# SKIN_PALETTES de más abajo (que es la skin de TEMPORADA de la mina entera,
# un concepto totalmente distinto que ya existía con ese nombre).
const CHARACTER_SKIN_TEXTURES := {
	"minero_plata": preload("res://assets/characters/skins/minero_plata.svg"),
	"minero_esmeralda": preload("res://assets/characters/skins/minero_esmeralda.svg"),
	"minero_diamante": preload("res://assets/characters/skins/minero_diamante.svg"),
	"ascensorista_plata": preload("res://assets/characters/skins/ascensorista_plata.svg"),
	"ascensorista_esmeralda": preload("res://assets/characters/skins/ascensorista_esmeralda.svg"),
	"ascensorista_diamante": preload("res://assets/characters/skins/ascensorista_diamante.svg"),
	"recolector_plata": preload("res://assets/characters/skins/recolector_plata.svg"),
	"recolector_esmeralda": preload("res://assets/characters/skins/recolector_esmeralda.svg"),
	"recolector_diamante": preload("res://assets/characters/skins/recolector_diamante.svg"),
}

# Variantes de "cuadrilla" del Minero (mismo diseño que minero.svg, solo con
# el color del mameluco distinto) — a pedido del usuario, comparando con un
# juego de referencia: un piso con varios Mineros a la vez (Nivel 10+, ver
# GameManager.floor_miner_count) se veía como el mismo clon repetido (antes
# solo había un tinte sutil de por medio, casi imperceptible). Se usan para
# los puestos 2do en adelante de un piso — el PRIMER puesto sigue mostrando
# siempre la skin puesta de verdad (o el look de siempre), así una skin
# comprada no "desaparece" entre cuadrilleros genéricos.
const MINER_CREW_TEXTURES := [
	preload("res://assets/characters/crew/minero_crew_b.svg"),
	preload("res://assets/characters/crew/minero_crew_c.svg"),
	preload("res://assets/characters/crew/minero_crew_d.svg"),
]

# Retratos de mascota (ver GameManager.PETS) — se usan tanto en el popup de
# Mascota como en pet_badge (el ícono flotante que la muestra "colocada en la
# mina", ver _refresh_pet_badge()).
const PET_TEXTURES := {
	"topo": preload("res://assets/pets/topo.svg"),
	"buho": preload("res://assets/pets/buho.svg"),
	"zorro": preload("res://assets/pets/zorro.svg"),
	"canario": preload("res://assets/pets/canario.svg"),
}

# Skins de temporada (Fase 6) — mismo formato que MINE_PALETTES, pero se
# desbloquean en un evento en vez de venir con cada mina. Mientras haya una
# puesta, reemplaza a la paleta normal de la mina activa (ver _mine_tex()).
const SKIN_PALETTES := {
	"halloween": {
		"banner": preload("res://assets/mine/halloween/entrance_banner.svg"),
		"floor_empty": preload("res://assets/mine/halloween/floor_empty.svg"),
		"floor_auto_fx": preload("res://assets/mine/halloween/floor_auto_fx.svg"),
	},
}

# ---------- Íconos (reemplazan emoji, que no se ven igual en todos los celulares) ----------
const ICON_PICKAXE := preload("res://assets/icons/pickaxe.svg")
const ICON_GIFT := preload("res://assets/icons/gift.svg")
const ICON_EMPTY_SLOT := preload("res://assets/icons/empty_slot.svg")
const ICON_SWAP := preload("res://assets/icons/swap.svg")
const ICON_BACKPACK := preload("res://assets/icons/backpack.svg")
const ICON_TV := preload("res://assets/icons/tv.svg")
const ICON_LOCK := preload("res://assets/icons/lock.svg")
const ICON_DICE := preload("res://assets/icons/dice.svg")
const ICON_CLOSE_X := preload("res://assets/icons/close_x.svg")
const ICON_SPARKLE := preload("res://assets/icons/sparkle.svg")
const ICON_POT_DESCUENTO := preload("res://assets/icons/pot_descuento.svg")
const ICON_POT_VELOCIDAD := preload("res://assets/icons/pot_velocidad.svg")
const ICON_POT_EFECTO := preload("res://assets/icons/pot_efecto.svg")
const ICON_CRYSTAL := preload("res://assets/icons/crystal.svg")
const ICON_CRATE := preload("res://assets/icons/crate.svg")
const ICON_NO_ADS := preload("res://assets/icons/no_ads.svg")
const ICON_MONEY := preload("res://assets/icons/money.svg")
const ICON_GLOBE := preload("res://assets/icons/globe.svg")
const ICON_PLAY := preload("res://assets/icons/play.svg")
const ICON_GEAR := preload("res://assets/icons/gear.svg")
const ICON_TROPHY := preload("res://assets/icons/trophy.svg")
const ICON_CHECKLIST := preload("res://assets/icons/checklist.svg")
const ICON_SHIP := preload("res://assets/icons/ship.svg")
const ICON_FIRE := preload("res://assets/icons/fire.svg")
const TEX_CONTINENT_SHAPE_A := preload("res://assets/map/continent_shape_a.svg")
const TEX_CONTINENT_SHAPE_B := preload("res://assets/map/continent_shape_b.svg")
const ICON_CROWN := preload("res://assets/icons/crown.svg")
const ICON_CHEST := preload("res://assets/icons/chest.svg")
const ICON_SHIRT := preload("res://assets/icons/shirt.svg")
const ICON_PAW := preload("res://assets/icons/paw.svg")
const ICON_ARROW_UP := preload("res://assets/icons/arrow_up.svg")
const ICON_ARROW_DOWN := preload("res://assets/icons/arrow_down.svg")
const ICON_WHEEL := preload("res://assets/icons/wheel.svg")
const ICON_SHOP_BAG := preload("res://assets/icons/shop_bag.svg")
const TEX_WHEEL_DIAL := preload("res://assets/mine/wheel_dial.svg")

# Barra fija de íconos (Ver anuncio/Prestigio/Mina/Continentes), pegada abajo
# de la pantalla en vez de arriba de todo — el pulgar la alcanza sin estirarse,
# y no se pierde de vista al hacer scroll. Alto total del panel (usado tanto
# para dibujarlo como para reservarle el mismo espacio abajo del contenido
# scrolleable, así el último piso no queda tapado detrás).
# Fase 10 (parte 107): ahora son 2 filas (íconos chicos + fila de "Potenciar"
# sola abajo, ver _build_floors_section), así que el alto total subió de 74
# (1 fila) a 118 (36 fila de íconos + 8 separación + 54 fila de héroe + 20 de
# margen interno del panel).
const BOTTOM_BAR_HEIGHT := 118.0

# ---------- Fondos temáticos de cada panel de rol (Fase 6) ----------
# Antes cada panel (Minero/Ascensorista/Recolector) era un rectángulo vacío,
# sin nada de fondo — a pedido del usuario, cada uno tiene ahora su propia
# escena de fondo. Ya solo se usa la del Recolector (fondo del Piso 0, ver
# _build_floors_section) — las de Minero/Ascensorista quedaron sin uso
# cuando se sacó el panel de rol apilado de la pantalla principal.
const ROLE_PANEL_BG := {
	"recolector": preload("res://assets/panels/exterior_panel_bg.svg"),
}

# ---------- Minijuego "Memoria de minerales" (Fase 6) ----------
# Prueba de concepto del "portón" para desbloquear un continente — reutiliza
# íconos que ya existen, sin arte nuevo.
const MEMORY_GAME_SYMBOLS := [ICON_POT_DESCUENTO, ICON_POT_VELOCIDAD, ICON_POT_EFECTO, ICON_CRYSTAL, ICON_CRATE, ICON_PICKAXE]
const MEMORY_GAME_MAX_MISTAKES := 8
const MEMORY_GAME_REWARD_CRYSTALS := 5.0

# Fase 15 (parte 112) — "Carrera de Pico": picar lo que cae antes de que
# llegue al piso, 12 segundos, Cristales según cuántos se agarran (los
# raros, de Cristal, valen el triple). Sin enfriamiento — a diferencia del
# cofre diario/la Rueda, esto es puro reflejo del jugador, jugable las veces
# que quiera (mismo criterio que ya se usa con el minijuego de memoria, que
# tampoco tiene límite de intentos).
const TAP_RUSH_ROUND_SECONDS := 12.0
const TAP_RUSH_CHUNK_FALL_SECONDS := 1.6
const TAP_RUSH_SPAWN_MIN := 0.5
const TAP_RUSH_SPAWN_MAX := 0.9
const TAP_RUSH_REWARD_PER_HIT := 0.5
const TAP_RUSH_RARE_CHANCE := 0.15
const TAP_RUSH_RARE_POINTS := 3
const TAP_RUSH_PLAY_AREA_SIZE := Vector2(280.0, 260.0)

# ---------- Animación (Fase 2.5) ----------
# Esto se achicó una vez (de un valor más grande a 160) para que entraran
# Esto subió de 160 a 230 (parte 63, "un piso grande") y ahora el usuario
# pidió lo contrario de nuevo: pisos MENOS altos, para que la mina se vea
# más jugable/práctica al subir y bajar (comparando con capturas donde se
# ven 2-3 pisos de un vistazo, no uno grande). Baja a 150 — más parecido al
# valor original, antes de la parte 63 — con el Minero/envase ya
# dimensionados para esa escala desde siempre (MINER_SPRITE_SIZE nunca se
# agrandó cuando ROW_HEIGHT subió a 230, así que no hace falta volver a
# tocarlo acá).
const ROW_HEIGHT := 150.0
# Pisos todavía bloqueados: fila compacta, sin el arte grande (no hay nada
# animado ahí todavía) — es lo que más recorta el scroll cuando faltan
# muchos pisos por desbloquear, sin tocar el alto de los pisos activos
# (ROW_HEIGHT de arriba, ya ajustado antes para que entre todo el contenido).
const ROW_HEIGHT_LOCKED := 46.0
# Piso 0: el Recolector y el almacén, arriba de todo, DENTRO del mismo
# carril scrolleable que los pisos 1-30 (antes vivían en una franja fija
# aparte, arriba de la pantalla — el usuario lo marcó como "duplicado": se
# veía una escena con Ascensorista+Recolector arriba, y otra vez
# Ascensorista+Mineros más abajo, como si fueran dos juegos superpuestos en
# vez de uno solo). Ahora es un piso más de la misma lista — el Ascensorista
# real arranca y vuelve siempre acá (ver _elevator_pass), igual que describió
# el usuario: "el punto de inicio del ascensorista es donde se encuentra el
# almacenero".
# Se achica un poco (230 → 200) en línea con ROW_HEIGHT de arriba — no tan
# drástico como los pisos normales porque acá adentro hay más cosas
# apiladas (insignia+ícono del Ascensorista arriba, envase+Recolector+
# cartel de piso abajo), pero igual aporta a la mina más compacta que pidió
# el usuario.
const PISO_0_HEIGHT := 200.0

const ELEVATOR_SPRITE_SIZE := Vector2(58, 63)
# Posición de reposo del Ascensorista real: en el Piso 0, junto al
# Recolector — "home" antes/después de cada bajada (ver _elevator_pass).
const ELEVATOR_HOME_POSITION := Vector2(4, PISO_0_HEIGHT / 2.0 - ELEVATOR_SPRITE_SIZE.y / 2.0)
# Ancho de la franja del riel/pozo (coincide con ascensorista_tap, ver
# _build_floors_section) — a pedido del usuario ("propuesta para que el
# ascensor se vea más realista"), ahí va el pozo con vigas + la jaula del
# Ascensorista con su cable (ver _rebuild_elevator_shaft_bg/
# _update_elevator_cable).
const ELEVATOR_SHAFT_WIDTH := 70.0
const ELEVATOR_BASE_PASS_SECONDS := 6.0    # duración de un tramo (ida) a capacidad base
const ELEVATOR_MIN_PASS_SECONDS := 1.5
const ELEVATOR_MAX_PASS_SECONDS := 10.0
const ELEVATOR_STOP_SECONDS := 0.25        # pausa al "recoger" en un piso automático

const COLLECTOR_SPRITE_SIZE := Vector2(58, 63)
# El Recolector arranca después de la columna del Ascensorista (ver
# PISO_0_HEIGHT/_build_floors_section) y cruza todo el Piso 0 hasta el
# almacén dibujado bien a la derecha del fondo (ver exterior_panel_bg.svg)
# — antes el recorrido terminaba a la mitad de la franja, lejos de
# cualquier almacén dibujado, y
# el usuario no podía "leer" adónde iba el material.
const COLLECTOR_START_X := 76.0
const COLLECTOR_TRACK_WIDTH := 290.0
const COLLECTOR_BASE_PASS_SECONDS := 1.6
const COLLECTOR_MIN_PASS_SECONDS := 0.5
const COLLECTOR_MAX_PASS_SECONDS := 3.0
const COLLECTOR_BOB_AMPLITUDE := 4.0        # rebote de "pisada" mientras camina al almacén
# Pisadas por SEGUNDO (no por tramo) — mismo ritmo que el Minero
# (MINER_BOB_STEPS / MINER_WALK_SECONDS = 2.0 / 0.5 = 4.0), para que la
# caminata se vea igual de natural sin importar cuánto dure el tramo
# completo (ver _collector_pass).
const COLLECTOR_STEP_RATE := 4.0

# Barra fija de arriba (ver _build_top_bar): solo el HUD de Dinero — antes
# esta franja incluía además una "escena de superficie" aparte
# (Ascensorista+Recolector cruzando a un almacén, partes 61-68), separada de
# la mina real; el usuario la marcó como un duplicado de lo que ya se ve
# abajo, en el Piso 0 (ver PISO_0_HEIGHT), así que se saca de acá — esta
# franja vuelve a ser solo el HUD, fija, sin escena.
const TOP_BAR_HUD_HEIGHT := 76.0
const TOP_BAR_HEIGHT := TOP_BAR_HUD_HEIGHT

# Pedacitos de carbón/roca que saltan cuando el Minero pica (ver
# _spawn_coal_chips(), llamado desde _update_miner_bob()).
const COAL_CHIP_COLORS := [
	Color(0.16, 0.13, 0.10),
	Color(0.22, 0.17, 0.12),
	Color(0.95, 0.65, 0.25),
]

# Monedas que saltan del Recolector al vender — a pedido del usuario (plan de
# 100+ mejoras, categoría I): antes la única confirmación visual era el
# texto flotante "vendido", sin ninguna partícula (el Dinero del HUD ya
# sube solo, de forma continua, así que acá no hace falta mostrar NINGÚN
# monto — solo el festejo).
const COIN_PARTICLE_COLORS := [
	Color(1.0, 0.84, 0.2),
	Color(0.85, 0.65, 0.1),
	Color(1.0, 0.95, 0.6),
]

# Polvo al desbloquear un piso — a pedido del usuario (plan de 100+ mejoras,
# categoría I): junto con el confetti (_spawn_confetti), un puñado de
# círculos grises expandiéndose y desvaneciéndose, como si se derrumbara la
# pared que tapaba el piso nuevo.
const DUST_PUFF_COLOR := Color(0.55, 0.52, 0.48)

# Confetti al llegar a un hito de Nivel de piso (ver FLOOR_LEVEL_MILESTONES/
# _spawn_confetti(), llamado desde el botón "Subir nivel" del popup de Nivel).
const CONFETTI_COLORS := [
	Color(1.0, 0.84, 0.2),
	Color(0.3, 0.76, 1.0),
	Color(1.0, 0.42, 0.42),
	Color(0.56, 0.93, 0.56),
	Color(0.78, 0.56, 1.0),
]
# Mismos umbrales que GameManager.floor_miner_count() — ya eran "el momento
# en que se nota que este piso subió de verdad" (aparece un Minero más), así
# que el confetti refuerza esa misma sensación en vez de inventar otra escala.
const FLOOR_LEVEL_MILESTONES := [10, 25, 50, 100, 200]

# Antes 74x81 (fijo) — con ROW_HEIGHT reducido de 210 a 160 (ver más arriba)
# ese tamaño ya no era proporcional a la fila. Achicado a la misma escala
# (160/210 ≈ 0.76). También se usa como tamaño para cada Minero adicional
# cuando un piso automatizado tiene más de uno (ver floor_miner_count en
# GameManager.gd y _build_floor_row más abajo).
const MINER_SPRITE_SIZE := Vector2(56, 62)
# Separación horizontal entre Mineros cuando un piso automatizado tiene más
# de uno trabajando a la vez (nivel 10+, ver GameManager.floor_miner_count).
const MINER_SLOT_SPACING := 54.0
const MINER_WALK_DISTANCE := 40.0          # cuánto camina hacia el fondo del túnel, en píxeles
const MINER_WORK_SECONDS := 2.2            # tiempo picando en el fondo
const MINER_WALK_SECONDS := 0.5            # tiempo caminando (ida o vuelta)
const MINER_DEPOSIT_SECONDS := 0.6         # pausa en la entrada, "depositando" el carbón
const MINER_PICK_AMPLITUDE := 4.0          # temblor del picazo mientras trabaja
const MINER_PICK_SPEED := 9.0              # radianes/seg del temblor
const MINER_CYCLE_SECONDS := MINER_WORK_SECONDS + MINER_WALK_SECONDS + MINER_DEPOSIT_SECONDS + MINER_WALK_SECONDS
# Variación de tinte por Minero — a pedido del usuario, comparando con la
# captura de referencia: un piso con varios Mineros (nivel 10+, ver
# GameManager.floor_miner_count) se veía como el mismo clon repetido. No hay
# arte nuevo por minero, solo un tinte sutil distinto por puesto (el primero
# siempre neutro/sin tinte, el sprite "principal" del piso).
const MINER_SLOT_TINTS := [
	Color(1.0, 1.0, 1.0),
	Color(0.82, 0.92, 1.08),
	Color(1.08, 0.92, 0.82),
	Color(0.9, 1.05, 0.88),
	Color(1.05, 0.88, 1.0),
	Color(1.05, 1.02, 0.78),
]
const MINER_BOB_AMPLITUDE := 5.0           # rebote de "pisada" al caminar, en píxeles hacia arriba
const MINER_BOB_STEPS := 2.0               # cuántas pisadas entran en cada tramo caminado
const MINER_IDLE_BOB_AMPLITUDE := 1.5      # rebote chico mientras pica o deposita (para que no se vea congelado)

var money_label: Label
var money_icon: TextureRect
var rate_label: Label
var rate_icon: TextureRect
var combo_label: Label
var account_level_btn: Button
var prestige_btn: Button
var mine_btn: Button
var ascensorista_btn: Button
var ad_boost_button: Button
var mega_boost_button: Button
var no_ads_badge: Button
var continents_button: Button
var continents_badge_dot: Panel
var settings_btn: Button
var daily_chest_btn: Button
var daily_chest_badge_dot: Panel

# Fase 14 (parte 111) — a pedido del usuario, plan de simplificación de
# botones: Evento + PREMIUM + Skins + Mascota (4 íconos de la barra de abajo)
# pasan a vivir juntos bajo un solo ícono "Tienda" (ver _open_tienda_popup);
# Logros + Misiones diarias + Rueda de bonus (2 íconos de arriba) pasan a
# vivir juntos bajo un solo ícono "Recompensas" (ver _open_recompensas_popup).
# Mismo patrón ya probado en el popup de Logros (varias secciones en 1 solo
# popup scrolleable) — las funciones `_fill_*_popup` de cada uno de los 6
# originales se reusan tal cual, solo cambia desde dónde se abren.
var tienda_btn: Button
var tienda_discovery_dot: Panel
var recompensas_btn: Button
var recompensas_badge_dot: Panel

# Fase 11 (parte 108) — puntito rojo de "todavía no abriste esto" en los
# íconos que un jugador nuevo puede no saber para qué sirven (ver
# GameManager.feature_discovered / _add_discovery_dot).
var prestige_discovery_dot: Panel
var mine_discovery_dot: Panel
# Último premio ganado en la Rueda de bonus, para mostrarlo en el popup justo
# después de girar (ver _fill_wheel_popup) — se limpia cada vez que el popup
# se abre de nuevo "en limpio" (ver _open_wheel_popup), para no mostrar un
# resultado viejo de la vez anterior.
var _wheel_last_result: Dictionary = {}
var ad_bonus_btn: Button
var _ad_bonus_was_visible: bool = false

# Insignia chica de "Nivel X/5" sobre cada personaje en el Piso 0 (ver
# _build_floors_section/_refresh_role_badges) — el estado completo y el
# botón de trabajar/obtener potenciador viven en el popup de "Cambiar
# potenciador" (_fill_install_popup), no acá.
var role_level_badges: Dictionary = {}

# Espacio vacío "de persona" físico del Ascensorista/Recolector en la propia
# escena de superficie (a pedido del usuario: "arriba del ascensor"/"al
# costado de la entradita del almacén") — persistentes (viven en piso0_layer,
# que no se reconstruye en cada _refresh_floors), su ícono/estado se
# actualiza en cada refresh (ver _refresh_role_potenciador_slots()), igual
# que role_level_badges de más arriba.
var ascensorista_slot_btn: Button
var recolector_slot_btn: Button
var role_slot_pulse_tweens: Dictionary = {}

var floors_container: VBoxContainer
var floors_stack: Control
var floors_scroll: ScrollContainer
# Fase 16 (parte 124) — capa de fondo del paralaje (ver _build_floors_section/
# _update_parallax_background): se mueve a una fracción del scroll real, para
# dar sensación de profundidad (como si hubiera roca de verdad más atrás).
var parallax_bg_layer: TextureRect
const PARALLAX_BG_HEIGHT := 3000.0
const PARALLAX_SPEED_FACTOR := 0.25
var elevator_sprite: TextureRect
var collector_sprite: TextureRect
# Fase 13 (parte 111): sombra del Almacenero, ver _process/_build_ground_
# shadow_node — NO es hija de collector_sprite (ver más abajo el porqué).
var collector_shadow: TextureRect
var top_bar_crate_icon: TextureRect
var elevator_status_label: Label
# Pozo + jaula del Ascensorista (propuesta de realismo, ver
# ELEVATOR_SHAFT_WIDTH/_rebuild_elevator_shaft_bg/_update_elevator_cable).
# `shaft_bg_layer` se reconstruye en cada _refresh_floors (sigue las alturas
# reales de los pisos, que cambian según bloqueado/desbloqueado); el cable es
# persistente (vive en rail_layer, igual que elevator_sprite) y se recalcula
# cuadro a cuadro en _process, ya que uno de sus 2 puntos sigue al Ascensorista.
var shaft_bg_layer: Control
var elevator_cable: Line2D
# Fase 16 (parte 123) — plan de inmersión, "cable trenzado": un segundo
# Line2D más fino, en zigzag sobre el mismo recorrido del cable principal,
# sugiriendo las hebras trenzadas sin necesitar una textura nueva.
var elevator_cable_braid: Line2D
# Viga (Panel) de cada piso, por índice — a pedido del usuario (plan de 100+
# mejoras, "plataforma de aterrizaje marcada"): se resalta la viga del piso
# donde el Ascensorista se detiene a recoger (ver _elevator_pass), reusando
# estas mismas vigas en vez de agregar un marcador aparte. Se repuebla en
# cada _rebuild_elevator_shaft_bg, igual que el resto del pozo.
var _shaft_beam_by_floor: Dictionary = {}

# Posición Y (arriba de la fila) de cada piso dentro de floors_stack — hace
# falta calcularlo a mano porque las filas ya no miden todas lo mismo (los
# pisos bloqueados son compactos). Se recalcula cada vez que se reconstruyen
# los pisos, en _refresh_floors().
var _floor_y_offsets: Array = []

# El carril real del Ascensorista mide 30 pisos de alto (bastante más que lo
# que entra en pantalla sin hacer scroll), así que casi nunca se lo ve
# moverse en la práctica. Estas dos variables alimentan un indicador SIEMPRE
# visible (franja fija, junto al Recolector) para que igual se note que
# sigue trabajando aunque el sprite del carril esté fuera de vista.
var _elevator_display_floor: int = 1
var _elevator_going_down: bool = true

# Mineros con animación de "trabajando" activa en este momento (se reconstruye
# cada vez que se reconstruyen los pisos). Cada ítem: {"sprite": ..., "base_x": ...,
# "base_y": ..., "sack": ..., "phase": ..., "last_pick_hit_index": ...} — "phase"
# y "last_pick_hit_index" son de _update_miner_bob, ver ahí (cada Minero anima
# con su propio reloj, no uno compartido entre todos).
var _active_miner_sprites: Array = []

# Enfriamiento del sonido de picar (ver _update_miner_bob) — a pedido del
# usuario ("que cada minero que cave tenga un sonidito"). Con hasta 6
# Mineros por piso y hasta 30 pisos, dejar que CADA picazo de CADA Minero
# sonara por separado sería un ruido constante e imposible de distinguir
# (y robaría todas las voces del pool de SoundManager, cortando sonidos más
# importantes como monedas/subir de nivel). Este enfriamiento global cap
# la frecuencia real de reproducción a un ritmo parecido al de UN solo
# Minero picando, sin importar cuántos haya activos a la vez.
var _pickaxe_sfx_cooldown: float = 0.0

# Popup modal (almacén / cambiar potenciador). Se abre encima de todo lo demás
# cuando el jugador toca un potenciador instalado, o el ícono del almacén.
var popup_layer: Control
var popup_panel: PanelContainer
# StyleBox base del panel de popups, sin tiñe — _render_popup() parte de una
# copia de este cada vez (ver tint en _open_popup) en vez de mutarlo directo,
# para no ir acumulando tiñes de un popup al siguiente.
var popup_base_panel_sb: StyleBoxFlat
var popup_content: VBoxContainer
var _current_popup_open: Callable = Callable()
# Selector de cantidad (x1/x10/x50/Max) del popup de Nivel de piso — a pedido
# del usuario, comparando con una captura de referencia de otro juego idle
# (Elevator Level, con ese mismo selector). -1 significa "Max". Es un solo
# valor compartido entre pisos (no por piso) porque el popup se cierra al
# cambiar de piso, así que no hace falta más que esto.
var _floor_level_buy_qty: int = 1

# Mismo selector x1/x10/x50/Max, pero para el popup de Nivel de Ascensorista/
# Recolector (ver _open_role_level_popup/_fill_role_level_popup más abajo) —
# var aparte de _floor_level_buy_qty de arriba por claridad, aunque nunca
# estén los dos popups abiertos a la vez.
var _role_level_buy_qty: int = 1

# Capa para los números "+N" flotantes al tocar (ver _build_fx_layer()).
var fx_layer: Control

# Capa para el confetti de hitos de Nivel (ver _build_popup_layer()).
var confetti_layer: Control

# Mapa de Continentes: "mar" con los 5 Continentes como islas, uno solo
# ScrollContainer con scroll libre en los dos ejes para todo el mapa (no hay
# "continente actual" — se ven y se scrollean los 5 juntos) — ver
# _build_continent_map_layer()/_open_continent_map(). Va DESPUÉS de
# popup_layer (se agrega al final en _ready) para quedar por encima de todo,
# igual que confetti_layer queda por encima de los popups.
var continent_map_layer: Control
var continent_map_canvas: Control
var continent_map_zoom_in_btn: Button
var continent_map_zoom_out_btn: Button
var _continent_map_zoom_index: int = 1
# Mapa de Continentes — punto E del plan de 50+ mejoras: a pedido del usuario
# ("quisiera que todos los continentes se puedan ver en una sola pantalla
# como si fuera el mapa de la tierra"), el mapa ahora abre en un resumen
# ("overview") con los 5 Continentes como islas chicas dispersas, todas
# visibles de un vistazo, SIN scroll — tocar una isla entra al modo
# "detalle" (el canvas scrolleable con zoom de siempre, sin tocar nada de
# esa lógica). `continent_map_overview_container` y
# `continent_map_detail_container` son hermanos dentro de `root_vbox`,
# alternando su visibilidad según `_continent_map_overview_mode`.
var _continent_map_overview_mode: bool = true
var continent_map_overview_container: Control
var continent_map_detail_container: Control
var continent_map_back_btn: Button

# Estado del minijuego de memoria (ver MEMORY_GAME_* más arriba). Vive acá,
# no en GameManager — es una partida de una sesión, no progreso del juego.
var _memory_game_active: bool = false
var _memory_game_won: bool = false
var _memory_game_lost: bool = false
var _memory_game_cards: Array = []      # símbolo (int, repetido en pares) por carta
var _memory_game_revealed: Array = []   # bool por carta — ya emparejada, queda visible
var _memory_game_flipped: Array = []    # índices dados vuelta ahora mismo (máx. 2)
var _memory_game_mistakes: int = 0

# Fase 15 (parte 112) — a pedido del usuario: "minijuegos dentro de la misma
# aplicación para que la gente pueda conseguir cosas". A diferencia del
# minijuego de memoria (que es un "portón" para desbloquear el siguiente
# Continente, una sola vez cada vez que corresponde), este es una actividad
# aparte, de reflejos, jugable las veces que quiera — picar Carbón/Cristales
# que caen, para ganar Cristales según el puntaje. Vive acá, no en
# GameManager — es una partida de una sesión, no progreso del juego.
var _tap_rush_active: bool = false
var _tap_rush_score: int = 0
var _tap_rush_last_reward: float = -1.0   # -1 = todavía no hay resultado que mostrar
var _tap_rush_play_area: Control = null
var _tap_rush_timer_lbl: Label = null
var _tap_rush_score_lbl: Label = null
# Token que se incrementa en cada ronda nueva — si el popup se cierra a
# mitad de una ronda, el bucle async de abajo lo nota (el token que tenía
# guardado ya no coincide) y corta solo, sin tocar nodos ya liberados.
var _tap_rush_round_token: int = 0

# Fase 16 (parte 117) — plan de jugabilidad, último ítem: mini-desafío de
# toques rápidos adentro de "¡Veta encontrada!" (ver _fill_ad_bonus_popup) —
# mismo patrón de token que Carrera de Pico, pero sin objetos cayendo: un
# solo botón grande a tocar lo más rápido posible durante unos segundos.
const VEIN_CHALLENGE_SECONDS := 4.0
const VEIN_CHALLENGE_TARGET_TAPS := 12
const VEIN_CHALLENGE_BONUS_MULTIPLIER := 2.0
var _vein_challenge_active: bool = false
var _vein_challenge_taps: int = 0
var _vein_challenge_token: int = 0
var _vein_challenge_timer_lbl: Label = null
var _vein_challenge_taps_lbl: Label = null

# Fase 16 (parte 119) — "Tres cofres": -1 = todavía no se jugó ninguna
# ronda en este popup; una vez elegido un cofre, guarda el resultado para
# poder mostrar los 3 abiertos (cuál tenía el premio grande) hasta que se
# toque "Jugar de nuevo".
var _three_chests_result: Dictionary = {}
var _three_chests_chosen: int = -1

# Fase 16 (parte 122) — "Mina cronometrada", mismo patrón de token que
# Carrera de Pico/el desafío de "¡Veta encontrada!".
var _chrono_mine_active: bool = false
var _chrono_mine_start_earned: float = 0.0
var _chrono_mine_last_result: Dictionary = {}
var _chrono_mine_round_token: int = 0
var _chrono_mine_timer_lbl: Label = null
var _chrono_mine_score_lbl: Label = null

# Reconstruir pisos/almacén en cada frame (60/seg) rompe los clics: el botón se
# destruye y se vuelve a crear a mitad del toque. Por eso esa reconstrucción
# "pesada" solo pasa cuando hay una acción real (señal state_changed) o, como
# respaldo, una vez por segundo — nunca en cada frame.
const STRUCTURE_REFRESH_INTERVAL := 1.0
var _structure_refresh_accum: float = 0.0


func _ready() -> void:
	_build_ui()
	GameManager.state_changed.connect(_refresh_ui)
	GameManager.achievement_unlocked.connect(_on_achievement_unlocked)
	GameManager.floor_potenciador_unlocked.connect(_on_floor_potenciador_unlocked)
	GameManager.role_potenciador_unlocked.connect(_on_role_potenciador_unlocked)
	GameManager.mineral_found.connect(_on_mineral_found)
	GameManager.account_level_up.connect(_on_account_level_up)
	_refresh_ui()
	_run_elevator_loop()
	_run_collector_loop()
	_show_splash_screen()


# Aviso flotante en el momento en que se desbloquea un logro — la lista
# completa (con los todavía bloqueados) vive en el popup de Logros
# (_fill_achievements_popup), este es solo el "¡ahora mismo pasó!".
func _on_achievement_unlocked(achievement_id: String) -> void:
	var ach := GameManager.achievement_by_id(achievement_id)
	if ach.is_empty() or not is_instance_valid(money_label):
		return
	SoundManager.play_sfx("potenciador")
	var spawn_pos: Vector2 = money_label.global_position + Vector2(money_label.size.x * 0.5, 30)
	_spawn_floating_text(spawn_pos, Localization.t("achievement_unlock_notification") % [Localization.t(ach["name"]), GameManager.format_number(float(ach["reward"]))])


# Fase 13 (parte 110) — a pedido del usuario: avisar en el momento justo en
# que un piso/rol llega al Nivel que desbloquea su espacio de potenciador,
# en vez de depender solo del tutorial inicial (que ya quedó atrás para
# cuando esto realmente pasa la primera vez).
func _on_floor_potenciador_unlocked(floor_index: int) -> void:
	if not is_instance_valid(money_label):
		return
	SoundManager.play_sfx("potenciador")
	var spawn_pos: Vector2 = money_label.global_position + Vector2(money_label.size.x * 0.5, 30)
	_spawn_floating_text(spawn_pos, Localization.t("floor_potenciador_unlocked_msg") % [floor_index + 1, GameManager.FLOOR_POTENCIADOR_LEVEL_REQUIRED])


func _on_role_potenciador_unlocked(role_name: String) -> void:
	if not is_instance_valid(money_label):
		return
	SoundManager.play_sfx("potenciador")
	var spawn_pos: Vector2 = money_label.global_position + Vector2(money_label.size.x * 0.5, 30)
	var role_key := "role_ascensorista" if role_name == "ascensorista" else "role_recolector"
	_spawn_floating_text(spawn_pos, Localization.t("role_potenciador_unlocked_msg") % [Localization.t(role_key), GameManager.ROLE_POTENCIADOR_LEVEL_REQUIRED])


# Fase 16 (parte 118) — aviso flotante en el momento en que aparece un
# mineral nuevo al azar (ver GameManager._grant_random_mineral) — la
# colección completa vive en el popup del Álbum (ver _fill_album_popup).
func _on_mineral_found(mineral_id: String, is_new: bool) -> void:
	if not is_instance_valid(money_label):
		return
	var m: Dictionary = GameManager.mineral_by_id(mineral_id)
	if m.is_empty():
		return
	SoundManager.play_sfx("potenciador")
	var spawn_pos: Vector2 = money_label.global_position + Vector2(money_label.size.x * 0.5, 30)
	var key: String = "mineral_found_new_msg" if is_new else "mineral_found_duplicate_msg"
	_spawn_floating_text(spawn_pos, Localization.t(key) % Localization.t(m["name"]))


# Fase 16 (parte 120) — aviso flotante en el momento en que sube el Nivel de
# cuenta (puede saltar más de uno de una sola vez, ver GameManager.
# _add_account_xp) — la vista completa vive en _fill_account_level_popup.
func _on_account_level_up(new_level: int) -> void:
	if not is_instance_valid(money_label):
		return
	SoundManager.play_sfx("potenciador")
	var spawn_pos: Vector2 = money_label.global_position + Vector2(money_label.size.x * 0.5, 30)
	_spawn_floating_text(spawn_pos, Localization.t("account_level_up_msg") % new_level)


# Pantalla de inicio con el nombre del juego, mostrada encima de todo lo
# demás apenas arranca. Un solo botón "Jugar" la saca de encima con un
# fundido corto. Se agrega como el último hijo de la raíz, así queda
# dibujada por encima del resto de la interfaz sin tocar su estructura.
func _show_splash_screen() -> void:
	var splash := Control.new()
	splash.set_anchors_preset(Control.PRESET_FULL_RECT)
	splash.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(splash)

	var bg := TextureRect.new()
	bg.texture = TEX_SPLASH
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	splash.add_child(bg)

	# Si mientras el juego estaba cerrado se acumuló ganancia inactiva
	# (ver GameManager._apply_offline_earnings), se avisa acá — es el
	# primer momento en que el jugador ve la pantalla, antes de tocar "Jugar".
	if GameManager.last_offline_earnings > 0.0:
		var offline_lbl := Label.new()
		offline_lbl.text = "Mientras no estabas (%s) ganaste %s" % [
			_format_offline_duration(GameManager.last_offline_seconds),
			GameManager.format_number(GameManager.last_offline_earnings),
		]
		offline_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		offline_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		offline_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
		offline_lbl.anchor_left = 0.5
		offline_lbl.anchor_right = 0.5
		offline_lbl.anchor_top = 1.0
		offline_lbl.anchor_bottom = 1.0
		offline_lbl.offset_left = -160
		offline_lbl.offset_right = 160
		offline_lbl.offset_top = -170
		offline_lbl.offset_bottom = -120
		splash.add_child(offline_lbl)

	var play_btn := Button.new()
	play_btn.text = Localization.t("splash_play")
	play_btn.icon = ICON_PICKAXE
	play_btn.anchor_left = 0.5
	play_btn.anchor_right = 0.5
	play_btn.anchor_top = 1.0
	play_btn.anchor_bottom = 1.0
	play_btn.offset_left = -80
	play_btn.offset_right = 80
	play_btn.offset_top = -110
	play_btn.offset_bottom = -60
	play_btn.add_theme_font_size_override("font_size", 20)
	splash.add_child(play_btn)

	# Pulso continuo — a pedido del usuario (plan de 100+ mejoras, categoría
	# H): "Jugar" invita más a tocarlo que quieto. `set_loops(500)`, NO
	# infinito: aunque `splash` no se reconstruye nunca, SÍ se destruye una
	# vez (al tocar "Jugar"), y eso alcanza para que un loop infinito tire
	# "Infinite loop detected" (encontrado probando esto mismo — no hace
	# falta que algo se reconstruya EN LOOP para pisar este bug, con que se
	# libere una sola vez mientras el tween sigue activo ya pasa).
	play_btn.pivot_offset = play_btn.size / 2.0
	var play_btn_tw := create_tween()
	play_btn_tw.set_loops(500)
	play_btn_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	play_btn_tw.tween_property(play_btn, "scale", Vector2(1.08, 1.08), 0.55)
	play_btn_tw.tween_property(play_btn, "scale", Vector2(1.0, 1.0), 0.55)

	play_btn.pressed.connect(func():
		play_btn.disabled = true
		# Este toque es el primer gesto real del jugador — además de sacar la
		# pantalla de inicio, es el momento correcto para arrancar la música
		# (varios navegadores no dejan sonar nada hasta el primer clic/toque
		# real del usuario).
		SoundManager.start_music()
		# Antes solo un fundido — ahora un acercamiento leve en paralelo, para
		# que se sienta más "entrando a la mina" que un simple apagón.
		splash.pivot_offset = splash.size / 2.0
		var tween := create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		tween.set_parallel(true)
		tween.tween_property(splash, "modulate:a", 0.0, 0.35)
		tween.tween_property(splash, "scale", Vector2(1.08, 1.08), 0.35)
		await tween.finished
		splash.queue_free()
		_maybe_show_tutorial()
	)


# Tutorial de bienvenida — a pedido del usuario: un jugador nuevo no entendía
# bien por dónde empezar. Fase 2 del plan de jugabilidad: antes era un popup
# modal con 3 párrafos; ahora es una "nubecita" de diálogo (como pidió el
# usuario, comparando con el juego de referencia) que avanza paso a paso, sin
# tapar toda la pantalla, con una colita que señala hacia arriba (los íconos
# del HUD) o hacia abajo (la lista de pisos) según el paso. Se muestra UNA
# sola vez por partida (ver GameManager.tutorial_seen/mark_tutorial_seen).
const TUTORIAL_STEPS := [
	{"text_key": "tutorial_step1", "tail_up": false},
	{"text_key": "tutorial_step2", "tail_up": false},
	{"text_key": "tutorial_step3", "tail_up": true},
	{"text_key": "tutorial_step4", "tail_up": false},
]
var _tutorial_bubble: Control = null
var _tutorial_step_index: int = 0


func _maybe_show_tutorial() -> void:
	if GameManager.tutorial_seen:
		return
	_tutorial_step_index = 0
	_show_tutorial_bubble()


func _show_tutorial_bubble() -> void:
	if is_instance_valid(_tutorial_bubble):
		_tutorial_bubble.queue_free()
	var step: Dictionary = TUTORIAL_STEPS[_tutorial_step_index]
	var is_last: bool = _tutorial_step_index == TUTORIAL_STEPS.size() - 1
	var btn_text: String = Localization.t("tutorial_ok") if is_last else Localization.t("tutorial_next")
	_tutorial_bubble = _build_speech_bubble(Localization.t(step["text_key"]), btn_text, step["tail_up"])
	add_child(_tutorial_bubble)


# "Nubecita" de diálogo: un globo con esquinas redondeadas + una colita
# triangular (un Panel chico rotado 45°, mismo color, medio superpuesto al
# borde del globo — truco liviano en vez de dibujar un polígono a mano) que
# apunta hacia arriba (HUD) o hacia abajo (lista de pisos), según el paso.
# Se ancla cerca del centro de la pantalla, debajo de la barra superior, en
# vez de taparla entera como un popup modal — así el jugador sigue viendo lo
# que se le está señalando.
func _build_speech_bubble(text: String, btn_text: String, tail_up: bool) -> Control:
	# Alto fijo (en vez de dejar que el PanelContainer se ajuste solo al
	# texto): la colita de abajo necesita saber dónde termina el globo para
	# pegarse ahí, y el alto real recién se conoce después de un cuadro de
	# layout — más simple y más robusto fijarlo de antemano (de sobra para
	# 2-3 líneas + botón) que esperar un cuadro y reposicionarla después.
	const BUBBLE_HEIGHT := 210.0
	var wrap := Control.new()
	wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bubble_color := Color(0.16, 0.42, 0.68)
	var bubble := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bubble_color
	sb.corner_radius_top_left = 18
	sb.corner_radius_top_right = 18
	sb.corner_radius_bottom_left = 18
	sb.corner_radius_bottom_right = 18
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	bubble.add_theme_stylebox_override("panel", sb)
	bubble.mouse_filter = Control.MOUSE_FILTER_STOP
	bubble.anchor_left = 0.5
	bubble.anchor_right = 0.5
	bubble.offset_left = -165
	bubble.offset_right = 165
	# Un poco más abajo de la barra superior si la colita apunta hacia
	# arriba (para dejarle lugar a la colita), un poco más arriba de la
	# lista de pisos si apunta hacia abajo.
	var bubble_top: float = (TOP_BAR_HEIGHT + 14) if tail_up else (TOP_BAR_HEIGHT + PISO_0_HEIGHT * 0.5 - 60)
	bubble.offset_top = bubble_top
	bubble.offset_bottom = bubble_top + BUBBLE_HEIGHT
	wrap.add_child(bubble)

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	bubble.add_child(inner)

	var lbl := Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl.add_theme_color_override("font_color", Color(1, 1, 1))
	inner.add_child(lbl)

	var btn := Button.new()
	btn.text = btn_text
	btn.pressed.connect(func():
		if _tutorial_step_index < TUTORIAL_STEPS.size() - 1:
			_tutorial_step_index += 1
			_show_tutorial_bubble()
		else:
			GameManager.mark_tutorial_seen()
			if is_instance_valid(_tutorial_bubble):
				_tutorial_bubble.queue_free()
			_tutorial_bubble = null
	)
	inner.add_child(btn)

	# La colita: un cuadradito rotado 45° del mismo color, mitad adentro
	# mitad afuera del globo, pegado al borde de arriba o de abajo.
	var tail := Panel.new()
	var tail_sb := StyleBoxFlat.new()
	tail_sb.bg_color = bubble_color
	tail.add_theme_stylebox_override("panel", tail_sb)
	tail.rotation_degrees = 45
	tail.anchor_left = 0.5
	tail.anchor_right = 0.5
	tail.offset_left = -11
	tail.offset_right = 11
	var tail_center: float = (bubble_top - 9) if tail_up else (bubble_top + BUBBLE_HEIGHT - 11)
	tail.offset_top = tail_center
	tail.offset_bottom = tail_center + 22
	wrap.add_child(tail)

	return wrap


func _process(delta: float) -> void:
	_refresh_labels()
	_pickaxe_sfx_cooldown = max(0.0, _pickaxe_sfx_cooldown - delta)
	_update_miner_bob()
	_update_elevator_cable()
	_update_parallax_background()
	# Fase 13 (parte 111): la sombra del Almacenero sigue su X (camina al
	# almacén y vuelve) pero nunca su Y (ver collector_shadow más arriba) —
	# así se queda pegada al piso en vez de flotar con sus pisadas.
	if is_instance_valid(collector_shadow) and is_instance_valid(collector_sprite):
		collector_shadow.position.x = collector_sprite.position.x + (COLLECTOR_SPRITE_SIZE.x - collector_shadow.custom_minimum_size.x) / 2.0
	_structure_refresh_accum += delta
	if _structure_refresh_accum >= STRUCTURE_REFRESH_INTERVAL:
		_structure_refresh_accum = 0.0
		_refresh_ui()


# Ciclo del minero: camina hacia el fondo del túnel, pica un rato (temblor),
# camina de vuelta a la entrada, hace una pausa corta ("deposita" el carbón),
# y repite. Todo se calcula a partir del tiempo global del reloj (una sola
# fórmula, sin guardar "en qué paso va" cada minero) — así, si la fila se
# reconstruye (pasa hasta 1 vez por segundo), el nuevo sprite retoma la
# animación en la fase exacta que le toca, sin saltos ni reinicios.
# Cada Minero tiene su PROPIA fase (ver "phase" en _build_floor_row) en vez
# de un solo reloj compartido para todos — a pedido del usuario, comparando
# con la captura de referencia: con un solo ciclo global, los 2-6 Mineros de
# un piso con varios picaban/caminaban exactamente en espejo, se veía
# "robótico"/sincronizado en vez de un grupo de verdad trabajando cada uno a
# su ritmo.
func _update_miner_bob() -> void:
	if _active_miner_sprites.is_empty():
		return
	var t := Time.get_ticks_msec() / 1000.0
	for entry in _active_miner_sprites:
		var sprite: TextureRect = entry["sprite"]
		if not is_instance_valid(sprite):
			continue
		var cycle := fmod(t + float(entry.get("phase", 0.0)), MINER_CYCLE_SECONDS)
		var offset := 0.0
		var bob := 0.0
		var flip := false
		if cycle < MINER_WORK_SECONDS:
			# Picando en el fondo del túnel: mira hacia la roca (a la derecha).
			offset = MINER_WALK_DISTANCE + sin(cycle * MINER_PICK_SPEED) * MINER_PICK_AMPLITUDE
			bob = -absf(sin(cycle * MINER_PICK_SPEED)) * MINER_IDLE_BOB_AMPLITUDE
			flip = false
			# Cada medio ciclo del temblor del pico es un "picazo" — ahí salen
			# los pedacitos de carbón, uno por Minero (cada uno con su propio
			# "last_pick_hit_index" guardado en su propia entrada, ya que cada
			# uno pica en un instante distinto ahora).
			var hit_index := int(cycle * MINER_PICK_SPEED / PI)
			if hit_index != int(entry.get("last_pick_hit_index", -1)):
				entry["last_pick_hit_index"] = hit_index
				_spawn_coal_chips(sprite.global_position + Vector2(sprite.size.x * 0.8, sprite.size.y * 0.4))
				# Sonido de picar — a pedido del usuario. Con el enfriamiento
				# global (_pickaxe_sfx_cooldown) de más arriba, no importa
				# cuántos Mineros golpeen justo en este cuadro: como mucho
				# suena uno, al ritmo de un solo Minero picando.
				if _pickaxe_sfx_cooldown <= 0.0:
					SoundManager.play_sfx("pickaxe")
					_pickaxe_sfx_cooldown = 0.09
		else:
			entry["last_pick_hit_index"] = -1
			cycle -= MINER_WORK_SECONDS
			if cycle < MINER_WALK_SECONDS:
				# Camina de vuelta hacia la entrada (a la izquierda). Antes solo
				# se movía en línea recta (deslizaba); ahora suma un rebote de
				# "pisadas" (sube y baja un par de veces en el tramo) para que
				# se lea como una caminata y no como un patinaje.
				var p := cycle / MINER_WALK_SECONDS
				offset = MINER_WALK_DISTANCE * (1.0 - p)
				bob = -absf(sin(p * PI * MINER_BOB_STEPS)) * MINER_BOB_AMPLITUDE
				flip = true
			else:
				cycle -= MINER_WALK_SECONDS
				if cycle < MINER_DEPOSIT_SECONDS:
					# Pausa en la entrada, depositando el carbón — un rebote chico
					# para que no se vea congelado en el instante de la pausa.
					offset = 0.0
					bob = -absf(sin((cycle / MINER_DEPOSIT_SECONDS) * PI)) * MINER_IDLE_BOB_AMPLITUDE
					flip = true
				else:
					cycle -= MINER_DEPOSIT_SECONDS
					# Camina de nuevo hacia el fondo (a la derecha).
					var p := cycle / MINER_WALK_SECONDS
					offset = MINER_WALK_DISTANCE * p
					bob = -absf(sin(p * PI * MINER_BOB_STEPS)) * MINER_BOB_AMPLITUDE
					flip = false
		sprite.position.x = entry["base_x"] + offset
		sprite.position.y = entry["base_y"] + bob
		sprite.flip_h = flip
		# El saco se muestra mientras "flip" es true — son justo las 2 fases
		# en las que el Minero ya picó y está volviendo con material
		# (caminando de vuelta + depositando, ver el bloque de arriba); se
		# oculta de nuevo en la fase final (volviendo a picar, con las
		# manos vacías).
		var sack: TextureRect = entry.get("sack")
		if is_instance_valid(sack):
			sack.visible = flip


# Cable de la jaula del Ascensorista: un extremo fijo en el malacate de
# arriba del pozo, el otro sigue la posición Y real de elevator_sprite cuadro
# a cuadro — así se estira/encoge solo, sin tweens propios, seguro siempre en
# sync con el Tween de posición que ya mueve a elevator_sprite (_elevator_pass).
func _update_elevator_cable() -> void:
	if not is_instance_valid(elevator_cable) or not is_instance_valid(elevator_sprite):
		return
	var top_point := Vector2(ELEVATOR_SHAFT_WIDTH / 2.0, 4.0)
	var cage_top := elevator_sprite.position + Vector2(ELEVATOR_SPRITE_SIZE.x / 2.0, 6.0)
	# Un leve balanceo en el medio (en vez de una línea perfectamente recta)
	# — a pedido del usuario (plan de 100+ mejoras, categoría D): da
	# sensación de peso real colgando, no un palito rígido. Más marcado
	# cuanto más largo el cable (más alejado de la polea), para que se note
	# sobre todo durante el viaje, no cuando está quieto en el Piso 0.
	var sway: float = sin(Time.get_ticks_msec() / 1000.0 * 1.6) * min(4.0, (cage_top.y - top_point.y) * 0.03)
	var mid_point := (top_point + cage_top) / 2.0 + Vector2(sway, 0)
	elevator_cable.points = PackedVector2Array([top_point, mid_point, cage_top])
	if is_instance_valid(elevator_cable_braid):
		elevator_cable_braid.points = _compute_cable_braid_points(top_point, mid_point, cage_top)

	# Fase 15 (parte 113) — chispitas en la polea mientras el cable está en
	# uso de verdad (Ascensorista automatizado) — a pedido del usuario, plan
	# de inmersión de la mina. Chance baja por cuadro (~1 cada 2 seg a 60fps)
	# en vez de un temporizador propio: _update_elevator_cable ya corre en
	# cada _process, no hace falta nada más para "cada tanto".
	if GameManager.roles["ascensorista"].get("automated", false) and randf() < 0.008:
		_spawn_elevator_sparks(elevator_cable.global_position + top_point)


# Fase 16 (parte 123) — puntos en zigzag sobre el mismo recorrido de 2
# tramos del cable principal (top→mid, mid→cage), alternando el lado a cada
# paso — sugiere las hebras trenzadas sin necesitar una textura nueva.
const CABLE_BRAID_SEGMENTS_PER_PART := 5
const CABLE_BRAID_AMPLITUDE := 1.6

func _compute_cable_braid_points(top_point: Vector2, mid_point: Vector2, cage_top: Vector2) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var path := [top_point, mid_point, cage_top]
	var step := 0
	for seg_i in range(2):
		var a: Vector2 = path[seg_i]
		var b: Vector2 = path[seg_i + 1]
		var dir: Vector2 = b - a
		var perp: Vector2 = Vector2(-dir.y, dir.x).normalized() if dir.length() > 0.001 else Vector2.RIGHT
		for s in range(CABLE_BRAID_SEGMENTS_PER_PART):
			var t: float = float(s) / float(CABLE_BRAID_SEGMENTS_PER_PART)
			var base: Vector2 = a.lerp(b, t)
			var side: float = 1.0 if step % 2 == 0 else -1.0
			pts.append(base + perp * CABLE_BRAID_AMPLITUDE * side)
			step += 1
	pts.append(cage_top)
	return pts


# Fase 16 (parte 124) — plan de inmersión, "paralaje": la capa de fondo se
# mueve a 1/4 de lo que se mueve el scroll real — se nota más roca "detrás"
# de la que ya se bajó, sin tener que animar nada por piso.
func _update_parallax_background() -> void:
	if not is_instance_valid(parallax_bg_layer) or not is_instance_valid(floors_scroll):
		return
	parallax_bg_layer.position.y = -float(floors_scroll.scroll_vertical) * PARALLAX_SPEED_FACTOR


# Tema visual propio (Fase 2.6) — antes todos los botones eran el gris
# genérico de Godot. Un solo Theme aplicado en la raíz alcanza para vestir
# TODOS los botones/labels del juego, sin tocar cada uno por separado.
func _build_theme() -> Theme:
	var t := Theme.new()

	var paper := Color(0.953, 0.925, 0.878)
	var amber := Color(1.0, 0.812, 0.510)

	var btn_normal := StyleBoxFlat.new()
	btn_normal.bg_color = Color(0.271, 0.227, 0.180)
	btn_normal.corner_radius_top_left = 10
	btn_normal.corner_radius_top_right = 10
	btn_normal.corner_radius_bottom_left = 10
	btn_normal.corner_radius_bottom_right = 10
	btn_normal.content_margin_left = 14
	btn_normal.content_margin_right = 14
	btn_normal.content_margin_top = 8
	btn_normal.content_margin_bottom = 8
	btn_normal.border_width_bottom = 3
	btn_normal.border_color = Color(0.086, 0.071, 0.059)

	var btn_hover := btn_normal.duplicate()
	btn_hover.bg_color = Color(0.353, 0.298, 0.235)

	var btn_pressed := btn_normal.duplicate()
	btn_pressed.bg_color = Color(0.176, 0.145, 0.114)
	btn_pressed.border_width_bottom = 0
	btn_pressed.content_margin_top = 10

	var btn_disabled := btn_normal.duplicate()
	btn_disabled.bg_color = Color(0.192, 0.160, 0.129)
	btn_disabled.border_color = Color(0.086, 0.071, 0.059, 0.4)

	t.set_stylebox("normal", "Button", btn_normal)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_pressed)
	t.set_stylebox("focus", "Button", btn_normal)
	t.set_stylebox("disabled", "Button", btn_disabled)
	t.set_color("font_color", "Button", paper)
	t.set_color("font_hover_color", "Button", amber)
	t.set_color("font_pressed_color", "Button", amber)
	t.set_color("font_disabled_color", "Button", Color(paper.r, paper.g, paper.b, 0.4))
	t.set_font_size("font_size", "Button", 15)
	t.set_constant("icon_max_width", "Button", 20)
	t.set_constant("h_separation", "Button", 8)

	t.set_color("font_color", "Label", paper)

	return t


func _build_ui() -> void:
	theme = _build_theme()

	# Fase 13 (parte 111) — a pedido del usuario: "partes del juego que aún no
	# se ven a pantalla completa", una separación gris entre el menú de abajo/
	# arriba y el juego. La mina y los paneles de rol ya llegan a los bordes
	# reales (ver comentario de `margin` más abajo, de una pasada anterior),
	# pero nada pintaba un fondo sólido para TODA la pantalla — el espaciador
	# del final de la lista de pisos (`bottom_spacer`, debajo de la barra de
	# abajo) y cualquier borde que un aspecto de pantalla distinto deje
	# descubierto mostraban el gris por defecto del motor en vez del marrón
	# oscuro del resto del juego. Este ColorRect, de fondo de TODO y detrás de
	# todo lo demás, se asegura de que nunca se vea ese gris.
	var full_bg := ColorRect.new()
	full_bg.color = Color(0.067, 0.055, 0.047)
	full_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	full_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(full_bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Antes había 20px de margen a los costados y abajo (y 48px arriba, para
	# el HUD de Dinero) — pensados para una lista de texto/botones, no para
	# una mina que tiene que llegar de punta a punta de la pantalla. Con esos
	# 20px, el fondo ilustrado de la mina quedaba con un borde parejo del
	# color de fondo de la app alrededor (los "bordes plomos" que se veían en
	# la captura) en vez de tocar los bordes reales de la pantalla. Ahora los
	# 4 son 0 — el HUD fijo de arriba y la barra de íconos de abajo siguen
	# teniendo su propio margen (van aparte, ver _build_top_bar/bottom_bar_wrap
	# más abajo), así que solo dejan de tenerlo la mina y los paneles de rol.
	margin.add_theme_constant_override("margin_left", 0)
	margin.add_theme_constant_override("margin_top", 0)
	margin.add_theme_constant_override("margin_right", 0)
	margin.add_theme_constant_override("margin_bottom", 0)
	add_child(margin)

	# Franja fija de arriba (HUD de Dinero superpuesto sobre el cielo del
	# Recolector) — va DESPUÉS de `margin` para dibujarse encima del
	# contenido scrolleable, y ANTES de no_ads_badge/bottom_bar_wrap/los
	# popups para que esos sigan por encima si llegaran a superponerse.
	add_child(_build_top_bar())

	# Antes esto era una página entera adentro de un ScrollContainer (con la
	# lista de pisos siendo, adentro, OTRO ScrollContainer de altura fija de
	# 320px) — quedaba una cajita chica de mina con un hueco vacío enorme
	# debajo, antes de llegar a la barra de abajo. Ahora `root` es hijo
	# directo de `margin` (que ya lo estira a toda la pantalla, como
	# cualquier Container) y es la lista de pisos, más abajo, la que se
	# estira para ocupar TODO el espacio vertical que sobra — así la mina
	# ocupa de punta a punta, con un solo scroll (el de los pisos), no dos.
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 14)
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(root)

	# Espaciador del alto exacto de la franja fija de arriba (ver
	# _build_top_bar) — sin esto, lo primero del contenido scrolleable
	# quedaría dibujado debajo del HUD/cielo fijo en vez de empezar después.
	# Mismo truco que ya usamos abajo con la barra de íconos (bottom_bar_wrap).
	var top_spacer := Control.new()
	top_spacer.custom_minimum_size = Vector2(0, TOP_BAR_HEIGHT)
	root.add_child(top_spacer)

	# Antes acá iba un "pozo" chico y fijo (Fase 6), y después (partes 61-68)
	# una franja de "superficie" FIJA y aparte, fuera de esta lista
	# scrolleable, con su propio Ascensorista+Recolector — el usuario la
	# marcó como un duplicado real: se veía una escena arriba (fija) con
	# esos dos personajes, y otra vez el Ascensorista con los Mineros más
	# abajo, como si fueran dos juegos superpuestos en uno. Se sacó del todo:
	# ahora Ascensorista, Recolector y los 30 pisos viven en UNA sola lista
	# continua y scrolleable (_build_floors_section) — el Recolector/almacén
	# son el "Piso 0", arriba de todo, y el Ascensorista real arranca y
	# vuelve siempre ahí (ver PISO_0_HEIGHT / _elevator_pass).
	root.add_child(_build_floors_section())

	# Espaciador al final del contenido scrolleable, del mismo alto que la
	# barra fija de íconos de abajo (ver más abajo) — sin esto, el último piso
	# de la lista quedaría parcialmente tapado detrás de la barra al hacer
	# scroll hasta el fondo.
	var bottom_spacer := Control.new()
	bottom_spacer.custom_minimum_size = Vector2(0, BOTTOM_BAR_HEIGHT)
	root.add_child(bottom_spacer)

	# Barra fija de íconos (Ver anuncio/Prestigio/Mina/Continentes), pegada
	# abajo de la pantalla — antes era una fila más adentro del contenido
	# scrolleable, arriba de todo, lejos del pulgar. Va como hijo directo de
	# la raíz (`self`), no de `root`/`scroll`, con un rect fijo por offsets —
	# igual que no_ads_badge más abajo — para que no scrollee con el resto.
	var bottom_bar_wrap := PanelContainer.new()
	var bottom_bar_sb := StyleBoxFlat.new()
	bottom_bar_sb.bg_color = Color(0.106, 0.09, 0.075)
	# Antes tenía 20px de margen a cada lado y 16px abajo (una "pastillita"
	# flotante) — contra el fondo por defecto de la pantalla (sin cubrir), eso
	# se veía como un borde/marco alrededor de la barra ("bordes abajo" que
	# reportó el usuario). Ahora toca los 3 bordes reales de la pantalla
	# (abajo e izquierda/derecha) — mismo criterio que ya se usa arriba con
	# top_bar/la mina. Las esquinas de abajo pasan a rectas (ya no hay fondo
	# detrás que se note en ellas); arriba se mantienen redondeadas para que
	# siga leyéndose como una barra, no un borde duro.
	bottom_bar_sb.corner_radius_top_left = 14
	bottom_bar_sb.corner_radius_top_right = 14
	bottom_bar_sb.corner_radius_bottom_left = 0
	bottom_bar_sb.corner_radius_bottom_right = 0
	bottom_bar_sb.content_margin_top = 10
	bottom_bar_sb.content_margin_bottom = 10
	bottom_bar_sb.content_margin_left = 12
	bottom_bar_sb.content_margin_right = 12
	bottom_bar_wrap.add_theme_stylebox_override("panel", bottom_bar_sb)
	bottom_bar_wrap.anchor_left = 0.0
	bottom_bar_wrap.anchor_right = 1.0
	bottom_bar_wrap.anchor_top = 1.0
	bottom_bar_wrap.anchor_bottom = 1.0
	bottom_bar_wrap.offset_left = 0
	bottom_bar_wrap.offset_right = 0
	bottom_bar_wrap.offset_bottom = 0
	bottom_bar_wrap.offset_top = -BOTTOM_BAR_HEIGHT
	add_child(bottom_bar_wrap)

	# Fase 10 (parte 107, punto 5/5 del plan de mejoras visuales): la barra de
	# abajo ahora son DOS filas, no una sola con todo mezclado — a pedido del
	# usuario, mirando la imagen de referencia donde el botón de refuerzo
	# principal ("Boost!") va solo, bien grande, en su propia franja, separado
	# de los íconos chicos de utilidad. Antes "Potenciar" competía visualmente
	# con 7-8 íconos del mismo tamaño alrededor; ahora los íconos chicos
	# (Prestigio/Mina/Continentes/Evento/PREMIUM/Skins/Mascota/Ajustes) van
	# arriba en su propia fila angosta, y "Potenciar"/"Fueguito" quedan solos
	# abajo, ocupando todo el ancho — la jerarquía "esto es lo importante
	# ahora" se nota de un vistazo, sin tener que leer texto.
	var bars_vbox := VBoxContainer.new()
	bars_vbox.add_theme_constant_override("separation", 8)
	var utility_row := HBoxContainer.new()
	utility_row.add_theme_constant_override("separation", 6)
	utility_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var hero_row := HBoxContainer.new()
	hero_row.add_theme_constant_override("separation", 8)
	hero_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hero_row.custom_minimum_size = Vector2(0, 54)
	const UTILITY_ICON_SIZE := Vector2(32, 36)

	# El tema global (_build_theme) le pone 14px de margen a cada lado a
	# TODOS los botones — bien para "Trabajar"/popups, pero con 6 íconos más
	# el botón grande de "Potenciar" no entraban en la barra (el mínimo ya
	# sumaba más que el ancho disponible y el 7º quedaba afuera de la
	# pantalla). Estos 6 íconos usan un margen más angosto, solo acá.
	var util_normal := StyleBoxFlat.new()
	util_normal.bg_color = Color(0.271, 0.227, 0.180)
	util_normal.corner_radius_top_left = 8
	util_normal.corner_radius_top_right = 8
	util_normal.corner_radius_bottom_left = 8
	util_normal.corner_radius_bottom_right = 8
	util_normal.content_margin_left = 4
	util_normal.content_margin_right = 4
	util_normal.content_margin_top = 8
	util_normal.content_margin_bottom = 8
	util_normal.border_width_bottom = 2
	util_normal.border_color = Color(0.086, 0.071, 0.059)
	var util_hover := util_normal.duplicate()
	util_hover.bg_color = Color(0.353, 0.298, 0.235)
	var util_pressed := util_normal.duplicate()
	util_pressed.bg_color = Color(0.176, 0.145, 0.114)
	util_pressed.border_width_bottom = 0
	util_pressed.content_margin_top = 10
	var util_disabled := util_normal.duplicate()
	util_disabled.bg_color = Color(0.192, 0.160, 0.129)
	util_disabled.border_color = Color(0.086, 0.071, 0.059, 0.4)

	var _style_util_btn := func(btn: Button) -> void:
		btn.add_theme_stylebox_override("normal", util_normal)
		btn.add_theme_stylebox_override("hover", util_hover)
		btn.add_theme_stylebox_override("pressed", util_pressed)
		btn.add_theme_stylebox_override("focus", util_normal)
		btn.add_theme_stylebox_override("disabled", util_disabled)

	prestige_btn = Button.new()
	prestige_btn.icon = ICON_CRYSTAL
	prestige_btn.custom_minimum_size = UTILITY_ICON_SIZE
	prestige_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prestige_btn.pressed.connect(func(): _open_prestige_popup())
	_style_util_btn.call(prestige_btn)
	utility_row.add_child(prestige_btn)
	prestige_discovery_dot = _add_discovery_dot(prestige_btn)

	mine_btn = Button.new()
	mine_btn.icon = ICON_SWAP
	mine_btn.custom_minimum_size = UTILITY_ICON_SIZE
	mine_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mine_btn.pressed.connect(func(): _open_mine_popup())
	_style_util_btn.call(mine_btn)
	utility_row.add_child(mine_btn)
	mine_discovery_dot = _add_discovery_dot(mine_btn)

	# El ícono del globo terráqueo deja claro de un vistazo que es sobre
	# progreso geográfico (minas agrupadas), no solo otro botón de texto —
	# antes usaba el mismo ícono de cristal que Prestigio, que no tenía nada
	# que ver. "Minijuego" ya no es un botón aparte: ahora vive adentro del
	# mapa de Continentes (ver _build_continent_map_layer), y solo aparece ahí
	# cuando de verdad hay algo que desbloquear con él.
	continents_button = Button.new()
	continents_button.icon = ICON_GLOBE
	continents_button.tooltip_text = Localization.t("tooltip_continents")
	continents_button.custom_minimum_size = UTILITY_ICON_SIZE
	continents_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	continents_button.pressed.connect(func(): _open_continent_map())
	_style_util_btn.call(continents_button)
	utility_row.add_child(continents_button)

	# Insignia roja: hay ganancia offline pendiente de reclamar en alguna
	# mina que no es la activa (ver GameManager.has_any_pending_mine_offline_
	# earnings()) — mismo estilo que achievements_badge_dot, para avisar sin
	# tener que abrir el mapa a revisar mina por mina.
	continents_badge_dot = Panel.new()
	var cont_dot_sb := StyleBoxFlat.new()
	cont_dot_sb.bg_color = Color(0.867, 0.204, 0.204)
	cont_dot_sb.corner_radius_top_left = 8
	cont_dot_sb.corner_radius_top_right = 8
	cont_dot_sb.corner_radius_bottom_left = 8
	cont_dot_sb.corner_radius_bottom_right = 8
	continents_badge_dot.add_theme_stylebox_override("panel", cont_dot_sb)
	continents_badge_dot.anchor_left = 1.0
	continents_badge_dot.anchor_right = 1.0
	continents_badge_dot.anchor_top = 0.0
	continents_badge_dot.anchor_bottom = 0.0
	continents_badge_dot.offset_left = -6
	continents_badge_dot.offset_right = 10
	continents_badge_dot.offset_top = -6
	continents_badge_dot.offset_bottom = 10
	continents_badge_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	continents_button.add_child(continents_badge_dot)
	_add_notification_pulse(continents_badge_dot)

	# "Potenciar" (ver anuncio -> x2 ganancia) va justo al medio de la barra,
	# destacado (verde, más grande, con texto) en vez de un ícono más entre
	# los otros 6 — a pedido del usuario, mirando una captura de otro juego
	# donde el botón de refuerzo principal se nota de un vistazo como LA
	# acción del momento, no un ícono perdido entre iguales.
	ad_boost_button = Button.new()
	ad_boost_button.icon = ICON_PLAY
	ad_boost_button.text = "Potenciar"
	ad_boost_button.clip_text = true
	# custom_minimum_size fijo (no solo stretch_ratio) porque clip_text=true
	# hace que Godot NO cuente el ancho del texto para el tamaño mínimo del
	# botón (así puede clipearlo) — sin un mínimo explícito, cuando los otros
	# 6 íconos ya casi llenan la barra no queda margen para repartir por
	# stretch_ratio y el texto "Potenciar" termina invisible (0px).
	ad_boost_button.custom_minimum_size = Vector2(140, 54)
	ad_boost_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var boost_normal := StyleBoxFlat.new()
	boost_normal.bg_color = Color(0.298, 0.686, 0.314)
	boost_normal.corner_radius_top_left = 12
	boost_normal.corner_radius_top_right = 12
	boost_normal.corner_radius_bottom_left = 12
	boost_normal.corner_radius_bottom_right = 12
	boost_normal.content_margin_left = 8
	boost_normal.content_margin_right = 8
	boost_normal.content_margin_top = 10
	boost_normal.content_margin_bottom = 10
	boost_normal.border_width_bottom = 3
	boost_normal.border_color = Color(0.153, 0.386, 0.157)
	var boost_hover := boost_normal.duplicate()
	boost_hover.bg_color = Color(0.376, 0.756, 0.392)
	var boost_pressed := boost_normal.duplicate()
	boost_pressed.bg_color = Color(0.184, 0.494, 0.196)
	boost_pressed.border_width_bottom = 0
	boost_pressed.content_margin_top = 12
	var boost_disabled := boost_normal.duplicate()
	boost_disabled.bg_color = Color(0.4, 0.45, 0.4)
	boost_disabled.border_color = Color(0.153, 0.386, 0.157, 0.4)
	ad_boost_button.add_theme_stylebox_override("normal", boost_normal)
	ad_boost_button.add_theme_stylebox_override("hover", boost_hover)
	ad_boost_button.add_theme_stylebox_override("pressed", boost_pressed)
	ad_boost_button.add_theme_stylebox_override("focus", boost_normal)
	ad_boost_button.add_theme_stylebox_override("disabled", boost_disabled)
	ad_boost_button.add_theme_color_override("font_color", Color(1, 1, 1))
	ad_boost_button.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	ad_boost_button.add_theme_color_override("font_pressed_color", Color(1, 1, 1))
	ad_boost_button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.7))
	ad_boost_button.pressed.connect(func(): GameManager.activate_ad_boost())
	hero_row.add_child(ad_boost_button)

	# "Fueguito" — mega-boost de fin de juego, igual de destacado que
	# "Potenciar" pero en tonos fuego (naranja/rojo) para distinguirlo de un
	# vistazo. Solo aparece una vez desbloqueados los 5 Continentes (ver
	# GameManager.all_continents_unlocked()) — _refresh_ui()/_refresh_labels()
	# lo esconde/muestra y actualiza su texto, igual que con ad_boost_button.
	mega_boost_button = Button.new()
	mega_boost_button.icon = ICON_FIRE
	mega_boost_button.text = "Fueguito"
	mega_boost_button.clip_text = true
	mega_boost_button.custom_minimum_size = Vector2(140, 54)
	mega_boost_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var mega_normal := StyleBoxFlat.new()
	mega_normal.bg_color = Color(0.886, 0.325, 0.102)
	mega_normal.corner_radius_top_left = 12
	mega_normal.corner_radius_top_right = 12
	mega_normal.corner_radius_bottom_left = 12
	mega_normal.corner_radius_bottom_right = 12
	mega_normal.content_margin_left = 8
	mega_normal.content_margin_right = 8
	mega_normal.content_margin_top = 10
	mega_normal.content_margin_bottom = 10
	mega_normal.border_width_bottom = 3
	mega_normal.border_color = Color(0.498, 0.165, 0.055)
	var mega_hover := mega_normal.duplicate()
	mega_hover.bg_color = Color(0.976, 0.427, 0.157)
	var mega_pressed := mega_normal.duplicate()
	mega_pressed.bg_color = Color(0.706, 0.235, 0.067)
	mega_pressed.border_width_bottom = 0
	mega_pressed.content_margin_top = 12
	var mega_disabled := mega_normal.duplicate()
	mega_disabled.bg_color = Color(0.4, 0.4, 0.4)
	mega_disabled.border_color = Color(0.498, 0.165, 0.055, 0.4)
	mega_boost_button.add_theme_stylebox_override("normal", mega_normal)
	mega_boost_button.add_theme_stylebox_override("hover", mega_hover)
	mega_boost_button.add_theme_stylebox_override("pressed", mega_pressed)
	mega_boost_button.add_theme_stylebox_override("focus", mega_normal)
	mega_boost_button.add_theme_stylebox_override("disabled", mega_disabled)
	mega_boost_button.add_theme_color_override("font_color", Color(1, 1, 1))
	mega_boost_button.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	mega_boost_button.add_theme_color_override("font_pressed_color", Color(1, 1, 1))
	mega_boost_button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.7))
	mega_boost_button.pressed.connect(func(): GameManager.activate_mega_boost())
	hero_row.add_child(mega_boost_button)

	# Fase 14 (parte 111) — a pedido del usuario: Evento, PREMIUM, Skins y
	# Mascota (4 íconos) pasan a vivir juntos bajo un solo ícono "Tienda" (ver
	# _open_tienda_popup/_fill_tienda_popup) — la barra de abajo baja de 8
	# íconos a 5.
	tienda_btn = Button.new()
	tienda_btn.icon = ICON_SHOP_BAG
	tienda_btn.tooltip_text = Localization.t("tooltip_tienda")
	tienda_btn.custom_minimum_size = UTILITY_ICON_SIZE
	tienda_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tienda_btn.pressed.connect(func(): _open_tienda_popup())
	_style_util_btn.call(tienda_btn)
	utility_row.add_child(tienda_btn)
	tienda_discovery_dot = _add_discovery_dot(tienda_btn)

	settings_btn = Button.new()
	settings_btn.icon = ICON_GEAR
	settings_btn.tooltip_text = "Ajustes"
	settings_btn.custom_minimum_size = UTILITY_ICON_SIZE
	settings_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_btn.pressed.connect(func(): _open_settings_popup())
	_style_util_btn.call(settings_btn)
	utility_row.add_child(settings_btn)

	bars_vbox.add_child(utility_row)
	bars_vbox.add_child(hero_row)
	bottom_bar_wrap.add_child(bars_vbox)

	# Insignia flotante "NO ADS", fija en la esquina superior izquierda de la
	# pantalla — no se mueve si el usuario hace scroll hacia abajo, a
	# diferencia del viejo botón "Quitar anuncios" (que era una fila más,
	# perdida entre las demás). Va como hijo directo de la raíz (`self`, un
	# Control simple, no un Container) con un rect fijo por offsets, para que
	# no scrollee con el resto ni un Container le imponga otro tamaño/posición.
	# Justo debajo de la franja fija de arriba (ver _build_top_bar), para no
	# superponerse con el HUD de Dinero ni con el Recolector.
	# Se agrega ANTES del popup layer para que un popup abierto la tape (no
	# tendría sentido poder tocarla con un popup encima).
	no_ads_badge = Button.new()
	no_ads_badge.icon = ICON_NO_ADS
	no_ads_badge.expand_icon = true
	no_ads_badge.tooltip_text = Localization.t("tooltip_remove_ads")
	no_ads_badge.anchor_left = 0.0
	no_ads_badge.anchor_right = 0.0
	no_ads_badge.anchor_top = 0.0
	no_ads_badge.anchor_bottom = 0.0
	no_ads_badge.offset_left = 14
	no_ads_badge.offset_top = TOP_BAR_HEIGHT + 8
	no_ads_badge.offset_right = 14 + 46
	no_ads_badge.offset_bottom = TOP_BAR_HEIGHT + 8 + 46
	no_ads_badge.pressed.connect(func(): _open_remove_ads_popup())
	add_child(no_ads_badge)

	# Cofre diario: mismo tipo de ícono flotante que no_ads_badge, justo al
	# lado (si no_ads_badge está oculto por tener "sin anuncios"/PREMIUM,
	# igual queda ahí solo, no se reacomoda — no vale la pena una fila entera
	# por 1-2 íconos). El puntito rojo avisa cuando hay uno para abrir, igual
	# que la campanita/insignia de notificación de otros juegos.
	daily_chest_btn = Button.new()
	daily_chest_btn.icon = ICON_CHEST
	daily_chest_btn.expand_icon = true
	daily_chest_btn.tooltip_text = Localization.t("tooltip_daily_chest")
	daily_chest_btn.anchor_left = 0.0
	daily_chest_btn.anchor_right = 0.0
	daily_chest_btn.anchor_top = 0.0
	daily_chest_btn.anchor_bottom = 0.0
	daily_chest_btn.offset_left = 14 + 46 + 10
	daily_chest_btn.offset_top = TOP_BAR_HEIGHT + 8
	daily_chest_btn.offset_right = 14 + 46 + 10 + 46
	daily_chest_btn.offset_bottom = TOP_BAR_HEIGHT + 8 + 46
	daily_chest_btn.pressed.connect(func(): _open_daily_chest_popup())
	add_child(daily_chest_btn)

	daily_chest_badge_dot = Panel.new()
	var dot_sb := StyleBoxFlat.new()
	dot_sb.bg_color = Color(0.867, 0.204, 0.204)
	dot_sb.corner_radius_top_left = 8
	dot_sb.corner_radius_top_right = 8
	dot_sb.corner_radius_bottom_left = 8
	dot_sb.corner_radius_bottom_right = 8
	daily_chest_badge_dot.add_theme_stylebox_override("panel", dot_sb)
	daily_chest_badge_dot.anchor_left = 1.0
	daily_chest_badge_dot.anchor_right = 1.0
	daily_chest_badge_dot.anchor_top = 0.0
	daily_chest_badge_dot.anchor_bottom = 0.0
	daily_chest_badge_dot.offset_left = -6
	daily_chest_badge_dot.offset_right = 10
	daily_chest_badge_dot.offset_top = -6
	daily_chest_badge_dot.offset_bottom = 10
	daily_chest_badge_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	daily_chest_btn.add_child(daily_chest_badge_dot)
	_add_notification_pulse(daily_chest_badge_dot)

	# Navegación rápida entre pisos: antes la única forma de llegar al piso 1
	# o al piso donde el jugador está progresando de verdad (el primero
	# todavía bloqueado) era arrastrar el scroll a mano por los 30 pisos.
	# Van en la misma fila flotante que no_ads_badge/daily_chest_btn (ícono
	# solo, mismo tamaño 46x46) — ese rincón arriba-a-la-izquierda de la mina
	# queda vacío en TODOS los pisos desbloqueados (el Minero/cajón están más
	# abajo, y el cartelito "Piso N"+tilde verde está arriba A LA DERECHA),
	# así que, a diferencia del borde derecho (ahí sí choca con el botón
	# "Nivel" de cada piso, probado y descartado), acá no tapan nada. (Hubo
	# una franja de "superficie" entre el HUD y la mina que por un tiempo
	# SÍ chocaba con esta fila — se sacó del todo, ver la última entrada de
	# BITACORA sobre mover el estado de Ascensorista/Recolector a un popup.)
	var floor_nav_up_btn := Button.new()
	floor_nav_up_btn.icon = ICON_ARROW_UP
	floor_nav_up_btn.expand_icon = true
	floor_nav_up_btn.tooltip_text = Localization.t("tooltip_nav_up")
	floor_nav_up_btn.anchor_left = 0.0
	floor_nav_up_btn.anchor_right = 0.0
	floor_nav_up_btn.anchor_top = 0.0
	floor_nav_up_btn.anchor_bottom = 0.0
	floor_nav_up_btn.offset_left = 14 + 46 + 10 + 46 + 10
	floor_nav_up_btn.offset_top = TOP_BAR_HEIGHT + 8
	floor_nav_up_btn.offset_right = 14 + 46 + 10 + 46 + 10 + 46
	floor_nav_up_btn.offset_bottom = TOP_BAR_HEIGHT + 8 + 46
	floor_nav_up_btn.pressed.connect(func(): _scroll_floors_to(0.0))
	add_child(floor_nav_up_btn)

	var floor_nav_down_btn := Button.new()
	floor_nav_down_btn.icon = ICON_ARROW_DOWN
	floor_nav_down_btn.expand_icon = true
	floor_nav_down_btn.tooltip_text = Localization.t("tooltip_nav_down")
	floor_nav_down_btn.anchor_left = 0.0
	floor_nav_down_btn.anchor_right = 0.0
	floor_nav_down_btn.anchor_top = 0.0
	floor_nav_down_btn.anchor_bottom = 0.0
	floor_nav_down_btn.offset_left = 14 + 46 + 10 + 46 + 10 + 46 + 10
	floor_nav_down_btn.offset_top = TOP_BAR_HEIGHT + 8
	floor_nav_down_btn.offset_right = 14 + 46 + 10 + 46 + 10 + 46 + 10 + 46
	floor_nav_down_btn.offset_bottom = TOP_BAR_HEIGHT + 8 + 46
	floor_nav_down_btn.pressed.connect(func(): _scroll_floors_to(_frontier_floor_scroll_y()))
	add_child(floor_nav_down_btn)

	# Fase 14 (parte 111) — a pedido del usuario: Logros + Misiones diarias +
	# Rueda de bonus (antes 2 íconos acá, Logros ya traía Misiones adentro)
	# pasan a vivir juntos bajo un solo ícono "Recompensas" (ver
	# _open_recompensas_popup/_fill_recompensas_popup). Mismo rincón vacío de
	# arriba-izquierda, último ícono de esta fila flotante.
	recompensas_btn = Button.new()
	recompensas_btn.icon = ICON_TROPHY
	recompensas_btn.expand_icon = true
	recompensas_btn.tooltip_text = Localization.t("tooltip_recompensas")
	recompensas_btn.anchor_left = 0.0
	recompensas_btn.anchor_right = 0.0
	recompensas_btn.anchor_top = 0.0
	recompensas_btn.anchor_bottom = 0.0
	recompensas_btn.offset_left = 14 + 46 + 10 + 46 + 10 + 46 + 10 + 46 + 10
	recompensas_btn.offset_top = TOP_BAR_HEIGHT + 8
	recompensas_btn.offset_right = 14 + 46 + 10 + 46 + 10 + 46 + 10 + 46 + 10 + 46
	recompensas_btn.offset_bottom = TOP_BAR_HEIGHT + 8 + 46
	recompensas_btn.pressed.connect(func(): _open_recompensas_popup())
	add_child(recompensas_btn)

	# El puntito avisa cuando hay ALGO para reclamar ahí adentro — una misión
	# diaria lista, o el giro gratis de la Rueda (antes eran 2 puntitos
	# separados, uno por ícono; ver _refresh_labels).
	recompensas_badge_dot = Panel.new()
	var recompensas_dot_sb := StyleBoxFlat.new()
	recompensas_dot_sb.bg_color = Color(0.867, 0.204, 0.204)
	recompensas_dot_sb.corner_radius_top_left = 8
	recompensas_dot_sb.corner_radius_top_right = 8
	recompensas_dot_sb.corner_radius_bottom_left = 8
	recompensas_dot_sb.corner_radius_bottom_right = 8
	recompensas_badge_dot.add_theme_stylebox_override("panel", recompensas_dot_sb)
	recompensas_badge_dot.anchor_left = 1.0
	recompensas_badge_dot.anchor_right = 1.0
	recompensas_badge_dot.anchor_top = 0.0
	recompensas_badge_dot.anchor_bottom = 0.0
	recompensas_badge_dot.offset_left = -6
	recompensas_badge_dot.offset_right = 10
	recompensas_badge_dot.offset_top = -6
	recompensas_badge_dot.offset_bottom = 10
	recompensas_badge_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	recompensas_btn.add_child(recompensas_badge_dot)
	_add_notification_pulse(recompensas_badge_dot)

	# Bonificación por anuncio ("¡Veta encontrada!") — ícono del Minero que
	# aparece solo, en el medio-derecha de la pantalla (encima de la mina,
	# no adentro de la lista scrolleable, para que no se pierda de vista si
	# el jugador está scrolleado más abajo), cada 90-120s, y dura 7s. Fondo
	# dorado para que se note que es distinto a un botón normal — arranca
	# oculto, _refresh_labels() lo muestra/oculta según GameManager.ad_bonus_available.
	ad_bonus_btn = Button.new()
	ad_bonus_btn.icon = TEX_MINERO
	ad_bonus_btn.expand_icon = true
	ad_bonus_btn.tooltip_text = Localization.t("tooltip_vein_found")
	ad_bonus_btn.visible = false
	ad_bonus_btn.anchor_left = 1.0
	ad_bonus_btn.anchor_right = 1.0
	ad_bonus_btn.anchor_top = 0.5
	ad_bonus_btn.anchor_bottom = 0.5
	ad_bonus_btn.offset_left = -80
	ad_bonus_btn.offset_right = -10
	ad_bonus_btn.offset_top = -40
	ad_bonus_btn.offset_bottom = 40
	var bonus_sb := StyleBoxFlat.new()
	bonus_sb.bg_color = Color(0.9, 0.68, 0.14)
	bonus_sb.corner_radius_top_left = 16
	bonus_sb.corner_radius_top_right = 16
	bonus_sb.corner_radius_bottom_left = 16
	bonus_sb.corner_radius_bottom_right = 16
	bonus_sb.border_width_bottom = 3
	bonus_sb.border_color = Color(0.6, 0.42, 0.05)
	var bonus_hover := bonus_sb.duplicate()
	bonus_hover.bg_color = Color(1.0, 0.78, 0.22)
	ad_bonus_btn.add_theme_stylebox_override("normal", bonus_sb)
	ad_bonus_btn.add_theme_stylebox_override("hover", bonus_hover)
	ad_bonus_btn.add_theme_stylebox_override("focus", bonus_sb)
	ad_bonus_btn.pressed.connect(func():
		# Estirar un poco la ventana visible al abrir el popup, así no se
		# vence justo mientras el jugador está leyendo/decidiendo tocar
		# "Ver anuncio y reclamar".
		if GameManager.ad_bonus_available:
			GameManager.ad_bonus_seconds_left = max(GameManager.ad_bonus_seconds_left, 20.0)
		_open_ad_bonus_popup()
	)
	add_child(ad_bonus_btn)

	# fx_layer ANTES que popup_layer (orden importa: el último hijo agregado
	# queda dibujado encima) — encontrado jugando con pisos automatizados:
	# los pedacitos de carbón que tira el Minero al picar (_spawn_coal_chips,
	# disparado todo el tiempo desde _update_miner_bob, no solo al tocar)
	# seguían apareciendo ENCIMA de cualquier popup abierto, incluso
	# metiéndose en medio del texto. Con fx_layer primero, popup_layer (el
	# fondo oscuro + el popup) queda arriba de esos efectos, como corresponde
	# a un modal.
	_build_fx_layer()
	_build_popup_layer()
	_build_continent_map_layer()


# Capa aparte (no scrollea, no bloquea clics) solo para los "+N" flotantes
# que aparecen al tocar un piso/rol — así sobreviven aunque la fila donde se
# tocó el botón se reconstruya un instante después (lo que pasa siempre,
# porque tocar dispara state_changed → _refresh_ui()).
func _build_fx_layer() -> void:
	fx_layer = Control.new()
	fx_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fx_layer)


# pos: posición GLOBAL (no relativa a ningún contenedor) donde se tocó.
# value: monto producido, SOLO cuando "text" es un número de producción real
# (no para "vendido", logros, etc.) — con eso, un toque que produce un monto
# grande (varios escalones de mil) se ve más grande y de otro color que uno
# chico, en vez de que todos los "+N" se vean exactamente igual sin importar
# cuánto produjeron. -1.0 (el valor por defecto) deja el estilo de siempre.
func _spawn_floating_text(pos: Vector2, text: String, value: float = -1.0, layer: Control = null) -> void:
	var lbl := Label.new()
	lbl.text = text
	var font_size := 16
	var color := Color(1.0, 0.812, 0.510)
	if value >= 0.0:
		match GameManager.number_magnitude(value):
			2, 3:
				color = Color(0.56, 0.93, 0.56)
				font_size = 18
			4, 5, 6, 7:
				color = Color(0.46, 0.78, 1.0)
				font_size = 20
			_:
				if GameManager.number_magnitude(value) >= 8:
					color = Color(0.85, 0.56, 1.0)
					font_size = 22
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	# Por defecto va a fx_layer (debajo de los popups/mapa) — el mapa de
	# Continentes pasa su propia capa explícita (ver _claim_mine_offline en
	# _build_continent_map_layer) porque está POR ENCIMA de fx_layer.
	(layer if layer != null else fx_layer).add_child(lbl)
	lbl.global_position = pos + Vector2(-14, -10)

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(lbl, "position:y", lbl.position.y - 36, 0.9)
	tween.tween_property(lbl, "modulate:a", 0.0, 0.9)
	tween.chain().tween_callback(lbl.queue_free)


# pos: posición GLOBAL (no relativa a ningún contenedor) de la punta del pico,
# en el instante del picazo — ver _update_miner_bob(). Unos pedacitos chicos
# (colores de COAL_CHIP_COLORS) saltan hacia arriba/afuera y se desvanecen.
func _spawn_coal_chips(pos: Vector2) -> void:
	var chip_count := 3
	for i in range(chip_count):
		var chip := ColorRect.new()
		var chip_size: float = randf_range(3.0, 6.0)
		chip.size = Vector2(chip_size, chip_size)
		chip.color = COAL_CHIP_COLORS[randi() % COAL_CHIP_COLORS.size()]
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_layer.add_child(chip)
		chip.global_position = pos + Vector2(randf_range(-3.0, 3.0), randf_range(-3.0, 3.0))
		var dir := Vector2(randf_range(-1.0, 1.0), randf_range(-1.5, -0.4)).normalized()
		var dist: float = randf_range(14.0, 26.0)
		var target: Vector2 = chip.position + dir * dist

		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(chip, "position", target, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(chip, "modulate:a", 0.0, 0.35).set_delay(0.08)
		tween.chain().tween_callback(chip.queue_free)


# Fase 15 (parte 113) — chispitas de la polea del Ascensorista mientras el
# cable está en uso de verdad (automatizado) — a pedido del usuario, plan de
# inmersión de la mina. Mismo patrón que _spawn_coal_chips, colores e
# impulso distintos (blanco/amarillo brillante, salpican para los costados
# y hacia abajo, como fricción metal contra metal).
const ELEVATOR_SPARK_COLORS := [
	Color(1.0, 0.95, 0.75),
	Color(1.0, 0.82, 0.35),
]

func _spawn_elevator_sparks(pos: Vector2) -> void:
	var spark_count := 2
	for i in range(spark_count):
		var spark := ColorRect.new()
		var spark_size: float = randf_range(2.0, 4.0)
		spark.size = Vector2(spark_size, spark_size)
		spark.color = ELEVATOR_SPARK_COLORS[randi() % ELEVATOR_SPARK_COLORS.size()]
		spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_layer.add_child(spark)
		spark.global_position = pos + Vector2(randf_range(-2.0, 2.0), 0.0)
		var dir := Vector2(randf_range(-1.0, 1.0), randf_range(0.3, 1.0)).normalized()
		var dist: float = randf_range(8.0, 16.0)
		var target: Vector2 = spark.position + dir * dist

		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(spark, "position", target, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(spark, "modulate:a", 0.0, 0.22)
		tween.chain().tween_callback(spark.queue_free)


# Monedas saltando — ver COIN_PARTICLE_COLORS más arriba. Mismo patrón que
# _spawn_coal_chips (ColorRects chicos, saltan y se desvanecen), solo con
# otra paleta y un salto un poco más alto/lento para que se lea distinto
# ("plata", no "piedra").
func _spawn_coin_burst(pos: Vector2) -> void:
	var coin_count := 4
	for i in range(coin_count):
		var coin := ColorRect.new()
		var coin_size: float = randf_range(4.0, 7.0)
		coin.size = Vector2(coin_size, coin_size)
		coin.color = COIN_PARTICLE_COLORS[randi() % COIN_PARTICLE_COLORS.size()]
		coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fx_layer.add_child(coin)
		coin.global_position = pos + Vector2(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0))
		var dir := Vector2(randf_range(-0.8, 0.8), -1.0).normalized()
		var dist: float = randf_range(18.0, 34.0)
		var target: Vector2 = coin.position + dir * dist

		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(coin, "position", target, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(coin, "modulate:a", 0.0, 0.45).set_delay(0.12)
		tween.chain().tween_callback(coin.queue_free)


# Puñado de círculos grises expandiéndose y desvaneciéndose — ver
# DUST_PUFF_COLOR más arriba, llamado junto con _spawn_confetti al
# desbloquear un piso nuevo.
func _spawn_dust_puff(pos: Vector2) -> void:
	var puff_count := 4
	for i in range(puff_count):
		var puff := Panel.new()
		var puff_size: float = randf_range(10.0, 18.0)
		var puff_sb := StyleBoxFlat.new()
		puff_sb.bg_color = DUST_PUFF_COLOR
		puff_sb.corner_radius_top_left = int(puff_size / 2.0)
		puff_sb.corner_radius_top_right = int(puff_size / 2.0)
		puff_sb.corner_radius_bottom_left = int(puff_size / 2.0)
		puff_sb.corner_radius_bottom_right = int(puff_size / 2.0)
		puff.add_theme_stylebox_override("panel", puff_sb)
		puff.mouse_filter = Control.MOUSE_FILTER_IGNORE
		puff.size = Vector2(puff_size, puff_size)
		puff.pivot_offset = puff.size / 2.0
		puff.modulate.a = 0.5
		fx_layer.add_child(puff)
		puff.global_position = pos + Vector2(randf_range(-6.0, 6.0), randf_range(-6.0, 6.0)) - puff.size / 2.0
		var dir := Vector2(randf_range(-1.0, 1.0), randf_range(-0.6, 0.2)).normalized()
		var dist: float = randf_range(10.0, 20.0)
		var target: Vector2 = puff.position + dir * dist

		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(puff, "position", target, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(puff, "scale", Vector2(1.8, 1.8), 0.5)
		tween.tween_property(puff, "modulate:a", 0.0, 0.5)
		tween.chain().tween_callback(puff.queue_free)


# center: posición GLOBAL (normalmente el centro del popup de Nivel) donde
# explota el confetti — ver FLOOR_LEVEL_MILESTONES, llamado desde el botón
# "Subir nivel" cuando el Nivel nuevo cae justo en uno de esos hitos. Va en
# confetti_layer (por ENCIMA del popup, no en fx_layer) para que se vea
# mientras el popup sigue abierto, que es cuando pasa esta acción.
# layer: por defecto confetti_layer (dentro de popup_layer, para quedar por
# encima de un popup que sigue abierto). Algunas acciones (ej. prestigiar)
# cierran el popup en el mismo toque — confetti_layer se escondería con él,
# así que esos casos pasan fx_layer explícito (vive fuera de popup_layer).
func _spawn_confetti(center: Vector2, layer: Control = null) -> void:
	var target_layer: Control = layer if layer != null else confetti_layer
	if not is_instance_valid(target_layer):
		return
	for i in range(18):
		var piece := ColorRect.new()
		var piece_size := Vector2(randf_range(4.0, 7.0), randf_range(6.0, 10.0))
		piece.size = piece_size
		piece.pivot_offset = piece_size / 2.0
		piece.color = CONFETTI_COLORS[randi() % CONFETTI_COLORS.size()]
		piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
		target_layer.add_child(piece)
		piece.global_position = center + Vector2(randf_range(-12.0, 12.0), randf_range(-12.0, 12.0))
		var dir := Vector2(randf_range(-1.0, 1.0), randf_range(-1.6, -0.3)).normalized()
		var dist: float = randf_range(70.0, 150.0)
		var target: Vector2 = piece.global_position + dir * dist + Vector2(0.0, 70.0)
		var dur: float = randf_range(0.6, 1.0)

		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(piece, "global_position", target, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(piece, "rotation_degrees", randf_range(180.0, 720.0), dur)
		tween.tween_property(piece, "modulate:a", 0.0, dur * 0.6).set_delay(dur * 0.4)
		tween.chain().tween_callback(piece.queue_free)


# Franja fija de arriba (no scrollea): solo el HUD de Dinero. Antes esta
# franja seguía con una "escena de superficie" aparte (Ascensorista +
# Recolector cruzando a un almacén) — el usuario la reportó como un
# duplicado de lo que ya se ve en el Piso 0, arriba de todo DENTRO de la
# mina scrolleable (ver _build_floors_section/PISO_0_HEIGHT): dos escenas
# con los mismos personajes, una fija y otra adentro de la lista, como si
# fueran dos juegos superpuestos. Se saca esa escena de acá del todo.
func _build_top_bar() -> Control:
	var top_bar := Control.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.anchor_top = 0.0
	top_bar.anchor_bottom = 0.0
	# Antes tenía 20px de margen a cada lado — a pedido del usuario (lo vio
	# "centrado" y angosto en vez de ir de punta a punta como la barra de
	# abajo, ver bottom_bar_wrap): ahora llega al borde real de la pantalla,
	# igual que el fondo de la barra inferior. El padding visual del
	# contenido (texto/íconos) lo sigue dando `hud` más abajo, con su propio
	# offset interno.
	top_bar.offset_left = 0.0
	top_bar.offset_right = 0.0
	top_bar.offset_top = 0.0
	top_bar.offset_bottom = TOP_BAR_HEIGHT
	top_bar.clip_contents = true

	# Un velo semi-transparente (no un panel opaco) detrás del texto, sobre
	# un fondo oscuro liso — ya no hay escena de superficie debajo que
	# "asomar".
	var hud_bg := ColorRect.new()
	hud_bg.color = Color(0.106, 0.09, 0.075)
	hud_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	top_bar.add_child(hud_bg)
	var hud_scrim := ColorRect.new()
	hud_scrim.color = Color(0.06, 0.05, 0.04, 0.55)
	hud_scrim.anchor_right = 1.0
	hud_scrim.offset_bottom = TOP_BAR_HUD_HEIGHT
	top_bar.add_child(hud_scrim)

	# Antes `hud` era una sola fila (HBox) con el monto de Dinero, el texto de
	# ritmo ("toca cada..."/"X/seg (automático)") y los 3 íconos de acceso
	# rápido todos peleando el mismo ancho — con textos largos (el ritmo puede
	# llegar a "toca cada trabajador para producir") terminaban recortados de
	# forma casi ilegible (ver captura del usuario: "45.2:" en vez de "45.23K",
	# "toca cada" cortado a la mitad). Ahora son 2 filas: arriba el monto +
	# los 3 íconos, abajo el texto de ritmo solo, con TODO el ancho para él.
	var hud := VBoxContainer.new()
	hud.add_theme_constant_override("separation", 2)
	hud.anchor_right = 1.0
	hud.offset_left = 14.0
	hud.offset_right = -14.0
	hud.offset_top = 8.0
	hud.offset_bottom = TOP_BAR_HUD_HEIGHT - 8.0

	var hud_top_row := HBoxContainer.new()
	hud_top_row.add_theme_constant_override("separation", 12)
	hud.add_child(hud_top_row)

	# El ícono va en su propia fila (HBox) junto con el texto, no en el
	# money_label directo — un Label no tiene una propiedad "icon" como los
	# botones, así que se arma a mano con un TextureRect al lado.
	var money_row := HBoxContainer.new()
	money_row.add_theme_constant_override("separation", 6)
	money_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	money_icon = TextureRect.new()
	money_icon.texture = ICON_MONEY
	money_icon.custom_minimum_size = Vector2(22, 22)
	money_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	money_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	money_row.add_child(money_icon)
	money_label = Label.new()
	money_label.text = "0"
	money_label.add_theme_font_size_override("font_size", 20)
	money_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	money_label.clip_text = true
	money_row.add_child(money_label)
	hud_top_row.add_child(money_row)

	# Fase 16 (parte 120) — Nivel de cuenta del jugador (separado del Nivel
	# de cada piso/rol): una placa chica junto al Dinero, con el Nivel actual
	# — al tocarla, el popup completo con el título, la barra de XP y de
	# dónde sale (ver _open_account_level_popup).
	account_level_btn = Button.new()
	account_level_btn.icon = ICON_CROWN
	account_level_btn.text = Localization.t("account_level_badge") % 1
	account_level_btn.tooltip_text = Localization.t("tooltip_account_level")
	account_level_btn.pressed.connect(func(): _open_account_level_popup())
	hud_top_row.add_child(account_level_btn)

	# Íconos para abrir "Cambiar potenciador" de Minero y Ascensorista — antes
	# se abrían tocando directamente a los personajes en un "pozo" fijo aparte
	# (ver Fase 6 parte 30), que se sacó del todo porque duplicaba al
	# Ascensorista real (el del carril largo, ver _build_floors_section).
	var minero_btn := Button.new()
	minero_btn.icon = ICON_PICKAXE
	minero_btn.tooltip_text = Localization.t("tooltip_change_booster") % _role_display_name("minero")
	minero_btn.pressed.connect(func(): _open_minero_overview_popup())
	hud_top_row.add_child(minero_btn)

	ascensorista_btn = Button.new()
	# Antes usaba TEX_ASCENSORISTA (la cara del personaje) — el usuario lo
	# reportó como "duplicado" con el Ascensorista real que ya está siempre
	# visible en la escena de superficie, debajo — dos copias del mismo
	# personaje en pantalla. Mismo criterio que minero_btn (pico, no la cara
	# del Minero) y que "Entrar"/"Cambiar potenciador" en otros popups:
	# ÍCONO GENÉRICO de la acción, no el personaje (etapa 5 del plan de
	# mejoras visuales, BITACORA).
	#
	# Antes de esto, tocar este ícono en modo manual TOCABA (producía), y
	# recién abría el popup una vez automatizado — a pedido del usuario
	# (comparando con una captura de Idle Miner Tycoon): el estado completo
	# ("Nivel X/5 — modo manual") y el botón de trabajar/obtener potenciador
	# no deben vivir en la pantalla principal, tienen que estar siempre
	# adentro de un popup. Ahora este ícono SIEMPRE abre el popup (en
	# cualquier estado) — el toque rápido para producir en modo manual se
	# mudó al personaje mismo, en la escena de abajo (ver ascensorista_tap).
	ascensorista_btn.icon = ICON_SWAP
	ascensorista_btn.tooltip_text = Localization.t("tooltip_view_change_booster") % _role_display_name("ascensorista")
	ascensorista_btn.pressed.connect(func(): _open_role_popup("ascensorista"))
	hud_top_row.add_child(ascensorista_btn)

	var recolector_btn := Button.new()
	# Mismo criterio que ascensorista_btn de acá arriba — antes el Recolector
	# no tenía ningún ícono fijo en el HUD, su popup recién se podía abrir
	# tocándolo directamente (y solo una vez automatizado). Se agrega este
	# ícono para que sea simétrico con Minero/Ascensorista y siempre se
	# pueda abrir el popup, en cualquier estado.
	recolector_btn.icon = ICON_CRATE
	recolector_btn.tooltip_text = Localization.t("tooltip_view_change_booster") % _role_display_name("recolector")
	recolector_btn.pressed.connect(func(): _open_role_popup("recolector"))
	hud_top_row.add_child(recolector_btn)

	var almacen_btn := Button.new()
	almacen_btn.icon = ICON_BACKPACK
	almacen_btn.tooltip_text = Localization.t("tooltip_booster_stash")
	almacen_btn.pressed.connect(func(): _open_general_popup())
	hud_top_row.add_child(almacen_btn)

	# Fila de ritmo de producción — a pedido del usuario, comparando con el
	# juego de referencia ("Idle Cash 42.2/s" bien visible junto al Dinero):
	# antes era solo texto chico y grisáceo, igual de discreto en modo manual
	# que una vez automatizada toda la mina. Ahora, una vez automática, se ve
	# dorada y con su propio ícono — el mismo tratamiento visual que la
	# producción de cada piso (ver _build_floor_row) — para que sea igual de
	# protagonista que el número de Dinero de arriba.
	var rate_row := HBoxContainer.new()
	rate_row.add_theme_constant_override("separation", 4)
	rate_icon = TextureRect.new()
	rate_icon.texture = ICON_SPARKLE
	rate_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rate_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rate_icon.custom_minimum_size = Vector2(14, 14)
	rate_row.add_child(rate_icon)
	rate_label = Label.new()
	rate_label.text = "modo manual"
	rate_label.add_theme_font_size_override("font_size", 13)
	rate_label.modulate = Color(1, 1, 1, 0.75)
	rate_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rate_label.clip_text = true
	rate_row.add_child(rate_label)
	hud.add_child(rate_row)

	# Combo de toques manuales (ver GameManager.manual_combo_steps/
	# manual_combo_multiplier()) — solo visible mientras hay un combo activo,
	# se actualiza cada cuadro en _refresh_labels() igual que rate_label/
	# money_label (sin reconstruir nada, por eso puede vivir ahí).
	combo_label = Label.new()
	combo_label.add_theme_font_size_override("font_size", 13)
	combo_label.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
	combo_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	combo_label.clip_text = true
	combo_label.visible = false
	hud.add_child(combo_label)

	top_bar.add_child(hud)

	return top_bar


func _build_floors_section() -> Control:
	# Fase 16 (parte 124) — plan de inmersión, último ítem: paralaje. Un
	# envoltorio (Control libre, no VBox) con la capa de fondo PRIMERO (no
	# scrollea con el contenido — se mueve sola, más despacio, en
	# _update_parallax_background) y el ScrollContainer real encima — mismo
	# espacio total que antes (size_flags_vertical se mueve acá), sin romper
	# el layout general de `root`.
	var wrapper := Control.new()
	wrapper.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wrapper.clip_contents = true

	parallax_bg_layer = TextureRect.new()
	parallax_bg_layer.texture = TEX_FLOOR_CRACKS
	parallax_bg_layer.stretch_mode = TextureRect.STRETCH_TILE
	parallax_bg_layer.modulate = Color(1, 1, 1, 0.3)
	parallax_bg_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parallax_bg_layer.anchor_right = 1.0
	parallax_bg_layer.offset_bottom = PARALLAX_BG_HEIGHT
	wrapper.add_child(parallax_bg_layer)

	var scroll := ScrollContainer.new()
	floors_scroll = scroll
	# Antes tenía una altura fija (320px) — quedaba como una cajita chica de
	# mina con un hueco vacío grande debajo antes de la barra inferior. Ahora
	# se estira para ocupar TODO el alto que sobra dentro de `root` (el resto
	# son elementos de tamaño fijo: escena del pozo, paneles de rol si están
	# visibles) — así la mina llena la pantalla de punta a punta.
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED

	# Los 30 pisos entran siempre (ya no hace falta la "ventana" de rendimiento
	# que usábamos con 50) — así el carril del Ascensorista puede ocupar el
	# alto total de la mina de una sola vez, sin tener que sincronizarse con
	# el scroll a mano. El alto real (distinto según cuántos pisos estén
	# bloqueados) se ajusta en _refresh_floors(), acá arranca con un valor
	# cualquiera que se corrige enseguida.
	floors_stack = Control.new()
	floors_stack.custom_minimum_size = Vector2(0, PISO_0_HEIGHT + GameManager.NUM_FLOORS * ROW_HEIGHT)
	# ¡ACÁ estaba el bug real de "la mina se ve vacía/gris"! Sin este
	# size_flags, el ScrollContainer le daba a floors_stack su ANCHO mínimo
	# (0, porque custom_minimum_size.x quedó en 0 arriba) en vez de estirarlo
	# a lo ancho de la pantalla — y como floors_container y cada fila de piso
	# usan anclas ("full rect") relativas a este padre, TODO heredaba ancho 0.
	# El fondo ilustrado de la mina (un TextureRect anclado) se volvía
	# literalmente invisible (0px de ancho); el Minero y el cajón seguían
	# viéndose porque usan .position fija en píxeles, no anclas — por eso
	# solo se veían esos dos sueltos sobre gris. Confirmado depurando el
	# juego real localmente (Godot + Xvfb) e imprimiendo los tamaños en
	# tiempo real, no adivinando por captura de pantalla.
	floors_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(floors_stack)

	# Piso 0: el Recolector y el almacén, ANTES del Piso 1 — primer hijo de
	# floors_stack (no de floors_container, que se vacía y reconstruye en
	# cada _refresh_floors()) para que collector_sprite sobreviva entre
	# refrescos igual que elevator_sprite (ver rail_layer, más abajo):
	# si se recreara cada vez, cualquier tween en curso sobre ese nodo se
	# cortaría a mitad de camino. Responde al pedido del usuario de que
	# Ascensorista+Recolector+Mineros se vean como UN SOLO cuadro, con el
	# Ascensorista real arrancando y volviendo siempre acá, en vez de la
	# escena de superficie aparte (fija, fuera de la mina) que había antes.
	var piso0_layer := Control.new()
	piso0_layer.anchor_right = 1.0
	piso0_layer.offset_bottom = PISO_0_HEIGHT
	floors_stack.add_child(piso0_layer)

	var piso0_bg := TextureRect.new()
	piso0_bg.texture = ROLE_PANEL_BG["recolector"]
	piso0_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	piso0_bg.stretch_mode = TextureRect.STRETCH_SCALE
	piso0_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	piso0_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piso0_layer.add_child(piso0_bg)

	# Valla de madera junto al camino del Recolector — plan de 100+ mejoras,
	# categoría C (con arte nuevo). Corre a la altura del piso, desde el
	# borde izquierdo hasta justo antes del almacén (que arranca ~x=316 en
	# exterior_panel_bg.svg), sin tapar a los personajes porque se agrega
	# ANTES que ellos en piso0_layer.
	var surface_fence := TextureRect.new()
	surface_fence.texture = TEX_SURFACE_FENCE
	surface_fence.stretch_mode = TextureRect.STRETCH_SCALE
	surface_fence.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	surface_fence.mouse_filter = Control.MOUSE_FILTER_IGNORE
	surface_fence.position = Vector2(0, PISO_0_HEIGHT - 44.0)
	surface_fence.custom_minimum_size = Vector2(COLLECTOR_START_X + COLLECTOR_TRACK_WIDTH - 50.0, 28.0)
	surface_fence.size = surface_fence.custom_minimum_size
	piso0_layer.add_child(surface_fence)

	# Luz cálida de la ventana del almacén, pulsando suave — a pedido del
	# usuario (plan de 100+ mejoras, categoría E). Posicionada como FRACCIÓN
	# del ancho/alto (coincide con la ventana oscura del propio
	# exterior_panel_bg.svg, x:324-346 e y:82-100 de su viewBox 400x180), no
	# en píxeles fijos, para que seguir alineada aunque cambie el ancho real
	# de pantalla.
	var warehouse_glow := ColorRect.new()
	warehouse_glow.color = Color(1.0, 0.82, 0.4, 0.55)
	warehouse_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	warehouse_glow.anchor_left = 324.0 / 400.0
	warehouse_glow.anchor_right = 346.0 / 400.0
	warehouse_glow.anchor_top = 82.0 / 180.0
	warehouse_glow.anchor_bottom = 100.0 / 180.0
	piso0_layer.add_child(warehouse_glow)
	var glow_tw := create_tween()
	glow_tw.set_loops()
	glow_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	glow_tw.tween_property(warehouse_glow, "color:a", 0.25, 1.4)
	glow_tw.tween_property(warehouse_glow, "color:a", 0.55, 1.4)

	# Insignia de Nivel del Ascensorista, sobre su posición de reposo (ver
	# ELEVATOR_HOME_POSITION más abajo) — el personaje en sí es el
	# elevator_sprite real (ver rail_layer), no un ícono aparte: mientras
	# está en modo manual no se mueve de acá, así que no hace falta que la
	# insignia lo siga.
	var ascensorista_badge := Label.new()
	ascensorista_badge.add_theme_font_size_override("font_size", 11)
	ascensorista_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ascensorista_badge.position = Vector2(0, 4)
	ascensorista_badge.size = Vector2(66, 14)
	piso0_layer.add_child(ascensorista_badge)
	role_level_badges["ascensorista"] = ascensorista_badge

	top_bar_crate_icon = TextureRect.new()
	top_bar_crate_icon.texture = ICON_CRATE
	top_bar_crate_icon.custom_minimum_size = Vector2(22, 22)
	top_bar_crate_icon.pivot_offset = Vector2(11, 11)
	top_bar_crate_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	top_bar_crate_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	top_bar_crate_icon.position = Vector2(20, PISO_0_HEIGHT - 62.0)
	piso0_layer.add_child(top_bar_crate_icon)

	# El Recolector cruza de izquierda (donde recibe) a derecha (el almacén,
	# ver COLLECTOR_START_X/TRACK_WIDTH más arriba).
	var recolector_badge := Label.new()
	recolector_badge.add_theme_font_size_override("font_size", 11)
	recolector_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	recolector_badge.position = Vector2(COLLECTOR_START_X - 8, PISO_0_HEIGHT - COLLECTOR_SPRITE_SIZE.y - 40)
	recolector_badge.size = Vector2(COLLECTOR_SPRITE_SIZE.x + 16, 14)
	piso0_layer.add_child(recolector_badge)
	role_level_badges["recolector"] = recolector_badge

	collector_sprite = TextureRect.new()
	collector_sprite.texture = TEX_RECOLECTOR
	collector_sprite.custom_minimum_size = COLLECTOR_SPRITE_SIZE
	collector_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	collector_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	collector_sprite.position = Vector2(COLLECTOR_START_X, PISO_0_HEIGHT - COLLECTOR_SPRITE_SIZE.y - 24)
	# Fase 13 (parte 111) — a pedido del usuario: "una nube negrita que no
	# permite que se vea realista la caminata" del Almacenero. Causa: la
	# sombra era HIJA de collector_sprite (ver _add_ground_shadow), así que
	# heredaba también el rebote vertical de sus "pisadas" (ver
	# _collector_pass/_play_manual_collector_hop) — subía y bajaba pegada al
	# personaje en vez de quedarse quieta en el piso, como una sombra de
	# verdad. Ahora es HERMANA (mismo padre, agregada ANTES para quedar
	# detrás) y solo sigue la X del personaje (ver _process), nunca su Y.
	collector_shadow = _build_ground_shadow_node(COLLECTOR_SPRITE_SIZE, 0.85)
	collector_shadow.position = Vector2(
		collector_sprite.position.x + (COLLECTOR_SPRITE_SIZE.x - collector_shadow.custom_minimum_size.x) / 2.0,
		collector_sprite.position.y + COLLECTOR_SPRITE_SIZE.y - collector_shadow.custom_minimum_size.y * 0.65,
	)
	piso0_layer.add_child(collector_shadow)
	piso0_layer.add_child(collector_sprite)

	elevator_status_label = Label.new()
	elevator_status_label.text = "Piso 1/%d" % GameManager.NUM_FLOORS
	elevator_status_label.add_theme_font_size_override("font_size", 12)
	elevator_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	elevator_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elevator_status_label.position = Vector2(0, PISO_0_HEIGHT - 28)
	elevator_status_label.size = Vector2(70, 24)
	piso0_layer.add_child(elevator_status_label)

	# Zona tocable del Ascensorista (izquierda, angosta) — separada de la
	# del Recolector (el resto) por el mismo motivo de siempre: antes, con
	# una sola zona a todo lo ancho, tocar al Ascensorista terminaba
	# produciendo del Recolector.
	var ascensorista_tap := _make_tap_zone(func(): _on_role_icon_pressed("ascensorista", elevator_sprite))
	ascensorista_tap.anchor_left = 0.0
	ascensorista_tap.anchor_right = 0.0
	ascensorista_tap.anchor_top = 0.0
	ascensorista_tap.anchor_bottom = 0.0
	ascensorista_tap.offset_right = 70.0
	ascensorista_tap.offset_bottom = PISO_0_HEIGHT
	piso0_layer.add_child(ascensorista_tap)

	var recolector_tap := _make_tap_zone(func(): _on_role_icon_pressed("recolector", collector_sprite))
	recolector_tap.anchor_left = 0.0
	recolector_tap.anchor_right = 1.0
	recolector_tap.anchor_top = 0.0
	recolector_tap.anchor_bottom = 0.0
	recolector_tap.offset_left = 70.0
	recolector_tap.offset_bottom = PISO_0_HEIGHT
	piso0_layer.add_child(recolector_tap)

	# Espacio vacío "de persona" físico del Ascensorista — a pedido del
	# usuario, "arriba del ascensor". Lo más arriba posible DENTRO de
	# piso0_layer, pero no en y=0: ahí arriba, fijos sobre TODA la pantalla
	# (no scrollean con la mina), están no_ads_badge/daily_chest_btn/
	# floor_nav_up/floor_nav_down/recompensas_btn (ver más arriba
	# en _build_ui, "TOP_BAR_HEIGHT + 8" hasta "+ 8 + 46") — un espacio puesto
	# ahí quedaría tapado por esos íconos (encontrado comparando screenshots:
	# hasta la propia insignia de Nivel del Ascensorista, que vive en ese
	# mismo rincón, termina detrás de ellos). Por eso baja lo justo para
	# quedar DEBAJO de esa franja fija, a la derecha del pozo (no choca con el
	# propio Ascensorista, que ocupa x 4-62). Se agrega DESPUÉS de
	# ascensorista_tap para que, al estar encima en el árbol, reciba el toque
	# él solo en su propio rectángulo chico, sin que la zona tocable grande se
	# lo robe.
	# `flat = true` no alcanza solo (ver nota igual en
	# _build_potenciador_slot_icon): el Theme global le agrega 14px de margen
	# de contenido a cada lado pensados para botones de texto, que en un
	# ícono de 36x36 lo dejaban casi invisible — StyleBoxEmpty sin márgenes
	# en los 2 nuevos botones de acá abajo.
	var no_margin_slot_sb := StyleBoxEmpty.new()

	ascensorista_slot_btn = Button.new()
	ascensorista_slot_btn.custom_minimum_size = Vector2(36, 36)
	ascensorista_slot_btn.icon = ICON_EMPTY_SLOT
	ascensorista_slot_btn.flat = true
	ascensorista_slot_btn.add_theme_stylebox_override("normal", no_margin_slot_sb)
	ascensorista_slot_btn.add_theme_stylebox_override("hover", no_margin_slot_sb)
	ascensorista_slot_btn.add_theme_stylebox_override("pressed", no_margin_slot_sb)
	ascensorista_slot_btn.add_theme_stylebox_override("focus", no_margin_slot_sb)
	ascensorista_slot_btn.expand_icon = true
	ascensorista_slot_btn.add_theme_constant_override("icon_max_width", 30)
	ascensorista_slot_btn.position = Vector2(ELEVATOR_SHAFT_WIDTH + 6.0, 46.0)
	ascensorista_slot_btn.pressed.connect(func(): _on_role_potenciador_slot_pressed("ascensorista"))
	piso0_layer.add_child(ascensorista_slot_btn)

	# Espacio vacío "de persona" físico del Recolector — a pedido del usuario,
	# "al costado de la entradita del almacén": justo pasando el final de su
	# carril (COLLECTOR_START_X + COLLECTOR_TRACK_WIDTH), a la misma altura
	# que camina.
	recolector_slot_btn = Button.new()
	recolector_slot_btn.custom_minimum_size = Vector2(36, 36)
	recolector_slot_btn.icon = ICON_EMPTY_SLOT
	recolector_slot_btn.flat = true
	recolector_slot_btn.add_theme_stylebox_override("normal", no_margin_slot_sb)
	recolector_slot_btn.add_theme_stylebox_override("hover", no_margin_slot_sb)
	recolector_slot_btn.add_theme_stylebox_override("pressed", no_margin_slot_sb)
	recolector_slot_btn.add_theme_stylebox_override("focus", no_margin_slot_sb)
	recolector_slot_btn.expand_icon = true
	recolector_slot_btn.add_theme_constant_override("icon_max_width", 30)
	recolector_slot_btn.position = Vector2(COLLECTOR_START_X + COLLECTOR_TRACK_WIDTH + 8.0, PISO_0_HEIGHT - COLLECTOR_SPRITE_SIZE.y - 24.0 + 14.0)
	recolector_slot_btn.pressed.connect(func(): _on_role_potenciador_slot_pressed("recolector"))
	piso0_layer.add_child(recolector_slot_btn)

	floors_container = VBoxContainer.new()
	floors_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	floors_container.add_theme_constant_override("separation", 0)
	floors_stack.add_child(floors_container)

	var rail_layer := Control.new()
	rail_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	rail_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	floors_stack.add_child(rail_layer)

	# Pozo con vigas, detrás de todo lo demás del riel — se reconstruye en
	# cada _refresh_floors (ver _rebuild_elevator_shaft_bg), así que empieza
	# vacío acá y no en _build_floor_row-time.
	shaft_bg_layer = Control.new()
	shaft_bg_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rail_layer.add_child(shaft_bg_layer)

	# Cable de la jaula: un extremo fijo arriba del pozo (el malacate/polea en
	# la superficie), el otro sigue al Ascensorista cuadro a cuadro (ver
	# _update_elevator_cable, llamado desde _process) — por eso vive acá,
	# persistente, y no se reconstruye con el resto de la fila.
	elevator_cable = Line2D.new()
	elevator_cable.width = 3.0
	elevator_cable.default_color = Color(0.2, 0.17, 0.14, 0.9)
	elevator_cable.points = PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
	rail_layer.add_child(elevator_cable)

	elevator_cable_braid = Line2D.new()
	elevator_cable_braid.width = 1.2
	elevator_cable_braid.default_color = Color(0.42, 0.37, 0.30, 0.65)
	elevator_cable_braid.points = PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
	rail_layer.add_child(elevator_cable_braid)

	var winch := Panel.new()
	var winch_sb := StyleBoxFlat.new()
	winch_sb.bg_color = Color(0.165, 0.137, 0.106)
	winch_sb.corner_radius_top_left = 7
	winch_sb.corner_radius_top_right = 7
	winch_sb.corner_radius_bottom_left = 7
	winch_sb.corner_radius_bottom_right = 7
	winch_sb.border_width_left = 2
	winch_sb.border_width_right = 2
	winch_sb.border_width_top = 2
	winch_sb.border_width_bottom = 2
	winch_sb.border_color = Color(0.08, 0.07, 0.05)
	winch.add_theme_stylebox_override("panel", winch_sb)
	winch.position = Vector2(ELEVATOR_SHAFT_WIDTH / 2.0 - 14.0, -4.0)
	winch.size = Vector2(28, 16)
	rail_layer.add_child(winch)

	elevator_sprite = TextureRect.new()
	elevator_sprite.texture = TEX_ASCENSORISTA
	elevator_sprite.custom_minimum_size = ELEVATOR_SPRITE_SIZE
	elevator_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	elevator_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	elevator_sprite.position = ELEVATOR_HOME_POSITION
	rail_layer.add_child(elevator_sprite)
	_add_ground_shadow(elevator_sprite, 0.7)

	# Jaula alrededor del Ascensorista — hija del sprite (ver TEX_ELEVATOR_CAGE),
	# centrada con un margen por fuera de su tamaño real.
	var cage := TextureRect.new()
	cage.texture = TEX_ELEVATOR_CAGE
	cage.custom_minimum_size = Vector2(74, 86)
	cage.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cage.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cage.position = Vector2((ELEVATOR_SPRITE_SIZE.x - 74.0) / 2.0, (ELEVATOR_SPRITE_SIZE.y - 86.0) / 2.0)
	cage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	elevator_sprite.add_child(cage)

	# Farol colgado adentro de la jaula — arte nuevo (plan de 100+ mejoras,
	# categoría D), hijo de `cage` para colgar siempre del mismo punto del
	# techo sin importar cómo se mueva el Ascensorista. Pulso de brillo
	# infinito de verdad: `cage` es parte de `elevator_sprite`, que es
	# persistente (nunca se libera durante una partida), a diferencia de los
	# nodos reconstruibles de floors_container (ver fx_tw/claim_tw y
	# BITACORA parte 78 para el motivo de por qué esos SÍ necesitan
	# set_loops(500) en vez de infinito).
	var lantern := TextureRect.new()
	lantern.texture = TEX_CAGE_LANTERN
	lantern.custom_minimum_size = Vector2(16, 22)
	lantern.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lantern.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lantern.position = Vector2(29, 9)
	lantern.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cage.add_child(lantern)
	var lantern_tw := create_tween()
	lantern_tw.set_loops()
	lantern_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lantern_tw.tween_property(lantern, "modulate", Color(1.3, 1.1, 0.75), 0.9)
	lantern_tw.tween_property(lantern, "modulate", Color(1.0, 1.0, 1.0), 0.9)

	wrapper.add_child(scroll)
	return wrapper


# Actualización liviana: solo cambia texto/estado de botones que ya existen
# (nunca crea ni destruye nodos), así que es segura de llamar en cada frame
# sin arriesgar que se pierda un clic en curso.
func _refresh_labels() -> void:
	money_label.text = GameManager.format_number(GameManager.money)
	account_level_btn.text = Localization.t("account_level_badge") % GameManager.account_level()
	# Prestigio ya no muestra el número de Cristales en el botón (ahora es
	# solo el ícono) — queda en el tooltip, y de forma completa adentro del
	# popup al tocarlo.
	prestige_btn.tooltip_text = "Prestigio (%s Cristales)" % GameManager.format_number(GameManager.crystals)
	# "Mina" también pasó a ser solo ícono — el nombre de la mina activa
	# queda en el tooltip (antes decía "Mina: Carbón" en el propio botón).
	mine_btn.tooltip_text = Localization.t("tooltip_mine_prefix") % Localization.t(GameManager.MINES[GameManager.current_mine]["material"])

	# Combo de toques manuales: solo se muestra mientras está activo (pasos >
	# 0) — se apaga solo cuando GameManager lo vence por inactividad (ver
	# GameManager._decay_manual_combo_if_expired(), llamado en su propio
	# _process()), sin que Main.gd tenga que manejar ningún timer propio acá.
	if GameManager.manual_combo_steps > 0:
		combo_label.visible = true
		# Fase 12 (parte 109): el emoji 🔥 se veía como un cuadradito roto acá
		# (fuente sin glifos de emoji a color) — sacado, igual que el resto de
		# los casos encontrados en la misma revisión (ver BITACORA).
		combo_label.text = "Combo x%d — producción +%d%%" % [
			GameManager.manual_combo_steps,
			int(round((GameManager.manual_combo_multiplier() - 1.0) * 100.0)),
		]
	else:
		combo_label.visible = false

	if GameManager.roles["ascensorista"].get("automated", false):
		# Antes decía "Piso X/30 bajando ↓" completo — no entraba en una
		# línea dentro del ancho angosto del pozo (Piso 0, ver
		# _build_floors_section) y se cortaba a la mitad. Acortado a lo
		# esencial, que ya entra solo.
		elevator_status_label.text = "%d/%d %s" % [
			_elevator_display_floor,
			GameManager.NUM_FLOORS,
			"↓" if _elevator_going_down else "↑",
		]
	else:
		elevator_status_label.text = "manual"

	if GameManager.is_fully_automatic():
		var rate: float = GameManager.estimated_rate_per_second()
		rate_label.text = Localization.t("topbar_rate_auto") % GameManager.format_number(rate)
		rate_label.add_theme_font_size_override("font_size", 16)
		rate_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
		rate_label.modulate = Color(1, 1, 1, 1)
		rate_icon.visible = true
	else:
		rate_label.text = Localization.t("topbar_rate_manual")
		rate_label.add_theme_font_size_override("font_size", 13)
		rate_label.remove_theme_color_override("font_color")
		rate_label.modulate = Color(1, 1, 1, 0.75)
		rate_icon.visible = false

	# Con "sin anuncios" comprado (o PREMIUM activo, que ya lo incluye) no
	# tiene sentido seguir ofreciendo ver un anuncio — se saca el botón
	# entero en vez de dejarlo ahí sin efecto.
	ad_boost_button.visible = not GameManager.ads_are_removed()
	if GameManager.ad_boost_active:
		ad_boost_button.text = "¡Activo!"
		ad_boost_button.tooltip_text = "x2 activo (%s restantes)" % GameManager.format_seconds(GameManager.ad_boost_seconds_left)
		ad_boost_button.disabled = true
	else:
		ad_boost_button.text = "Potenciar"
		ad_boost_button.tooltip_text = "Ver anuncio (simulado): x2 ganancia 30 min"
		ad_boost_button.disabled = false

	# El "fueguito" recién aparece con los 5 Continentes desbloqueados — hasta
	# entonces ni se muestra (no tiene sentido mostrar un botón que todavía no
	# se puede usar, y menos explicar por qué en este punto del juego).
	mega_boost_button.visible = not GameManager.ads_are_removed() and GameManager.all_continents_unlocked()
	if GameManager.mega_boost_active:
		mega_boost_button.text = "¡Activo!"
		mega_boost_button.tooltip_text = "x2 activo (%s restantes) — se suma al de Potenciar" % GameManager.format_seconds(GameManager.mega_boost_seconds_left)
		mega_boost_button.disabled = true
	else:
		mega_boost_button.text = "Fueguito"
		mega_boost_button.tooltip_text = "Ver anuncio (simulado): x2 ganancia en TODOS los continentes, 30 min"
		mega_boost_button.disabled = false

	# Con la compra ya hecha no queda nada que ofrecer — se esconde la
	# insignia en vez de dejarla ahí sin sentido (antes el botón de texto
	# completo cambiaba a "Anuncios desactivados"; una insignia chica que ya
	# no aplica es mejor sacarla del medio).
	no_ads_badge.visible = not GameManager.ads_are_removed()

	# Fase 15 (parte 113): el mismo ícono/popup del cofre diario ahora también
	# tiene la Racha de regreso adentro (ver _fill_daily_chest_popup) — el
	# puntito avisa si hay CUALQUIERA de los 2 para reclamar, no solo el cofre.
	if GameManager.can_claim_daily_chest() or GameManager.can_claim_login_streak():
		daily_chest_badge_dot.visible = true
		daily_chest_btn.tooltip_text = "Cofre diario — ¡listo para abrir!"
	else:
		daily_chest_badge_dot.visible = false
		daily_chest_btn.tooltip_text = "Cofre diario — volvé en %s" % _format_offline_duration(GameManager.daily_chest_seconds_left())

	# Fase 14 (parte 111): un solo puntito para "Recompensas" (antes 2
	# separados, uno por ícono) — se prende si hay una misión diaria lista
	# para reclamar O el giro gratis de la Rueda listo.
	var any_mission_claimable := false
	for m in GameManager.DAILY_MISSIONS:
		if GameManager.can_claim_daily_mission(m["id"]):
			any_mission_claimable = true
			break
	recompensas_badge_dot.visible = any_mission_claimable or GameManager.can_spin_wheel_free()

	continents_badge_dot.visible = GameManager.has_any_pending_mine_offline_earnings()
	continents_button.tooltip_text = Localization.t("tooltip_continents")
	if continents_badge_dot.visible:
		continents_button.tooltip_text = Localization.t("tooltip_continents_pending") % GameManager.format_number(GameManager.total_pending_mine_offline_earnings())

	# Fase 11 (parte 108)/Fase 14 (parte 111): puntitos de "todavía no abriste
	# esto" — Tienda reemplaza a los 3 que tenían PREMIUM/Skins/Mascota por
	# separado.
	prestige_discovery_dot.visible = not GameManager.feature_discovered.get("prestige", true)
	mine_discovery_dot.visible = not GameManager.feature_discovered.get("mine", true)
	tienda_discovery_dot.visible = not GameManager.feature_discovered.get("tienda", true)

	# Bonificación por anuncio — chequeado acá (cada frame, como el resto de
	# _refresh_labels) porque GameManager NO emite state_changed en su tick
	# (ver _tick_ad_bonus), igual que la producción pasiva. Un "pop" chico de
	# escala la primera vez que aparece, para que se note (no cada frame que
	# sigue visible, sino solo en la transición oculto→visible).
	ad_bonus_btn.visible = GameManager.ad_bonus_available
	if GameManager.ad_bonus_available and not _ad_bonus_was_visible:
		ad_bonus_btn.scale = Vector2(0.6, 0.6)
		ad_bonus_btn.pivot_offset = ad_bonus_btn.size / 2.0
		var pop_tween := create_tween()
		pop_tween.set_trans(Tween.TRANS_BACK)
		pop_tween.set_ease(Tween.EASE_OUT)
		pop_tween.tween_property(ad_bonus_btn, "scale", Vector2.ONE, 0.3)
	_ad_bonus_was_visible = GameManager.ad_bonus_available

	# "Insignia PREMIUM" (uno de los 4 beneficios prometidos en el popup): un
	# resplandor dorado en el ícono de Tienda de la barra de abajo mientras
	# esté activo, para que se note de un vistazo que la suscripción está
	# funcionando (antes era en el ícono de PREMIUM, que ahora vive adentro
	# de Tienda).
	if GameManager.premium_active:
		tienda_btn.modulate = Color(1.0, 0.85, 0.35)
		tienda_btn.tooltip_text = "PREMIUM activo"
	else:
		tienda_btn.modulate = Color(1, 1, 1)
		tienda_btn.tooltip_text = Localization.t("tooltip_tienda")


# Actualización pesada: reconstruye las listas (pisos, panel de roles). Solo se
# llama ante una acción real del jugador (señal state_changed) o, como
# respaldo, una vez por segundo desde _process() — nunca en cada frame.
# El popup (si está abierto) NO se toca acá a propósito, por la misma razón:
# reconstruirlo cada 1 seg podría romper un clic en curso dentro de él.
func _refresh_ui() -> void:
	_refresh_labels()
	_refresh_role_badges()
	_refresh_role_potenciador_slots()
	_refresh_equipped_skins()
	_refresh_floors()


# collector_sprite/elevator_sprite viven en piso0_layer/rail_layer, que son
# PERSISTENTES (no se reconstruyen en cada _refresh_floors, a propósito,
# para no cortar sus Tweens en curso) — así que un cambio de skin no les
# llega solo con que _build_floor_row los vuelva a crear (eso sí pasa
# automático para los Mineros, que si viven adentro de floors_container).
# Esta función los actualiza directo, sin reconstruir nada más.
func _refresh_equipped_skins() -> void:
	if is_instance_valid(collector_sprite):
		collector_sprite.texture = _current_role_texture("recolector")
	if is_instance_valid(elevator_sprite):
		elevator_sprite.texture = _current_role_texture("ascensorista")


func _active_buffs_summary() -> String:
	var parts: Array = []
	var display_names := {
		"descuento": Localization.t("buff_descuento"),
		"velocidad": Localization.t("buff_velocidad"),
		"efecto_minero": Localization.t("buff_efecto_minero"),
		"efecto_ascensorista": Localization.t("buff_efecto_ascensorista"),
		"efecto_recolector": Localization.t("buff_efecto_recolector"),
	}
	for key in ["descuento", "velocidad", "efecto_minero", "efecto_ascensorista", "efecto_recolector"]:
		var buff: Dictionary = GameManager.active_buffs[key]
		if buff["active"]:
			parts.append("%s +%d%% (%s)" % [display_names[key], int(buff["pct"]), GameManager.format_seconds(buff["seconds_left"])])
	if parts.is_empty():
		return ""
	return Localization.t("active_buffs_prefix") + " · ".join(parts)


# Igual que _active_buffs_summary(), pero solo con lo que aplica a un rol
# puntual (los globales — Descuento/Velocidad — más el Efecto de ese rol si
# está activo) — para mostrar adentro del popup de ese piso/rol en vez de
# arriba de todo (ver _fill_install_popup).
func _role_relevant_buffs_text(role_name: String) -> String:
	var parts: Array = []
	var display_names := {
		"descuento": Localization.t("buff_descuento"),
		"velocidad": Localization.t("buff_velocidad"),
		"efecto_minero": Localization.t("buff_efecto_minero"),
		"efecto_ascensorista": Localization.t("buff_efecto_ascensorista"),
		"efecto_recolector": Localization.t("buff_efecto_recolector"),
	}
	for key in ["descuento", "velocidad", "efecto_%s" % role_name]:
		var buff: Dictionary = GameManager.active_buffs[key]
		if buff["active"]:
			parts.append("%s +%d%% (%s)" % [display_names[key], int(buff["pct"]), GameManager.format_seconds(buff["seconds_left"])])
	if parts.is_empty():
		return ""
	return Localization.t("active_buffs_prefix_role") + " · ".join(parts)


# Texto de estado del Minero ("X/Y pisos automatizados..."). Antes vivía
# siempre visible en el panel de arriba; ahora solo se muestra adentro del
# popup de "Cambiar potenciador" de cada piso (ver _fill_install_popup) — acá
# queda como una sola función para no repetir el cálculo en los dos lugares.
func _minero_status_text() -> String:
	var unlocked_count := 0
	var automated_count := 0
	for f in GameManager.floors:
		if f["unlocked"]:
			unlocked_count += 1
			if f.get("automated", false):
				automated_count += 1
	return "%d/%d pisos automatizados — toca un piso para trabajarlo" % [automated_count, unlocked_count]


# Texto "Automático — <potenciador>" de Ascensorista/Recolector, una vez
# automatizados — vive solo adentro del popup de "Cambiar potenciador" de
# ese rol (ver _role_status_text y _fill_install_popup, que comparten esta
# misma función para no repetir el texto en los 2 lugares).
func _role_automated_status_text(role_name: String) -> String:
	var pot = GameManager.roles[role_name].get("potenciador")
	if pot == null:
		return "Automático — sin potenciador instalado"
	return "Automático — %s" % GameManager.potenciador_label(pot)


# Texto de estado de Ascensorista/Recolector que sirve para los dos casos
# (automático o todavía manual) — a diferencia de _role_automated_status_text,
# que asumía que siempre ya estaba automatizado. Ese supuesto era falso: el
# popup de "Cambiar potenciador" (_fill_install_popup) se abre también
# tocando el ícono del Ascensorista en el HUD, o el Recolector, ANTES de
# automatizarlos — y ahí terminaba mostrando "Automático — sin potenciador
# instalado" para un rol que en realidad seguía en modo manual, lo cual hacía
# parecer que el juego estaba roto (bug real reportado por el usuario).
func _role_status_text(role_name: String) -> String:
	var role: Dictionary = GameManager.roles[role_name]
	if role.get("automated", false):
		return _role_automated_status_text(role_name)
	# A pedido del usuario: el espacio de potenciador ya NO depende de tocar
	# un número fijo de veces — depende del Nivel real del rol (el mismo
	# sistema 1-1000 que ya suben con Dinero). Hasta que llegue al Nivel
	# necesario, se sigue trabajando a mano (tap_role()/tocar el personaje).
	var level: int = int(role.get("level", 1))
	var required: int = GameManager.ROLE_POTENCIADOR_LEVEL_REQUIRED
	if GameManager.role_potenciador_slot_unlocked(role_name):
		return "¡Ya podés colocar su potenciador! Tocá el espacio vacío para activarlo."
	return "Nivel %d/%d para automatizar — hasta entonces, tocá \"Trabajar\" acá abajo, o directamente al personaje en la escena de arriba." % [level, required]


# Insignia chica de "Nivel X/5" sobre el personaje en la escena de
# superficie — a pedido del usuario (comparando con Idle Miner Tycoon): el
# estado completo y el botón de trabajar/obtener potenciador NO van en la
# pantalla principal, solo este número, igual de discreto que el "Level 70"
# flotante de la referencia. El resto vive en el popup de "Cambiar
# potenciador" (_fill_install_popup), que ahora se puede abrir en cualquier
# momento desde el ícono del HUD correspondiente (antes solo una vez
# automatizado).
func _refresh_role_badges() -> void:
	for role_name in SINGLE_ROLE_ORDER:
		var badge: Label = role_level_badges.get(role_name)
		if not is_instance_valid(badge):
			continue
		var role: Dictionary = GameManager.roles[role_name]
		if role.get("automated", false):
			badge.visible = false
			continue
		badge.visible = true
		var level: int = int(role.get("level", 1))
		var required: int = GameManager.ROLE_POTENCIADOR_LEVEL_REQUIRED
		badge.text = "¡Listo!" if GameManager.role_potenciador_slot_unlocked(role_name) else "Nivel %d/%d" % [level, required]


# Estado (ícono/opacidad/tooltip/pulso) de ascensorista_slot_btn/
# recolector_slot_btn, los espacios vacíos "de persona" físicos del
# Ascensorista/Recolector en la propia escena (ver _build_ui) — a diferencia
# de los del Minero (que viven adentro de cada fila de piso, reconstruida en
# cada _refresh_floors), estos 2 botones son persistentes, así que acá solo
# se los actualiza en el lugar, nunca se recrean.
func _refresh_role_potenciador_slots() -> void:
	for role_name in SINGLE_ROLE_ORDER:
		var slot_btn: Button = ascensorista_slot_btn if role_name == "ascensorista" else recolector_slot_btn
		if not is_instance_valid(slot_btn):
			continue
		var role: Dictionary = GameManager.roles[role_name]
		var installed = role.get("potenciador")
		var level: int = int(role.get("level", 1))
		var required: int = GameManager.ROLE_POTENCIADOR_LEVEL_REQUIRED
		var unlocked: bool = GameManager.role_potenciador_slot_unlocked(role_name)
		var should_pulse: bool = installed == null and unlocked
		if installed != null and typeof(installed) == TYPE_DICTIONARY:
			slot_btn.icon = _icon_for_potenciador(installed)
			slot_btn.modulate = Color(1, 1, 1, 1)
			slot_btn.tooltip_text = Localization.t("potenciador_installed_tooltip")
		elif unlocked:
			slot_btn.icon = ICON_EMPTY_SLOT
			slot_btn.modulate = Color(1, 1, 1, 1)
			slot_btn.tooltip_text = Localization.t("get_booster")
		else:
			slot_btn.icon = ICON_EMPTY_SLOT
			slot_btn.modulate = Color(1, 1, 1, 0.35)
			slot_btn.tooltip_text = Localization.t("potenciador_locked_tooltip") % [level, required]

		var existing_tween: Tween = role_slot_pulse_tweens.get(role_name)
		var is_pulsing_now: bool = is_instance_valid(existing_tween) and existing_tween.is_running()
		if should_pulse and not is_pulsing_now:
			slot_btn.pivot_offset = slot_btn.size / 2.0
			var tw := create_tween()
			tw.set_loops()
			tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw.tween_property(slot_btn, "scale", Vector2(1.14, 1.14), 0.5)
			tw.tween_property(slot_btn, "scale", Vector2(1.0, 1.0), 0.5)
			role_slot_pulse_tweens[role_name] = tw
		elif not should_pulse and is_pulsing_now:
			existing_tween.kill()
			slot_btn.scale = Vector2(1.0, 1.0)


# Al tocar el espacio vacío de Ascensorista/Recolector en la escena: si ya
# tiene un potenciador instalado, o todavía no llegó al Nivel requerido,
# abre el popup de "Cambiar potenciador" (mismo destino que tocar al
# personaje una vez automatizado) — si ya se puede reclamar, lo reclama al
# instante, igual que el botón físico del Minero en cada fila de piso.
func _on_role_potenciador_slot_pressed(role_name: String) -> void:
	var role: Dictionary = GameManager.roles[role_name]
	if role.get("potenciador") != null:
		_open_role_popup(role_name)
		return
	if GameManager.role_potenciador_slot_unlocked(role_name):
		if GameManager.claim_role_potenciador(role_name):
			SoundManager.play_sfx("potenciador")
		return
	_open_role_popup(role_name)


func _format_offline_duration(seconds: float) -> String:
	var total_min: int = int(seconds) / 60
	var hours: int = total_min / 60
	var minutes: int = total_min % 60
	if hours > 0:
		return "%dh %dm" % [hours, minutes]
	return "%dm" % max(1, minutes)


func _current_mine_id() -> String:
	return GameManager.MINES[GameManager.current_mine]["id"]


# Nombre del rol traducido (ver Localization.gd) — se usa en vez de un
# diccionario fijo en todos los lugares donde ese nombre se le muestra al
# jugador, para que responda al idioma elegido en Ajustes.
func _role_display_name(role_name: String) -> String:
	return Localization.t("role_" + role_name)


func _current_role_texture(role_name: String) -> Texture2D:
	var equipped: String = GameManager.equipped_skin.get(role_name, "")
	if equipped != "" and CHARACTER_SKIN_TEXTURES.has(equipped):
		return CHARACTER_SKIN_TEXTURES[equipped]
	return ROLE_TEXTURES[role_name]


func _mine_tex(key: String) -> Texture2D:
	if GameManager.active_skin != "" and SKIN_PALETTES.has(GameManager.active_skin):
		return SKIN_PALETTES[GameManager.active_skin][key]
	return MINE_PALETTES[_current_mine_id()][key]


# Degradé de "viñeta de profundidad" (oscuro-claro-oscuro de arriba a abajo)
# reusado en los 30 pisos — generado una sola vez (son todos idénticos, solo
# cambia el stretch al alto real de la fila) y cacheado, en vez de crear un
# GradientTexture2D nuevo por piso en cada _refresh_floors.
var _floor_depth_vignette_cache: GradientTexture2D = null
func _floor_depth_vignette_tex() -> GradientTexture2D:
	if _floor_depth_vignette_cache != null:
		return _floor_depth_vignette_cache
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([
		Color(0, 0, 0, 0.42),
		Color(0, 0, 0, 0.0),
		Color(0, 0, 0, 0.0),
		Color(0, 0, 0, 0.5),
	])
	gradient.offsets = PackedFloat32Array([0.0, 0.22, 0.78, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.width = 4
	tex.height = 220
	_floor_depth_vignette_cache = tex
	return tex


func _make_icon(tex: Texture2D) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = tex
	icon.custom_minimum_size = Vector2(20, 20)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	return icon


# Una fila de "ventaja" para el popup de Quitar anuncios: icono chico a la
# izquierda + título corto y una línea de texto explicativo a la derecha.
func _add_benefit_row(container: VBoxContainer, tex: Texture2D, title_text: String, body_text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)

	var icon := TextureRect.new()
	icon.texture = tex
	icon.custom_minimum_size = Vector2(32, 32)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	row.add_child(icon)

	var text_col := VBoxContainer.new()
	text_col.add_theme_constant_override("separation", 2)
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var title_lbl := Label.new()
	title_lbl.text = title_text
	title_lbl.add_theme_font_size_override("font_size", 15)
	text_col.add_child(title_lbl)

	var body_lbl := Label.new()
	body_lbl.text = body_text
	body_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	body_lbl.add_theme_font_size_override("font_size", 12)
	body_lbl.modulate = Color(1, 1, 1, 0.75)
	text_col.add_child(body_lbl)

	row.add_child(text_col)
	container.add_child(row)


# Botón invisible (sin fondo, sin texto) que solo sirve para hacer una zona
# de la pantalla tocable — usado para que el personaje mismo (Ascensorista/
# Recolector en la escena fija) sea el que abra su popup de "Cambiar
# potenciador", en vez de un botón aparte que quedaba desconectado de él. El
# que llama todavía tiene que ubicarlo (anchors/offsets) sobre el Control
# correspondiente, igual que con no_ads_badge/bottom_bar_wrap.
func _make_tap_zone(callback: Callable) -> Button:
	var btn := Button.new()
	btn.flat = true
	var empty := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", empty)
	btn.add_theme_stylebox_override("hover", empty)
	btn.add_theme_stylebox_override("pressed", empty)
	btn.add_theme_stylebox_override("focus", empty)
	btn.add_theme_stylebox_override("disabled", empty)
	btn.pressed.connect(callback)
	return btn


# Cada tipo de potenciador (Descuento/Velocidad/Efecto) tiene su propio
# dibujo, para distinguirlos de un vistazo en las listas del almacén.
func _icon_for_potenciador(pot: Dictionary) -> Texture2D:
	match pot["type"]:
		"descuento":
			return ICON_POT_DESCUENTO
		"velocidad":
			return ICON_POT_VELOCIDAD
		"efecto":
			return ICON_POT_EFECTO
		_:
			return ICON_SPARKLE


# El "espacio vacío de persona" físico del potenciador, en la escena en vez
# de solo adentro de un popup — a pedido del usuario (comparando con el juego
# de referencia): "cuando el juego recién inicia, ese espacio parece vacío.
# Y una vez que alguien da clic en ese espacio vacío, ahí te da la opción de
# colocar el potenciador". Un solo botón-ícono chico con 3 estados:
# - instalado (installed_pot != null): muestra el ícono de ESE potenciador
#   (ver _icon_for_potenciador), siempre a toda opacidad.
# - desbloqueado (installed_pot == null, slot_unlocked == true): silueta
#   punteada ICON_EMPTY_SLOT a toda opacidad, con un pulso continuo para que
#   se note que ya se puede tocar — on_claim() reclama al instante, igual que
#   el botón de texto que había antes adentro del popup.
# - bloqueado (installed_pot == null, slot_unlocked == false): la misma
#   silueta pero bien atenuada (semi-transparente), para que se vea "el
#   espacio ya existe, todavía no" desde el principio — on_info_tap() deja
#   ver el progreso real (abre el popup de Nivel correspondiente). El mismo
#   callback se usa también cuando YA está instalado, para ver sus detalles.
func _build_potenciador_slot_icon(installed_pot, slot_unlocked: bool, level_now: int, level_required: int, on_claim: Callable, on_info_tap: Callable) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(36, 36)
	btn.flat = true
	# `flat = true` solo esconde el FONDO — el Theme global (ver _build_theme)
	# igual sigue aplicando sus márgenes de contenido (14px a cada lado) para
	# acomodar ícono/texto, pensados para botones de TEXTO más grandes. En un
	# botón de 36x36 solo-ícono eso dejaba apenas 8px visibles de ícono real
	# (encontrado comparando con captura de pantalla: el ícono directamente no
	# se veía). Un StyleBoxEmpty sin márgenes, iguales que el de los íconos de
	# la barra inferior (ver util_normal en _build_ui), lo soluciona.
	var no_margin_sb := StyleBoxEmpty.new()
	btn.add_theme_stylebox_override("normal", no_margin_sb)
	btn.add_theme_stylebox_override("hover", no_margin_sb)
	btn.add_theme_stylebox_override("pressed", no_margin_sb)
	btn.add_theme_stylebox_override("focus", no_margin_sb)
	btn.icon = ICON_EMPTY_SLOT
	btn.expand_icon = true
	btn.add_theme_constant_override("icon_max_width", 30)
	if installed_pot != null and typeof(installed_pot) == TYPE_DICTIONARY:
		btn.icon = _icon_for_potenciador(installed_pot)
		btn.modulate = Color(1, 1, 1, 1)
		btn.tooltip_text = Localization.t("potenciador_installed_tooltip")
		if on_info_tap.is_valid():
			btn.pressed.connect(on_info_tap)
	elif slot_unlocked:
		btn.modulate = Color(1, 1, 1, 1)
		btn.tooltip_text = Localization.t("get_booster")
		if on_claim.is_valid():
			btn.pressed.connect(on_claim)
		# Fase 13 (parte 110) — a pedido del usuario: "una animación que le dé
		# como un brillo alrededor de la silueta... que incite el clic". El
		# pulso de escala que ya había (más abajo) se notaba poco a simple
		# vista — ahora, además, un halo circular dorado DETRÁS del ícono
		# (`show_behind_parent`, más grande que el botón) que late en opacidad
		# sin parar, bien visible aunque el jugador no esté mirando fijo este
		# punto exacto de la pantalla.
		var glow := Panel.new()
		var glow_size: Vector2 = btn.custom_minimum_size * 1.8
		var glow_sb := StyleBoxFlat.new()
		glow_sb.bg_color = Color(1.0, 0.82, 0.25, 0.55)
		var glow_radius: int = int(glow_size.x / 2.0)
		glow_sb.corner_radius_top_left = glow_radius
		glow_sb.corner_radius_top_right = glow_radius
		glow_sb.corner_radius_bottom_left = glow_radius
		glow_sb.corner_radius_bottom_right = glow_radius
		glow.add_theme_stylebox_override("panel", glow_sb)
		glow.custom_minimum_size = glow_size
		glow.position = (btn.custom_minimum_size - glow_size) / 2.0
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.show_behind_parent = true
		glow.modulate.a = 0.3
		btn.add_child(glow)
		glow.pivot_offset = glow_size / 2.0
		var glow_tw := create_tween()
		glow_tw.set_loops(500)
		glow_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		glow_tw.tween_property(glow, "modulate:a", 1.0, 0.6)
		glow_tw.tween_property(glow, "modulate:a", 0.3, 0.6)
		btn.pivot_offset = btn.custom_minimum_size / 2.0
		# `set_loops(500)`, no infinito — mismo motivo que claim_btn/fx_tw en
		# _build_floor_row: este nodo puede vivir adentro de floors_container,
		# reconstruido en cada _refresh_floors.
		var tw := create_tween()
		tw.set_loops(500)
		tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(btn, "scale", Vector2(1.14, 1.14), 0.5)
		tw.tween_property(btn, "scale", Vector2(1.0, 1.0), 0.5)
	else:
		btn.modulate = Color(1, 1, 1, 0.35)
		btn.tooltip_text = Localization.t("potenciador_locked_tooltip") % [level_now, level_required]
		if on_info_tap.is_valid():
			btn.pressed.connect(on_info_tap)
	return btn


# Insignia de "Nivel" dorada — a pedido del usuario, comparando con el juego
# de referencia: ahí el botón de Nivel es EL elemento protagonista de cada
# piso (grande, dorado, con volumen 3D), mientras que el nuestro se perdía
# como un botón de texto más entre otros dos. Mismo diseño para pisos
# automáticos (`big = true`, tamaño fijo en la esquina) y manuales
# (`big = false`, tamaño compacto adentro de btn_row, al lado de "Trabajar")
# — antes eran 2 estilos completamente distintos sin relación visual entre
# sí.
func _build_level_badge(level: int, on_press: Callable, big: bool) -> Button:
	var btn := Button.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.89, 0.63, 0.14)
	var radius: int = 12 if big else 9
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	sb.border_width_bottom = 4 if big else 3
	sb.border_color = Color(0.56, 0.37, 0.05)
	var sb_hover := sb.duplicate()
	sb_hover.bg_color = Color(0.97, 0.72, 0.2)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb_hover)
	btn.add_theme_stylebox_override("pressed", sb_hover)
	btn.add_theme_stylebox_override("focus", sb)
	if big:
		btn.custom_minimum_size = Vector2(56, 48)
	else:
		btn.custom_minimum_size = Vector2(44, 0)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 0)

	var arrow := TextureRect.new()
	arrow.texture = ICON_ARROW_UP
	# `expand_mode` SIN poner (el default, EXPAND_KEEP_SIZE) hace que el
	# tamaño mínimo real sea el de la textura NATIVA (48x48 — arrow_up.svg es
	# grande), ignorando custom_minimum_size por completo: encontrado
	# comparando con captura de pantalla, el ícono se comía toda la insignia
	# y el número de abajo quedaba sin espacio (invisible). EXPAND_IGNORE_SIZE
	# hace que custom_minimum_size sí mande.
	arrow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arrow.custom_minimum_size = Vector2(0, 14 if big else 10)
	arrow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(arrow)

	var num := Label.new()
	num.text = "%d" % level
	num.add_theme_font_size_override("font_size", 18 if big else 15)
	num.add_theme_color_override("font_color", Color(0.28, 0.16, 0.02))
	num.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	num.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(num)

	btn.add_child(vbox)
	btn.tooltip_text = Localization.t("floor_level_btn") % level
	if on_press.is_valid():
		btn.pressed.connect(on_press)
	_pulse_icon(btn)
	return btn


func _floor_row_height(f: Dictionary) -> float:
	return ROW_HEIGHT if f["unlocked"] else ROW_HEIGHT_LOCKED


# El "piso actual" para la navegación rápida (botón ▼, ver _build_ui) es el
# primer piso todavía bloqueado — es a donde el jugador vuelve una y otra vez
# a juntar Dinero para desbloquear el siguiente. Si ya desbloqueó los 30,
# no hay frontera: va al último piso (el más nuevo/alto en Nivel).
func _frontier_floor_scroll_y() -> float:
	var y := 0.0
	var found := false
	for i in range(GameManager.floors.size()):
		if not GameManager.floors[i]["unlocked"]:
			y = _floor_y_offsets[i] if i < _floor_y_offsets.size() else 0.0
			found = true
			break
	if not found and not _floor_y_offsets.is_empty():
		y = _floor_y_offsets[_floor_y_offsets.size() - 1]
	# Sin este margen, un piso bloqueado (solo 56px de alto, todo su botón de
	# "Desbloquear" ocupado) quedaba JUSTO debajo de la barra fija de arriba,
	# tapado por los íconos flotantes de navegación/cofre/NO ADS que viven ahí
	# (ver _build_ui) — que para un piso DESBLOQUEADO (160px, con la parte de
	# arriba-izquierda siempre vacía) no tapan nada, pero para uno bloqueado sí
	# tapaban el único botón que tiene. Restando esto, el piso de la frontera
	# queda un poco más abajo, visible completo debajo de esos íconos.
	return max(0.0, y - 60.0)


# Scroll animado (no salto brusco) de la lista de pisos hacia target_y —
# usado por los botones de navegación rápida (▲ Piso 1 / ▼ piso actual).
# ScrollContainer ya clampea solo cualquier valor fuera de rango (no hace
# falta calcular el máximo acá).
func _scroll_floors_to(target_y: float) -> void:
	if not is_instance_valid(floors_scroll):
		return
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(floors_scroll, "scroll_vertical", int(target_y), 0.4)


func _refresh_floors() -> void:
	for child in floors_container.get_children():
		child.queue_free()
	_active_miner_sprites.clear()

	# floors_container está anclado full-rect dentro de floors_stack, igual
	# que piso0_layer (ver _build_floors_section) — sin este espaciador
	# invisible al principio, el banner/Piso 1 de acá abajo arrancarían en
	# el mismo y=0 y quedarían dibujados DEBAJO de piso0_layer, tapados.
	var piso0_spacer := Control.new()
	piso0_spacer.custom_minimum_size = Vector2(0, PISO_0_HEIGHT)
	floors_container.add_child(piso0_spacer)

	# Antes acá iba un banner de "entrada a la mina" (entrance_banner.svg):
	# a pedido del usuario, se sacó por completo — ocupaba una franja grande
	# entre el Piso 0 y el Piso 1 sin aportar nada útil, y esa altura ahora
	# se la queda directamente el Piso 1. El arte (MINE_PALETTES[...]
	# ["banner"]) queda sin usar, igual que antes de que se agregara esto.

	# Ya no hace falta "ventana" de rendimiento (eran 50 pisos, ahora son 30):
	# se listan todos siempre, así el carril del Ascensorista coincide 1 a 1
	# con la posición real de cada piso sin cálculos de scroll aparte. El
	# acumulador arranca en PISO_0_HEIGHT (no en 0) porque el espaciador de
	# arriba empuja el Piso 1 hacia abajo esa misma distancia dentro de
	# floors_stack — sin este ajuste, el carril del Ascensorista (rail_layer,
	# que vive en el mismo espacio de coordenadas que floors_container)
	# quedaría desalineado con los pisos reales.
	_floor_y_offsets.clear()
	var y := PISO_0_HEIGHT
	for i in range(GameManager.floors.size()):
		_floor_y_offsets.append(y)
		floors_container.add_child(_build_floor_row(i))
		y += _floor_row_height(GameManager.floors[i])
	floors_stack.custom_minimum_size = Vector2(0, y)
	_rebuild_elevator_shaft_bg(y)


# Pozo con vigas detrás del riel del Ascensorista — propuesta de realismo
# que eligió el usuario ("pozo con vigas + jaula completa"). Se reconstruye
# acá (no una sola vez al crear la escena) porque sus vigas tienen que
# coincidir con la altura REAL de cada piso (_floor_y_offsets), que cambia
# según cuáles están bloqueados/desbloqueados. No toca `elevator_sprite` ni
# su Tween — vive en un contenedor hermano (shaft_bg_layer) dentro del mismo
# rail_layer persistente.
func _rebuild_elevator_shaft_bg(total_height: float) -> void:
	for child in shaft_bg_layer.get_children():
		child.queue_free()

	# El pozo (fondo oscuro opaco) solo baja hasta donde la mina YA está
	# excavada — los pisos todavía bloqueados no tienen nada que mostrar ahí
	# (y su fila es angosta: su ícono de candado + "Piso N" arrancan justo
	# en esta misma franja de x, así que un pozo opaco encima los taparía).
	# Se corta en el primer piso bloqueado que encuentra.
	var pit_bottom := PISO_0_HEIGHT
	# Cada entrada: [y, índice de piso] — -1 para la viga del fondo (no
	# corresponde a ningún piso), ver _shaft_beam_by_floor más abajo.
	var beam_entries: Array = []
	for i in range(GameManager.floors.size()):
		if not GameManager.floors[i]["unlocked"]:
			break
		if i < _floor_y_offsets.size():
			beam_entries.append([_floor_y_offsets[i], i])
			pit_bottom = _floor_y_offsets[i] + _floor_row_height(GameManager.floors[i])
	pit_bottom = min(pit_bottom, total_height)
	beam_entries.append([pit_bottom, -1])
	_shaft_beam_by_floor.clear()

	var pit := Panel.new()
	var pit_sb := StyleBoxFlat.new()
	pit_sb.bg_color = Color(0.067, 0.055, 0.043, 0.92)
	pit.add_theme_stylebox_override("panel", pit_sb)
	pit.position = Vector2(0, PISO_0_HEIGHT)
	pit.size = Vector2(ELEVATOR_SHAFT_WIDTH, max(0.0, pit_bottom - PISO_0_HEIGHT))
	shaft_bg_layer.add_child(pit)

	# Rieles laterales (2 líneas verticales finas, más claras) donde "corre"
	# la jaula — puramente decorativo, da sensación de carril de verdad.
	for rail_x in [10.0, ELEVATOR_SHAFT_WIDTH - 10.0]:
		var side_rail := ColorRect.new()
		side_rail.color = Color(0.35, 0.29, 0.22, 0.6)
		side_rail.position = Vector2(rail_x - 1.5, PISO_0_HEIGHT)
		side_rail.size = Vector2(3, max(0.0, pit_bottom - PISO_0_HEIGHT))
		side_rail.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shaft_bg_layer.add_child(side_rail)

	# Una viga por cada límite de piso ya excavado + una al final del último,
	# como si fueran los marcos que sostienen cada nivel del pozo real.
	for entry in beam_entries:
		var beam_y: float = entry[0]
		var beam_floor_index: int = entry[1]
		var beam := Panel.new()
		var beam_sb := StyleBoxFlat.new()
		beam_sb.bg_color = Color(0.231, 0.169, 0.122)
		beam_sb.border_width_top = 1
		beam_sb.border_width_bottom = 1
		beam_sb.border_color = Color(0.1, 0.08, 0.06)
		beam.add_theme_stylebox_override("panel", beam_sb)
		beam.position = Vector2(0, beam_y - 3.0)
		beam.size = Vector2(ELEVATOR_SHAFT_WIDTH, 6)
		shaft_bg_layer.add_child(beam)
		if beam_floor_index >= 0:
			_shaft_beam_by_floor[beam_floor_index] = beam

		# Fase 16 (parte 123) — plan de inmersión, "vigas más detalladas": un
		# filo más claro arriba (efecto biselado, sin arte nuevo) + remaches
		# chicos a lo largo — para que se lea como una viga remachada de
		# verdad, no una barra lisa de un solo color.
		var beam_highlight := ColorRect.new()
		beam_highlight.color = Color(0.35, 0.27, 0.20, 0.55)
		beam_highlight.position = Vector2(0, beam_y - 3.0)
		beam_highlight.size = Vector2(ELEVATOR_SHAFT_WIDTH, 1.5)
		beam_highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shaft_bg_layer.add_child(beam_highlight)

		var rivet_count := 4
		for r in range(rivet_count):
			var rivet_x: float = (ELEVATOR_SHAFT_WIDTH / float(rivet_count + 1)) * float(r + 1)
			var rivet := Panel.new()
			var rivet_sb := StyleBoxFlat.new()
			rivet_sb.bg_color = Color(0.12, 0.095, 0.07)
			rivet_sb.corner_radius_top_left = 2
			rivet_sb.corner_radius_top_right = 2
			rivet_sb.corner_radius_bottom_left = 2
			rivet_sb.corner_radius_bottom_right = 2
			rivet.add_theme_stylebox_override("panel", rivet_sb)
			rivet.position = Vector2(rivet_x - 1.5, beam_y - 1.5)
			rivet.size = Vector2(3, 3)
			rivet.mouse_filter = Control.MOUSE_FILTER_IGNORE
			shaft_bg_layer.add_child(rivet)


# Fila compacta para pisos todavía no desbloqueados — no hay nada animado
# ahí todavía, así que no hace falta el arte grande ni la tarjeta de texto.
# Es lo que más recorta el scroll cuando faltan muchos pisos por desbloquear.
func _build_locked_floor_row(i: int, f: Dictionary) -> Control:
	var row := Control.new()
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT_LOCKED)
	row.clip_contents = true

	# Antes esta fila era una caja lisa sin nada que ver — un salto brusco de
	# estilo contra los pisos YA desbloqueados (que sí muestran el arte de la
	# mina). Ahora se ve el mismo fondo, bien oscurecido/apagado, para que se
	# note que es "la misma mina, todavía sin picar", no otro widget distinto.
	var dim_bg := TextureRect.new()
	dim_bg.texture = _mine_tex("floor_empty")
	dim_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim_bg.stretch_mode = TextureRect.STRETCH_SCALE
	dim_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Encontrado probándolo: con el overlay de abajo (sb, 55% negro) ENCIMA,
	# un modulate tan oscuro como (0.4, 0.4, 0.42, 0.9) terminaba invisible a
	# simple vista — más oscuro que "apagado". Más claro acá y menos opaco el
	# overlay de abajo, para que el arte se note aunque sea tenue.
	dim_bg.modulate = Color(0.65, 0.65, 0.68, 1.0)
	row.add_child(dim_bg)

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.078, 0.063, 0.051, 0.35)
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_left = 8
	sb.corner_radius_bottom_right = 8
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_theme_stylebox_override("panel", sb)
	row.add_child(panel)

	var inner := HBoxContainer.new()
	inner.add_theme_constant_override("separation", 10)
	panel.add_child(inner)

	inner.add_child(_make_icon(ICON_LOCK))

	var label := Label.new()
	label.text = Localization.t("floor_locked") % (i + 1)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_child(label)

	# El costo de desbloquear tiene que leerse siempre — a pedido del usuario
	# ("para abrir los demás pisos debe estar visible la cantidad de dinero
	# que necesitamos"). Antes `clip_text = true` hacía que Godot calculara el
	# ancho mínimo del botón CASI EN CERO (ignora el texto al medir), así que
	# con la fila ya compacta (ROW_HEIGHT_LOCKED, parte 70) el botón terminaba
	# dibujado como una placa vacía sin ningún número — sin `clip_text` el
	# botón vuelve a pedir el ancho real de su texto, que entra sobrado en el
	# espacio horizontal de la fila (lo que faltaba era alto, no ancho).
	# Rediseñado como una placa grande resaltante (verde si alcanza, gris
	# apagado si no) en vez del botón de texto plano de siempre — a pedido
	# del usuario, comparando con una captura de referencia ("New Shaft $X").
	var unlock_btn := Button.new()
	var unlock_cost: float = f["unlock_cost"] * GameManager.floor_unlock_discount_multiplier()
	var can_unlock: bool = GameManager.money >= unlock_cost
	unlock_btn.text = Localization.t("floor_unlock") % GameManager.format_number(unlock_cost)
	unlock_btn.icon = ICON_LOCK
	unlock_btn.add_theme_font_size_override("font_size", 12)
	unlock_btn.add_theme_constant_override("icon_max_width", 15)
	var unlock_sb := StyleBoxFlat.new()
	unlock_sb.corner_radius_top_left = 10
	unlock_sb.corner_radius_top_right = 10
	unlock_sb.corner_radius_bottom_left = 10
	unlock_sb.corner_radius_bottom_right = 10
	unlock_sb.border_width_bottom = 3
	unlock_sb.content_margin_left = 10
	unlock_sb.content_margin_right = 10
	if can_unlock:
		unlock_sb.bg_color = Color(0.286, 0.608, 0.286)
		unlock_sb.border_color = Color(0.184, 0.408, 0.184)
	else:
		unlock_sb.bg_color = Color(0.22, 0.2, 0.17)
		unlock_sb.border_color = Color(0.14, 0.13, 0.11)
	unlock_btn.add_theme_stylebox_override("normal", unlock_sb)
	unlock_btn.add_theme_stylebox_override("hover", unlock_sb)
	unlock_btn.add_theme_stylebox_override("pressed", unlock_sb)
	unlock_btn.add_theme_stylebox_override("focus", unlock_sb)
	unlock_btn.add_theme_stylebox_override("disabled", unlock_sb)
	# Antes `disabled = not can_unlock` — a pedido del usuario (plan de 100+
	# mejoras, categoría I), ahora el botón se puede tocar siempre: si no
	# alcanza el Dinero, vibra en vez de simplemente no responder (un botón
	# `disabled` no recibe el toque del todo, así que no había ningún
	# feedback de "casi, pero no alcanza").
	var idx := i
	var unlock_btn_ref := unlock_btn
	unlock_btn.pressed.connect(func():
		if GameManager.money < unlock_cost:
			_shake_node(unlock_btn_ref)
			return
		# La posición se toma ANTES de llamar a unlock_floor() — ese llamado
		# reconstruye toda la fila en el mismo cuadro (como con crate_icon/
		# miner_for_tap en otros lados de este mismo archivo), así que
		# unlock_btn_ref ya no existiría si se leyera DESPUÉS.
		var confetti_pos: Vector2 = unlock_btn_ref.global_position + unlock_btn_ref.size / 2.0
		if GameManager.unlock_floor(idx):
			SoundManager.play_sfx("unlock")
			# Confetti al desbloquear un piso nuevo — a pedido del usuario
			# (plan de 100+ mejoras, categoría I): antes solo los hitos de
			# Nivel festejaban con confetti, desbloquear un piso entero
			# quedaba sin ningún festejo.
			_spawn_confetti(confetti_pos)
			_spawn_dust_puff(confetti_pos)
	)
	inner.add_child(unlock_btn)

	return row


func _build_floor_row(i: int) -> Control:
	var f: Dictionary = GameManager.floors[i]

	if not f["unlocked"]:
		return _build_locked_floor_row(i, f)

	var row := Control.new()
	row.custom_minimum_size = Vector2(0, ROW_HEIGHT)

	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	row.add_child(bg)

	# El minero ya no viene "horneado" en el fondo — es un sprite aparte,
	# superpuesto, para poder animarlo (bailecito de "trabajando").
	bg.texture = _mine_tex("floor_empty")
	var is_automated: bool = f.get("automated", false)

	# El brillo/línea de "piso automatizado" va DETRÁS del Minero (entre el
	# fondo y el sprite) — antes se agregaba después de todo y esa capa
	# (el resplandor + la línea del piso) quedaba encima, tapándole los pies
	# al Minero justo donde camina.
	if is_automated:
		var fx := TextureRect.new()
		fx.texture = _mine_tex("floor_auto_fx")
		fx.set_anchors_preset(Control.PRESET_FULL_RECT)
		fx.stretch_mode = TextureRect.STRETCH_SCALE
		fx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		row.add_child(fx)
		# Parpadeo sutil del brillo — a pedido del usuario (plan de 100+
		# mejoras, categoría C): antes quedaba a opacidad fija, se sentía
		# estático; con un pulso lento y aleatorio por piso (duración/fase
		# propia, no sincronizada entre los 30) se lee más como una luz de
		# trabajo de verdad que como un sticker pegado.
		fx.modulate.a = randf_range(0.75, 1.0)
		var fx_tw := create_tween()
		# `set_loops(500)` (no infinito) a propósito: este nodo vive adentro
		# de floors_container, que se reconstruye entero en cada
		# _refresh_floors (cualquier acción dispara una) — un tween infinito
		# (`set_loops()` sin número) atado a un nodo que se destruye así de
		# seguido tira "Infinite loop detected" la próxima vez que Godot
		# intenta seguir el loop sobre un nodo ya liberado. 500 vueltas (~15
		# minutos a este ritmo) alcanza de sobra: mucho antes de agotarlas ya
		# se reconstruyó la fila de nuevo con un tween nuevo.
		fx_tw.set_loops(500)
		fx_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		fx_tw.tween_property(fx, "modulate:a", randf_range(0.6, 0.78), randf_range(1.1, 1.9))
		fx_tw.tween_property(fx, "modulate:a", randf_range(0.92, 1.0), randf_range(1.1, 1.9))

	# Grietas/vetas de roca — arte nuevo compartido entre los 26 temas de
	# mina (ver TEX_FLOOR_CRACKS), por encima del fondo/brillo pero por
	# debajo de la viñeta y los Mineros, para que se note la roca real del
	# piso sin tener que editar cada floor_empty.svg por separado.
	var cracks := TextureRect.new()
	cracks.texture = TEX_FLOOR_CRACKS
	cracks.set_anchors_preset(Control.PRESET_FULL_RECT)
	cracks.stretch_mode = TextureRect.STRETCH_SCALE
	cracks.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cracks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(cracks)

	# Variante por bioma — arte nuevo compartido por FAMILIA de mina (ver
	# BIOME_FAMILY_BY_MINE_ID), no por los 25 temas uno por uno. Se omite con
	# una skin de temporada activa (halloween, etc.), que ya tiene su propia
	# identidad visual completa.
	if GameManager.active_skin == "":
		var biome_family: String = BIOME_FAMILY_BY_MINE_ID.get(_current_mine_id(), "")
		if BIOME_OVERLAY_BY_FAMILY.has(biome_family):
			var biome := TextureRect.new()
			biome.texture = BIOME_OVERLAY_BY_FAMILY[biome_family]
			biome.set_anchors_preset(Control.PRESET_FULL_RECT)
			biome.stretch_mode = TextureRect.STRETCH_SCALE
			biome.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			biome.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(biome)

	# Viñeta de profundidad (más oscuro arriba/abajo, claro al medio) — a
	# pedido del usuario, comparando con la captura de referencia: da
	# sensación de túnel/pozo real en vez de una franja plana, sin tocar
	# ninguno de los 26 fondos de piso (floor_empty.svg por tema). Un solo
	# degradé compartido entre los 30 pisos (ver _floor_depth_vignette_tex),
	# por encima del fondo/brillo pero por debajo de los Mineros.
	var vignette := TextureRect.new()
	vignette.texture = _floor_depth_vignette_tex()
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(vignette)

	# Fase 15 (parte 112) — a pedido del usuario: la mina se veía poco
	# realista, "plana". Motitas de polvo ambiente flotando despacio (encima
	# de la viñeta, por debajo de los Mineros) suman profundidad/vida sin
	# tocar ninguno de los 26 fondos de piso.
	_add_floor_dust_motes(row)
	# Fase 15 (parte 113) — destellos de mineral sobre las grietas, mismo
	# criterio que las motitas de arriba.
	_add_floor_ore_glints(row)
	# Fase 16 (parte 116) — plan de inmersión, ítem 5: estalactita + gota de
	# agua animada SOLO en los pisos más profundos de cada mina (los últimos
	# 12 de 30), para que se note que se bajó de verdad, además del degradé
	# de la viñeta que ya oscurecía el fondo en esos pisos.
	if i >= DEEP_FLOOR_INDEX_THRESHOLD:
		_add_floor_stalactite_drip(row)

	# Cuántos Mineros picando a la vez le tocan a este piso, según su Nivel
	# (ver GameManager.floor_miner_count) — solo aplica a pisos automatizados:
	# los que se trabajan a mano solo tienen la mitad izquierda del piso libre
	# (la otra mitad la ocupa la tarjeta de texto/botón, ver `content` más
	# abajo), así que ahí siempre queda 1 solo Minero, sin importar el Nivel.
	var miner_count := 1
	if is_automated:
		miner_count = GameManager.floor_miner_count(int(f.get("level", 1)))
	var miner_base_x := 62.0
	# Con 5-6 Mineros a la separación normal (MINER_SLOT_SPACING), el último
	# terminaba pisando el botón "Nivel" (esquina inferior derecha del piso,
	# ver más abajo) — para 1-4 Mineros entran holgados a 54px de separación,
	# para 5-6 se comprime un poco (nunca por debajo de este límite) para que
	# el grupo entero quede a la izquierda de esa esquina.
	const MINER_SLOTS_SAFE_RIGHT_X := 320.0
	var miner_spacing := MINER_SLOT_SPACING
	if miner_count > 1:
		var max_span: float = MINER_SLOTS_SAFE_RIGHT_X - miner_base_x - MINER_SPRITE_SIZE.x
		miner_spacing = min(MINER_SLOT_SPACING, max_span / float(miner_count - 1))
	# Sprite del Minero de este piso cuando NO está automatizado (siempre 1
	# solo, ver miner_count más arriba) — se guarda acá para poder disparar
	# los pedacitos de carbón (_spawn_coal_chips) en SU posición al tocar
	# "Trabajar" más abajo. Antes, en modo manual, el Minero se quedaba
	# parado sin ningún gesto al tocar (solo los pisos YA automatizados
	# entraban en _active_miner_sprites, que es lo único que anima
	# _update_miner_bob), dando la sensación de que el piso no respondía —
	# aunque el Dinero sí subiera. La posición se lee ANTES de llamar a
	# tap_floor() (ver más abajo), no después — tap_floor() reconstruye la
	# lista de pisos en el mismo cuadro, así que este sprite deja de existir
	# apenas vuelve.
	var manual_miner_sprite: TextureRect = null
	for slot in range(miner_count):
		var slot_x := miner_base_x + slot * miner_spacing
		var slot_sprite := TextureRect.new()
		# El PRIMER puesto siempre muestra la skin puesta de verdad (o el look
		# de siempre); del segundo en adelante, si no hay ninguna skin
		# comprada puesta, usa una "cuadrilla" de color distinto (ver
		# MINER_CREW_TEXTURES) en vez de clonar la misma skin — si hay una
		# skin puesta, se respeta esa para TODOS los puestos (no tendría
		# sentido pagar por una skin y verla solo en 1 de 6 Mineros).
		var has_skin_equipped: bool = GameManager.equipped_skin.get("minero", "") != ""
		if slot > 0 and not has_skin_equipped:
			slot_sprite.texture = MINER_CREW_TEXTURES[(slot - 1) % MINER_CREW_TEXTURES.size()]
		else:
			slot_sprite.texture = _current_role_texture("minero")
		slot_sprite.custom_minimum_size = MINER_SPRITE_SIZE
		slot_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		slot_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		slot_sprite.position = Vector2(slot_x, ROW_HEIGHT - MINER_SPRITE_SIZE.y - 9.0)
		slot_sprite.modulate = MINER_SLOT_TINTS[slot % MINER_SLOT_TINTS.size()]
		row.add_child(slot_sprite)
		_add_ground_shadow(slot_sprite, 0.75)
		# Fase 16 (parte 116) — plan de inmersión, ítem 6: además del halo
		# circular de más abajo (que ya simula la lámpara EN SÍ), un degradé
		# de luz DIRECCIONAL que cae de la lámpara hacia el piso — para que se
		# note que la luz ilumina hacia abajo/adelante, no solo "brilla en el
		# casco". Hecho con GradientTexture2D (2 colores, sin arte nuevo):
		# opaco arriba, transparente abajo, con una leve inclinación.
		var lamp_beam_gradient := Gradient.new()
		lamp_beam_gradient.set_color(0, Color(1.0, 0.85, 0.55, 0.28))
		lamp_beam_gradient.set_color(1, Color(1.0, 0.85, 0.55, 0.0))
		var lamp_beam_tex := GradientTexture2D.new()
		lamp_beam_tex.gradient = lamp_beam_gradient
		lamp_beam_tex.fill = GradientTexture2D.FILL_LINEAR
		lamp_beam_tex.fill_from = Vector2(0.5, 0.0)
		lamp_beam_tex.fill_to = Vector2(0.5, 1.0)
		lamp_beam_tex.width = 24
		lamp_beam_tex.height = 60
		var lamp_beam := TextureRect.new()
		lamp_beam.texture = lamp_beam_tex
		lamp_beam.custom_minimum_size = Vector2(24, 60)
		lamp_beam.position = Vector2(MINER_SPRITE_SIZE.x * 0.5 - 12.0, 8.0)
		lamp_beam.pivot_offset = Vector2(12.0, 0.0)
		lamp_beam.rotation_degrees = 13.0
		lamp_beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_sprite.add_child(lamp_beam)

		# Fase 15 (parte 112) — a pedido del usuario: la mina se veía poco
		# realista/viva. Un halo cálido de la lámpara del casco, latiendo
		# despacio (cada Minero con su propia duración, para que no pulsen
		# todos en espejo — mismo criterio que floor_auto_fx/_update_miner_bob)
		# suma una fuente de luz de verdad en vez de un sprite estático.
		var lamp_glow := TextureRect.new()
		lamp_glow.texture = TEX_LAMP_GLOW
		lamp_glow.custom_minimum_size = Vector2(26, 26)
		lamp_glow.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lamp_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lamp_glow.position = Vector2(MINER_SPRITE_SIZE.x * 0.5 - 13.0, 2.0)
		lamp_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lamp_glow.modulate.a = 0.5
		slot_sprite.add_child(lamp_glow)
		# `set_loops(500)`, no infinito — mismo motivo que el resto de los
		# tweens de pisos (floors_container se reconstruye hasta 1 vez por
		# segundo; un loop infinito sobre un nodo liberado así de seguido tira
		# "Infinite loop detected").
		var glow_tw := create_tween()
		glow_tw.set_loops(500)
		glow_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var glow_dur: float = randf_range(0.9, 1.4)
		glow_tw.tween_property(lamp_glow, "modulate:a", randf_range(0.75, 0.95), glow_dur)
		glow_tw.tween_property(lamp_glow, "modulate:a", randf_range(0.35, 0.5), glow_dur)
		if is_automated:
			# Saco al hombro, oculto por defecto — _update_miner_bob lo muestra
			# solo mientras el Minero está "flip_h" (volviendo con material /
			# depositando), ver ese mismo método para la lógica completa del
			# ciclo. Hijo del sprite para no necesitar posición/flip propios.
			var sack := TextureRect.new()
			sack.texture = TEX_ORE_SACK
			sack.custom_minimum_size = Vector2(22, 22)
			sack.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			sack.position = Vector2(MINER_SPRITE_SIZE.x * 0.52, -6)
			sack.mouse_filter = Control.MOUSE_FILTER_IGNORE
			sack.visible = false
			slot_sprite.add_child(sack)
			# Fase propia por Minero (piso + puesto) para que no se muevan
			# todos en espejo — ver _update_miner_bob.
			var phase: float = fmod(float(i) * 1.7 + float(slot) * 0.9, MINER_CYCLE_SECONDS)
			_active_miner_sprites.append({"sprite": slot_sprite, "base_x": slot_x, "base_y": slot_sprite.position.y, "sack": sack, "phase": phase})
		else:
			manual_miner_sprite = slot_sprite

	# El "envase" donde el Minero deja el material al volver de picar, justo
	# donde pasa el carril del Ascensorista (x=4 a 62) — es la zona de
	# entrega entre los dos: acá el Minero se va a la derecha a picar y
	# vuelve a dejarlo, y el Ascensorista pasa por acá a recogerlo.
	var crate_icon := TextureRect.new()
	crate_icon.texture = ICON_CRATE
	crate_icon.custom_minimum_size = Vector2(26, 26)
	crate_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	crate_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crate_icon.position = Vector2(32, ROW_HEIGHT - 32.0)
	row.add_child(crate_icon)

	# Vagoneta de mineral decorativa — arte nuevo (plan de 100+ mejoras,
	# categoría C), solo en pisos automatizados de Nivel alto (mismo umbral
	# que el primer salto de GameManager.floor_miner_count): a esa altura ya
	# no alcanza con un solo envase, así que se "nota" con una vagoneta
	# propia arriba a la derecha (lejos del cartel de piso y del botón de
	# Nivel, los otros 2 elementos fijos de esa esquina).
	if is_automated and int(f.get("level", 1)) >= 10:
		var cart := TextureRect.new()
		cart.texture = TEX_ORE_CART
		cart.custom_minimum_size = Vector2(42, 31)
		cart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		cart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cart.anchor_left = 1.0
		cart.anchor_right = 1.0
		cart.offset_left = -50.0
		cart.offset_right = -8.0
		cart.offset_top = 8.0
		cart.offset_bottom = 39.0
		row.add_child(cart)
		_add_ore_cart_smoke(cart)

	if is_automated:
		# Un piso automatizado ya no muestra texto ni el botón "Cambiar
		# potenciador" acá — antes cada uno de los 12 pisos podía sumar su
		# propia fila de texto + botón, sobrecargando la pantalla. Ahora esa
		# lista entera (piso + potenciador + "Cambiar") vive en un solo popup,
		# al tocar al Minero en la escena de arriba (ver
		# _open_minero_overview_popup) — acá solo queda la escena animada.
		# Antes era texto suelto ("Piso N") arriba A LA DERECHA — a pedido del
		# usuario (comparando con capturas de referencia): el número de piso
		# va como una placa chica a la IZQUIERDA, junto al riel del
		# Ascensorista, no del lado derecho.
		var floor_tag_panel := PanelContainer.new()
		var floor_tag_sb := StyleBoxFlat.new()
		floor_tag_sb.bg_color = Color(0.106, 0.09, 0.075, 0.88)
		floor_tag_sb.corner_radius_top_left = 6
		floor_tag_sb.corner_radius_top_right = 6
		floor_tag_sb.corner_radius_bottom_left = 6
		floor_tag_sb.corner_radius_bottom_right = 6
		floor_tag_sb.content_margin_left = 8
		floor_tag_sb.content_margin_right = 8
		floor_tag_sb.content_margin_top = 2
		floor_tag_sb.content_margin_bottom = 2
		floor_tag_panel.add_theme_stylebox_override("panel", floor_tag_sb)
		floor_tag_panel.position = Vector2(4, 6)
		var floor_tag := Label.new()
		floor_tag.text = "%d" % (i + 1)
		floor_tag.add_theme_font_size_override("font_size", 15)
		floor_tag_panel.add_child(floor_tag)
		row.add_child(floor_tag_panel)

		# Botón de Nivel, abajo a la derecha — a pedido del usuario: el piso
		# automatizado también tiene que poder seguir subiendo de nivel, no
		# solo los que todavía se trabajan a mano. Insignia dorada compartida
		# con la versión compacta de los pisos manuales (ver
		# _build_level_badge) — antes era un cuadrado azul genérico sin
		# relación visual con nada más en la mina.
		var idx0 := i
		var level_btn := _build_level_badge(int(f.get("level", 1)), func(): _open_floor_level_popup(idx0), true)
		level_btn.anchor_left = 1.0
		level_btn.anchor_right = 1.0
		level_btn.anchor_top = 1.0
		level_btn.anchor_bottom = 1.0
		level_btn.offset_left = -60
		level_btn.offset_right = -8
		level_btn.offset_top = -52
		level_btn.offset_bottom = -8
		row.add_child(level_btn)

		# Potenciador instalado del Minero, a la izquierda del botón de Nivel
		# — a pedido del usuario, el espacio del potenciador va "donde está el
		# botón para subir el nivel del piso". Acá ya está siempre instalado
		# (un piso solo llega a `is_automated` después de reclamarlo), así
		# que solo hace falta mostrar su ícono, sin pulso ni callback de
		# reclamar.
		var floor_pot_badge := _build_potenciador_slot_icon(f.get("potenciador"), true, 0, 0, Callable(), func(): _open_floor_level_popup(idx0))
		floor_pot_badge.anchor_left = 1.0
		floor_pot_badge.anchor_right = 1.0
		floor_pot_badge.anchor_top = 1.0
		floor_pot_badge.anchor_bottom = 1.0
		floor_pot_badge.offset_left = -102
		floor_pot_badge.offset_right = -66
		floor_pot_badge.offset_top = -48
		floor_pot_badge.offset_bottom = -12
		row.add_child(floor_pot_badge)
		return row

	# Tarjeta semitransparente para que el texto se lea bien encima del fondo
	# ilustrado. Antes empezaba en el 28% del ancho, así que se metía justo
	# en la zona donde camina y pica el Minero (hasta ~176px) — la tarjeta
	# semitransparente, oscura, le tapaba/opacaba las botas ahí. Ahora arranca
	# después de toda esa zona, para no superponerse nunca con el personaje.
	# Solo hace falta para pisos NO automatizados: son los únicos que todavía
	# necesitan texto/botón siempre visibles (el progreso hacia el
	# potenciador, y "Trabajar"/"Obtener potenciador").
	# Antes 0.5 — con "Nivel"/"Trabajar" ahora uno al lado del otro (ver
	# btn_row más abajo) hacía falta más ancho para que el texto de los 2
	# botones no quedara clipeado a 3-4 letras. El Minero, aun en su punto
	# más lejano de picar (base_x 62 + MINER_WALK_DISTANCE 40 + su propio
	# ancho ~56px), no pasa de ~158px, así que 0.40 (~165px en 412) sigue sin
	# invadirlo.
	# Antes (ROW_HEIGHT=160) anchor_top/anchor_bottom en fracciones (0.08/0.92)
	# alcanzaba para que la tarjeta ocupara casi toda la fila sin verse vacía.
	# Con ROW_HEIGHT=340 (etapa 2 del plan de mejoras visuales — "un piso
	# grande", ver BITACORA parte 63) esas mismas fracciones dejaban una
	# tarjeta semitransparente ENORME con el texto flotando solo en el medio
	# (`inner.alignment = CENTER`) — se ve mal, como medio vacía. Ahora es alto
	# FIJO, centrado verticalmente, para que la tarjeta se quede compacta
	# alrededor de su contenido real sin importar qué tan alta sea la fila.
	var content := Control.new()
	content.anchor_left = 0.40
	content.anchor_right = 1.0
	content.anchor_top = 0.5
	content.anchor_bottom = 0.5
	content.offset_top = -58
	content.offset_bottom = 58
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

	var floor_level_now: int = int(f.get("level", 1))
	var required_level: int = GameManager.FLOOR_POTENCIADOR_LEVEL_REQUIRED
	var slot_unlocked: bool = GameManager.floor_potenciador_slot_unlocked(i)

	# Número de piso chico arriba, producción GRANDE y con ícono abajo — a
	# pedido del usuario, comparando con el juego de referencia: ahí el
	# número de producción es grande y claro, no un renglón de texto corrido
	# ("Piso N — produce X/seg — ...") como teníamos antes.
	var floor_tag_lbl := Label.new()
	floor_tag_lbl.text = Localization.t("floor_number_label") % (i + 1)
	floor_tag_lbl.add_theme_font_size_override("font_size", 12)
	floor_tag_lbl.modulate = Color(1, 1, 1, 0.65)
	inner.add_child(floor_tag_lbl)

	var rate_row := HBoxContainer.new()
	rate_row.add_theme_constant_override("separation", 4)
	rate_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var rate_icon := TextureRect.new()
	rate_icon.texture = ICON_MONEY
	rate_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rate_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rate_icon.custom_minimum_size = Vector2(18, 18)
	rate_row.add_child(rate_icon)
	var rate_lbl := Label.new()
	rate_lbl.text = Localization.t("floor_rate_per_sec") % GameManager.format_number(GameManager.floor_effective_production(f))
	rate_lbl.add_theme_font_size_override("font_size", 20)
	rate_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	# Sin esto, un número largo (ej. "756.68K/seg") le pide al HBox todo el
	# ancho de su texto sin achicarse y termina empujando TODA la pantalla
	# más ancha que los 420px fijos (se ve todo corrido/con scroll).
	rate_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	rate_lbl.custom_minimum_size = Vector2(130, 0)
	rate_row.add_child(rate_lbl)
	inner.add_child(rate_row)
	# Barra visual del progreso hacia el espacio de potenciador — a pedido
	# del usuario, ahora mide el NIVEL real del piso (antes medía toques
	# manuales, un contador aparte sin ningún otro uso).
	inner.add_child(_build_progress_bar(float(min(floor_level_now, required_level)) / float(required_level), Color(1.0, 0.82, 0.25)))

	# "Nivel" y "Trabajar"/"Obtener potenciador" van uno al lado del otro (antes
	# apilados) — con el ROW_HEIGHT más bajo (ver más arriba) ya no entraban
	# los 3 (texto + 2 botones apilados) sin que el de abajo quedara cortado
	# por el piso siguiente. En una sola fila ocupan la mitad del alto.
	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	inner.add_child(btn_row)

	# Misma insignia dorada que la de los pisos automáticos (ver
	# _build_level_badge), acá en su versión compacta — antes era un botón de
	# texto genérico ("Nivel N") que se perdía al lado de "Trabajar".
	var idx1 := i
	var level_btn := _build_level_badge(int(f.get("level", 1)), func(): _open_floor_level_popup(idx1), false)
	btn_row.add_child(level_btn)

	# Fase 13 (parte 110) — a pedido del usuario: el botón "Trabajar" al lado
	# del Minero no debería estar — lo correcto es tocar al personaje mismo,
	# como ya decía (sin cumplirlo de verdad) el primer paso del tutorial
	# ("también podés tocar directamente al personaje"). Ahora ESE es el
	# único gesto para picar a mano: una zona de toque invisible del mismo
	# tamaño que el sprite, encima suyo (ver _make_tap_zone, mismo truco que
	# ya se usa para el Ascensorista/Recolector arriba de todo).
	var idx3 := i
	var miner_for_tap := manual_miner_sprite
	var on_miner_tap := func():
		# OJO: la posición del Minero se toma ACÁ, ANTES de llamar a
		# tap_floor() — ese llamado emite "state_changed", que reconstruye
		# toda la lista de pisos EN EL MISMO cuadro (ver _refresh_ui), así
		# que el sprite de este piso ya no existe (fue destruido y
		# reemplazado por uno nuevo) apenas tap_floor() vuelve. Intentar
		# animar/leer ese sprite DESPUÉS tiraba "Target object freed
		# before starting" (encontrado probando con clics reales de
		# verdad, no solo con GameManager en consola).
		var has_sprite := is_instance_valid(miner_for_tap)
		var spawn_pos := Vector2.ZERO
		var chip_pos := Vector2.ZERO
		if has_sprite:
			spawn_pos = miner_for_tap.global_position + Vector2(miner_for_tap.size.x * 0.5, 0.0)
			chip_pos = miner_for_tap.global_position + Vector2(miner_for_tap.size.x * 0.8, miner_for_tap.size.y * 0.4)
		# Highlight del envase al tocar — a pedido del usuario (plan de 100+
		# mejoras, categoría C). Tiene que dispararse ANTES de tap_floor()
		# (mismo motivo que arriba): ese llamado reconstruye toda la fila en
		# el mismo cuadro, así que el crate_icon de ahora ya no existiría si
		# se intentara pulsar después.
		if is_instance_valid(crate_icon):
			_pulse_icon(crate_icon)
		var produced: float = GameManager.tap_floor(idx3)
		SoundManager.play_sfx("tap")
		if produced > 0.0:
			_spawn_floating_text(spawn_pos, "+%s" % GameManager.format_number(produced), produced)
			if has_sprite:
				_spawn_coal_chips(chip_pos)
	if manual_miner_sprite != null:
		var miner_tap_zone := _make_tap_zone(on_miner_tap)
		miner_tap_zone.set_anchors_preset(Control.PRESET_FULL_RECT)
		manual_miner_sprite.add_child(miner_tap_zone)
		# Respira/pulsa suave todo el tiempo mientras espera el toque — a
		# pedido del usuario ("cada uno de los personajes tiene que sentirse
		# vivo"), para que no se vea parado del todo quieto ahora que ya no
		# hay un botón de texto al lado marcando "acá es".
		_invite_tap_animation(manual_miner_sprite)

	# El espacio vacío de persona físico, siempre visible (atenuado si
	# todavía no llegó al Nivel requerido, a toda opacidad y pulsando una vez
	# que ya se puede reclamar) — ver _build_potenciador_slot_icon más arriba.
	# Los 2 callbacks se arman ANTES de la llamada (no como lambdas inline en
	# medio de la lista de argumentos) para no depender de cómo GDScript
	# interpreta una coma justo después del cuerpo indentado de un lambda.
	var idx2 := i
	var on_claim_floor_slot := func():
		if GameManager.claim_floor_potenciador(idx2):
			SoundManager.play_sfx("potenciador")
	var on_info_floor_slot := func(): _open_floor_level_popup(idx2)
	var floor_slot_badge := _build_potenciador_slot_icon(null, slot_unlocked, floor_level_now, required_level, on_claim_floor_slot, on_info_floor_slot)
	btn_row.add_child(floor_slot_badge)

	return row


# ============================================================
# Animaciones del Ascensorista y el Recolector.
# Se recalculan en cada tramo a partir de la capacidad REAL del rol (nivel +
# potenciador instalado + buff de velocidad si está activo) — si el jugador
# mejora a mitad de un recorrido, el próximo tramo ya sale más rápido, sin
# reiniciar nada a mano.
# ============================================================

func _run_elevator_loop() -> void:
	while is_inside_tree():
		await _elevator_pass(true)
		await _elevator_pass(false)


func _elevator_pass_duration() -> float:
	var factor: float = GameManager.elevator_capacity_per_second() / GameManager.ELEVATOR_BASE_CAPACITY
	var duration: float = ELEVATOR_BASE_PASS_SECONDS / max(factor, 0.01)
	return clamp(duration, ELEVATOR_MIN_PASS_SECONDS, ELEVATOR_MAX_PASS_SECONDS)


# Mueve elevator_sprite a target_y con la misma curva de siempre (acelera y
# frena suave, como un ascensor real, no a velocidad constante con frenada
# en seco).
func _tween_elevator_to(target_y: float, duration: float) -> void:
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(elevator_sprite, "position:y", target_y, duration)
	await tween.finished


# going_down = true: del Piso 0 (home, junto al Recolector) al último piso.
# false: al revés (vuelve a casa). Se detiene un instante en cada piso
# automatizado, como si recogiera ahí — SOLO bajando: a pedido del usuario
# ("cuando ya ha recolectado hacia abajo, al momento que sube... ya no está
# pasando para recolectar... sube más rápido"), de vuelta ya no tiene nada
# más que levantar, así que no para en ningún piso.
func _elevator_pass(going_down: bool) -> void:
	# Antes esto corría siempre, aunque el Ascensorista todavía no estuviera
	# automatizado — se veía "trabajando" (Piso X/30 subiendo/bajando) sin
	# que hubiera ninguna producción real, lo cual confundía mucho más de lo
	# que entretenía. Ahora se queda quieto (en su posición de reposo, el
	# Piso 0) hasta que de verdad corresponda.
	if not GameManager.roles["ascensorista"].get("automated", false):
		await get_tree().create_timer(0.5).timeout
		return

	var num_floors: int = GameManager.NUM_FLOORS
	# +1 tramo: el viaje entre el Piso 0 (home) y el Piso 1 — antes el
	# Ascensorista "aparecía" directo en el Piso 1 sin mostrar ese primer
	# tramo real de bajada/subida (a pedido del usuario: "su punto de inicio
	# es donde se encuentra el almacenero... y va hacia abajo").
	var leg_duration: float = _elevator_pass_duration() / float(num_floors + 1)
	var order := range(num_floors)
	if not going_down:
		order = order.duplicate()
		order.reverse()

	if going_down and is_instance_valid(elevator_sprite):
		var row_h0: float = _floor_row_height(GameManager.floors[0]) if GameManager.floors.size() > 0 else ROW_HEIGHT
		var target_y0: float = (_floor_y_offsets[0] if _floor_y_offsets.size() > 0 else PISO_0_HEIGHT) + row_h0 / 2.0 - ELEVATOR_SPRITE_SIZE.y / 2.0
		await _tween_elevator_to(target_y0, leg_duration)

	for i in order:
		if not is_inside_tree() or not is_instance_valid(elevator_sprite):
			return
		_elevator_display_floor = i + 1
		_elevator_going_down = going_down
		# Los pisos ya no miden todos lo mismo (los bloqueados son compactos),
		# así que la posición de cada uno se toma de _floor_y_offsets en vez
		# de calcularla con "i * ROW_HEIGHT".
		var row_top: float = _floor_y_offsets[i] if i < _floor_y_offsets.size() else i * ROW_HEIGHT
		var row_h: float = _floor_row_height(GameManager.floors[i]) if i < GameManager.floors.size() else ROW_HEIGHT
		var target_y: float = row_top + row_h / 2.0 - ELEVATOR_SPRITE_SIZE.y / 2.0
		await _tween_elevator_to(target_y, leg_duration)
		if going_down and i < GameManager.floors.size() and GameManager.floors[i].get("automated", false):
			# Antes esta pausa era muda — se detenía un instante y ya, sin
			# ninguna señal de que "acá está recogiendo". Ahora el
			# Ascensorista REAL rebota en el momento exacto de la parada —
			# en el mismo piso donde el Minero picó, conectando visualmente
			# los dos sin inventar ningún mecanismo nuevo.
			_pulse_icon(elevator_sprite)
			# Plataforma de aterrizaje marcada — a pedido del usuario (plan de
			# 100+ mejoras, categoría D): la viga de ESTE piso (ver
			# _shaft_beam_by_floor) también pulsa, no solo el Ascensorista,
			# para que se note cuál es el "piso de verdad" donde se detuvo.
			if _shaft_beam_by_floor.has(i):
				_pulse_icon(_shaft_beam_by_floor[i])
			await get_tree().create_timer(ELEVATOR_STOP_SECONDS).timeout

	# El Ascensorista y el Recolector corren en dos loops separados, a
	# velocidades independientes (cada uno según su propia capacidad
	# económica — ver _elevator_pass_duration/_collector_pass_duration), así
	# que sincronizarlos de verdad (que el Recolector solo arranque cuando el
	# Ascensorista "de verdad" llega) los ataría entre sí de una forma que no
	# tiene sentido en el diseño actual (uno se volvería tan lento como el
	# otro). En vez de eso: cuando el Ascensorista termina de volver al Piso
	# 0 (home, junto al Recolector), se pulsa el envase — la señal visual de
	# "acá dejó la carga" — para que se lea como una entrega, aunque el
	# Recolector la levante en su propio momento.
	if not going_down and is_instance_valid(elevator_sprite):
		await _tween_elevator_to(ELEVATOR_HOME_POSITION.y, leg_duration)
		_pulse_elevator_handoff()


# Ver comentario en _elevator_pass — pulso visual (no lógico) del envase del
# HUD para marcar el momento en que el Ascensorista "entrega" arriba de todo.
# Antes, tocar el ícono del Ascensorista (HUD de arriba) o al Recolector (su
# sprite, en la mitad de abajo de esa misma franja) abría directo el popup de
# "Cambiar potenciador" — pensado para cuando YA estaban automatizados. Pero
# ese mismo ícono es el único acceso visible a esos roles ANTES de
# automatizarlos para un jugador recién entrando (el otro, el panel "Nivel
# X/Y — modo manual" más abajo en la pantalla, es fácil de no notar) — y
# mientras tanto el popup igual se abría, mostrando "Automático — sin
# potenciador instalado" para un rol que en realidad no hacía nada todavía
# (bug real reportado por el usuario: "no se puede dar clic... no funciona").
# Ahora, mientras el rol siga en modo manual, tocar su ícono LO HACE
# TRABAJAR directamente (mismo efecto que tocar "Trabajar" en el panel de
# abajo) con el mismo número "+N" flotante que ya usa el Minero, más un
# pulso visual en el propio ícono — recién al automatizarse pasa a abrir el
# popup de potenciadores, que ahí sí tiene sentido.
func _on_role_icon_pressed(role_name: String, visual_node: Control) -> void:
	if GameManager.roles[role_name].get("automated", false):
		_open_role_popup(role_name)
		return
	var spawn_pos: Vector2 = visual_node.global_position + visual_node.size / 2.0
	var produced: float = GameManager.tap_role(role_name)
	SoundManager.play_sfx("tap")
	_pulse_icon(visual_node)
	match role_name:
		"ascensorista":
			_play_manual_elevator_hop()
		"recolector":
			_play_manual_collector_hop()
	if produced > 0.0:
		_spawn_floating_text(spawn_pos, "+%s" % GameManager.format_number(produced), produced)


# "Viaje corto" del Ascensorista (baja un poco y vuelve), disparado por UN
# toque manual en su ícono — a diferencia del recorrido automático completo
# (ver _elevator_pass), que solo corre una vez automatizado, y no toca
# ninguna variable de ese recorrido (_elevator_display_floor, etc.). Es pura
# confirmación visual de ESTE toque puntual.
func _play_manual_elevator_hop() -> void:
	if not is_instance_valid(elevator_sprite):
		return
	var base_y: float = elevator_sprite.position.y
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(elevator_sprite, "position:y", base_y + 46.0, 0.16)
	tw.tween_property(elevator_sprite, "position:y", base_y, 0.22)


# Mismo criterio que _play_manual_elevator_hop, para el Recolector: un paso
# corto hacia el almacén (derecha) y vuelta, distinto del recorrido completo
# de _collector_pass (que solo corre ya automatizado).
func _play_manual_collector_hop() -> void:
	if not is_instance_valid(collector_sprite):
		return
	var base_x: float = collector_sprite.position.x
	var base_y: float = collector_sprite.position.y
	var hop_x: float = min(60.0, COLLECTOR_TRACK_WIDTH - COLLECTOR_SPRITE_SIZE.x)
	collector_sprite.flip_h = true
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.set_parallel(true)
	tw.tween_property(collector_sprite, "position:x", base_x + hop_x, 0.16)
	tw.tween_property(collector_sprite, "position:y", base_y - COLLECTOR_BOB_AMPLITUDE, 0.16)
	tw.chain().set_parallel(true)
	tw.tween_property(collector_sprite, "position:x", base_x, 0.22)
	tw.tween_property(collector_sprite, "position:y", base_y, 0.22)
	tw.chain().tween_callback(func():
		if is_instance_valid(collector_sprite):
			collector_sprite.flip_h = false
	)


# Fase 15 (parte 112) — unas pocas motitas de polvo por piso, flotando
# despacio y apagándose/prendiéndose (nunca estáticas) — a pedido del
# usuario, plan de inmersión de la mina. `set_loops(500)`, no infinito, mismo
# motivo que el resto de los tweens de pisos (ver floor_auto_fx más arriba).
const FLOOR_DUST_MOTE_COUNT := 3

func _add_floor_dust_motes(row: Control) -> void:
	var accent: Color = _current_biome_accent_color()
	for i in range(FLOOR_DUST_MOTE_COUNT):
		var mote := ColorRect.new()
		var sz: float = randf_range(2.0, 4.0)
		mote.size = Vector2(sz, sz)
		mote.color = Color(accent.r, accent.g, accent.b, 0.0)
		mote.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var base_y: float = randf_range(20.0, ROW_HEIGHT - 30.0)
		mote.position = Vector2(randf_range(30.0, 380.0), base_y)
		row.add_child(mote)

		var dur: float = randf_range(2.5, 4.5)
		var tw := create_tween()
		tw.set_loops(500)
		tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(mote, "modulate:a", randf_range(0.16, 0.3), dur)
		tw.parallel().tween_property(mote, "position:y", base_y - randf_range(14.0, 24.0), dur * 2.0)
		tw.tween_property(mote, "modulate:a", 0.0, dur)
		tw.tween_callback(func():
			if is_instance_valid(mote):
				mote.position.y = base_y
		)


# Fase 15 (parte 113) — destellos ocasionales sobre las grietas/vetas de roca
# (ver TEX_FLOOR_CRACKS) sugiriendo que hay mineral brillando con la luz — a
# pedido del usuario, plan de inmersión de la mina. Mismo ícono que ya usa el
# HUD (ICON_SPARKLE), sin arte nuevo. Cada uno destella bien rápido y después
# espera un buen rato (el loop entero, no solo el destello, dura `wait+flash`,
# así no son todos sincronizados entre sí ni adentro del mismo piso).
const FLOOR_ORE_GLINT_COUNT := 2

func _add_floor_ore_glints(row: Control) -> void:
	var accent: Color = _current_biome_accent_color()
	for i in range(FLOOR_ORE_GLINT_COUNT):
		var glint := TextureRect.new()
		glint.texture = ICON_SPARKLE
		glint.custom_minimum_size = Vector2(12, 12)
		glint.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		glint.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glint.modulate = Color(accent.r, accent.g, accent.b, 0.0)
		glint.position = Vector2(randf_range(30.0, 380.0), randf_range(20.0, ROW_HEIGHT - 30.0))
		row.add_child(glint)

		var wait: float = randf_range(3.0, 7.0)
		var tw := create_tween()
		tw.set_loops(500)
		tw.tween_property(glint, "modulate:a", 1.0, 0.15).set_delay(wait).set_trans(Tween.TRANS_SINE)
		tw.tween_property(glint, "modulate:a", 0.0, 0.35).set_trans(Tween.TRANS_SINE)


# Fase 16 (parte 116) — plan de inmersión, ítem 1: humo/chispas en la
# vagoneta de mineral de los pisos automatizados de Nivel alto (ver más
# arriba, TEX_ORE_CART) — pequeñas motas subiendo y apagándose, sugiriendo
# actividad/fricción real en la vagoneta, mismo criterio que las motitas de
# polvo y los destellos de mineral.
func _add_ore_cart_smoke(cart: TextureRect) -> void:
	for i in range(2):
		var puff := ColorRect.new()
		var sz: float = randf_range(4.0, 7.0)
		puff.size = Vector2(sz, sz)
		puff.color = Color(0.78, 0.76, 0.74, 0.0)
		puff.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var base_x: float = randf_range(4.0, 34.0)
		puff.position = Vector2(base_x, 2.0)
		cart.add_child(puff)

		var dur: float = randf_range(1.3, 2.1)
		var tw := create_tween()
		tw.set_loops(500)
		tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tw.tween_property(puff, "modulate:a", randf_range(0.35, 0.55), dur * 0.3)
		tw.parallel().tween_property(puff, "position:y", 2.0 - randf_range(14.0, 22.0), dur)
		tw.tween_property(puff, "modulate:a", 0.0, dur * 0.7)
		tw.tween_callback(func():
			if is_instance_valid(puff):
				puff.position.y = 2.0
		)


# Fase 16 (parte 116) — plan de inmersión, ítem 5: estalactita fija (3
# segmentos que se angostan hacia abajo, sin arte nuevo) + una gota de agua
# que cae en loop por debajo — solo en los pisos más profundos de cada mina
# (ver DEEP_FLOOR_INDEX_THRESHOLD).
const DEEP_FLOOR_INDEX_THRESHOLD := 18
const WATER_DRIP_COLOR := Color(0.55, 0.78, 0.88, 0.8)

func _add_floor_stalactite_drip(row: Control) -> void:
	var drip_x: float = randf_range(60.0, 340.0)

	var seg_widths := [10.0, 6.0, 3.0]
	var y := 0.0
	for w in seg_widths:
		var seg := ColorRect.new()
		seg.color = Color(0.46, 0.41, 0.37, 0.95)
		seg.size = Vector2(w, 8.0)
		seg.position = Vector2(drip_x - w / 2.0, y)
		seg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(seg)
		y += 7.0

	var drop := ColorRect.new()
	drop.color = WATER_DRIP_COLOR
	drop.size = Vector2(3, 5)
	var start_y: float = y
	drop.position = Vector2(drip_x - 1.5, start_y)
	drop.modulate.a = 0.0
	drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(drop)

	var dur: float = randf_range(1.6, 2.6)
	var wait: float = randf_range(0.8, 2.4)
	var tw := create_tween()
	tw.set_loops(500)
	tw.tween_interval(wait)
	tw.tween_property(drop, "modulate:a", 1.0, 0.15)
	tw.parallel().tween_property(drop, "position:y", start_y + 46.0, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_property(drop, "modulate:a", 0.0, 0.2)
	tw.tween_callback(func():
		if is_instance_valid(drop):
			drop.position.y = start_y
	)


# Construye el TextureRect de la sombra en sí (sin agregarlo a nadie ni
# posicionarlo) — extraído de _add_ground_shadow para poder reusarlo también
# en una sombra SIN padre (ver collector_shadow más abajo).
func _build_ground_shadow_node(sprite_size: Vector2, width_ratio: float) -> TextureRect:
	var shadow := TextureRect.new()
	shadow.texture = TEX_GROUND_SHADOW
	shadow.stretch_mode = TextureRect.STRETCH_SCALE
	shadow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shadow_w: float = sprite_size.x * width_ratio
	var shadow_h: float = shadow_w * 0.32
	shadow.custom_minimum_size = Vector2(shadow_w, shadow_h)
	return shadow


# Sombra ovalada a los pies de un personaje (Minero/Ascensorista/Recolector)
# — categoría D del plan de 50+ mejoras ("pulido general" de realismo). Se
# agrega como HIJO de `sprite` (no hermano) para que siga cualquier Tween de
# posición de su padre sin necesitar animación propia. `width_ratio` angosta
# la sombra respecto al ancho del sprite (los personajes son más angostos que
# altos, una sombra del mismo ancho se ve demasiado ancha).
func _add_ground_shadow(sprite: Control, width_ratio: float = 0.85) -> void:
	var shadow := _build_ground_shadow_node(sprite.custom_minimum_size, width_ratio)
	shadow.position = Vector2((sprite.custom_minimum_size.x - shadow.custom_minimum_size.x) / 2.0, sprite.custom_minimum_size.y - shadow.custom_minimum_size.y * 0.65)
	sprite.add_child(shadow)
	shadow.show_behind_parent = true


# Vibración horizontal corta — a pedido del usuario (plan de 100+ mejoras,
# categoría I): feedback táctil al tocar un botón de compra sin que alcance
# el Dinero, en vez de que el botón simplemente no reaccione (`disabled`).
# Pulso continuo (escala 1.0→1.3→1.0, en loop) para los puntitos rojos de
# notificación (cofre diario, logros, rueda, continentes) — a pedido del
# usuario (plan de 100+ mejoras, categoría B): antes quedaban estáticos,
# ahora laten como una notificación de verdad.
func _add_notification_pulse(dot: Control) -> void:
	dot.pivot_offset = dot.size / 2.0
	var tw := create_tween()
	tw.set_loops()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(dot, "scale", Vector2(1.3, 1.3), 0.5)
	tw.tween_property(dot, "scale", Vector2(1.0, 1.0), 0.5)


# Fase 13 (parte 110): pulso lento y sutil (bastante más chico que
# _add_notification_pulse, que es para avisos) — para el Minero manual, que
# ahora se toca directamente a él (ya no hay botón "Trabajar" al lado) y
# necesita sentirse "vivo"/tocable en vez de una estatua. `set_loops(500)`,
# no infinito — mismo motivo que el resto de los tweens de pisos (viven
# adentro de floors_container, que se reconstruye hasta 1 vez por segundo;
# un loop infinito sobre un nodo que se libera así de seguido tira "Infinite
# loop detected" la próxima vez que Godot intenta seguirlo).
func _invite_tap_animation(sprite: Control) -> void:
	sprite.pivot_offset = sprite.custom_minimum_size / 2.0
	var tw := create_tween()
	tw.set_loops(500)
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(sprite, "scale", Vector2(1.05, 1.05), 0.55)
	tw.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.55)


# Fase 11 (parte 108) — mismo puntito rojo que continents_badge_dot/
# achievements_badge_dot, pero para "nunca toqué este ícono" en vez de "hay
# algo para reclamar acá" (ver GameManager.feature_discovered). La visibilidad
# se actualiza en _refresh_labels y se apaga para siempre la primera vez que
# se abre el popup correspondiente (ver GameManager.mark_feature_discovered).
func _add_discovery_dot(btn: Button) -> Panel:
	var dot := Panel.new()
	var dot_sb := StyleBoxFlat.new()
	dot_sb.bg_color = Color(0.867, 0.204, 0.204)
	dot_sb.corner_radius_top_left = 8
	dot_sb.corner_radius_top_right = 8
	dot_sb.corner_radius_bottom_left = 8
	dot_sb.corner_radius_bottom_right = 8
	dot.add_theme_stylebox_override("panel", dot_sb)
	dot.anchor_left = 1.0
	dot.anchor_right = 1.0
	dot.anchor_top = 0.0
	dot.anchor_bottom = 0.0
	dot.offset_left = -6
	dot.offset_right = 8
	dot.offset_top = -4
	dot.offset_bottom = 8
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(dot)
	_add_notification_pulse(dot)
	return dot


func _shake_node(node: Control) -> void:
	if not is_instance_valid(node):
		return
	var base_x: float = node.position.x
	var tw := create_tween()
	tw.tween_property(node, "position:x", base_x - 6, 0.05)
	tw.tween_property(node, "position:x", base_x + 6, 0.05)
	tw.tween_property(node, "position:x", base_x - 4, 0.05)
	tw.tween_property(node, "position:x", base_x + 4, 0.05)
	tw.tween_property(node, "position:x", base_x, 0.05)


func _pulse_icon(node: Control) -> void:
	if not is_instance_valid(node):
		return
	node.pivot_offset = node.size / 2.0
	node.scale = Vector2(1.0, 1.0)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "scale", Vector2(1.22, 1.22), 0.12)
	tw.chain().tween_property(node, "scale", Vector2(1.0, 1.0), 0.22)


func _pulse_elevator_handoff() -> void:
	if not is_instance_valid(top_bar_crate_icon):
		return
	top_bar_crate_icon.scale = Vector2(1.0, 1.0)
	top_bar_crate_icon.modulate = Color(1, 1, 1)
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.set_parallel(true)
	tw.tween_property(top_bar_crate_icon, "scale", Vector2(1.6, 1.6), 0.14)
	tw.tween_property(top_bar_crate_icon, "modulate", Color(1.6, 1.35, 0.7), 0.14)
	tw.chain().set_parallel(true)
	tw.tween_property(top_bar_crate_icon, "scale", Vector2(1.0, 1.0), 0.26)
	tw.tween_property(top_bar_crate_icon, "modulate", Color(1, 1, 1), 0.26)

	# El Ascensorista real (ya de vuelta en el Piso 0, ver _elevator_pass)
	# rebota en el mismo instante — así se lee como "bajó, dejó la carga, y
	# eso es lo que el Recolector está por levantar", en vez de un envase
	# solo que aparece brillando sin conexión con nada.
	_pulse_icon(elevator_sprite)


func _run_collector_loop() -> void:
	while is_inside_tree():
		await _collector_pass(true)
		await _collector_pass(false)


func _collector_pass_duration() -> float:
	var factor: float = GameManager.collector_capacity_per_second() / GameManager.COLLECTOR_BASE_CAPACITY
	var duration: float = COLLECTOR_BASE_PASS_SECONDS / max(factor, 0.01)
	return clamp(duration, COLLECTOR_MIN_PASS_SECONDS, COLLECTOR_MAX_PASS_SECONDS)


# going_right = true: el Recolector viaja hacia el almacén (a la derecha),
# con el material que le dejó el Ascensorista. Al llegar, se confirma con un
# "vendido" flotante — el Dinero de arriba ya viene subiendo solo (la
# producción real es continua, no por viaje), esto es la confirmación
# visual de que ese material ya se convirtió en plata.
func _collector_pass(going_right: bool) -> void:
	if not is_inside_tree() or not is_instance_valid(collector_sprite):
		return
	# Mismo motivo que en _elevator_pass(): quieto (y sin mostrar "vendido")
	# hasta que el Recolector esté automatizado de verdad.
	if not GameManager.roles["recolector"].get("automated", false):
		await get_tree().create_timer(0.5).timeout
		return
	# Antes miraba siempre para el mismo lado sin importar hacia dónde
	# caminaba (se veía "de espaldas" la mitad del recorrido) — ahora mira
	# hacia donde va, igual que el Minero.
	collector_sprite.flip_h = not going_right
	var base_y: float = collector_sprite.position.y
	var target_x: float = COLLECTOR_START_X + COLLECTOR_TRACK_WIDTH - COLLECTOR_SPRITE_SIZE.x if going_right else COLLECTOR_START_X
	var duration: float = _collector_pass_duration()
	var tween := create_tween()
	tween.set_parallel(true)
	# Antes deslizaba en línea recta a velocidad constante; ahora acelera y
	# frena suave (set_trans/ease) para el desplazamiento en sí.
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(collector_sprite, "position:x", target_x, duration)
	# Pisadas a un RITMO FIJO (COLLECTOR_STEP_RATE pisadas/seg, igual que el
	# Minero) — a pedido del usuario: "mejorar los movimientos de caminata del
	# almacenero, así como se mejoró el del minero". Antes el rebote usaba un
	# número FIJO de pisadas (COLLECTOR_BOB_STEPS) repartidas sobre la
	# duración completa del tramo (0→1 de progreso) — como esa duración varía
	# mucho según qué tan rápido produce el Recolector (0.5 a 3 segundos), el
	# mismo puñado de pisadas quedaba estirado o comprimido: en producciones
	# lentas se veía como 1-2 rebotes lentos en vez de una caminata de
	# verdad, y en las rápidas, un temblor demasiado veloz. Ahora el argumento
	# del seno es el TIEMPO TRANSCURRIDO (no la fracción 0-1), así que la
	# cadencia es siempre la misma sin importar cuánto dure el tramo — un
	# tramo más largo simplemente se ve con MÁS pisadas, no con las mismas
	# pisadas más lentas.
	var bob_step := func(elapsed: float) -> void:
		if is_instance_valid(collector_sprite):
			collector_sprite.position.y = base_y - absf(sin(elapsed * COLLECTOR_STEP_RATE * PI)) * COLLECTOR_BOB_AMPLITUDE
	tween.tween_method(bob_step, 0.0, duration, duration)
	await tween.finished
	if is_instance_valid(collector_sprite):
		collector_sprite.position.y = base_y
	if going_right and is_instance_valid(collector_sprite):
		_spawn_floating_text(collector_sprite.global_position, "vendido")
		_spawn_coin_burst(collector_sprite.global_position)
		# Rebote del ícono de Dinero del HUD — a pedido del usuario (plan de
		# 100+ mejoras, categoría B/E), solo en ESTE momento puntual (la
		# venta, no cada vez que el Dinero sube un poco más por la
		# producción continua, que sería demasiado seguido/spam visual).
		_pulse_icon(money_icon)


# ============================================================
# Popup modal — reemplaza a la vieja sección fija de "Almacén" de arriba.
# Se abre al tocar un potenciador instalado (piso o rol) o el ícono 🎒 del
# HUD. Nunca se reconstruye solo (ni por señal ni por el respaldo de 1 seg):
# solo cambia en respuesta directa a un botón tocado adentro del popup mismo,
# para no repetir el bug de "se rompe el clic a mitad de camino".
# ============================================================

func _build_popup_layer() -> void:
	popup_layer = Control.new()
	popup_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	popup_layer.visible = false
	add_child(popup_layer)

	var backdrop := ColorRect.new()
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	backdrop.color = Color(0, 0, 0, 0.62)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_close_popup()
	)
	popup_layer.add_child(backdrop)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup_layer.add_child(center)

	const POPUP_WIDTH := 320.0
	const POPUP_CONTENT_MARGIN := 18.0
	popup_panel = PanelContainer.new()
	popup_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	popup_panel.custom_minimum_size = Vector2(POPUP_WIDTH, 0)
	popup_base_panel_sb = StyleBoxFlat.new()
	popup_base_panel_sb.bg_color = Color(0.106, 0.09, 0.075, 0.98)
	popup_base_panel_sb.corner_radius_top_left = 16
	popup_base_panel_sb.corner_radius_top_right = 16
	popup_base_panel_sb.corner_radius_bottom_left = 16
	popup_base_panel_sb.corner_radius_bottom_right = 16
	popup_base_panel_sb.content_margin_left = POPUP_CONTENT_MARGIN
	popup_base_panel_sb.content_margin_right = POPUP_CONTENT_MARGIN
	popup_base_panel_sb.content_margin_top = 16
	popup_base_panel_sb.content_margin_bottom = 16
	popup_base_panel_sb.border_width_left = 2
	popup_base_panel_sb.border_width_right = 2
	popup_base_panel_sb.border_width_top = 2
	popup_base_panel_sb.border_width_bottom = 2
	popup_base_panel_sb.border_color = Color(0.271, 0.227, 0.180)
	popup_panel.add_theme_stylebox_override("panel", popup_base_panel_sb)
	center.add_child(popup_panel)

	var popup_scroll := ScrollContainer.new()
	popup_scroll.custom_minimum_size = Vector2(0, 420)
	popup_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	popup_panel.add_child(popup_scroll)

	popup_content = VBoxContainer.new()
	popup_content.add_theme_constant_override("separation", 8)
	# Con scroll horizontal deshabilitado uno esperaría que el ScrollContainer
	# fuerce a su hijo a ocupar todo el ancho disponible — en la práctica NO
	# es así (confirmado con prints en tiempo real: popup_content terminaba
	# con solo 145px de ancho en un panel de 320px). Sin un ancho mínimo
	# explícito, cualquier Label con autowrap adentro no tiene contra qué
	# envolver, colapsa a un ancho casi nulo, y el layout entero se
	# retroalimenta angostándose (se vio como texto en una sola columna de
	# una palabra por línea). Fijar el mínimo acá, una sola vez, lo evita
	# de raíz para todos los popups.
	popup_content.custom_minimum_size = Vector2(POPUP_WIDTH - POPUP_CONTENT_MARGIN * 2.0, 0)
	popup_scroll.add_child(popup_content)

	# Capa para el confetti de hitos de Nivel (ver _spawn_confetti) — último
	# hijo de popup_layer a propósito, para que se vea POR ENCIMA del propio
	# popup (a diferencia de fx_layer, que va deliberadamente por DEBAJO de
	# los popups desde la parte 41, para que los pedacitos de carbón no
	# taparan texto). El confetti solo se dispara desde una acción que pasa
	# con un popup abierto (subir de Nivel un piso), así que alcanza con que
	# viva adentro de popup_layer en vez de en la raíz.
	confetti_layer = Control.new()
	confetti_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	confetti_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup_layer.add_child(confetti_layer)


# tint: color sutil propio de cada tipo de popup (Prestigio violeta/cristal,
# Almacén dorado, etc.) en vez de que todos los popups se vean exactamente
# iguales — Color(0,0,0,0) (el default) deja el panel sin teñir, como antes.
func _open_popup(title: String, builder: Callable, tint: Color = Color(0, 0, 0, 0)) -> void:
	_current_popup_open = func(): _render_popup(title, builder, tint)
	_current_popup_open.call()


func _render_popup(title: String, builder: Callable, tint: Color = Color(0, 0, 0, 0)) -> void:
	# Se nota si este llamado es la PRIMERA vez que se abre (popup_layer
	# todavía no estaba visible) o un refresco de uno ya abierto (cambiar de
	# cantidad, comprar algo) — el fundido+acercamiento de apertura
	# (_play_popup_open_animation) solo tiene que jugar la primera vez, nunca
	# en cada refresco, si no se repetiría con cada click.
	var is_fresh_open: bool = not popup_layer.visible

	for child in popup_content.get_children():
		child.queue_free()

	if tint.a > 0.0:
		var tinted_sb: StyleBoxFlat = popup_base_panel_sb.duplicate()
		tinted_sb.bg_color = popup_base_panel_sb.bg_color.lerp(tint, 0.22)
		tinted_sb.border_color = popup_base_panel_sb.border_color.lerp(tint, 0.5)
		popup_panel.add_theme_stylebox_override("panel", tinted_sb)
	else:
		popup_panel.add_theme_stylebox_override("panel", popup_base_panel_sb)

	var header := HBoxContainer.new()
	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.add_theme_font_size_override("font_size", 20)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_lbl)

	# Botón X circular arriba a la derecha (a pedido del usuario, comparando
	# con la captura de referencia) — además del "Cerrar" de abajo, que se
	# deja para no perder un botón grande y cómodo al pulgar en pantallas
	# chicas.
	var close_x_btn := Button.new()
	close_x_btn.icon = ICON_CLOSE_X
	close_x_btn.custom_minimum_size = Vector2(32, 32)
	var close_x_sb := StyleBoxFlat.new()
	close_x_sb.bg_color = Color(1, 1, 1, 0.08)
	close_x_sb.corner_radius_top_left = 16
	close_x_sb.corner_radius_top_right = 16
	close_x_sb.corner_radius_bottom_left = 16
	close_x_sb.corner_radius_bottom_right = 16
	close_x_btn.add_theme_stylebox_override("normal", close_x_sb)
	close_x_btn.add_theme_stylebox_override("hover", close_x_sb)
	close_x_btn.add_theme_stylebox_override("pressed", close_x_sb)
	close_x_btn.add_theme_stylebox_override("focus", close_x_sb)
	close_x_btn.pressed.connect(_close_popup)
	header.add_child(close_x_btn)
	popup_content.add_child(header)
	popup_content.add_child(HSeparator.new())

	builder.call(popup_content)

	popup_content.add_child(HSeparator.new())
	var close_btn := Button.new()
	close_btn.text = Localization.t("close")
	close_btn.pressed.connect(_close_popup)
	popup_content.add_child(close_btn)

	popup_layer.visible = true
	if is_fresh_open:
		_play_popup_open_animation()


# Fundido + acercamiento al abrir un popup (de 0.9 a 1.0 de escala, de
# transparente a opaco) — a pedido del usuario, plan de 100+ mejoras
# visuales, categoría F. `await` 1 cuadro antes de animar: recién creado en
# este mismo cuadro, `popup_panel.size` todavía puede ser (0,0) hasta que el
# motor termine de acomodar el layout, y pivot_offset necesita el tamaño
# real para centrar el escalado en el medio del panel, no en su esquina.
func _play_popup_open_animation() -> void:
	if not is_instance_valid(popup_panel):
		return
	await get_tree().process_frame
	if not is_instance_valid(popup_panel):
		return
	popup_panel.pivot_offset = popup_panel.size / 2.0
	popup_panel.scale = Vector2(0.9, 0.9)
	popup_panel.modulate.a = 0.0
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.set_parallel(true)
	tw.tween_property(popup_panel, "scale", Vector2(1.0, 1.0), 0.22)
	tw.tween_property(popup_panel, "modulate:a", 1.0, 0.16)


# Vuelve a dibujar el popup abierto (usado después de comprar/instalar/quitar,
# SIEMPRE en respuesta directa a un botón del popup — nunca por un timer).
func _refresh_open_popup() -> void:
	if popup_layer.visible and _current_popup_open.is_valid():
		_current_popup_open.call()


func _close_popup() -> void:
	popup_layer.visible = false
	_current_popup_open = Callable()


func _open_floor_popup(floor_index: int) -> void:
	_open_popup("Piso %d — Minero" % (floor_index + 1), func(container):
		_fill_install_popup(container, "minero", floor_index)
	)


# Nivel de piso (infinito, aparte de los potenciadores) — ver GameManager
# floor_effective_production()/floor_level_up_cost()/level_up_floor().
func _open_floor_level_popup(floor_index: int) -> void:
	var level: int = int(GameManager.floors[floor_index].get("level", 1))
	_floor_level_buy_qty = 1
	_open_popup("Piso %d — Nivel %d" % [floor_index + 1, level], func(container):
		_fill_floor_level_popup(container, floor_index)
	)


# Nivel de Ascensorista/Recolector — a pedido del usuario ("el ascensorista
# no tiene niveles"), mismo sistema y mismo tope que el Nivel de piso de
# arriba, ver GameManager role_level_up_cost()/level_up_role()/
# elevator_capacity_per_second()/collector_capacity_per_second().
func _open_role_level_popup(role_name: String) -> void:
	var level: int = int(GameManager.roles[role_name].get("level", 1))
	_role_level_buy_qty = 1
	_open_popup(Localization.t("role_level_title") % [_role_display_name(role_name), level], func(container):
		_fill_role_level_popup(container, role_name)
	)


# Rediseñado a pedido del usuario, comparando con una captura de referencia
# de otro juego idle (popup "Elevator Level N"): retrato + flecha verde con
# el total de niveles a comprar + barra de progreso hacia el próximo
# aumento de Mineros, una lista de estadísticas (producción, Mineros) con su
# delta en verde, y un selector de cantidad (x1/x10/x50/Max) + costo total +
# botón grande "Subir" abajo — en vez de las 2 líneas de texto + 1 botón de
# antes.
func _fill_floor_level_popup(container: VBoxContainer, floor_index: int) -> void:
	var f: Dictionary = GameManager.floors[floor_index]
	var level: int = int(f.get("level", 1))
	# Tope de Nivel (a pedido del usuario) — con el piso ya en FLOOR_MAX_LEVEL
	# no hay nada para comprar: qty/cost quedan en 0 y más abajo se omiten el
	# selector x1/x10/x50/Max y el botón "Subir", reemplazados por un aviso.
	var is_maxed: bool = GameManager.floor_is_level_maxed(floor_index)

	# Cantidad a comprar según el selector (ver _build_floor_qty_selector_row) —
	# "Max" (-1) se resuelve acá mismo a cuántos niveles alcanzan con el
	# Dinero actual; si no alcanza ni para 1 (de cualquier modo, incluido
	# Max), se deja en 1 para poder seguir mostrando su costo/falta de plata.
	var qty: int = 0 if is_maxed else _floor_level_buy_qty
	if not is_maxed and qty < 0:
		qty = max(1, GameManager.floor_max_affordable_levels(floor_index))
	var cost: float = GameManager.floor_bulk_level_cost(floor_index, qty)
	var can_afford: bool = GameManager.money >= cost

	var next_level: int = level + qty
	var current_production: float = GameManager.floor_effective_production(f)
	var next_production: float = f["production"] * pow(GameManager.FLOOR_LEVEL_PRODUCTION_GROWTH, next_level - 1)
	var current_miners: int = GameManager.floor_miner_count(level)
	var next_miners: int = GameManager.floor_miner_count(next_level)

	# ---------- Encabezado: retrato + flecha "+N" + barra hacia el próximo
	# aumento de Mineros ----------
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	container.add_child(header)

	var portrait := TextureRect.new()
	portrait.texture = _current_role_texture("minero")
	portrait.custom_minimum_size = Vector2(56, 62)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	header.add_child(portrait)

	var arrow_box := VBoxContainer.new()
	arrow_box.alignment = BoxContainer.ALIGNMENT_CENTER
	arrow_box.add_theme_constant_override("separation", 0)
	var arrow_icon := TextureRect.new()
	arrow_icon.texture = ICON_ARROW_UP
	arrow_icon.custom_minimum_size = Vector2(34, 34)
	arrow_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	arrow_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arrow_icon.modulate = Color(0.4, 0.85, 0.35)
	arrow_box.add_child(arrow_icon)
	var arrow_lbl := Label.new()
	arrow_lbl.text = "MAX" if is_maxed else ("+%d" % qty)
	arrow_lbl.add_theme_font_size_override("font_size", 14)
	arrow_lbl.add_theme_color_override("font_color", Color(0.4, 0.85, 0.35))
	arrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow_box.add_child(arrow_lbl)
	header.add_child(arrow_box)

	var progress_box := VBoxContainer.new()
	progress_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	progress_box.add_theme_constant_override("separation", 4)
	header.add_child(progress_box)

	var milestone_prev := 1
	var milestone_next := -1
	for m in FLOOR_LEVEL_MILESTONES:
		if m <= level:
			milestone_prev = m
		elif milestone_next < 0:
			milestone_next = m
	var hint_lbl := Label.new()
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	if milestone_next < 0:
		hint_lbl.text = "Mineros al máximo (%d)" % current_miners
		progress_box.add_child(hint_lbl)
		progress_box.add_child(_build_progress_bar(1.0, Color(0.4, 0.85, 0.35)))
	else:
		hint_lbl.text = "Próximo aumento de Mineros en el nivel %d" % milestone_next
		progress_box.add_child(hint_lbl)
		var span: float = float(milestone_next - milestone_prev)
		var into: float = float(min(level, milestone_next) - milestone_prev)
		progress_box.add_child(_build_progress_bar(into / span if span > 0.0 else 1.0, Color(0.4, 0.85, 0.35)))

	container.add_child(HSeparator.new())

	# ---------- Estadísticas: valor actual + delta en verde ----------
	container.add_child(_build_floor_level_stat_row(ICON_SPARKLE, "Producción", "%s/seg" % GameManager.format_number(current_production), "" if is_maxed else "+%s/seg" % GameManager.format_number(next_production - current_production)))
	if is_maxed:
		container.add_child(_build_floor_level_stat_row(ICON_PICKAXE, "Mineros picando", "%d" % current_miners, ""))
	elif next_miners > current_miners:
		container.add_child(_build_floor_level_stat_row(ICON_PICKAXE, "Mineros picando", "%d" % current_miners, "+%d" % (next_miners - current_miners)))
	else:
		container.add_child(_build_floor_level_stat_row(ICON_PICKAXE, "Mineros picando", "%d" % current_miners, ""))

	container.add_child(HSeparator.new())

	# ---------- Tope de Nivel alcanzado: sin selector ni botón "Subir",
	# un solo aviso (a pedido del usuario, ver FLOOR_MAX_LEVEL) ----------
	if is_maxed:
		var maxed_box := HBoxContainer.new()
		maxed_box.alignment = BoxContainer.ALIGNMENT_CENTER
		maxed_box.add_theme_constant_override("separation", 8)
		maxed_box.custom_minimum_size = Vector2(0, 52)
		var maxed_icon := TextureRect.new()
		maxed_icon.texture = ICON_TROPHY
		maxed_icon.custom_minimum_size = Vector2(24, 24)
		maxed_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		maxed_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		maxed_box.add_child(maxed_icon)
		var maxed_lbl := Label.new()
		maxed_lbl.text = Localization.t("floor_level_maxed") % GameManager.FLOOR_MAX_LEVEL
		maxed_lbl.add_theme_font_size_override("font_size", 16)
		maxed_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
		maxed_box.add_child(maxed_lbl)
		container.add_child(maxed_box)
		return

	# ---------- Selector de cantidad + costo + botón "Subir" ----------
	container.add_child(_build_floor_qty_selector_row(floor_index))

	var up_btn := Button.new()
	up_btn.custom_minimum_size = Vector2(0, 52)
	var up_sb := StyleBoxFlat.new()
	up_sb.corner_radius_top_left = 12
	up_sb.corner_radius_top_right = 12
	up_sb.corner_radius_bottom_left = 12
	up_sb.corner_radius_bottom_right = 12
	up_sb.border_width_bottom = 4
	if can_afford:
		up_sb.bg_color = Color(0.286, 0.608, 0.286)
		up_sb.border_color = Color(0.184, 0.408, 0.184)
	else:
		up_sb.bg_color = Color(0.3, 0.27, 0.22)
		up_sb.border_color = Color(0.2, 0.18, 0.15)
	up_btn.add_theme_stylebox_override("normal", up_sb)
	up_btn.add_theme_stylebox_override("hover", up_sb)
	up_btn.add_theme_stylebox_override("pressed", up_sb)
	up_btn.add_theme_stylebox_override("focus", up_sb)
	up_btn.add_theme_font_size_override("font_size", 16)
	up_btn.icon = ICON_SPARKLE
	# Antes `disabled = true` cuando no alcanzaba — a pedido del usuario (plan
	# de 100+ mejoras, categoría I), el botón queda siempre tocable: si no
	# alcanza, vibra en vez de no responder.
	if can_afford:
		up_btn.text = Localization.t("level_up_buy") % [qty, GameManager.format_number(cost)]
	else:
		up_btn.text = Localization.t("level_up_short") % GameManager.format_number(cost - GameManager.money)
	var idx := floor_index
	var qty_to_buy := qty
	var up_btn_ref := up_btn
	var could_afford := can_afford
	up_btn.pressed.connect(func():
		if not could_afford:
			_shake_node(up_btn_ref)
			return
		var old_level: int = int(GameManager.floors[idx].get("level", 1))
		var bought := GameManager.level_up_floor_multi(idx, qty_to_buy)
		if bought > 0:
			SoundManager.play_sfx("level_up")
			# Estela/destello de "éxito" en CUALQUIER subida de nivel, no
			# solo en los hitos — a pedido del usuario (plan de 100+
			# mejoras, categoría I). `popup_panel` sigue existiendo
			# después de _refresh_open_popup() (ese llamado solo destruye
			# los hijos de `popup_content`, nunca el panel en sí), así
			# que el brillo no se corta a mitad de camino.
			if is_instance_valid(popup_panel):
				popup_panel.modulate = Color(1.3, 1.25, 0.9)
				var flash_tw := create_tween()
				flash_tw.tween_property(popup_panel, "modulate", Color(1, 1, 1), 0.3)
			var new_level: int = old_level + bought
			var hit_milestone := false
			for m in FLOOR_LEVEL_MILESTONES:
				if m > old_level and m <= new_level:
					hit_milestone = true
					break
			if hit_milestone and is_instance_valid(popup_panel):
				_spawn_confetti(popup_panel.global_position + popup_panel.size / 2.0)
		_refresh_open_popup()
	)
	container.add_child(up_btn)


# Una fila de estadística del popup de Nivel: ícono + etiqueta a la
# izquierda, valor actual + delta en verde a la derecha (delta vacío si
# comprar `qty` no cambia ese valor, p. ej. los Mineros entre dos hitos).
func _build_floor_level_stat_row(icon: Texture2D, label_text: String, value_text: String, delta_text: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)

	var icon_rect := TextureRect.new()
	icon_rect.texture = icon
	icon_rect.custom_minimum_size = Vector2(20, 20)
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	row.add_child(icon_rect)

	var label := Label.new()
	label.text = label_text
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)

	var value_lbl := Label.new()
	value_lbl.text = value_text
	row.add_child(value_lbl)

	if not delta_text.is_empty():
		var delta_lbl := Label.new()
		delta_lbl.text = delta_text
		delta_lbl.add_theme_color_override("font_color", Color(0.4, 0.85, 0.35))
		row.add_child(delta_lbl)

	return row


# Selector x1/x10/x50/Max — el botón de la cantidad elegida queda resaltado.
# Tocar uno solo vuelve a pintar el popup (_refresh_open_popup), no compra
# nada todavía (eso lo hace el botón "Subir" de más abajo, con esa cantidad).
func _build_floor_qty_selector_row(floor_index: int) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var options := [[1, "x1"], [10, "x10"], [50, "x50"], [-1, "Max"]]
	for opt in options:
		var qty_value: int = opt[0]
		var btn := Button.new()
		btn.text = opt[1]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var selected: bool = qty_value == _floor_level_buy_qty
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.231, 0.447, 0.722) if selected else Color(0.169, 0.141, 0.114)
		sb.corner_radius_top_left = 8
		sb.corner_radius_top_right = 8
		sb.corner_radius_bottom_left = 8
		sb.corner_radius_bottom_right = 8
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("focus", sb)
		btn.pressed.connect(func():
			_floor_level_buy_qty = qty_value
			_refresh_open_popup()
		)
		row.add_child(btn)
	return row


# Versión para Ascensorista/Recolector de _fill_floor_level_popup de arriba —
# misma estructura (retrato + flecha "+N", estadística con delta, selector +
# botón "Subir"/"Nivel máximo"), sin la barra de "próximo aumento de
# Mineros" (eso es puramente del Minero/piso, acá no aplica). La estadística
# que se muestra es la capacidad (unidades/seg de material que mueve o
# vende), que es justo lo que GameManager sube con ROLE_LEVEL_CAPACITY_GROWTH.
func _fill_role_level_popup(container: VBoxContainer, role_name: String) -> void:
	var role: Dictionary = GameManager.roles[role_name]
	var level: int = int(role.get("level", 1))
	var is_maxed: bool = GameManager.role_is_level_maxed(role_name)

	var qty: int = 0 if is_maxed else _role_level_buy_qty
	if not is_maxed and qty < 0:
		qty = max(1, GameManager.role_max_affordable_levels(role_name))
	var cost: float = GameManager.role_bulk_level_cost(role_name, qty)
	var can_afford: bool = GameManager.money >= cost

	var current_capacity: float = GameManager.elevator_capacity_per_second() if role_name == "ascensorista" else GameManager.collector_capacity_per_second()
	# Capacidad proyectada con `qty` niveles más — misma fórmula que
	# elevator_capacity_per_second()/collector_capacity_per_second(), pero
	# aislando solo el factor del Nivel (el resto de multiplicadores no
	# cambia al comprar niveles, así que se puede factorizar afuera).
	var level_factor_now: float = pow(GameManager.ROLE_LEVEL_CAPACITY_GROWTH, level - 1)
	var level_factor_next: float = pow(GameManager.ROLE_LEVEL_CAPACITY_GROWTH, level + qty - 1)
	var next_capacity: float = current_capacity * (level_factor_next / level_factor_now) if level_factor_now > 0.0 else current_capacity

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	container.add_child(header)

	var portrait := TextureRect.new()
	portrait.texture = _current_role_texture(role_name)
	portrait.custom_minimum_size = Vector2(56, 62)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	header.add_child(portrait)

	var arrow_box := VBoxContainer.new()
	arrow_box.alignment = BoxContainer.ALIGNMENT_CENTER
	arrow_box.add_theme_constant_override("separation", 0)
	var arrow_icon := TextureRect.new()
	arrow_icon.texture = ICON_ARROW_UP
	arrow_icon.custom_minimum_size = Vector2(34, 34)
	arrow_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	arrow_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	arrow_icon.modulate = Color(0.4, 0.85, 0.35)
	arrow_box.add_child(arrow_icon)
	var arrow_lbl := Label.new()
	arrow_lbl.text = "MAX" if is_maxed else ("+%d" % qty)
	arrow_lbl.add_theme_font_size_override("font_size", 14)
	arrow_lbl.add_theme_color_override("font_color", Color(0.4, 0.85, 0.35))
	arrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow_box.add_child(arrow_lbl)
	header.add_child(arrow_box)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	var title_lbl := Label.new()
	title_lbl.text = Localization.t("role_level_title") % [_role_display_name(role_name), level]
	title_lbl.add_theme_font_size_override("font_size", 15)
	title_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	title_box.add_child(title_lbl)
	header.add_child(title_box)

	container.add_child(HSeparator.new())

	container.add_child(_build_floor_level_stat_row(ICON_SPARKLE, "Capacidad", "%s/seg" % GameManager.format_number(current_capacity), "" if is_maxed else "+%s/seg" % GameManager.format_number(next_capacity - current_capacity)))

	container.add_child(HSeparator.new())

	if is_maxed:
		var maxed_box := HBoxContainer.new()
		maxed_box.alignment = BoxContainer.ALIGNMENT_CENTER
		maxed_box.add_theme_constant_override("separation", 8)
		maxed_box.custom_minimum_size = Vector2(0, 52)
		var maxed_icon := TextureRect.new()
		maxed_icon.texture = ICON_TROPHY
		maxed_icon.custom_minimum_size = Vector2(24, 24)
		maxed_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		maxed_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		maxed_box.add_child(maxed_icon)
		var maxed_lbl := Label.new()
		maxed_lbl.text = Localization.t("floor_level_maxed") % GameManager.FLOOR_MAX_LEVEL
		maxed_lbl.add_theme_font_size_override("font_size", 16)
		maxed_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
		maxed_box.add_child(maxed_lbl)
		container.add_child(maxed_box)
		return

	container.add_child(_build_role_qty_selector_row(role_name))

	var up_btn := Button.new()
	up_btn.custom_minimum_size = Vector2(0, 52)
	var up_sb := StyleBoxFlat.new()
	up_sb.corner_radius_top_left = 12
	up_sb.corner_radius_top_right = 12
	up_sb.corner_radius_bottom_left = 12
	up_sb.corner_radius_bottom_right = 12
	up_sb.border_width_bottom = 4
	if can_afford:
		up_sb.bg_color = Color(0.286, 0.608, 0.286)
		up_sb.border_color = Color(0.184, 0.408, 0.184)
	else:
		up_sb.bg_color = Color(0.3, 0.27, 0.22)
		up_sb.border_color = Color(0.2, 0.18, 0.15)
	up_btn.add_theme_stylebox_override("normal", up_sb)
	up_btn.add_theme_stylebox_override("hover", up_sb)
	up_btn.add_theme_stylebox_override("pressed", up_sb)
	up_btn.add_theme_stylebox_override("focus", up_sb)
	up_btn.add_theme_font_size_override("font_size", 16)
	up_btn.icon = ICON_SPARKLE
	if can_afford:
		up_btn.text = Localization.t("level_up_buy") % [qty, GameManager.format_number(cost)]
	else:
		up_btn.text = Localization.t("level_up_short") % GameManager.format_number(cost - GameManager.money)
	var role_name_fixed := role_name
	var qty_to_buy := qty
	var up_btn_ref := up_btn
	var could_afford := can_afford
	up_btn.pressed.connect(func():
		if not could_afford:
			_shake_node(up_btn_ref)
			return
		var bought := GameManager.level_up_role_multi(role_name_fixed, qty_to_buy)
		if bought > 0:
			SoundManager.play_sfx("level_up")
			if is_instance_valid(popup_panel):
				popup_panel.modulate = Color(1.3, 1.25, 0.9)
				var flash_tw := create_tween()
				flash_tw.tween_property(popup_panel, "modulate", Color(1, 1, 1), 0.3)
		_refresh_open_popup()
	)
	container.add_child(up_btn)


# Mismo selector x1/x10/x50/Max de _build_floor_qty_selector_row, adaptado a
# `_role_level_buy_qty`/GameManager.role_*.
func _build_role_qty_selector_row(role_name: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var options := [[1, "x1"], [10, "x10"], [50, "x50"], [-1, "Max"]]
	for opt in options:
		var qty_value: int = opt[0]
		var btn := Button.new()
		btn.text = opt[1]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var selected: bool = qty_value == _role_level_buy_qty
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.231, 0.447, 0.722) if selected else Color(0.169, 0.141, 0.114)
		sb.corner_radius_top_left = 8
		sb.corner_radius_top_right = 8
		sb.corner_radius_bottom_left = 8
		sb.corner_radius_bottom_right = 8
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("focus", sb)
		btn.pressed.connect(func():
			_role_level_buy_qty = qty_value
			_refresh_open_popup()
		)
		row.add_child(btn)
	return row


# Se abre con el ícono del Minero en el HUD de arriba (ver _build_top_bar).
# Antes cada piso automatizado mostraba su propio texto ("Piso N — produce...")
# y botón "Cambiar potenciador" en la lista principal — con 12 pisos eso podía
# ser 12 botones sueltos en pantalla. Ahora esa lista entera vive acá adentro,
# y en la lista principal los pisos automatizados quedan solo con la escena
# (el Minero picando), sin texto ni botón encima.
func _open_minero_overview_popup() -> void:
	_open_popup(_role_display_name("minero"), func(container):
		_fill_minero_overview_popup(container)
	)


func _fill_minero_overview_popup(container: VBoxContainer) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	var header_icon := TextureRect.new()
	header_icon.texture = _current_role_texture("minero")
	header_icon.custom_minimum_size = Vector2(40, 44)
	header_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	header_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	header.add_child(header_icon)
	var header_title := Label.new()
	header_title.text = _role_display_name("minero")
	header_title.add_theme_font_size_override("font_size", 18)
	header.add_child(header_title)
	container.add_child(header)

	var status_lbl := Label.new()
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	status_lbl.text = _minero_status_text()
	container.add_child(status_lbl)

	var buffs_text := _role_relevant_buffs_text("minero")
	if buffs_text != "":
		var buffs_lbl := Label.new()
		buffs_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		buffs_lbl.text = buffs_text
		container.add_child(buffs_lbl)

	container.add_child(HSeparator.new())

	var found_any := false
	for i in range(GameManager.floors.size()):
		var f: Dictionary = GameManager.floors[i]
		if not f.get("automated", false):
			continue
		found_any = true

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var pot = f.get("potenciador")
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "Piso %d — %s" % [i + 1, "sin potenciador" if pot == null else GameManager.potenciador_label(pot)]
		row.add_child(lbl)

		var change_btn := Button.new()
		change_btn.text = "Cambiar"
		change_btn.icon = ICON_SWAP
		var idx := i
		change_btn.pressed.connect(func(): _open_floor_popup(idx))
		row.add_child(change_btn)

		container.add_child(row)

	if not found_any:
		var empty_lbl := Label.new()
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		empty_lbl.text = "(todavía no automatizaste ningún piso — tocá 'Trabajar' en la lista de pisos para empezar)"
		empty_lbl.modulate = Color(1, 1, 1, 0.6)
		container.add_child(empty_lbl)


func _open_role_popup(role_name: String) -> void:
	_open_popup(_role_display_name(role_name), func(container):
		_fill_install_popup(container, role_name, -1)
	)


func _open_general_popup() -> void:
	_open_popup(Localization.t("tooltip_booster_stash"), func(container):
		_fill_general_popup(container)
	, Color(0.8, 0.6, 0.25))


func _open_prestige_popup() -> void:
	GameManager.mark_feature_discovered("prestige")
	_open_popup(Localization.t("prestige_title"), func(container):
		_fill_prestige_popup(container)
	, Color(0.45, 0.55, 0.95))


func _open_mine_popup() -> void:
	GameManager.mark_feature_discovered("mine")
	_open_popup(Localization.t("choose_mine_title"), func(container):
		_fill_mine_popup(container)
	)


func _open_remove_ads_popup() -> void:
	_open_popup(Localization.t("tooltip_remove_ads"), func(container):
		_fill_remove_ads_popup(container)
	)


# Compra única real ($20) para no ver más anuncios. El cobro real todavía no
# se puede procesar (falta el export a Android + la cuenta de Google Play
# con Billing configurado) — mientras tanto, se puede simular la compra
# para probar que el resto del sistema (esconder el botón de ver anuncio,
# guardarlo entre sesiones) funciona bien.
func _fill_remove_ads_popup(container: VBoxContainer) -> void:
	if GameManager.premium_active and not GameManager.ads_removed:
		var premium_lbl := Label.new()
		premium_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		premium_lbl.text = "Ya no ves anuncios — está incluido en tu suscripción PREMIUM."
		container.add_child(premium_lbl)
		return
	if GameManager.ads_removed:
		var done_lbl := Label.new()
		done_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		done_lbl.text = "Anuncios desactivados (simulado) — no vas a ver más el botón de \"Ver anuncio\"."
		container.add_child(done_lbl)

		container.add_child(HSeparator.new())

		var reset_note := Label.new()
		reset_note.autowrap_mode = TextServer.AUTOWRAP_WORD
		reset_note.text = "Esto es solo para pruebas — una compra real no tendría este botón."
		reset_note.modulate = Color(1, 1, 1, 0.5)
		container.add_child(reset_note)

		var reset_btn := Button.new()
		reset_btn.text = "Deshacer simulación (prueba)"
		reset_btn.pressed.connect(func():
			GameManager.debug_reset_remove_ads()
			_refresh_open_popup()
		)
		container.add_child(reset_btn)
		return

	var explain := Label.new()
	explain.autowrap_mode = TextServer.AUTOWRAP_WORD
	explain.text = "Compra única de $20 USD: no ver más anuncios en el juego."
	container.add_child(explain)

	container.add_child(HSeparator.new())

	_add_benefit_row(container, ICON_NO_ADS, "Sin interrupciones",
		"No más cortes de video mientras jugás — la partida sigue sin pausas.")
	_add_benefit_row(container, ICON_SPARKLE, "Pantalla más limpia",
		"Se libera el espacio que hoy ocupan los avisos.")
	_add_benefit_row(container, ICON_GIFT, "Apoyás el juego",
		"Ayudás a crear nuevas minas, personajes y contenido.")
	_add_benefit_row(container, ICON_CRYSTAL, "Pago único",
		"Se paga una sola vez — sin suscripciones ni cobros repetidos.")

	container.add_child(HSeparator.new())

	var honesty_note := Label.new()
	honesty_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	honesty_note.text = "El cobro real todavía no está disponible — falta activar el pago en Google Play. Mientras tanto podés simular la compra para probar el resto (sin gastar nada de verdad)."
	container.add_child(honesty_note)

	var buy_btn := Button.new()
	buy_btn.text = "Simular compra (prueba, sin cobro)"
	buy_btn.icon = ICON_NO_ADS
	buy_btn.pressed.connect(func():
		GameManager.buy_remove_ads_simulated()
		_refresh_open_popup()
	)
	container.add_child(buy_btn)


# Fase 14 (parte 111) — a pedido del usuario, plan de simplificación de
# botones: Evento, PREMIUM, Skins y Mascota (antes 4 íconos separados en la
# barra de abajo) ahora viven juntos en un solo popup con una sección por
# cada uno — mismo patrón ya probado en el popup de Logros (Misiones diarias
# + Logros, 2 secciones en 1 solo popup scrolleable). Las 4 funciones
# `_fill_*_popup` de abajo se reusan tal cual, sin tocar su contenido.
func _open_tienda_popup() -> void:
	GameManager.mark_feature_discovered("tienda")
	_open_popup(Localization.t("tienda_title"), func(container):
		_fill_tienda_popup(container)
	, Color(0.55, 0.35, 0.75))


func _fill_tienda_popup(container: VBoxContainer) -> void:
	var ev := GameManager.current_event()
	if not ev.is_empty():
		var event_title := Label.new()
		event_title.text = Localization.t("tienda_section_event")
		event_title.add_theme_font_size_override("font_size", 16)
		event_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
		container.add_child(event_title)
		_fill_event_popup(container)
		container.add_child(HSeparator.new())

	var premium_title := Label.new()
	premium_title.text = "PREMIUM"
	premium_title.add_theme_font_size_override("font_size", 16)
	premium_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(premium_title)
	_fill_premium_popup(container)

	container.add_child(HSeparator.new())

	var skins_title := Label.new()
	skins_title.text = Localization.t("tienda_section_skins")
	skins_title.add_theme_font_size_override("font_size", 16)
	skins_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(skins_title)
	_fill_skins_popup(container)

	container.add_child(HSeparator.new())

	var pets_title := Label.new()
	pets_title.text = Localization.t("tienda_section_pets")
	pets_title.add_theme_font_size_override("font_size", 16)
	pets_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(pets_title)
	_fill_pets_popup(container)

	container.add_child(HSeparator.new())

	# Fase 16 (parte 118) — igual criterio que Investigación/Expedición: el
	# Álbum tiene su propia pantalla (grilla de 20), acá solo va la entrada
	# con el progreso actual.
	var album_title := Label.new()
	album_title.text = Localization.t("tienda_section_album")
	album_title.add_theme_font_size_override("font_size", 16)
	album_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(album_title)
	var album_desc := Label.new()
	album_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	album_desc.text = Localization.t("album_intro")
	container.add_child(album_desc)
	var album_open_btn := Button.new()
	album_open_btn.text = Localization.t("album_open_btn") % [GameManager.minerals_collected.size(), GameManager.MINERALS.size()]
	album_open_btn.icon = ICON_SPARKLE
	album_open_btn.pressed.connect(func(): _open_album_popup())
	container.add_child(album_open_btn)


# Skins de personaje — a pedido del usuario: cambiar el traje de Minero/
# Ascensorista/Recolector, con costo (simulado, ver GameManager.
# buy_skin_simulated — mismo caso que PREMIUM/quitar anuncios, todavía sin
# pasarela de pago real) y, en algunas, un efecto de velocidad temporal
# activable (reusa active_buffs["efecto_<rol>"], igual que un potenciador).
func _fill_skins_popup(container: VBoxContainer) -> void:
	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	intro.text = Localization.t("skins_intro")
	container.add_child(intro)

	for role_name in _single_role_order_with_minero():
		container.add_child(HSeparator.new())
		var role_title := Label.new()
		role_title.text = _role_display_name(role_name)
		role_title.add_theme_font_size_override("font_size", 16)
		container.add_child(role_title)
		container.add_child(_build_skin_card(role_name, ""))
		for skin_id in GameManager.SKINS.keys():
			if GameManager.SKINS[skin_id]["role"] == role_name:
				container.add_child(_build_skin_card(role_name, skin_id))


# SINGLE_ROLE_ORDER (ver más abajo) solo trae Ascensorista/Recolector (los
# dos roles "sin pisos") — acá hace falta también Minero, así que es una
# función aparte en vez de reusar esa constante.
func _single_role_order_with_minero() -> Array:
	return ["minero", "ascensorista", "recolector"]


# Una "carta" del popup de Skins: retrato + nombre + precio/estado + botón de
# acción. `skin_id == ""` es la opción "look de siempre" (gratis, sin
# efecto) para poder volver atrás después de equipar una skin de pago.
func _build_skin_card(role_name: String, skin_id: String) -> Control:
	var is_default: bool = skin_id == ""
	var equipped: String = GameManager.equipped_skin.get(role_name, "")
	var is_equipped: bool = equipped == skin_id
	var owned: bool = is_default or GameManager.skin_owned(skin_id)

	var card := PanelContainer.new()
	var card_sb := StyleBoxFlat.new()
	card_sb.bg_color = Color(1.0, 0.85, 0.3, 0.12) if is_equipped else Color(1, 1, 1, 0.04)
	card_sb.corner_radius_top_left = 10
	card_sb.corner_radius_top_right = 10
	card_sb.corner_radius_bottom_left = 10
	card_sb.corner_radius_bottom_right = 10
	card_sb.content_margin_left = 8
	card_sb.content_margin_right = 8
	card_sb.content_margin_top = 6
	card_sb.content_margin_bottom = 6
	card.add_theme_stylebox_override("panel", card_sb)

	var card_box := VBoxContainer.new()
	card_box.add_theme_constant_override("separation", 6)
	card.add_child(card_box)

	# Fila de arriba: retrato + nombre/estado — el/los botón/es van ABAJO, en
	# su propia fila a todo el ancho (la tarjeta es angosta, ~320px de popup,
	# y "Comprar $X.XX" + "Activar efecto" no entraban al lado del retrato
	# sin recortarse).
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	card_box.add_child(top_row)

	var portrait := TextureRect.new()
	portrait.texture = ROLE_TEXTURES[role_name] if is_default else CHARACTER_SKIN_TEXTURES[skin_id]
	portrait.custom_minimum_size = Vector2(44, 48)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	top_row.add_child(portrait)

	var info_box := VBoxContainer.new()
	info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_box.add_theme_constant_override("separation", 2)
	top_row.add_child(info_box)

	var name_lbl := Label.new()
	name_lbl.text = Localization.t("skins_default_look") if is_default else Localization.t(GameManager.SKINS[skin_id]["name"])
	if is_equipped:
		name_lbl.text += " ✓"
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	info_box.add_child(name_lbl)

	if not is_default:
		var skin: Dictionary = GameManager.SKINS[skin_id]
		var sub_lbl := Label.new()
		sub_lbl.add_theme_font_size_override("font_size", 12)
		sub_lbl.modulate = Color(1, 1, 1, 0.75)
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		if skin.has("permanent_pct"):
			sub_lbl.text = Localization.t("skins_permanent_desc") % int(skin["permanent_pct"])
		elif skin.has("effect_pct"):
			sub_lbl.text = Localization.t("skins_effect_desc") % [int(skin["effect_pct"]), int(skin["effect_minutes"])]
		else:
			sub_lbl.text = Localization.t("skins_cosmetic_only")
		info_box.add_child(sub_lbl)

		# Duración: las baratas (con "duration_days") valen por 15 días desde
		# la compra, la Diamante (sin "duration_days") es para siempre — ver
		# GameManager.skin_expiry/skin_seconds_left.
		var duration_lbl := Label.new()
		duration_lbl.add_theme_font_size_override("font_size", 12)
		duration_lbl.modulate = Color(1.0, 0.85, 0.5, 0.9) if skin.has("duration_days") else Color(0.6, 1.0, 0.7, 0.9)
		duration_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		if skin.has("duration_days"):
			if owned:
				var days_left: int = int(ceil(GameManager.skin_seconds_left(skin_id) / 86400.0))
				duration_lbl.text = Localization.t("skins_expires_in") % max(1, days_left)
			else:
				duration_lbl.text = Localization.t("skins_duration_notice") % int(skin["duration_days"])
		else:
			duration_lbl.text = Localization.t("skins_permanent_notice")
		info_box.add_child(duration_lbl)

	if not owned:
		var skin: Dictionary = GameManager.SKINS[skin_id]
		var buy_btn := Button.new()
		buy_btn.text = Localization.t("skins_buy") % float(skin["price_usd"])
		buy_btn.pressed.connect(func():
			GameManager.buy_skin_simulated(skin_id)
			_refresh_open_popup()
		)
		card_box.add_child(buy_btn)
	else:
		if not is_equipped:
			var equip_btn := Button.new()
			equip_btn.text = Localization.t("skins_equip")
			equip_btn.pressed.connect(func():
				if is_default:
					GameManager.unequip_skin(role_name)
				else:
					GameManager.equip_skin(skin_id)
				_refresh_open_popup()
			)
			card_box.add_child(equip_btn)
		if not is_default and GameManager.SKINS[skin_id].has("effect_pct"):
			var buff: Dictionary = GameManager.active_buffs.get("efecto_" + role_name, {"active": false})
			var effect_btn := Button.new()
			effect_btn.text = Localization.t("skins_effect_active") if buff.get("active", false) else Localization.t("skins_activate_effect")
			effect_btn.disabled = buff.get("active", false)
			effect_btn.pressed.connect(func():
				GameManager.activate_skin_effect(skin_id)
				_refresh_open_popup()
			)
			card_box.add_child(effect_btn)

	return card


# Mascotas (Fase 9, Fase 4 de 4 del plan de jugabilidad) — mismo patrón que
# el popup de Skins (_fill_skins_popup/_build_skin_card de más arriba), pero
# se compran con Cristales en vez de dinero real, y son todas permanentes
# (no hay nada parecido a skin_expiry acá).
func _fill_pets_popup(container: VBoxContainer) -> void:
	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	intro.text = Localization.t("pets_intro")
	container.add_child(intro)

	# Fase 12 (parte 109): el emoji 💎 se veía como un cuadradito roto (fuente
	# sin glifos de emoji a color) — reemplazado por el ícono de Cristal de
	# verdad, mismo patrón que ya usa el popup de Prestigio (ver hero_icon en
	# _fill_prestige_popup) en vez de un emoji suelto en el texto.
	var crystals_row := HBoxContainer.new()
	crystals_row.add_theme_constant_override("separation", 6)
	var crystals_icon := TextureRect.new()
	crystals_icon.texture = ICON_CRYSTAL
	crystals_icon.custom_minimum_size = Vector2(22, 22)
	crystals_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	crystals_row.add_child(crystals_icon)
	var crystals_lbl := Label.new()
	crystals_lbl.text = GameManager.format_number(GameManager.crystals)
	crystals_lbl.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	crystals_row.add_child(crystals_lbl)
	container.add_child(crystals_row)

	container.add_child(HSeparator.new())
	container.add_child(_build_pet_card(""))
	for pet_id in GameManager.PETS.keys():
		container.add_child(_build_pet_card(pet_id))


const PET_BONUS_DESC_KEYS := {
	"production": "pets_bonus_production",
	"offline": "pets_bonus_offline",
	"discount": "pets_bonus_discount",
	"ad_bonus": "pets_bonus_ad_bonus",
}


# `pet_id == ""` es la opción "sin mascota" (volver a no tener ninguna
# puesta), igual que skin_id == "" en _build_skin_card.
func _build_pet_card(pet_id: String) -> Control:
	var is_default: bool = pet_id == ""
	var is_equipped: bool = GameManager.active_pet == pet_id
	var owned: bool = is_default or GameManager.pet_owned(pet_id)

	var card := PanelContainer.new()
	var card_sb := StyleBoxFlat.new()
	card_sb.bg_color = Color(1.0, 0.85, 0.3, 0.12) if is_equipped else Color(1, 1, 1, 0.04)
	card_sb.corner_radius_top_left = 10
	card_sb.corner_radius_top_right = 10
	card_sb.corner_radius_bottom_left = 10
	card_sb.corner_radius_bottom_right = 10
	card_sb.content_margin_left = 8
	card_sb.content_margin_right = 8
	card_sb.content_margin_top = 6
	card_sb.content_margin_bottom = 6
	card.add_theme_stylebox_override("panel", card_sb)

	var card_box := VBoxContainer.new()
	card_box.add_theme_constant_override("separation", 6)
	card.add_child(card_box)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 10)
	card_box.add_child(top_row)

	if not is_default:
		var portrait := TextureRect.new()
		portrait.texture = PET_TEXTURES[pet_id]
		portrait.custom_minimum_size = Vector2(44, 48)
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		top_row.add_child(portrait)
	else:
		var portrait := TextureRect.new()
		portrait.texture = ICON_PAW
		portrait.custom_minimum_size = Vector2(44, 48)
		portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		top_row.add_child(portrait)

	var info_box := VBoxContainer.new()
	info_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_box.add_theme_constant_override("separation", 2)
	top_row.add_child(info_box)

	var name_lbl := Label.new()
	name_lbl.text = Localization.t("pets_default_look") if is_default else String(GameManager.PETS[pet_id]["name"])
	if is_equipped:
		name_lbl.text += " ✓"
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	info_box.add_child(name_lbl)

	if not is_default:
		var pet: Dictionary = GameManager.PETS[pet_id]
		var sub_lbl := Label.new()
		sub_lbl.add_theme_font_size_override("font_size", 12)
		sub_lbl.modulate = Color(0.6, 1.0, 0.7, 0.9)
		sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		var desc_key: String = PET_BONUS_DESC_KEYS.get(pet["bonus_type"], "")
		sub_lbl.text = Localization.t(desc_key) % int(pet["bonus_pct"]) if desc_key != "" else ""
		info_box.add_child(sub_lbl)

	if not owned:
		var pet: Dictionary = GameManager.PETS[pet_id]
		var price: int = int(pet["price_crystals"])
		var buy_btn := Button.new()
		buy_btn.text = Localization.t("pets_buy") % price
		buy_btn.disabled = GameManager.crystals < price
		buy_btn.pressed.connect(func():
			GameManager.buy_pet(pet_id)
			_refresh_open_popup()
		)
		card_box.add_child(buy_btn)
	elif not is_equipped:
		var equip_btn := Button.new()
		equip_btn.text = Localization.t("skins_equip")
		equip_btn.pressed.connect(func():
			GameManager.set_active_pet(pet_id)
			_refresh_open_popup()
		)
		card_box.add_child(equip_btn)

	return card


# Suscripción mensual real ($2.99 USD/mes) con funciones especiales. Mismo
# caso que "Quitar anuncios": el cobro recurrente real todavía no se puede
# procesar (falta el export a Android + Google Play Billing con
# suscripciones), así que por ahora solo se puede activar de forma simulada.
func _fill_premium_popup(container: VBoxContainer) -> void:
	if GameManager.premium_active:
		var done_lbl := Label.new()
		done_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		done_lbl.text = "PREMIUM activo (simulado) — ya tenés los 4 beneficios de abajo."
		container.add_child(done_lbl)

		container.add_child(HSeparator.new())

		_add_benefit_row(container, ICON_NO_ADS, "Sin anuncios",
			"Nunca ves publicidad — incluye el beneficio de \"Quitar anuncios\".")
		_add_benefit_row(container, ICON_SPARKLE, "+%d%% de producción" % int(GameManager.PREMIUM_PRODUCTION_BONUS_PCT),
			"Toda la mina produce más, todo el tiempo que esté activa la suscripción.")
		_add_benefit_row(container, ICON_POT_DESCUENTO, "-%d%% al desbloquear pisos" % int(GameManager.PREMIUM_UNLOCK_DISCOUNT_PCT),
			"Descuento extra, se suma al de cualquier potenciador de descuento.")
		_add_benefit_row(container, ICON_CROWN, "Insignia PREMIUM",
			"Se nota en el ícono del HUD que sos suscriptor.")

		container.add_child(HSeparator.new())

		var reset_note := Label.new()
		reset_note.autowrap_mode = TextServer.AUTOWRAP_WORD
		reset_note.text = "Esto es solo para pruebas — una suscripción real no tendría este botón (se cancelaría desde Google Play)."
		reset_note.modulate = Color(1, 1, 1, 0.5)
		container.add_child(reset_note)

		var reset_btn := Button.new()
		reset_btn.text = "Deshacer simulación (prueba)"
		reset_btn.pressed.connect(func():
			GameManager.debug_reset_premium()
			_refresh_open_popup()
		)
		container.add_child(reset_btn)
		return

	var explain := Label.new()
	explain.autowrap_mode = TextServer.AUTOWRAP_WORD
	explain.text = "Suscripción mensual de $%.2f USD: funciones especiales mientras esté activa." % GameManager.PREMIUM_PRICE_USD
	container.add_child(explain)

	container.add_child(HSeparator.new())

	_add_benefit_row(container, ICON_NO_ADS, "Sin anuncios",
		"Nunca ves publicidad — incluye el beneficio de \"Quitar anuncios\".")
	_add_benefit_row(container, ICON_SPARKLE, "+%d%% de producción" % int(GameManager.PREMIUM_PRODUCTION_BONUS_PCT),
		"Toda la mina produce más, todo el tiempo que esté activa la suscripción.")
	_add_benefit_row(container, ICON_POT_DESCUENTO, "-%d%% al desbloquear pisos" % int(GameManager.PREMIUM_UNLOCK_DISCOUNT_PCT),
		"Descuento extra, se suma al de cualquier potenciador de descuento.")
	_add_benefit_row(container, ICON_CROWN, "Insignia PREMIUM",
		"Se nota en el ícono del HUD que sos suscriptor.")

	container.add_child(HSeparator.new())

	var honesty_note := Label.new()
	honesty_note.autowrap_mode = TextServer.AUTOWRAP_WORD
	honesty_note.text = "El cobro recurrente real todavía no está disponible — falta activar suscripciones en Google Play. Mientras tanto podés simular la suscripción para probar el resto (sin gastar nada de verdad, y sin que se cobre de nuevo cada mes)."
	container.add_child(honesty_note)

	var subscribe_btn := Button.new()
	subscribe_btn.text = "Simular suscripción (prueba, sin cobro)"
	subscribe_btn.icon = ICON_CROWN
	subscribe_btn.pressed.connect(func():
		GameManager.activate_premium_simulated()
		_refresh_open_popup()
	)
	container.add_child(subscribe_btn)


# Fase 11 (parte 108) — Guía / Cómo jugar: a pedido del usuario ("no se
# explica muy bien cómo funciona el juego"), un repaso de TODO el juego
# siempre disponible desde Ajustes, no solo el tutorial de 3 pasos inicial
# (que solo cubre Pisos/Ascensorista/Recolector y nunca más se vuelve a ver).
func _open_guide_popup() -> void:
	_open_popup(Localization.t("guide_title"), func(container):
		_fill_guide_popup(container)
	)


func _build_guide_section(container: VBoxContainer, icon: Texture2D, title_key: String, desc_key: String) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	var icon_rect := TextureRect.new()
	icon_rect.texture = icon
	icon_rect.custom_minimum_size = Vector2(26, 26)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header.add_child(icon_rect)
	var title_lbl := Label.new()
	title_lbl.text = Localization.t(title_key)
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	header.add_child(title_lbl)
	container.add_child(header)

	var desc_lbl := Label.new()
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc_lbl.text = Localization.t(desc_key)
	container.add_child(desc_lbl)
	container.add_child(HSeparator.new())


func _fill_guide_popup(container: VBoxContainer) -> void:
	var intro_lbl := Label.new()
	intro_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	intro_lbl.text = Localization.t("guide_intro")
	intro_lbl.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	container.add_child(intro_lbl)
	container.add_child(HSeparator.new())

	_build_guide_section(container, ICON_PICKAXE, "guide_section_floors_title", "guide_section_floors_desc")
	_build_guide_section(container, ICON_CRATE, "guide_section_roles_title", "guide_section_roles_desc")
	_build_guide_section(container, ICON_POT_EFECTO, "guide_section_potenciadores_title", "guide_section_potenciadores_desc")
	_build_guide_section(container, ICON_CRYSTAL, "guide_section_prestige_title", "guide_section_prestige_desc")
	_build_guide_section(container, ICON_GLOBE, "guide_section_mines_title", "guide_section_mines_desc")
	_build_guide_section(container, ICON_TROPHY, "guide_section_achievements_title", "guide_section_achievements_desc")
	_build_guide_section(container, ICON_SHIRT, "guide_section_skins_pets_title", "guide_section_skins_pets_desc")
	_build_guide_section(container, ICON_CROWN, "guide_section_premium_title", "guide_section_premium_desc")
	_build_guide_section(container, ICON_PLAY, "guide_section_boost_title", "guide_section_boost_desc")
	_build_guide_section(container, ICON_SPARKLE, "guide_section_events_title", "guide_section_events_desc")


func _open_settings_popup() -> void:
	_open_popup(Localization.t("settings_title"), func(container):
		_fill_settings_popup(container)
	)


func _fill_settings_popup(container: VBoxContainer) -> void:
	var version_lbl := Label.new()
	version_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	version_lbl.text = "Mina Wiki Idle"
	version_lbl.add_theme_font_size_override("font_size", 18)
	container.add_child(version_lbl)

	container.add_child(HSeparator.new())

	var sfx_btn := Button.new()
	sfx_btn.text = Localization.t("settings_sound") % (Localization.t("settings_on") if not GameManager.sfx_muted else Localization.t("settings_off"))
	sfx_btn.icon = ICON_SPARKLE
	sfx_btn.pressed.connect(func():
		SoundManager.set_sfx_muted(not GameManager.sfx_muted)
		if not GameManager.sfx_muted:
			SoundManager.play_sfx("tap")
		_refresh_open_popup()
	)
	container.add_child(sfx_btn)

	var music_btn := Button.new()
	music_btn.text = Localization.t("settings_music") % (Localization.t("settings_on") if not GameManager.music_muted else Localization.t("settings_off"))
	music_btn.icon = ICON_SPARKLE
	music_btn.pressed.connect(func():
		SoundManager.set_music_muted(not GameManager.music_muted)
		_refresh_open_popup()
	)
	container.add_child(music_btn)

	container.add_child(HSeparator.new())

	# Selector de idioma — a pedido del usuario ("solo español + inglés por
	# ahora"). Por ahora solo cubre una primera tanda de textos (pantalla de
	# inicio, tutorial, barra superior, pisos) — el resto del juego sigue en
	# español directo y se va traduciendo en tandas siguientes.
	var lang_lbl := Label.new()
	lang_lbl.text = "%s:" % Localization.t("settings_language")
	container.add_child(lang_lbl)
	var lang_row := HBoxContainer.new()
	lang_row.add_theme_constant_override("separation", 8)
	for lang_opt in [["es", "Español"], ["en", "English"]]:
		var lang_code: String = lang_opt[0]
		var lang_btn := Button.new()
		lang_btn.text = lang_opt[1]
		lang_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var is_current: bool = GameManager.language == lang_code
		var lang_sb := StyleBoxFlat.new()
		lang_sb.bg_color = Color(0.231, 0.447, 0.722) if is_current else Color(0.169, 0.141, 0.114)
		lang_sb.corner_radius_top_left = 8
		lang_sb.corner_radius_top_right = 8
		lang_sb.corner_radius_bottom_left = 8
		lang_sb.corner_radius_bottom_right = 8
		lang_btn.add_theme_stylebox_override("normal", lang_sb)
		lang_btn.add_theme_stylebox_override("hover", lang_sb)
		lang_btn.add_theme_stylebox_override("pressed", lang_sb)
		lang_btn.add_theme_stylebox_override("focus", lang_sb)
		lang_btn.pressed.connect(func():
			GameManager.set_language(lang_code)
			_refresh_open_popup()
		)
		lang_row.add_child(lang_btn)
	container.add_child(lang_row)

	container.add_child(HSeparator.new())

	var guide_btn := Button.new()
	guide_btn.text = Localization.t("settings_guide_btn")
	guide_btn.pressed.connect(func(): _open_guide_popup())
	container.add_child(guide_btn)

	container.add_child(HSeparator.new())

	var reset_lbl := Label.new()
	reset_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	reset_lbl.text = Localization.t("settings_reset_desc")
	container.add_child(reset_lbl)

	var reset_btn := Button.new()
	reset_btn.text = Localization.t("settings_reset_btn")
	reset_btn.pressed.connect(func():
		_open_popup(Localization.t("reset_confirm_title"), func(confirm_container: VBoxContainer):
			_fill_reset_confirm_popup(confirm_container)
		)
	)
	container.add_child(reset_btn)


# Segundo paso (confirmación) del botón de arriba — evita que un toque
# accidental borre el progreso sin querer.
func _fill_reset_confirm_popup(container: VBoxContainer) -> void:
	var warn_lbl := Label.new()
	warn_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	warn_lbl.text = Localization.t("reset_warn")
	container.add_child(warn_lbl)

	container.add_child(HSeparator.new())

	var confirm_btn := Button.new()
	confirm_btn.text = Localization.t("reset_confirm_btn")
	confirm_btn.pressed.connect(func():
		GameManager.reset_progress()
		_close_popup()
	)
	container.add_child(confirm_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = Localization.t("cancel")
	cancel_btn.pressed.connect(func():
		_open_settings_popup()
	)
	container.add_child(cancel_btn)


func _open_daily_chest_popup() -> void:
	_open_popup(Localization.t("tooltip_daily_chest"), func(container):
		_fill_daily_chest_popup(container)
	)


func _fill_daily_chest_popup(container: VBoxContainer) -> void:
	var icon := TextureRect.new()
	icon.texture = ICON_CHEST
	icon.custom_minimum_size = Vector2(72, 72)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	container.add_child(icon)

	if GameManager.can_claim_daily_chest():
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.text = "¡Hay un cofre esperando! Abrilo y llevate %s de regalo, gratis — no hace falta ver ningún anuncio." % GameManager.format_number(GameManager.daily_chest_reward_amount())
		container.add_child(lbl)

		var open_btn := Button.new()
		open_btn.text = "Abrir cofre"
		open_btn.icon = ICON_CHEST
		open_btn.pressed.connect(func():
			GameManager.claim_daily_chest()
			SoundManager.play_sfx("chest")
			_refresh_open_popup()
		)
		container.add_child(open_btn)
	else:
		var lbl2 := Label.new()
		lbl2.autowrap_mode = TextServer.AUTOWRAP_WORD
		lbl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl2.text = "Ya abriste el cofre de hoy. Volvé en %s por el siguiente." % _format_offline_duration(GameManager.daily_chest_seconds_left())
		container.add_child(lbl2)

	container.add_child(HSeparator.new())
	_fill_login_streak_section(container)


# Fase 15 (parte 113) — a pedido del usuario, plan de jugabilidad/retención:
# premiar volver TODOS los días, no solo "hay algo nuevo cada 24hs" (eso ya
# lo cubre el cofre diario, de más arriba). Mismo ícono/popup que el cofre —
# no hace falta un ícono más en una barra que recién se vino a simplificar.
func _fill_login_streak_section(container: VBoxContainer) -> void:
	var title := Label.new()
	title.text = Localization.t("login_streak_title")
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(title)

	var next_day: int = GameManager.login_streak_next_day()

	var dots_row := HBoxContainer.new()
	dots_row.add_theme_constant_override("separation", 6)
	dots_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	container.add_child(dots_row)
	for day in range(1, GameManager.LOGIN_STREAK_CYCLE_DAYS + 1):
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(28, 28)
		var dot_sb := StyleBoxFlat.new()
		if day < next_day:
			dot_sb.bg_color = Color(0.298, 0.686, 0.314)
		elif day == next_day:
			dot_sb.bg_color = Color(0.89, 0.63, 0.14)
		else:
			dot_sb.bg_color = Color(0.22, 0.19, 0.16)
		dot_sb.corner_radius_top_left = 14
		dot_sb.corner_radius_top_right = 14
		dot_sb.corner_radius_bottom_left = 14
		dot_sb.corner_radius_bottom_right = 14
		dot.add_theme_stylebox_override("panel", dot_sb)
		var dot_lbl := Label.new()
		dot_lbl.text = "%d" % day
		dot_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
		dot_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dot_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		dot_lbl.add_theme_font_size_override("font_size", 13)
		dot.add_child(dot_lbl)
		dots_row.add_child(dot)

	var streak_reward: float = GameManager.login_streak_reward_for_day(next_day)
	if GameManager.can_claim_login_streak():
		var streak_lbl := Label.new()
		streak_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		streak_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		streak_lbl.text = Localization.t("login_streak_claim_desc") % [next_day, GameManager.format_number(streak_reward)]
		container.add_child(streak_lbl)

		var streak_btn := Button.new()
		streak_btn.text = Localization.t("login_streak_claim_btn")
		streak_btn.icon = ICON_CRYSTAL
		streak_btn.pressed.connect(func():
			GameManager.claim_login_streak()
			SoundManager.play_sfx("chest")
			_refresh_open_popup()
		)
		container.add_child(streak_btn)
	else:
		var streak_lbl2 := Label.new()
		streak_lbl2.autowrap_mode = TextServer.AUTOWRAP_WORD
		streak_lbl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		streak_lbl2.text = Localization.t("login_streak_wait_desc") % _format_offline_duration(GameManager.login_streak_seconds_left())
		container.add_child(streak_lbl2)


# ============================================================
# Fase 14 (parte 111) — a pedido del usuario, plan de simplificación de
# botones: Logros + Misiones diarias (ya vivían juntos en _fill_achievements_
# popup) + Rueda de bonus (antes su propio ícono arriba) ahora viven juntos
# bajo un solo ícono "Recompensas". Mismo patrón que _fill_tienda_popup: cada
# función `_fill_*_popup` original se reusa tal cual, como una sección más
# adentro de un solo popup scrolleable.
# ============================================================

func _open_recompensas_popup() -> void:
	_wheel_last_result = {}
	_open_popup(Localization.t("recompensas_title"), func(container):
		_fill_recompensas_popup(container)
	, Color(0.95, 0.8, 0.3))


func _fill_recompensas_popup(container: VBoxContainer) -> void:
	_fill_achievements_popup(container)

	container.add_child(HSeparator.new())

	var wheel_title := Label.new()
	wheel_title.text = Localization.t("recompensas_section_wheel")
	wheel_title.add_theme_font_size_override("font_size", 16)
	wheel_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(wheel_title)
	_fill_wheel_popup(container)

	container.add_child(HSeparator.new())

	# Fase 15 (parte 112) — "Carrera de Pico" tiene su propio popup (necesita
	# toda la pantalla para la ronda en vivo, no una sección más entre otras)
	# — acá solo va la entrada, igual que el minijuego de memoria vive aparte
	# del Mapa de Continentes que lo abre.
	var tap_rush_title := Label.new()
	tap_rush_title.text = Localization.t("recompensas_section_tap_rush")
	tap_rush_title.add_theme_font_size_override("font_size", 16)
	tap_rush_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(tap_rush_title)
	var tap_rush_desc := Label.new()
	tap_rush_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	tap_rush_desc.text = Localization.t("tap_rush_intro") % [int(TAP_RUSH_ROUND_SECONDS), GameManager.format_number(TAP_RUSH_REWARD_PER_HIT)]
	container.add_child(tap_rush_desc)
	var tap_rush_open_btn := Button.new()
	tap_rush_open_btn.text = Localization.t("tap_rush_open_btn")
	tap_rush_open_btn.icon = ICON_PICKAXE
	tap_rush_open_btn.pressed.connect(func(): _open_tap_rush_popup())
	container.add_child(tap_rush_open_btn)

	container.add_child(HSeparator.new())

	# Fase 16 (parte 114) — igual que "Carrera de Pico": el árbol de
	# Investigación tiene su propio popup (6 filas + descripciones no caben
	# cómodas como una sección más), acá solo va la entrada.
	var research_title := Label.new()
	research_title.text = Localization.t("recompensas_section_research")
	research_title.add_theme_font_size_override("font_size", 16)
	research_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(research_title)
	var research_desc := Label.new()
	research_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	research_desc.text = Localization.t("research_intro")
	container.add_child(research_desc)
	var research_open_btn := Button.new()
	research_open_btn.text = Localization.t("research_open_btn") % GameManager.research_points
	research_open_btn.icon = ICON_GEAR
	research_open_btn.pressed.connect(func(): _open_research_popup())
	container.add_child(research_open_btn)

	container.add_child(HSeparator.new())

	# Fase 16 (parte 115) — igual criterio que Carrera de Pico/Investigación:
	# la Expedición tiene su propio popup (elegir duración, barra de
	# progreso, reclamar), acá solo va la entrada con el estado actual.
	var expedition_title := Label.new()
	expedition_title.text = Localization.t("recompensas_section_expedition")
	expedition_title.add_theme_font_size_override("font_size", 16)
	expedition_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(expedition_title)
	var expedition_desc := Label.new()
	expedition_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	if GameManager.expedition_active:
		if GameManager.can_claim_expedition():
			expedition_desc.text = Localization.t("expedition_ready_desc") % GameManager.format_number(GameManager.expedition_reward)
		else:
			expedition_desc.text = Localization.t("expedition_in_progress_desc") % _format_offline_duration(GameManager.expedition_seconds_left())
	else:
		expedition_desc.text = Localization.t("expedition_intro")
	container.add_child(expedition_desc)
	var expedition_open_btn := Button.new()
	expedition_open_btn.text = Localization.t("expedition_open_btn")
	expedition_open_btn.icon = ICON_BACKPACK
	expedition_open_btn.pressed.connect(func(): _open_expedition_popup())
	container.add_child(expedition_open_btn)

	container.add_child(HSeparator.new())

	# Fase 16 (parte 119) — igual criterio que Carrera de Pico/Investigación/
	# Expedición: "Tres cofres" tiene su propio popup, acá solo la entrada.
	var chests_title := Label.new()
	chests_title.text = Localization.t("recompensas_section_three_chests")
	chests_title.add_theme_font_size_override("font_size", 16)
	chests_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(chests_title)
	var chests_desc := Label.new()
	chests_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	chests_desc.text = Localization.t("three_chests_intro") % [GameManager.format_number(GameManager.THREE_CHESTS_BIG_CRYSTALS), GameManager.format_number(GameManager.THREE_CHESTS_SMALL_CRYSTALS)]
	container.add_child(chests_desc)
	var chests_open_btn := Button.new()
	chests_open_btn.text = Localization.t("three_chests_open_btn")
	chests_open_btn.icon = ICON_CHEST
	chests_open_btn.pressed.connect(func(): _open_three_chests_popup())
	container.add_child(chests_open_btn)

	container.add_child(HSeparator.new())

	# Fase 16 (parte 122) — último ítem del plan de jugabilidad: Mina
	# cronometrada. Igual criterio que las secciones de arriba: solo la
	# entrada acá, el juego en sí vive en su propio popup.
	var chrono_title := Label.new()
	chrono_title.text = Localization.t("recompensas_section_chrono_mine")
	chrono_title.add_theme_font_size_override("font_size", 16)
	chrono_title.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	container.add_child(chrono_title)
	var chrono_desc := Label.new()
	chrono_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	chrono_desc.text = Localization.t("chrono_mine_best") % GameManager.format_number(GameManager.chrono_best_score)
	container.add_child(chrono_desc)
	var chrono_open_btn := Button.new()
	chrono_open_btn.text = Localization.t("chrono_mine_open_btn")
	chrono_open_btn.icon = ICON_FIRE
	chrono_open_btn.pressed.connect(func(): _open_chrono_mine_popup())
	container.add_child(chrono_open_btn)


# ============================================================
# Rueda de bonus — distinta de la bonificación por anuncio ("¡Veta
# encontrada!", que aparece sola): esta la pide el jugador tocando el ícono
# de Recompensas (ver recompensas_btn). Girar gratis una vez por día, o ver
# un anuncio (simulado) para un giro extra cada 10 minutos. Ver
# GameManager.WHEEL_PRIZES / spin_wheel_free() / spin_wheel_ad() /
# claim_wheel_prize().
# ============================================================

func _fill_wheel_popup(container: VBoxContainer) -> void:
	if not _wheel_last_result.is_empty():
		var result: Dictionary = _wheel_last_result
		var won_lbl := Label.new()
		won_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		won_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		won_lbl.add_theme_font_size_override("font_size", 18)
		won_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
		var amount_text: String = result["amount_text"]
		won_lbl.text = "¡Ganaste %s!" % amount_text
		container.add_child(won_lbl)

	# ---- La rueda: un fondo de 8 franjas (wheel_dial.svg) con un ícono de
	# Dinero o Cristal superpuesto en cada una, según WHEEL_PRIZES — el
	# círculo entero (wheel_spin) es lo que gira al tocar un botón de abajo.
	# La flechita de arriba queda FIJA (no es hija de wheel_spin).
	const WHEEL_SIZE := 220.0
	var wheel_wrap := Control.new()
	wheel_wrap.custom_minimum_size = Vector2(WHEEL_SIZE, WHEEL_SIZE + 16)
	wheel_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	container.add_child(wheel_wrap)

	var wheel_spin := Control.new()
	wheel_spin.name = "WheelSpin"
	wheel_spin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	wheel_spin.position = Vector2(0, 16)
	wheel_spin.custom_minimum_size = Vector2(WHEEL_SIZE, WHEEL_SIZE)
	wheel_spin.pivot_offset = Vector2(WHEEL_SIZE / 2.0, WHEEL_SIZE / 2.0)
	wheel_wrap.add_child(wheel_spin)

	var wheel_bg := TextureRect.new()
	wheel_bg.texture = TEX_WHEEL_DIAL
	wheel_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	wheel_bg.stretch_mode = TextureRect.STRETCH_SCALE
	wheel_spin.add_child(wheel_bg)

	var prize_count: int = GameManager.WHEEL_PRIZES.size()
	var slice_deg: float = 360.0 / float(prize_count)
	var center := Vector2(WHEEL_SIZE / 2.0, WHEEL_SIZE / 2.0)
	var icon_radius: float = WHEEL_SIZE * 0.355
	for i in range(prize_count):
		var prize: Dictionary = GameManager.WHEEL_PRIZES[i]
		var slice_icon := TextureRect.new()
		slice_icon.texture = ICON_CRYSTAL if prize["type"] == "crystals" else ICON_MONEY
		slice_icon.custom_minimum_size = Vector2(24, 24)
		slice_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		# -90° para que la franja 0 arranque arriba (donde está la flechita
		# fija) en vez de a la derecha — mismo criterio que el ángulo de giro
		# final más abajo, para que ícono y franja terminen coincidiendo.
		var angle_rad: float = deg_to_rad(i * slice_deg + slice_deg / 2.0 - 90.0)
		slice_icon.position = center + Vector2(cos(angle_rad), sin(angle_rad)) * icon_radius - Vector2(12, 12)
		wheel_spin.add_child(slice_icon)

	var pointer := Label.new()
	pointer.text = "▼"
	pointer.add_theme_font_size_override("font_size", 22)
	pointer.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
	pointer.anchor_left = 0.5
	pointer.anchor_right = 0.5
	pointer.offset_left = -11
	pointer.offset_right = 11
	pointer.offset_top = -2
	pointer.offset_bottom = 20
	wheel_wrap.add_child(pointer)

	# Gira wheel_spin varias vueltas completas y lo frena justo con la franja
	# "index" bajo la flechita fija de arriba — misma fórmula de ángulo que
	# el ícono de esa franja (ver más arriba), solo que acá hay que ir para
	# el otro lado (restar de 360) porque estamos rotando la RUEDA, no
	# ubicando un punto fijo sobre ella.
	if GameManager.can_spin_wheel_free():
		var free_btn := Button.new()
		free_btn.text = "Girar gratis"
		free_btn.icon = ICON_WHEEL
		free_btn.pressed.connect(func():
			free_btn.disabled = true
			var idx: int = GameManager.spin_wheel_free()
			if idx >= 0:
				_wheel_spin_and_claim(wheel_spin, slice_deg, idx)
		)
		container.add_child(free_btn)
	else:
		var free_lbl := Label.new()
		free_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		free_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		free_lbl.text = "Ya usaste tu giro gratis de hoy. Volvé en %s por el siguiente." % _format_offline_duration(GameManager.wheel_free_spin_seconds_left())
		container.add_child(free_lbl)

	if GameManager.can_spin_wheel_ad():
		var ad_btn := Button.new()
		ad_btn.text = "Ver anuncio y girar de nuevo"
		ad_btn.icon = ICON_TV
		ad_btn.pressed.connect(func():
			ad_btn.disabled = true
			var idx: int = GameManager.spin_wheel_ad()
			if idx >= 0:
				_wheel_spin_and_claim(wheel_spin, slice_deg, idx)
		)
		container.add_child(ad_btn)
	else:
		var ad_lbl := Label.new()
		ad_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		ad_lbl.modulate = Color(1, 1, 1, 0.7)
		ad_lbl.text = "Podés ver otro anuncio por un giro extra en %s." % _format_offline_duration(GameManager.wheel_ad_spin_seconds_left())
		container.add_child(ad_lbl)


# Gira wheel_spin varias vueltas completas y lo frena justo con la franja
# "index" bajo la flechita fija de arriba (mismo criterio de ángulo que el
# ícono de esa franja en _fill_wheel_popup, solo que acá se gira la RUEDA en
# vez de ubicar un punto fijo sobre ella, así que va para el lado contrario).
# Función aparte (no una lambda local) porque necesita "await" — igual que
# _elevator_pass()/_collector_pass(), se llama sin esperarla (fire-and-forget:
# el popup se actualiza solo una vez que termina de girar).
func _wheel_spin_and_claim(wheel_spin: Control, slice_deg: float, index: int) -> void:
	SoundManager.play_sfx("wheel")
	var target: float = 360.0 * 5.0 + (360.0 - (index * slice_deg + slice_deg / 2.0))
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(wheel_spin, "rotation_degrees", target, 2.2)
	await tw.finished
	if not is_instance_valid(wheel_spin):
		return
	var prize: Dictionary = GameManager.WHEEL_PRIZES[index]
	var amount: float = GameManager.claim_wheel_prize(index)
	var amount_text: String = ("%s Cristales" % GameManager.format_number(amount)) if prize["type"] == "crystals" else GameManager.format_number(amount)
	_wheel_last_result = {"amount_text": amount_text}
	_refresh_open_popup()


# Bonificación por anuncio ("¡Veta encontrada!") — ver GameManager
# mine_potential_rate()/claim_ad_bonus() y _tick_ad_bonus().
func _open_ad_bonus_popup() -> void:
	_open_popup(Localization.t("tooltip_vein_found"), func(container):
		_fill_ad_bonus_popup(container)
	)


func _fill_ad_bonus_popup(container: VBoxContainer) -> void:
	var icon := TextureRect.new()
	icon.texture = TEX_MINERO
	icon.custom_minimum_size = Vector2(64, 70)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	container.add_child(icon)

	if not GameManager.ad_bonus_available:
		var gone_lbl := Label.new()
		gone_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		gone_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gone_lbl.text = "Se te escapó esta vez — la próxima veta aparece pronto, quedate atento."
		container.add_child(gone_lbl)
		return

	# Fase 16 (parte 117) — mientras el mini-desafío de toques rápidos está en
	# curso, el popup entero pasa a mostrar SOLO esa pantalla (igual criterio
	# que Carrera de Pico: _build_tap_rush_play_ui reemplaza al resto).
	if _vein_challenge_active:
		_build_vein_challenge_play_ui(container)
		return

	var minutes: int = int(round(GameManager.ad_bonus_minutes))
	var reward: float = GameManager.mine_potential_rate() * GameManager.ad_bonus_minutes * 60.0

	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.text = "El Minero encontró una veta escondida — mirá un anuncio y llevate de una sola vez lo que la mina produce en los próximos %d minutos: %s." % [minutes, GameManager.format_number(reward)]
	container.add_child(lbl)

	container.add_child(HSeparator.new())

	var honesty := Label.new()
	honesty.autowrap_mode = TextServer.AUTOWRAP_WORD
	honesty.modulate = Color(1, 1, 1, 0.6)
	honesty.text = "El anuncio real todavía no está conectado — falta configurar AdMob. Por ahora se simula, sin ver nada de verdad."
	container.add_child(honesty)

	var claim_btn := Button.new()
	claim_btn.icon = ICON_PLAY
	claim_btn.text = "Ver anuncio y reclamar (%s)" % GameManager.format_number(reward)
	claim_btn.pressed.connect(func():
		GameManager.claim_ad_bonus()
		_close_popup()
	)
	container.add_child(claim_btn)

	container.add_child(HSeparator.new())

	var challenge_lbl := Label.new()
	challenge_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	challenge_lbl.modulate = Color(1, 1, 1, 0.75)
	challenge_lbl.text = Localization.t("vein_challenge_intro") % [VEIN_CHALLENGE_TARGET_TAPS, int(VEIN_CHALLENGE_SECONDS), int(VEIN_CHALLENGE_BONUS_MULTIPLIER)]
	container.add_child(challenge_lbl)

	var challenge_btn := Button.new()
	challenge_btn.icon = ICON_PICKAXE
	challenge_btn.text = Localization.t("vein_challenge_start_btn")
	challenge_btn.pressed.connect(func():
		_vein_challenge_active = true
		_vein_challenge_taps = 0
		_refresh_open_popup()
		_run_vein_challenge_round()
	)
	container.add_child(challenge_btn)


func _build_vein_challenge_play_ui(container: VBoxContainer) -> void:
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 14)
	hud.alignment = BoxContainer.ALIGNMENT_CENTER

	_vein_challenge_taps_lbl = Label.new()
	_vein_challenge_taps_lbl.text = Localization.t("vein_challenge_taps") % [_vein_challenge_taps, VEIN_CHALLENGE_TARGET_TAPS]
	_vein_challenge_taps_lbl.add_theme_font_size_override("font_size", 16)
	hud.add_child(_vein_challenge_taps_lbl)

	_vein_challenge_timer_lbl = Label.new()
	_vein_challenge_timer_lbl.text = "%ds" % int(ceil(VEIN_CHALLENGE_SECONDS))
	_vein_challenge_timer_lbl.add_theme_font_size_override("font_size", 16)
	_vein_challenge_timer_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	hud.add_child(_vein_challenge_timer_lbl)
	container.add_child(hud)

	var tap_btn := Button.new()
	tap_btn.text = Localization.t("vein_challenge_tap_btn")
	tap_btn.icon = TEX_MINERO
	tap_btn.custom_minimum_size = Vector2(0, 120)
	tap_btn.add_theme_font_size_override("font_size", 20)
	var token: int = _vein_challenge_token
	tap_btn.pressed.connect(func():
		if token != _vein_challenge_token:
			return
		_vein_challenge_taps += 1
		if is_instance_valid(_vein_challenge_taps_lbl):
			_vein_challenge_taps_lbl.text = Localization.t("vein_challenge_taps") % [_vein_challenge_taps, VEIN_CHALLENGE_TARGET_TAPS]
		SoundManager.play_sfx("tap")
	)
	container.add_child(tap_btn)


# Fase 16 (parte 117) — token-guarded (mismo criterio que
# _run_tap_rush_round): si el popup se cierra a mitad del desafío, el token
# ya no coincide y el bucle corta solo sin tocar nodos liberados.
func _run_vein_challenge_round() -> void:
	_vein_challenge_token += 1
	var token := _vein_challenge_token
	var time_left: float = VEIN_CHALLENGE_SECONDS
	while time_left > 0.0:
		await get_tree().create_timer(0.1).timeout
		if token != _vein_challenge_token:
			return
		time_left -= 0.1
		if is_instance_valid(_vein_challenge_timer_lbl):
			_vein_challenge_timer_lbl.text = "%ds" % int(ceil(max(time_left, 0.0)))
	if token != _vein_challenge_token:
		return
	_vein_challenge_active = false
	var bonus_multiplier: float = VEIN_CHALLENGE_BONUS_MULTIPLIER if _vein_challenge_taps >= VEIN_CHALLENGE_TARGET_TAPS else 1.0
	var reward: float = GameManager.claim_ad_bonus(bonus_multiplier)
	if reward > 0.0:
		SoundManager.play_sfx("chest")
	_close_popup()
	if bonus_multiplier > 1.0:
		await get_tree().process_frame
		_spawn_floating_text(get_viewport_rect().size / 2.0, Localization.t("vein_challenge_success") % GameManager.format_number(reward))


# Prueba de concepto de eventos de temporada (Fase 6): mientras dure el
# evento, cambia el aspecto de la mina activa. Reclamar la skin la deja
# para siempre — se puede seguir usando aunque el evento ya haya terminado.
func _fill_event_popup(container: VBoxContainer) -> void:
	var ev := GameManager.current_event()
	if ev.is_empty():
		var over_lbl := Label.new()
		over_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		over_lbl.text = "No hay ningún evento corriendo ahora mismo."
		container.add_child(over_lbl)
		return

	var skin_id: String = String(ev.get("skin", ""))
	var bonus_pct: float = float(ev.get("bonus_pct", 0.0))
	var crystals_reward: float = float(ev.get("crystals_reward", 0.0))
	var has_skin: bool = skin_id != "" and GameManager.unlocked_skins.has(skin_id)

	var name_lbl := Label.new()
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	name_lbl.add_theme_font_size_override("font_size", 18)
	name_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
	name_lbl.text = Localization.t(ev["name"])
	container.add_child(name_lbl)

	# Fase 16 (parte 121) — plan de jugabilidad, "eventos más variados": a
	# diferencia de Halloween (su único beneficio es la skin), los eventos
	# nuevos además dan un bonus de producción AUTOMÁTICO mientras dure el
	# evento (ver GameManager.event_bonus_multiplier(), sin necesitar ningún
	# botón ni timer propio — se prende/apaga solo con la fecha) y un regalo
	# de Cristales de una sola vez.
	if bonus_pct > 0.0:
		var bonus_lbl := Label.new()
		bonus_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		bonus_lbl.text = Localization.t("event_bonus_active") % int(bonus_pct)
		container.add_child(bonus_lbl)

	if crystals_reward > 0.0:
		container.add_child(HSeparator.new())
		if GameManager.claimed_event_crystal_ids.has(ev["id"]):
			var claimed_lbl := Label.new()
			claimed_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
			claimed_lbl.text = Localization.t("event_crystals_claimed")
			container.add_child(claimed_lbl)
		else:
			var crystals_btn := Button.new()
			crystals_btn.text = Localization.t("event_crystals_claim_btn") % GameManager.format_number(crystals_reward)
			crystals_btn.icon = ICON_CRYSTAL
			crystals_btn.pressed.connect(func():
				if GameManager.claim_event_crystals() > 0.0:
					SoundManager.play_sfx("chest")
					_refresh_open_popup()
			)
			container.add_child(crystals_btn)

	if skin_id == "":
		return

	container.add_child(HSeparator.new())

	var skin_intro := Label.new()
	skin_intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	skin_intro.text = "Mientras dure, la mina cambia de aspecto. Reclamá la skin para poder seguir usándola después, aunque el evento ya haya terminado."
	container.add_child(skin_intro)

	if has_skin:
		var got_lbl := Label.new()
		got_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		got_lbl.text = "Ya tenés esta skin."
		container.add_child(got_lbl)
	else:
		var claim_btn := Button.new()
		claim_btn.text = "Reclamar skin"
		claim_btn.icon = ICON_GIFT
		claim_btn.pressed.connect(func():
			GameManager.claim_event_skin()
			_refresh_open_popup()
		)
		container.add_child(claim_btn)

	container.add_child(HSeparator.new())

	var toggle_btn := Button.new()
	if GameManager.active_skin == skin_id:
		toggle_btn.text = "Quitar skin (volver al aspecto normal)"
		toggle_btn.pressed.connect(func():
			GameManager.set_active_skin("")
			_refresh_open_popup()
		)
	else:
		toggle_btn.text = "Usar esta skin"
		toggle_btn.disabled = not has_skin
		toggle_btn.pressed.connect(func():
			GameManager.set_active_skin(skin_id)
			_refresh_open_popup()
		)
	container.add_child(toggle_btn)




# Barra de progreso chica y reutilizable (pensada para filas de popups: logros,
# misiones diarias) — reemplaza el típico "(3/15)" metido en medio de un
# párrafo de texto por algo que se lee de un vistazo. frac ya viene
# clampeado 0..1; fill_color es el color de la parte llena.
func _build_progress_bar(frac: float, fill_color: Color) -> Control:
	var track := Panel.new()
	track.custom_minimum_size = Vector2(0, 10)
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var track_sb := StyleBoxFlat.new()
	track_sb.bg_color = Color(0, 0, 0, 0.35)
	track_sb.corner_radius_top_left = 5
	track_sb.corner_radius_top_right = 5
	track_sb.corner_radius_bottom_left = 5
	track_sb.corner_radius_bottom_right = 5
	track.add_theme_stylebox_override("panel", track_sb)

	var fill := Panel.new()
	fill.anchor_left = 0.0
	fill.anchor_top = 0.0
	fill.anchor_bottom = 1.0
	fill.anchor_right = clamp(frac, 0.0, 1.0)
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = fill_color
	fill_sb.corner_radius_top_left = 5
	fill_sb.corner_radius_top_right = 5
	fill_sb.corner_radius_bottom_left = 5
	fill_sb.corner_radius_bottom_right = 5
	fill.add_theme_stylebox_override("panel", fill_sb)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(fill)

	return track


# Misiones diarias arriba (se reinician cada 24hs, premian jugar activamente
# hoy) y Logros abajo (permanentes, de toda la partida) — mismo popup para no
# sumar un segundo ícono más a una barra ya bastante llena.
func _fill_achievements_popup(container: VBoxContainer) -> void:
	var missions_title := Label.new()
	missions_title.text = Localization.t("daily_missions_title")
	missions_title.add_theme_font_size_override("font_size", 16)
	container.add_child(missions_title)

	var missions_sub := Label.new()
	missions_sub.autowrap_mode = TextServer.AUTOWRAP_WORD
	missions_sub.modulate = Color(1, 1, 1, 0.65)
	missions_sub.text = Localization.t("daily_missions_reset_in") % _format_offline_duration(GameManager.daily_missions_seconds_left())
	container.add_child(missions_sub)

	for m in GameManager.DAILY_MISSIONS:
		var id: String = m["id"]
		var progress: int = int(GameManager.daily_mission_progress.get(id, 0))
		var target: int = int(m["target"])
		var claimed: bool = bool(GameManager.daily_mission_claimed.get(id, false))

		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 4)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		var row_icon := TextureRect.new()
		row_icon.texture = ICON_CHECKLIST
		row_icon.custom_minimum_size = Vector2(26, 26)
		row_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		row_icon.modulate = Color(1, 1, 1) if claimed else Color(1, 1, 1, 0.85)
		row.add_child(row_icon)

		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%s\n%s (%d/%d) — %s %s" % [
			Localization.t(m["name"]), Localization.t(m["desc"]), min(progress, target), target, GameManager.format_number(float(m["reward"])), Localization.t("crystals_word"),
		]
		row.add_child(lbl)

		card.add_child(row)

		var btn := Button.new()
		# Fase 14 (parte 111) — bug encontrado al revisar el popup combinado de
		# Recompensas: el botón AL LADO del texto (ver versión anterior en
		# git log) competía por ancho con `lbl` — con clip_text=true SIN ancho
		# mínimo, el botón quedaba invisible (bug de la parte 109, ya
		# corregido); dándole un ancho mínimo fijo para que el texto se vea
		# (fix de la parte 109) volvía a empujar a `lbl` a una columna angosta
		# de una palabra por línea para misiones con nombre/descripción larga
		# (el MISMO bug que el comentario original de esta función advertía,
		# solo que con los roles invertidos). La solución de fondo: el botón
		# ya no compite por ancho con el texto — va en SU PROPIA fila, debajo,
		# pegado a la derecha, donde puede tener su ancho natural sin afectar
		# el ajuste de línea del texto de arriba.
		btn.size_flags_horizontal = Control.SIZE_SHRINK_END
		if claimed:
			btn.text = Localization.t("mission_claimed_btn")
			btn.disabled = true
		elif progress >= target:
			btn.text = Localization.t("mission_claim_btn")
			btn.icon = ICON_GIFT
			btn.pressed.connect(func():
				if GameManager.claim_daily_mission(id) > 0.0:
					SoundManager.play_sfx("chest")
					_refresh_open_popup()
			)
		else:
			btn.text = Localization.t("mission_pending_btn")
			btn.disabled = true
		card.add_child(btn)

		var mission_frac: float = 0.0 if target <= 0 else float(min(progress, target)) / float(target)
		var mission_bar_color := Color(0.231, 0.447, 0.722) if not claimed else Color(0.298, 0.686, 0.314)
		card.add_child(_build_progress_bar(mission_frac, mission_bar_color))

		container.add_child(card)

	container.add_child(HSeparator.new())

	var ach_title := Label.new()
	ach_title.text = Localization.t("achievements_title") % [GameManager.unlocked_achievements.size(), GameManager.ACHIEVEMENTS.size()]
	ach_title.add_theme_font_size_override("font_size", 16)
	container.add_child(ach_title)

	var ach_sub := Label.new()
	ach_sub.autowrap_mode = TextServer.AUTOWRAP_WORD
	ach_sub.modulate = Color(1, 1, 1, 0.65)
	ach_sub.text = Localization.t("achievements_permanent_note")
	container.add_child(ach_sub)

	# Separados en 2 grupos (conseguidos primero, con un cartel de sección
	# entre los dos) en vez de una sola lista mezclada — a pedido del
	# usuario (plan de 100+ mejoras, categoría F): antes había que leer el
	# ícono de cada fila una por una para notar cuáles ya estaban.
	var unlocked_achievements: Array = []
	var locked_achievements: Array = []
	for a in GameManager.ACHIEVEMENTS:
		if GameManager.unlocked_achievements.has(a["id"]):
			unlocked_achievements.append(a)
		else:
			locked_achievements.append(a)

	if not unlocked_achievements.is_empty():
		var unlocked_header := Label.new()
		unlocked_header.text = Localization.t("achievements_unlocked_header")
		unlocked_header.add_theme_font_size_override("font_size", 13)
		unlocked_header.add_theme_color_override("font_color", Color(1.0, 0.82, 0.25))
		container.add_child(unlocked_header)
		for a in unlocked_achievements:
			container.add_child(_build_achievement_card(a, true))

	if not locked_achievements.is_empty():
		if not unlocked_achievements.is_empty():
			container.add_child(HSeparator.new())
		var locked_header := Label.new()
		locked_header.text = Localization.t("achievements_locked_header")
		locked_header.add_theme_font_size_override("font_size", 13)
		locked_header.modulate = Color(1, 1, 1, 0.65)
		container.add_child(locked_header)
		for a in locked_achievements:
			container.add_child(_build_achievement_card(a, false))


func _build_achievement_card(a: Dictionary, unlocked: bool) -> Control:
	var card := VBoxContainer.new()
	card.add_theme_constant_override("separation", 4)
	# `return_node` es lo que se agrega al popup: el propio `card` para los
	# bloqueados, o el PanelContainer con fondo dorado que lo envuelve para
	# los conseguidos (ver más abajo) — `card` en sí sigue siendo donde se
	# agregan fila+barra en los dos casos.
	var return_node: Control = card

	# Fondo dorado tenue detrás de los ya conseguidos — distinguible de un
	# vistazo, no solo por el ícono/opacidad de antes.
	if unlocked:
		var card_sb := StyleBoxFlat.new()
		card_sb.bg_color = Color(1.0, 0.82, 0.25, 0.08)
		card_sb.corner_radius_top_left = 8
		card_sb.corner_radius_top_right = 8
		card_sb.corner_radius_bottom_left = 8
		card_sb.corner_radius_bottom_right = 8
		card_sb.content_margin_left = 6
		card_sb.content_margin_right = 6
		card_sb.content_margin_top = 4
		card_sb.content_margin_bottom = 4
		var card_panel := PanelContainer.new()
		card_panel.add_theme_stylebox_override("panel", card_sb)
		card_panel.add_child(card)
		return_node = card_panel

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)

	var icon := TextureRect.new()
	icon.texture = ICON_TROPHY if unlocked else ICON_LOCK
	icon.custom_minimum_size = Vector2(26, 26)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	icon.modulate = Color(1, 1, 1) if unlocked else Color(1, 1, 1, 0.4)
	row.add_child(icon)

	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.modulate = Color(1, 1, 1) if unlocked else Color(1, 1, 1, 0.55)
	var current: float = float(a["value"]) if unlocked else GameManager.achievement_metric(a["type"])
	var progress_text: String
	if unlocked:
		progress_text = Localization.t("achievement_unlocked_label")
	else:
		progress_text = "%s/%s" % [GameManager.format_number(current), GameManager.format_number(float(a["value"]))]
	lbl.text = "%s\n%s — %s %s (%s)" % [Localization.t(a["name"]), Localization.t(a["desc"]), GameManager.format_number(float(a["reward"])), Localization.t("crystals_word"), progress_text]
	row.add_child(lbl)
	card.add_child(row)

	var ach_frac: float = 1.0 if unlocked else (0.0 if float(a["value"]) <= 0.0 else clamp(current / float(a["value"]), 0.0, 1.0))
	var ach_bar_color := Color(1.0, 0.82, 0.25) if unlocked else Color(0.5, 0.45, 0.35)
	card.add_child(_build_progress_bar(ach_frac, ach_bar_color))

	return return_node


# ---------- Mapa de Continentes: "mar" con los 5 Continentes como islas ----------
# A pedido del usuario, reemplaza la primera versión (un continente a la vez
# con flechas): ahora es UN SOLO mapa con los 5 Continentes juntos, como islas
# separadas por mar, dentro de un ScrollContainer con scroll libre en los dos
# ejes — se scrollea arriba/abajo e izquierda/derecha por todo el mapa, no
# por "ventanas" de a un continente. Dos botones (lupa +/-) acercan o alejan
# (3 niveles de zoom), reescalando todo el layout — no hay forma confiable de
# hacer pinch-to-zoom táctil real en este entorno de pruebas (sin pantalla
# táctil para simularlo), así que el acercar/alejar es con botones.

const CONTINENT_MAP_ZOOM_LEVELS := [0.6, 0.8, 1.0]
const CONTINENT_MAP_BASE_CANVAS_SIZE := Vector2(1100, 3450)
# Más grande que antes a propósito: a pedido del usuario, cada isla tiene que
# "leerse" de verdad como un pedazo de tierra separado por mar (como
# continentes reales), no una tarjeta chica — y con la silueta orgánica
# (ver TEX_CONTINENT_SHAPE_A/B) hace falta más margen del que parece a
# simple vista para que el racimo de 5 minas quede siempre adentro de la
# costa, incluso en la parte más angosta de la silueta.
const CONTINENT_MAP_BASE_ISLAND_SIZE := Vector2(480, 554)
const CONTINENT_MAP_BASE_NODE_SIZE := Vector2(108, 122)
# Centro de cada isla/continente (de la primera, abajo, a la última, arriba)
# en zigzag — a propósito, así hace falta scrollear en los dos ejes para ver
# las 5. Espaciadas 650px en vertical y 480px en horizontal (bien más que el
# alcance máximo de una isla) para que, aun con la silueta orgánica, nunca
# se toquen entre sí — se vio tocándose con márgenes más chicos al probarlo.
const CONTINENT_MAP_BASE_CONTINENT_POS := [
	Vector2(280, 2980),
	Vector2(760, 2330),
	Vector2(280, 1680),
	Vector2(760, 1030),
	Vector2(280, 380),
]
# Posiciones (relativas al centro de la isla) de las 5 minas de un
# continente, en 3 filas (2+2+1) espaciadas 130px (> que el alto de un nodo,
# 122px) para que no se superpongan entre sí.
const CONTINENT_MAP_BASE_NODE_OFFSETS := [
	Vector2(-70, 130),
	Vector2(70, 130),
	Vector2(-70, 0),
	Vector2(70, 0),
	Vector2(0, -130),
]
# Posiciones fijas (fracción 0..1 del canvas) de las "olas" decorativas del
# mar de fondo — fijas (no al azar) para que no salten de lugar cada vez que
# se reconstruye el mapa (zoom, reclamar, etc.).
# Colores de isla por continente, a tono con su temática (tierra/gemas/
# metales/cristales/cósmico) — antes todas las islas eran del mismo verde.
const CONTINENT_ISLAND_THEMES := [
	{"bg": Color(0.49, 0.42, 0.29, 0.85), "border": Color(0.3, 0.6, 0.35, 0.8)},
	{"bg": Color(0.42, 0.22, 0.48, 0.85), "border": Color(0.75, 0.35, 0.85, 0.8)},
	{"bg": Color(0.28, 0.33, 0.40, 0.85), "border": Color(0.55, 0.68, 0.8, 0.8)},
	{"bg": Color(0.16, 0.40, 0.40, 0.85), "border": Color(0.35, 0.85, 0.78, 0.8)},
	{"bg": Color(0.28, 0.2, 0.45, 0.85), "border": Color(1.0, 0.78, 0.25, 0.8)},
]

# Overview del mapa (punto E del plan de 50+ mejoras): posiciones de las 5
# islas como FRACCIÓN (0..1) del tamaño del contenedor, no píxeles fijos —
# así se adapta a cualquier tamaño de pantalla sin necesitar scroll, siempre
# mostrando las 5 de un vistazo ("como si fuera el mapa de la tierra", a
# pedido del usuario). Dispersión irregular tipo mapa (no una grilla
# perfecta ni una columna), 3 arriba + 2 abajo.
const CONTINENT_OVERVIEW_POS := [
	Vector2(0.24, 0.20),
	Vector2(0.70, 0.16),
	Vector2(0.84, 0.47),
	Vector2(0.32, 0.56),
	Vector2(0.62, 0.84),
]
const CONTINENT_OVERVIEW_BADGE_SIZE := Vector2(118, 104)
# Posiciones (fracción 0..1) de las nubes decorativas del overview — fijas
# (no al azar) para que no salten de lugar cada vez que se reconstruye el
# overview, igual que CONTINENT_MAP_WAVE_FRACTIONS más abajo para las olas
# del modo detalle.
const CONTINENT_OVERVIEW_CLOUD_FRACTIONS := [
	Vector2(0.05, 0.08),
	Vector2(0.55, 0.3),
	Vector2(0.15, 0.62),
	Vector2(0.6, 0.78),
]

# 42 puntos (antes 14) — con el canvas mucho más grande desde la parte 55,
# 14 se veían demasiado sueltos. Fijos (no al azar) para que no salten de
# lugar cada vez que se reconstruye el mapa (zoom, reclamar, etc.) —
# generados una sola vez con semilla fija, no a mano.
const CONTINENT_MAP_WAVE_FRACTIONS := [
	Vector2(0.631, 0.044), Vector2(0.289, 0.234), Vector2(0.722, 0.670), Vector2(0.869, 0.103),
	Vector2(0.427, 0.049), Vector2(0.236, 0.505), Vector2(0.055, 0.211), Vector2(0.641, 0.543),
	Vector2(0.237, 0.586), Vector2(0.791, 0.026), Vector2(0.787, 0.690), Vector2(0.350, 0.169),
	Vector2(0.930, 0.343), Vector2(0.117, 0.113), Vector2(0.827, 0.600), Vector2(0.789, 0.721),
	Vector2(0.534, 0.954), Vector2(0.386, 0.550), Vector2(0.810, 0.614), Vector2(0.840, 0.574),
	Vector2(0.692, 0.064), Vector2(0.244, 0.298), Vector2(0.105, 0.243), Vector2(0.125, 0.287),
	Vector2(0.628, 0.370), Vector2(0.378, 0.221), Vector2(0.281, 0.919), Vector2(0.639, 0.605),
	Vector2(0.191, 0.720), Vector2(0.184, 0.384), Vector2(0.960, 0.634), Vector2(0.554, 0.677),
	Vector2(0.822, 0.765), Vector2(0.245, 0.051), Vector2(0.327, 0.277), Vector2(0.228, 0.925),
	Vector2(0.854, 0.322), Vector2(0.646, 0.400), Vector2(0.890, 0.460), Vector2(0.279, 0.257),
	Vector2(0.558, 0.272), Vector2(0.580, 0.882),
]


func _open_continent_map() -> void:
	_continent_map_overview_mode = true
	_refresh_continent_overview()
	continent_map_overview_container.visible = true
	continent_map_detail_container.visible = false
	continent_map_back_btn.visible = false
	continent_map_zoom_out_btn.visible = false
	continent_map_zoom_in_btn.visible = false
	continent_map_layer.visible = true


func _close_continent_map() -> void:
	continent_map_layer.visible = false


# Tocar una isla en el overview entra al modo "detalle" de siempre (canvas
# scrolleable + zoom), centrado en ese Continente — en vez de abrir el mapa
# siempre ahí directo, así el overview (todas las islas de un vistazo) es lo
# primero que se ve cada vez, como pidió el usuario.
func _enter_continent_detail(c: int) -> void:
	_continent_map_overview_mode = false
	continent_map_overview_container.visible = false
	continent_map_detail_container.visible = true
	continent_map_back_btn.visible = true
	continent_map_zoom_out_btn.visible = true
	continent_map_zoom_in_btn.visible = true
	_refresh_continent_map(false, c)


func _back_to_continent_overview() -> void:
	_continent_map_overview_mode = true
	_refresh_continent_overview()
	continent_map_overview_container.visible = true
	continent_map_detail_container.visible = false
	continent_map_back_btn.visible = false
	continent_map_zoom_out_btn.visible = false
	continent_map_zoom_in_btn.visible = false


func _build_continent_map_layer() -> void:
	continent_map_layer = Control.new()
	continent_map_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	continent_map_layer.visible = false
	continent_map_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(continent_map_layer)

	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.043, 0.067, 0.09, 0.99)
	bg.mouse_filter = Control.MOUSE_FILTER_STOP
	continent_map_layer.add_child(bg)

	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.add_theme_constant_override("separation", 4)
	continent_map_layer.add_child(root_vbox)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	var header_margin := MarginContainer.new()
	header_margin.add_theme_constant_override("margin_left", 10)
	header_margin.add_theme_constant_override("margin_right", 10)
	header_margin.add_theme_constant_override("margin_top", 14)
	header_margin.add_theme_constant_override("margin_bottom", 6)
	header_margin.add_child(header)
	root_vbox.add_child(header_margin)

	var title_lbl := Label.new()
	title_lbl.text = Localization.t("continent_map_title")
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_size_override("font_size", 18)
	header.add_child(title_lbl)

	# Volver al overview (las 5 islas de un vistazo) desde el modo detalle —
	# solo visible ahí, ver _enter_continent_detail/_back_to_continent_overview.
	continent_map_back_btn = Button.new()
	continent_map_back_btn.text = Localization.t("continent_map_back_btn")
	# Fase 12 (parte 109): el emoji 🗺 que tenía el texto se veía como un
	# cuadradito roto — reemplazado por el ícono de verdad (ya existía,
	# ICON_GLOBE, el mismo que usa continents_button en la barra de abajo).
	continent_map_back_btn.icon = ICON_GLOBE
	continent_map_back_btn.tooltip_text = Localization.t("tooltip_map_back")
	continent_map_back_btn.visible = false
	continent_map_back_btn.pressed.connect(_back_to_continent_overview)
	header.add_child(continent_map_back_btn)

	continent_map_zoom_out_btn = Button.new()
	continent_map_zoom_out_btn.text = "－"
	continent_map_zoom_out_btn.tooltip_text = Localization.t("tooltip_zoom_out")
	continent_map_zoom_out_btn.pressed.connect(func():
		_continent_map_zoom_index = max(0, _continent_map_zoom_index - 1)
		_refresh_continent_map()
	)
	header.add_child(continent_map_zoom_out_btn)

	continent_map_zoom_in_btn = Button.new()
	continent_map_zoom_in_btn.text = "＋"
	continent_map_zoom_in_btn.tooltip_text = Localization.t("tooltip_zoom_in")
	continent_map_zoom_in_btn.pressed.connect(func():
		_continent_map_zoom_index = min(CONTINENT_MAP_ZOOM_LEVELS.size() - 1, _continent_map_zoom_index + 1)
		_refresh_continent_map()
	)
	header.add_child(continent_map_zoom_in_btn)

	var close_btn := Button.new()
	close_btn.text = Localization.t("close")
	close_btn.pressed.connect(_close_continent_map)
	header.add_child(close_btn)

	# Modo detalle (canvas scrolleable + zoom de siempre) y overview (las 5
	# islas de un vistazo, nuevo) son dos contenedores HERMANOS dentro de
	# root_vbox — se alternan con `.visible`, ver _open_continent_map /
	# _enter_continent_detail / _back_to_continent_overview. Ninguno de los
	# dos se reconstruye al alternar modo, solo al refrescar su propio
	# contenido (_refresh_continent_map / _refresh_continent_overview).
	continent_map_detail_container = VBoxContainer.new()
	continent_map_detail_container.add_theme_constant_override("separation", 4)
	continent_map_detail_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(continent_map_detail_container)

	# Fila de "salto rápido": 5 botones (uno por Continente, pintado con su
	# color de isla) que centran el mapa de un toque, en vez de tener que
	# scrollear a mano por todo el mar para encontrarlo.
	var jump_row := HBoxContainer.new()
	jump_row.add_theme_constant_override("separation", 6)
	jump_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var jump_margin := MarginContainer.new()
	jump_margin.add_theme_constant_override("margin_left", 10)
	jump_margin.add_theme_constant_override("margin_right", 10)
	jump_margin.add_theme_constant_override("margin_bottom", 6)
	jump_margin.add_child(jump_row)
	continent_map_detail_container.add_child(jump_margin)

	for c in range(GameManager.CONTINENTS.size()):
		var jump_btn := Button.new()
		jump_btn.text = str(c + 1)
		jump_btn.tooltip_text = Localization.t(GameManager.CONTINENTS[c]["name"])
		jump_btn.custom_minimum_size = Vector2(40, 36)
		var theme: Dictionary = CONTINENT_ISLAND_THEMES[c] if c < CONTINENT_ISLAND_THEMES.size() else CONTINENT_ISLAND_THEMES[0]
		var jump_sb := StyleBoxFlat.new()
		jump_sb.bg_color = theme["bg"]
		jump_sb.corner_radius_top_left = 18
		jump_sb.corner_radius_top_right = 18
		jump_sb.corner_radius_bottom_left = 18
		jump_sb.corner_radius_bottom_right = 18
		jump_sb.border_width_left = 2
		jump_sb.border_width_right = 2
		jump_sb.border_width_top = 2
		jump_sb.border_width_bottom = 2
		jump_sb.border_color = theme["border"]
		jump_btn.add_theme_stylebox_override("normal", jump_sb)
		jump_btn.add_theme_stylebox_override("hover", jump_sb)
		jump_btn.add_theme_stylebox_override("pressed", jump_sb)
		jump_btn.add_theme_stylebox_override("focus", jump_sb)
		var jump_c: int = c
		jump_btn.pressed.connect(func(): _focus_continent_on_map(jump_c))
		jump_row.add_child(jump_btn)

	var map_scroll := ScrollContainer.new()
	map_scroll.name = "ContinentMapScroll"
	map_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	map_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	continent_map_detail_container.add_child(map_scroll)

	continent_map_canvas = Control.new()
	continent_map_canvas.name = "ContinentMapCanvas"
	map_scroll.add_child(continent_map_canvas)

	# Overview: las 5 islas dispersas como "mapa de la tierra", todas
	# visibles de un vistazo, sin scroll ni zoom — ver _build_continent_overview.
	continent_map_overview_container = Control.new()
	continent_map_overview_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	continent_map_overview_container.mouse_filter = Control.MOUSE_FILTER_STOP
	root_vbox.add_child(continent_map_overview_container)


# Reconstruye el overview completo (se llama cada vez que se abre el mapa o
# se vuelve a él desde el modo detalle) — barato: son solo 5 islas chicas,
# sin el canvas pesado ni las rutas/olas del modo detalle.
func _refresh_continent_overview() -> void:
	for child in continent_map_overview_container.get_children():
		child.queue_free()

	var sea := ColorRect.new()
	sea.set_anchors_preset(Control.PRESET_FULL_RECT)
	sea.color = Color(0.067, 0.157, 0.235)
	sea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	continent_map_overview_container.add_child(sea)

	# Nubes decorativas, derivando despacio — a pedido del usuario (plan de
	# 100+ mejoras, categoría G/E): sin arte nuevo, solo óvalos translúcidos
	# (mismo truco que las "olas" del modo detalle) para que el mar del
	# overview no se sienta tan vacío/estático. `set_loops(500)`, no
	# infinito: este contenedor se reconstruye cada vez que se vuelve al
	# overview (ver _back_to_continent_overview).
	for cloud_frac in CONTINENT_OVERVIEW_CLOUD_FRACTIONS:
		var cloud := Panel.new()
		var cloud_sb := StyleBoxFlat.new()
		cloud_sb.bg_color = Color(1, 1, 1, 0.07)
		var cloud_w: float = randf_range(70.0, 130.0)
		var cloud_h: float = cloud_w * 0.38
		cloud_sb.corner_radius_top_left = int(cloud_h / 2.0)
		cloud_sb.corner_radius_top_right = int(cloud_h / 2.0)
		cloud_sb.corner_radius_bottom_left = int(cloud_h / 2.0)
		cloud_sb.corner_radius_bottom_right = int(cloud_h / 2.0)
		cloud.add_theme_stylebox_override("panel", cloud_sb)
		cloud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cloud.anchor_left = cloud_frac.x
		cloud.anchor_right = cloud_frac.x
		cloud.anchor_top = cloud_frac.y
		cloud.anchor_bottom = cloud_frac.y
		cloud.offset_left = 0
		cloud.offset_top = -cloud_h / 2.0
		cloud.offset_bottom = cloud_h / 2.0
		cloud.offset_right = cloud_w
		continent_map_overview_container.add_child(cloud)
		var cloud_tw := create_tween()
		cloud_tw.set_loops(500)
		cloud_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var drift: float = randf_range(14.0, 26.0)
		var drift_dur: float = randf_range(5.0, 9.0)
		cloud_tw.tween_property(cloud, "position:x", cloud.position.x + drift, drift_dur)
		cloud_tw.tween_property(cloud, "position:x", cloud.position.x, drift_dur)

	var hint_lbl := Label.new()
	hint_lbl.text = Localization.t("continent_map_hint")
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.modulate = Color(1, 1, 1, 0.6)
	hint_lbl.anchor_left = 0.0
	hint_lbl.anchor_right = 1.0
	hint_lbl.anchor_top = 0.0
	hint_lbl.anchor_bottom = 0.0
	hint_lbl.offset_top = 4
	hint_lbl.offset_bottom = 24
	continent_map_overview_container.add_child(hint_lbl)

	# Contador de progreso total ("X/30 minas") — a pedido del usuario (plan
	# de 100+ mejoras, categoría G), comparando con la captura de referencia.
	var total_mines: int = GameManager.MINES.size()
	var unlocked_mines := 0
	for mine_index in range(total_mines):
		if GameManager.can_switch_to_mine(mine_index):
			unlocked_mines += 1
	var progress_lbl := Label.new()
	progress_lbl.text = Localization.t("continent_map_progress_overview") % [unlocked_mines, total_mines]
	progress_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_lbl.add_theme_font_size_override("font_size", 12)
	progress_lbl.modulate = Color(1.0, 0.82, 0.25, 0.9)
	progress_lbl.anchor_left = 0.0
	progress_lbl.anchor_right = 1.0
	progress_lbl.anchor_top = 0.0
	progress_lbl.anchor_bottom = 0.0
	progress_lbl.offset_top = 24
	progress_lbl.offset_bottom = 42
	continent_map_overview_container.add_child(progress_lbl)

	for c in range(GameManager.CONTINENTS.size()):
		continent_map_overview_container.add_child(_build_overview_island_badge(c))


# Una isla chica y tocable del overview: silueta + nombre + progreso (o
# candado si el Continente todavía está bloqueado) — mucho más simple que
# `_build_continent_island` (ese sigue intacto para el modo detalle, con
# sus 5 nodos de mina de siempre). Tocar la isla entera (no solo un botón
# chico adentro) entra al modo detalle de ese Continente.
func _build_overview_island_badge(c: int) -> Control:
	var continent: Dictionary = GameManager.CONTINENTS[c]
	var mine_indices: Array = continent["mine_indices"]
	var is_unlocked: bool = c < GameManager.continents_unlocked.size() and GameManager.continents_unlocked[c]
	var theme: Dictionary = CONTINENT_ISLAND_THEMES[c] if c < CONTINENT_ISLAND_THEMES.size() else CONTINENT_ISLAND_THEMES[0]
	var bg_color: Color = theme["bg"] if is_unlocked else Color(0.3, 0.31, 0.33, 0.5)
	var border_color: Color = theme["border"] if is_unlocked else Color(0.2, 0.2, 0.22, 0.6)
	# Isla activa con borde dorado — a pedido del usuario (plan de 100+
	# mejoras, categoría G), igual que el borde dorado del nodo de mina
	# activa en el modo detalle (ver _build_mine_map_node), replicado acá
	# para que se note cuál es sin tener que entrar al detalle.
	var is_active_continent: bool = c == _continent_index_for_mine(GameManager.current_mine)
	if is_active_continent:
		border_color = Color(1.0, 0.82, 0.25, 0.95)
	var frac: Vector2 = CONTINENT_OVERVIEW_POS[c] if c < CONTINENT_OVERVIEW_POS.size() else Vector2(0.5, 0.5)
	var badge_size := CONTINENT_OVERVIEW_BADGE_SIZE

	var badge := Button.new()
	badge.flat = true
	badge.anchor_left = frac.x
	badge.anchor_right = frac.x
	badge.anchor_top = frac.y
	badge.anchor_bottom = frac.y
	badge.offset_left = -badge_size.x / 2.0
	badge.offset_right = badge_size.x / 2.0
	badge.offset_top = -badge_size.y / 2.0
	badge.offset_bottom = badge_size.y / 2.0
	var cc: int = c
	badge.pressed.connect(func(): _enter_continent_detail(cc))

	var shape_tex: Texture2D = TEX_CONTINENT_SHAPE_A if c % 2 == 0 else TEX_CONTINENT_SHAPE_B

	var coast := TextureRect.new()
	coast.texture = shape_tex
	coast.stretch_mode = TextureRect.STRETCH_SCALE
	coast.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coast.modulate = border_color
	coast.set_anchors_preset(Control.PRESET_FULL_RECT)
	coast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(coast)

	var island := TextureRect.new()
	island.texture = shape_tex
	island.stretch_mode = TextureRect.STRETCH_SCALE
	island.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	island.modulate = bg_color
	island.anchor_left = 0.08
	island.anchor_right = 0.92
	island.anchor_top = 0.08
	island.anchor_bottom = 0.92
	island.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(island)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 2)
	badge.add_child(vbox)

	var name_lbl := Label.new()
	name_lbl.text = Localization.t(continent["name"])
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	name_lbl.add_theme_font_size_override("font_size", 13)
	if not is_unlocked:
		name_lbl.modulate = Color(1, 1, 1, 0.6)
	vbox.add_child(name_lbl)

	if is_unlocked:
		var unlocked_count := 0
		for mine_index in mine_indices:
			if GameManager.can_switch_to_mine(mine_index):
				unlocked_count += 1
		var progress_lbl := Label.new()
		progress_lbl.text = Localization.t("continent_map_progress_detail") % [unlocked_count, mine_indices.size()]
		progress_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		progress_lbl.add_theme_font_size_override("font_size", 10)
		progress_lbl.modulate = Color(1, 1, 1, 0.85)
		vbox.add_child(progress_lbl)
	else:
		var lock_icon := TextureRect.new()
		lock_icon.texture = ICON_LOCK
		lock_icon.custom_minimum_size = Vector2(18, 18)
		lock_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		lock_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(lock_icon)

	return badge


# focus_active_mine = true la primera vez que se abre el mapa (centra en la
# mina que se está jugando); false en cualquier otro refresco (cambiar de
# zoom, reclamar una ganancia pendiente) — ahí se mantiene el mismo punto
# del mar que el jugador ya estaba mirando, para no "teletransportarlo".
# `focus_continent` (>= 0) centra en ESE Continente en vez de en la mina
# activa o en el punto donde estaba el scroll — usado al entrar en modo
# detalle desde una isla del overview (ver _enter_continent_detail). Tiene
# que resolverse ACÁ (no con una llamada aparte a _focus_continent_on_map
# después) porque esta función scrollea de nuevo sola, después de su propio
# `await`, y pisaría cualquier scroll que se hubiera fijado antes.
func _refresh_continent_map(focus_active_mine: bool = false, focus_continent: int = -1) -> void:
	var scroll: ScrollContainer = continent_map_canvas.get_parent()
	var old_canvas_size: Vector2 = continent_map_canvas.size
	var old_center_frac := Vector2(0.5, 0.5)
	if not focus_active_mine and focus_continent < 0 and old_canvas_size.x > 0.0 and old_canvas_size.y > 0.0:
		old_center_frac = (Vector2(scroll.scroll_horizontal, scroll.scroll_vertical) + scroll.size / 2.0) / old_canvas_size

	for child in continent_map_canvas.get_children():
		child.queue_free()

	var zoom: float = CONTINENT_MAP_ZOOM_LEVELS[_continent_map_zoom_index]
	continent_map_zoom_out_btn.disabled = _continent_map_zoom_index <= 0
	continent_map_zoom_in_btn.disabled = _continent_map_zoom_index >= CONTINENT_MAP_ZOOM_LEVELS.size() - 1

	var canvas_size: Vector2 = CONTINENT_MAP_BASE_CANVAS_SIZE * zoom
	continent_map_canvas.custom_minimum_size = canvas_size

	# El mar de fondo: un degradé azul + unas "olas" circulares translúcidas,
	# todo generado por código (sin archivos nuevos) — se agrega primero para
	# quedar dibujado detrás de todo lo demás.
	var sea := TextureRect.new()
	var sea_gradient := Gradient.new()
	sea_gradient.colors = PackedColorArray([
		Color(0.055, 0.149, 0.235),
		Color(0.090, 0.247, 0.361),
		Color(0.055, 0.149, 0.235),
	])
	var sea_tex := GradientTexture2D.new()
	sea_tex.gradient = sea_gradient
	sea_tex.fill = GradientTexture2D.FILL_LINEAR
	sea_tex.fill_from = Vector2(0.5, 0.0)
	sea_tex.fill_to = Vector2(0.5, 1.0)
	sea_tex.width = max(1, int(canvas_size.x))
	sea_tex.height = max(1, int(canvas_size.y))
	sea.texture = sea_tex
	sea.custom_minimum_size = canvas_size
	sea.size = canvas_size
	continent_map_canvas.add_child(sea)

	for wave_i in range(CONTINENT_MAP_WAVE_FRACTIONS.size()):
		var frac: Vector2 = CONTINENT_MAP_WAVE_FRACTIONS[wave_i]
		var wave := Panel.new()
		var wave_sb := StyleBoxFlat.new()
		# Alterna dos estilos para que no se vean todas iguales: "espuma"
		# (relleno sólido tenue) y "onda" (solo el borde, como una ondita en
		# el agua) — antes todas eran el mismo círculo relleno.
		var is_ripple: bool = wave_i % 3 == 0
		var wave_size: float = (randf_range(46.0, 78.0) if is_ripple else randf_range(26.0, 48.0)) * zoom
		if is_ripple:
			wave_sb.bg_color = Color(0, 0, 0, 0)
			wave_sb.border_width_left = 2
			wave_sb.border_width_right = 2
			wave_sb.border_width_top = 2
			wave_sb.border_width_bottom = 2
			wave_sb.border_color = Color(0.6, 0.78, 0.85, 0.16)
		else:
			wave_sb.bg_color = Color(0.6, 0.78, 0.85, 0.10)
		wave_sb.corner_radius_top_left = int(wave_size / 2.0)
		wave_sb.corner_radius_top_right = int(wave_size / 2.0)
		wave_sb.corner_radius_bottom_left = int(wave_size / 2.0)
		wave_sb.corner_radius_bottom_right = int(wave_size / 2.0)
		wave.add_theme_stylebox_override("panel", wave_sb)
		wave.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wave.size = Vector2(wave_size, wave_size)
		wave.position = (frac as Vector2) * canvas_size - wave.size / 2.0
		continent_map_canvas.add_child(wave)
		# Olas respirando (alpha subiendo/bajando de a poco) — a pedido del
		# usuario (plan de 100+ mejoras, categoría G): antes quedaban fijas,
		# un mar sin ningún movimiento. `set_loops(500)` (NO infinito): este
		# nodo vive en continent_map_canvas, que se reconstruye entero cada
		# vez que cambia el zoom — un loop infinito de verdad acá tiraría
		# "Infinite loop detected" la próxima vez que se reconstruya con el
		# tween todavía activo (mismo bug ya encontrado y corregido en
		# floor_auto_fx/claim_btn, ver BITACORA parte 78).
		var wave_tw := create_tween()
		wave_tw.set_loops(500)
		wave_tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var wave_dur: float = randf_range(1.8, 3.2)
		wave_tw.tween_property(wave, "modulate:a", randf_range(0.35, 0.6), wave_dur)
		wave_tw.tween_property(wave, "modulate:a", 1.0, wave_dur)

	# Ruta marítima entre continentes consecutivos — PUNTEADA de verdad (varios
	# segmentos cortos con huecos, no una línea sólida) y con un barquito en
	# el medio, para que se sienta más "mapa de aventura" que un diagrama.
	for c in range(GameManager.CONTINENTS.size() - 1):
		var pa: Vector2 = CONTINENT_MAP_BASE_CONTINENT_POS[c] * zoom
		var pb: Vector2 = CONTINENT_MAP_BASE_CONTINENT_POS[c + 1] * zoom
		var route_vec: Vector2 = pb - pa
		var route_len: float = route_vec.length()
		if route_len > 1.0:
			var route_dir: Vector2 = route_vec / route_len
			var dash_len := 18.0 * zoom
			var gap_len := 14.0 * zoom
			var step := dash_len + gap_len
			var dist := 0.0
			while dist < route_len:
				var seg_end: float = min(dist + dash_len, route_len)
				var dash := Line2D.new()
				dash.add_point(pa + route_dir * dist)
				dash.add_point(pa + route_dir * seg_end)
				dash.width = 5.0 * zoom
				dash.default_color = Color(0.85, 0.82, 0.6, 0.45)
				continent_map_canvas.add_child(dash)
				dist += step

		var ship := TextureRect.new()
		ship.texture = ICON_SHIP
		ship.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		var ship_size := Vector2(34, 34) * zoom
		ship.size = ship_size
		ship.pivot_offset = ship_size / 2.0
		ship.rotation = route_vec.angle() - PI / 2.0
		ship.position = pa + route_vec * 0.5 - ship_size / 2.0
		ship.modulate = Color(1, 1, 1, 0.85)
		ship.mouse_filter = Control.MOUSE_FILTER_IGNORE
		continent_map_canvas.add_child(ship)

	for c in range(GameManager.CONTINENTS.size()):
		_build_continent_island(c, zoom)

	await get_tree().process_frame
	if focus_active_mine:
		var c: int = _continent_index_for_mine(GameManager.current_mine)
		var i: int = GameManager.CONTINENTS[c]["mine_indices"].find(GameManager.current_mine)
		if i < 0:
			i = 0
		var focus_pos: Vector2 = (CONTINENT_MAP_BASE_CONTINENT_POS[c] + CONTINENT_MAP_BASE_NODE_OFFSETS[i]) * zoom
		scroll.scroll_horizontal = int(max(0.0, focus_pos.x - scroll.size.x / 2.0))
		scroll.scroll_vertical = int(max(0.0, focus_pos.y - scroll.size.y / 2.0))
	elif focus_continent >= 0:
		var center: Vector2 = CONTINENT_MAP_BASE_CONTINENT_POS[focus_continent] * zoom
		var target_c: Vector2 = center - scroll.size / 2.0
		scroll.scroll_horizontal = int(clamp(target_c.x, 0.0, max(0.0, canvas_size.x - scroll.size.x)))
		scroll.scroll_vertical = int(clamp(target_c.y, 0.0, max(0.0, canvas_size.y - scroll.size.y)))
	else:
		var target: Vector2 = old_center_frac * canvas_size - scroll.size / 2.0
		scroll.scroll_horizontal = int(clamp(target.x, 0.0, max(0.0, canvas_size.x - scroll.size.x)))
		scroll.scroll_vertical = int(clamp(target.y, 0.0, max(0.0, canvas_size.y - scroll.size.y)))


func _continent_index_for_mine(mine_index: int) -> int:
	for c in range(GameManager.CONTINENTS.size()):
		if GameManager.CONTINENTS[c]["mine_indices"].has(mine_index):
			return c
	return 0


# Centra el scroll del mapa en la isla del continente "c", sin tocar el
# zoom actual — usado por los botones de salto rápido del encabezado.
func _focus_continent_on_map(c: int) -> void:
	var zoom: float = CONTINENT_MAP_ZOOM_LEVELS[_continent_map_zoom_index]
	var center: Vector2 = CONTINENT_MAP_BASE_CONTINENT_POS[c] * zoom
	var scroll: ScrollContainer = continent_map_canvas.get_parent()
	var canvas_size: Vector2 = continent_map_canvas.size
	var target: Vector2 = center - scroll.size / 2.0
	scroll.scroll_horizontal = int(clamp(target.x, 0.0, max(0.0, canvas_size.x - scroll.size.x)))
	scroll.scroll_vertical = int(clamp(target.y, 0.0, max(0.0, canvas_size.y - scroll.size.y)))


# Dibuja una isla completa: el "bulto" de tierra, el nombre del continente,
# sus 5 minas en racimo, y — si corresponde — el acceso al minijuego que
# desbloquea el continente siguiente.
func _build_continent_island(c: int, zoom: float) -> void:
	var continent: Dictionary = GameManager.CONTINENTS[c]
	var mine_indices: Array = continent["mine_indices"]
	var center: Vector2 = CONTINENT_MAP_BASE_CONTINENT_POS[c] * zoom
	var is_unlocked: bool = c < GameManager.continents_unlocked.size() and GameManager.continents_unlocked[c]

	var island_size: Vector2 = CONTINENT_MAP_BASE_ISLAND_SIZE * zoom
	var theme: Dictionary = CONTINENT_ISLAND_THEMES[c] if c < CONTINENT_ISLAND_THEMES.size() else CONTINENT_ISLAND_THEMES[0]
	# A pedido del usuario: que se note que son de verdad "pedazos de tierra"
	# separados por mar (como continentes reales), no tarjetas redondeadas
	# iguales entre sí. Cada isla es una silueta ORGÁNICA (dos variantes,
	# alternadas por continente — ver gen_blobs.py) en vez de un rectángulo
	# con esquinas redondeadas. Se dibuja en DOS capas del mismo contorno:
	# una un poco más grande (color de borde, hace de "costa") detrás de
	# otra más chica (color de relleno) encima — así se ve una orilla sin
	# necesitar un trazo dentro del propio SVG.
	var shape_tex: Texture2D = TEX_CONTINENT_SHAPE_A if c % 2 == 0 else TEX_CONTINENT_SHAPE_B
	var bg_color: Color = theme["bg"] if is_unlocked else Color(0.3, 0.31, 0.33, 0.5)
	var border_color: Color = theme["border"] if is_unlocked else Color(0.2, 0.2, 0.22, 0.6)

	var coast := TextureRect.new()
	coast.texture = shape_tex
	coast.stretch_mode = TextureRect.STRETCH_SCALE
	# Sin esto, TextureRect ignora el .size de abajo y dibuja el SVG a su
	# tamaño nativo (el del viewBox) SIEMPRE — encontrado recién probando:
	# las islas no encogían con el zoom y terminaban pisándose entre sí.
	coast.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coast.modulate = border_color
	coast.size = island_size * 1.07
	coast.position = center - coast.size / 2.0
	coast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	continent_map_canvas.add_child(coast)

	var island := TextureRect.new()
	island.texture = shape_tex
	island.stretch_mode = TextureRect.STRETCH_SCALE
	island.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	island.modulate = bg_color
	island.size = island_size
	island.position = center - island_size / 2.0
	island.mouse_filter = Control.MOUSE_FILTER_IGNORE
	continent_map_canvas.add_child(island)

	var name_lbl := Label.new()
	name_lbl.text = Localization.t(continent["name"])
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", int(16 * zoom))
	if not is_unlocked:
		name_lbl.modulate = Color(1, 1, 1, 0.55)
	var name_w: float = island_size.x
	name_lbl.custom_minimum_size = Vector2(name_w, 0)
	name_lbl.position = center + Vector2(-name_w / 2.0, -island_size.y / 2.0 - 26.0 * zoom)
	continent_map_canvas.add_child(name_lbl)

	for i in range(mine_indices.size()):
		var mine_index: int = mine_indices[i]
		var offset: Vector2 = CONTINENT_MAP_BASE_NODE_OFFSETS[i] * zoom
		continent_map_canvas.add_child(_build_mine_map_node(mine_index, center + offset, zoom))

	var continent_completed := true
	for mine_index in mine_indices:
		if not GameManager.can_switch_to_mine(mine_index):
			continent_completed = false
			break
	var next_continent_locked: bool = (
		c + 1 < GameManager.CONTINENTS.size()
		and (c + 1 >= GameManager.continents_unlocked.size() or not GameManager.continents_unlocked[c + 1])
	)
	if continent_completed and next_continent_locked:
		var minigame_box := VBoxContainer.new()
		minigame_box.add_theme_constant_override("separation", 6)
		var box_w: float = island_size.x * 0.9
		minigame_box.custom_minimum_size = Vector2(box_w, 0)
		minigame_box.position = center + Vector2(-box_w / 2.0, island_size.y / 2.0 + 14.0 * zoom)

		var minigame_lbl := Label.new()
		minigame_lbl.text = Localization.t("continent_map_minigame_prompt") % mine_indices.size()
		minigame_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		minigame_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		minigame_lbl.add_theme_font_size_override("font_size", max(10, int(13 * zoom)))
		minigame_box.add_child(minigame_lbl)

		var minigame_btn := Button.new()
		minigame_btn.text = Localization.t("minigame_btn_label")
		minigame_btn.icon = ICON_POT_EFECTO
		minigame_btn.pressed.connect(func():
			_close_continent_map()
			_open_minigame_popup()
		)
		minigame_box.add_child(minigame_btn)

		continent_map_canvas.add_child(minigame_box)


# Un nodo del mapa: miniatura de la mina + nombre + estado (activa/entrar/
# bloqueada) + si tiene ganancia offline pendiente (GameManager.
# pending_mine_offline_earnings), un botón aparte para reclamarla.
func _build_mine_map_node(mine_index: int, center: Vector2, zoom: float) -> Control:
	var mine: Dictionary = GameManager.MINES[mine_index]
	var is_active: bool = mine_index == GameManager.current_mine
	var is_unlocked: bool = GameManager.can_switch_to_mine(mine_index)
	var node_size: Vector2 = CONTINENT_MAP_BASE_NODE_SIZE * zoom

	var node := PanelContainer.new()
	node.position = center - node_size / 2.0
	node.custom_minimum_size = node_size
	node.size = node_size

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.106, 0.09, 0.075, 0.98) if is_unlocked else Color(0.08, 0.07, 0.06, 0.9)
	sb.corner_radius_top_left = 12
	sb.corner_radius_top_right = 12
	sb.corner_radius_bottom_left = 12
	sb.corner_radius_bottom_right = 12
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	sb.border_width_left = 3
	sb.border_width_right = 3
	sb.border_width_top = 3
	sb.border_width_bottom = 3
	sb.border_color = Color(1.0, 0.82, 0.25) if is_active else (Color(0.271, 0.227, 0.180) if is_unlocked else Color(0.2, 0.17, 0.14))
	node.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	node.add_child(vbox)

	var palette: Dictionary = MINE_PALETTES.get(mine["id"], {})
	if palette.has("floor_empty"):
		var tex := TextureRect.new()
		tex.texture = palette["floor_empty"]
		tex.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		tex.custom_minimum_size = Vector2(0, 32 * zoom)
		tex.modulate = Color(1, 1, 1, 1) if is_unlocked else Color(1, 1, 1, 0.35)
		vbox.add_child(tex)

	var name_lbl := Label.new()
	name_lbl.text = Localization.t(mine["name"])
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.add_theme_font_size_override("font_size", max(9, int(11 * zoom)))
	if not is_unlocked:
		name_lbl.modulate = Color(1, 1, 1, 0.5)
	vbox.add_child(name_lbl)

	var idx: int = mine_index
	var action_btn := Button.new()
	action_btn.add_theme_font_size_override("font_size", max(9, int(12 * zoom)))
	if is_active:
		action_btn.text = Localization.t("continent_map_btn_playing")
		action_btn.disabled = true
	elif is_unlocked:
		action_btn.text = Localization.t("mine_btn_enter")
		action_btn.icon = ICON_SWAP
		action_btn.pressed.connect(func():
			if GameManager.switch_mine(idx):
				_close_continent_map()
		)
	else:
		action_btn.text = Localization.t("mine_btn_locked")
		action_btn.icon = ICON_LOCK
		action_btn.disabled = true
	vbox.add_child(action_btn)

	# Ganancia offline pendiente — solo puede haber en minas desbloqueadas
	# que no son la activa (ver GameManager._compute_pending_mine_offline_earnings).
	var pending: float = GameManager.mine_offline_earnings_pending(mine_index)
	if pending > 0.0:
		var claim_btn := Button.new()
		claim_btn.text = "+%s" % GameManager.format_number(pending)
		claim_btn.icon = ICON_MONEY
		claim_btn.add_theme_font_size_override("font_size", max(9, int(12 * zoom)))
		var claim_sb := StyleBoxFlat.new()
		claim_sb.bg_color = Color(0.2, 0.55, 0.26)
		claim_sb.corner_radius_top_left = 8
		claim_sb.corner_radius_top_right = 8
		claim_sb.corner_radius_bottom_left = 8
		claim_sb.corner_radius_bottom_right = 8
		claim_btn.add_theme_stylebox_override("normal", claim_sb)
		claim_btn.pressed.connect(func():
			var claimed := GameManager.claim_mine_offline_earnings(idx)
			if claimed > 0.0:
				SoundManager.play_sfx("coin")
				_spawn_floating_text(node.global_position + node.size / 2.0, "+%s" % GameManager.format_number(claimed), claimed, continent_map_layer)
				_refresh_continent_map()
		)
		vbox.add_child(claim_btn)

	return node


func _open_minigame_popup() -> void:
	_open_popup(Localization.t("minigame_title"), func(container):
		_fill_minigame_popup(container)
	)


# El "portón" de minijuego para desbloquear continentes — ganar da un premio
# chico de Cristales Y desbloquea el siguiente continente si corresponde
# (ver _resolve_memory_flip()/GameManager.unlock_next_continent_via_minigame()).
func _fill_minigame_popup(container: VBoxContainer) -> void:
	if not _memory_game_active:
		var intro := Label.new()
		intro.autowrap_mode = TextServer.AUTOWRAP_WORD
		intro.text = Localization.t("memory_game_intro") % [
			MEMORY_GAME_SYMBOLS.size(),
			MEMORY_GAME_MAX_MISTAKES,
			GameManager.format_number(MEMORY_GAME_REWARD_CRYSTALS),
		]
		container.add_child(intro)

		var start_btn := Button.new()
		start_btn.text = Localization.t("memory_game_start_btn")
		start_btn.icon = ICON_PICKAXE
		start_btn.pressed.connect(func():
			_start_memory_game()
			_refresh_open_popup()
		)
		container.add_child(start_btn)
		return

	if _memory_game_won or _memory_game_lost:
		var result_lbl := Label.new()
		result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		if _memory_game_won:
			result_lbl.text = Localization.t("memory_game_won") % GameManager.format_number(MEMORY_GAME_REWARD_CRYSTALS)
		else:
			result_lbl.text = Localization.t("memory_game_lost")
		container.add_child(result_lbl)

		var again_btn := Button.new()
		again_btn.text = Localization.t("memory_game_again_btn")
		again_btn.pressed.connect(func():
			_start_memory_game()
			_refresh_open_popup()
		)
		container.add_child(again_btn)
		return

	var status_lbl := Label.new()
	status_lbl.text = Localization.t("memory_game_mistakes_status") % [_memory_game_mistakes, MEMORY_GAME_MAX_MISTAKES]
	container.add_child(status_lbl)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)

	var waiting_resolution: bool = _memory_game_flipped.size() >= 2

	for i in range(_memory_game_cards.size()):
		var card_btn := Button.new()
		card_btn.custom_minimum_size = Vector2(64, 64)
		if _memory_game_revealed[i]:
			card_btn.icon = MEMORY_GAME_SYMBOLS[_memory_game_cards[i]]
			card_btn.disabled = true
		elif _memory_game_flipped.has(i):
			card_btn.icon = MEMORY_GAME_SYMBOLS[_memory_game_cards[i]]
			card_btn.disabled = true
		else:
			card_btn.icon = ICON_LOCK
			card_btn.disabled = waiting_resolution
			var idx: int = i
			card_btn.pressed.connect(func():
				_flip_memory_card(idx)
				_refresh_open_popup()
			)
		grid.add_child(card_btn)

	container.add_child(grid)

	if waiting_resolution:
		var resolve_btn := Button.new()
		resolve_btn.text = Localization.t("memory_game_continue_btn")
		resolve_btn.pressed.connect(func():
			_resolve_memory_flip()
			_refresh_open_popup()
		)
		container.add_child(resolve_btn)

	var quit_btn := Button.new()
	quit_btn.text = Localization.t("memory_game_quit_btn")
	quit_btn.pressed.connect(func():
		_memory_game_active = false
		_refresh_open_popup()
	)
	container.add_child(quit_btn)


# Baraja MEMORY_GAME_SYMBOLS.size() * 2 cartas (cada símbolo dos veces) y
# reinicia el estado de la partida.
func _start_memory_game() -> void:
	var pairs: Array = []
	for i in range(MEMORY_GAME_SYMBOLS.size()):
		pairs.append(i)
		pairs.append(i)
	pairs.shuffle()

	_memory_game_cards = pairs
	_memory_game_revealed = []
	for i in range(pairs.size()):
		_memory_game_revealed.append(false)
	_memory_game_flipped = []
	_memory_game_mistakes = 0
	_memory_game_active = true
	_memory_game_won = false
	_memory_game_lost = false


# Da vuelta una carta. Cuando ya hay 2 dadas vuelta, no hace nada más hasta
# que se resuelvan con _resolve_memory_flip() — así el jugador llega a ver
# las dos antes de que se vuelvan a tapar (sin usar ningún timer).
func _flip_memory_card(index: int) -> void:
	if not _memory_game_active or _memory_game_won or _memory_game_lost:
		return
	if _memory_game_flipped.size() >= 2:
		return
	if _memory_game_revealed[index] or _memory_game_flipped.has(index):
		return
	_memory_game_flipped.append(index)


func _resolve_memory_flip() -> void:
	if _memory_game_flipped.size() != 2:
		return
	var a: int = _memory_game_flipped[0]
	var b: int = _memory_game_flipped[1]
	if _memory_game_cards[a] == _memory_game_cards[b]:
		_memory_game_revealed[a] = true
		_memory_game_revealed[b] = true
	else:
		_memory_game_mistakes += 1
	_memory_game_flipped.clear()

	if not _memory_game_revealed.has(false):
		_memory_game_won = true
		GameManager.grant_crystals(MEMORY_GAME_REWARD_CRYSTALS)
		GameManager.unlock_next_continent_via_minigame()
		if is_instance_valid(popup_panel):
			_spawn_confetti(popup_panel.global_position + popup_panel.size / 2.0)
	elif _memory_game_mistakes >= MEMORY_GAME_MAX_MISTAKES:
		_memory_game_lost = true


# ============================================================
# Fase 15 (parte 112) — "Carrera de Pico": minijuego de reflejos aparte del
# de memoria (ver más arriba). Picar lo que cae antes de que llegue al
# fondo de la ronda de 12 segundos, para ganar Cristales según el puntaje.
# Se abre desde adentro de Recompensas (ver _fill_recompensas_popup).
# ============================================================

func _open_tap_rush_popup() -> void:
	_tap_rush_last_reward = -1.0
	_open_popup(Localization.t("tap_rush_title"), func(container):
		_fill_tap_rush_popup(container)
	, Color(0.35, 0.55, 0.85))


func _fill_tap_rush_popup(container: VBoxContainer) -> void:
	if _tap_rush_active:
		_build_tap_rush_play_ui(container)
		return

	if _tap_rush_last_reward >= 0.0:
		var result_lbl := Label.new()
		result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		result_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		result_lbl.add_theme_font_size_override("font_size", 18)
		result_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
		result_lbl.text = Localization.t("tap_rush_result") % [_tap_rush_score, GameManager.format_number(_tap_rush_last_reward)]
		container.add_child(result_lbl)
		container.add_child(HSeparator.new())

	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	intro.text = Localization.t("tap_rush_intro") % [int(TAP_RUSH_ROUND_SECONDS), GameManager.format_number(TAP_RUSH_REWARD_PER_HIT)]
	container.add_child(intro)

	var start_btn := Button.new()
	start_btn.text = Localization.t("tap_rush_again_btn") if _tap_rush_last_reward >= 0.0 else Localization.t("tap_rush_start_btn")
	start_btn.icon = ICON_PICKAXE
	start_btn.pressed.connect(func():
		_tap_rush_active = true
		_refresh_open_popup()
		_run_tap_rush_round()
	)
	container.add_child(start_btn)


func _build_tap_rush_play_ui(container: VBoxContainer) -> void:
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 14)
	hud.alignment = BoxContainer.ALIGNMENT_CENTER

	_tap_rush_score_lbl = Label.new()
	_tap_rush_score_lbl.text = Localization.t("tap_rush_score") % _tap_rush_score
	_tap_rush_score_lbl.add_theme_font_size_override("font_size", 16)
	hud.add_child(_tap_rush_score_lbl)

	_tap_rush_timer_lbl = Label.new()
	_tap_rush_timer_lbl.text = "%ds" % int(ceil(TAP_RUSH_ROUND_SECONDS))
	_tap_rush_timer_lbl.add_theme_font_size_override("font_size", 16)
	_tap_rush_timer_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	hud.add_child(_tap_rush_timer_lbl)
	container.add_child(hud)

	var play_sb := StyleBoxFlat.new()
	play_sb.bg_color = Color(0.067, 0.055, 0.047)
	play_sb.corner_radius_top_left = 10
	play_sb.corner_radius_top_right = 10
	play_sb.corner_radius_bottom_left = 10
	play_sb.corner_radius_bottom_right = 10
	var play_wrap := PanelContainer.new()
	play_wrap.add_theme_stylebox_override("panel", play_sb)
	container.add_child(play_wrap)

	_tap_rush_play_area = Control.new()
	_tap_rush_play_area.custom_minimum_size = TAP_RUSH_PLAY_AREA_SIZE
	_tap_rush_play_area.clip_contents = true
	play_wrap.add_child(_tap_rush_play_area)


# Un solo bucle (ticks de 0.1s) maneja la cuenta regresiva Y los turnos de
# aparición — más simple y más fácil de cortar de forma segura que 2
# corutinas aparte compitiendo por los mismos nodos. `token` se compara en
# cada vuelta: si alguien arrancó una ronda nueva (o el popup se cerró, ver
# abajo) esta vuelta vieja corta sola en vez de seguir tocando nodos ajenos.
func _run_tap_rush_round() -> void:
	_tap_rush_round_token += 1
	var token := _tap_rush_round_token
	_tap_rush_score = 0
	var time_left: float = TAP_RUSH_ROUND_SECONDS
	var next_spawn: float = 0.0
	while time_left > 0.0:
		await get_tree().create_timer(0.1).timeout
		if token != _tap_rush_round_token or not is_instance_valid(_tap_rush_play_area):
			return
		time_left -= 0.1
		next_spawn -= 0.1
		if is_instance_valid(_tap_rush_timer_lbl):
			_tap_rush_timer_lbl.text = "%ds" % int(ceil(max(time_left, 0.0)))
		if next_spawn <= 0.0:
			next_spawn = randf_range(TAP_RUSH_SPAWN_MIN, TAP_RUSH_SPAWN_MAX)
			_spawn_tap_rush_chunk(token)
	if token != _tap_rush_round_token:
		return
	_tap_rush_active = false
	var reward: float = float(_tap_rush_score) * TAP_RUSH_REWARD_PER_HIT
	if reward > 0.0:
		GameManager.grant_crystals(reward)
	_tap_rush_last_reward = reward
	if is_instance_valid(_tap_rush_play_area):
		_refresh_open_popup()


func _spawn_tap_rush_chunk(token: int) -> void:
	if not is_instance_valid(_tap_rush_play_area):
		return
	var is_rare: bool = randf() < TAP_RUSH_RARE_CHANCE

	var chunk := Button.new()
	chunk.flat = true
	var empty_sb := StyleBoxEmpty.new()
	chunk.add_theme_stylebox_override("normal", empty_sb)
	chunk.add_theme_stylebox_override("hover", empty_sb)
	chunk.add_theme_stylebox_override("pressed", empty_sb)
	chunk.add_theme_stylebox_override("focus", empty_sb)
	chunk.icon = ICON_CRYSTAL if is_rare else TEX_ORE_SACK
	chunk.expand_icon = true
	chunk.add_theme_constant_override("icon_max_width", 30)
	chunk.custom_minimum_size = Vector2(36, 36)
	var max_x: float = TAP_RUSH_PLAY_AREA_SIZE.x - chunk.custom_minimum_size.x
	chunk.position = Vector2(randf_range(0.0, max(max_x, 0.0)), -40.0)
	_tap_rush_play_area.add_child(chunk)

	var points: int = TAP_RUSH_RARE_POINTS if is_rare else 1
	chunk.pressed.connect(func():
		if token != _tap_rush_round_token or not is_instance_valid(chunk):
			return
		_tap_rush_score += points
		if is_instance_valid(_tap_rush_score_lbl):
			_tap_rush_score_lbl.text = Localization.t("tap_rush_score") % _tap_rush_score
		SoundManager.play_sfx("tap")
		_spawn_coal_chips(chunk.global_position + chunk.size / 2.0)
		chunk.queue_free()
	)

	var target_y: float = TAP_RUSH_PLAY_AREA_SIZE.y + 10.0
	var tw := create_tween()
	tw.tween_property(chunk, "position:y", target_y, TAP_RUSH_CHUNK_FALL_SECONDS)
	tw.tween_callback(func():
		if is_instance_valid(chunk):
			chunk.queue_free()
	)


# ============================================================
# Puntos de Investigación / árbol de mejoras permanentes (Fase 16, parte 114)
# — 1 Punto de Investigación por cada Logro desbloqueado (ver
# GameManager._check_achievements), gastados en 6 nodos PERMANENTES y
# lineales (ver GameManager.RESEARCH_TREE). Popup propio, igual que Carrera
# de Pico, porque 6 filas con descripción no caben cómodas como una sección
# más dentro de Recompensas.
# ============================================================

func _open_research_popup() -> void:
	_open_popup(Localization.t("research_title"), func(container):
		_fill_research_popup(container)
	, Color(0.45, 0.65, 0.55))


func _fill_research_popup(container: VBoxContainer) -> void:
	var points_lbl := Label.new()
	points_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	points_lbl.add_theme_font_size_override("font_size", 18)
	points_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
	points_lbl.text = Localization.t("research_points_available") % GameManager.research_points
	container.add_child(points_lbl)

	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	intro.modulate = Color(1, 1, 1, 0.65)
	intro.text = Localization.t("research_intro")
	container.add_child(intro)

	container.add_child(HSeparator.new())

	for i in range(GameManager.RESEARCH_TREE.size()):
		var node: Dictionary = GameManager.RESEARCH_TREE[i]
		var id: String = node["id"]
		var unlocked: bool = GameManager.research_unlocked.has(id)
		var buyable: bool = GameManager.can_unlock_research_node(i)
		var locked: bool = not unlocked and not buyable

		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 4)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		var row_icon := TextureRect.new()
		row_icon.texture = ICON_GEAR
		row_icon.custom_minimum_size = Vector2(26, 26)
		row_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		row_icon.modulate = Color(1, 1, 1) if unlocked else Color(1, 1, 1, 0.4 if locked else 0.85)
		row.add_child(row_icon)

		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.modulate = Color(1, 1, 1) if not locked else Color(1, 1, 1, 0.5)
		lbl.text = "%s\n%s" % [Localization.t(node["name"]), Localization.t(node["desc"])]
		row.add_child(lbl)

		card.add_child(row)

		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_SHRINK_END
		if unlocked:
			btn.text = Localization.t("research_unlocked_btn")
			btn.disabled = true
		elif buyable:
			btn.text = Localization.t("research_unlock_btn") % int(node["cost"])
			btn.icon = ICON_GEAR
			btn.pressed.connect(func():
				if GameManager.unlock_research_node(i):
					SoundManager.play_sfx("chest")
					_refresh_open_popup()
			)
		else:
			btn.text = Localization.t("research_locked_btn") % int(node["cost"])
			btn.disabled = true
		card.add_child(btn)

		container.add_child(card)


# ============================================================
# Expedición (Fase 16, parte 115) — mandar a un Minero explorador por horas,
# a cambio de un premio en Dinero mayor al que hubiera dado la mina sola en
# ese tiempo (ver GameManager.mine_potential_rate()/EXPEDITION_OPTIONS). A
# diferencia de Carrera de Pico, acá no hace falta ningún loop en vivo
# mientras el popup está abierto — son horas, no segundos — alcanza con
# mostrar el estado de un vistazo y refrescar al reabrir.
# ============================================================

func _open_expedition_popup() -> void:
	_open_popup(Localization.t("expedition_title"), func(container):
		_fill_expedition_popup(container)
	, Color(0.55, 0.45, 0.30))


func _fill_expedition_popup(container: VBoxContainer) -> void:
	if GameManager.expedition_active:
		if GameManager.can_claim_expedition():
			var ready_lbl := Label.new()
			ready_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
			ready_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ready_lbl.add_theme_font_size_override("font_size", 18)
			ready_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
			ready_lbl.text = Localization.t("expedition_ready_title") % GameManager.format_number(GameManager.expedition_reward)
			container.add_child(ready_lbl)

			var claim_btn := Button.new()
			claim_btn.text = Localization.t("expedition_claim_btn")
			claim_btn.icon = ICON_BACKPACK
			claim_btn.pressed.connect(func():
				if GameManager.claim_expedition() > 0.0:
					SoundManager.play_sfx("chest")
					_refresh_open_popup()
			)
			container.add_child(claim_btn)
		else:
			var wait_lbl := Label.new()
			wait_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
			wait_lbl.text = Localization.t("expedition_in_progress_desc") % _format_offline_duration(GameManager.expedition_seconds_left())
			container.add_child(wait_lbl)
			container.add_child(_build_progress_bar(GameManager.expedition_progress(), Color(0.773, 0.561, 0.235)))

			var preview_lbl := Label.new()
			preview_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
			preview_lbl.modulate = Color(1, 1, 1, 0.65)
			preview_lbl.text = Localization.t("expedition_reward_preview") % GameManager.format_number(GameManager.expedition_reward)
			container.add_child(preview_lbl)
		return

	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	intro.text = Localization.t("expedition_intro")
	container.add_child(intro)

	container.add_child(HSeparator.new())

	var rate: float = GameManager.mine_potential_rate()
	for i in range(GameManager.EXPEDITION_OPTIONS.size()):
		var opt: Dictionary = GameManager.EXPEDITION_OPTIONS[i]
		var hours: float = float(opt["hours"])
		var preview_reward: float = rate * hours * 3600.0 * float(opt["bonus"])

		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 4)

		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		lbl.text = Localization.t("expedition_option_desc") % [int(hours), roundi((float(opt["bonus"]) - 1.0) * 100.0), GameManager.format_number(preview_reward)]
		card.add_child(lbl)

		var btn := Button.new()
		btn.text = Localization.t("expedition_start_btn") % int(hours)
		btn.icon = ICON_BACKPACK
		btn.pressed.connect(func():
			if GameManager.start_expedition(i):
				SoundManager.play_sfx("tap")
				_refresh_open_popup()
		)
		card.add_child(btn)

		container.add_child(card)


# ============================================================
# Álbum de minerales (Fase 16, parte 118) — grilla de 20 minerales (ver
# GameManager.MINERALS/MINERAL_RARITIES), cada uno aparece solo al azar de a
# uno (ver GameManager._tick_mineral_find). Cada ficha es un Panel+StyleBox
# coloreado por rareza (no un ícono nuevo, mismo criterio sin-arte-nuevo de
# la parte 116) — gris/verde/azul/violeta/dorado de común a legendario.
# ============================================================

func _open_album_popup() -> void:
	_open_popup(Localization.t("album_title"), func(container):
		_fill_album_popup(container)
	, Color(0.55, 0.45, 0.70))


func _build_mineral_chip(mineral: Dictionary, found: bool) -> Control:
	var card := VBoxContainer.new()
	card.add_theme_constant_override("separation", 4)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var rarity: String = mineral["rarity"]
	var rarity_color: Color = GameManager.MINERAL_RARITIES[rarity]["color"]

	var chip := PanelContainer.new()
	chip.custom_minimum_size = Vector2(44, 44)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var chip_sb := StyleBoxFlat.new()
	chip_sb.bg_color = rarity_color if found else Color(0.2, 0.2, 0.2, 0.6)
	chip_sb.corner_radius_top_left = 10
	chip_sb.corner_radius_top_right = 10
	chip_sb.corner_radius_bottom_left = 10
	chip_sb.corner_radius_bottom_right = 10
	chip.add_theme_stylebox_override("panel", chip_sb)
	card.add_child(chip)

	var name_lbl := Label.new()
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	name_lbl.add_theme_font_size_override("font_size", 13)
	name_lbl.text = Localization.t(mineral["name"]) if found else "?"
	name_lbl.modulate = Color(1, 1, 1) if found else Color(1, 1, 1, 0.5)
	card.add_child(name_lbl)

	return card


func _fill_album_popup(container: VBoxContainer) -> void:
	var complete: bool = GameManager.mineral_album_complete()

	var progress_lbl := Label.new()
	progress_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress_lbl.add_theme_font_size_override("font_size", 18)
	progress_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
	progress_lbl.text = Localization.t("album_progress") % [GameManager.minerals_collected.size(), GameManager.MINERALS.size()]
	container.add_child(progress_lbl)

	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	intro.modulate = Color(1, 1, 1, 0.65)
	intro.text = Localization.t("album_complete_bonus") % int(GameManager.MINERAL_ALBUM_COMPLETE_BONUS_PCT) if not complete else Localization.t("album_complete_done") % int(GameManager.MINERAL_ALBUM_COMPLETE_BONUS_PCT)
	container.add_child(intro)

	container.add_child(HSeparator.new())

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for mineral in GameManager.MINERALS:
		var found: bool = GameManager.minerals_collected.has(mineral["id"])
		grid.add_child(_build_mineral_chip(mineral, found))
	container.add_child(grid)


# ============================================================
# Tres cofres (Fase 16, parte 119) — tercer minijuego de azar: elegir 1 de 3
# cofres, uno tiene el premio grande (x5 Cristales), los otros 2 el premio
# chico (x1). Sin estado en GameManager (ver GameManager.play_three_chests)
# más que el premio en sí — el resultado de la ronda vive en Main.gd
# (_three_chests_result/_three_chests_chosen) igual que Carrera de Pico.
# ============================================================

func _open_three_chests_popup() -> void:
	_three_chests_result = {}
	_three_chests_chosen = -1
	_open_popup(Localization.t("three_chests_title"), func(container):
		_fill_three_chests_popup(container)
	, Color(0.70, 0.55, 0.30))


func _fill_three_chests_popup(container: VBoxContainer) -> void:
	var revealed: bool = _three_chests_chosen >= 0

	if revealed:
		var reward: float = float(_three_chests_result.get("reward", 0.0))
		var big_index: int = int(_three_chests_result.get("big_index", -1))
		var won_big: bool = _three_chests_chosen == big_index
		var result_lbl := Label.new()
		result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		result_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		result_lbl.add_theme_font_size_override("font_size", 18)
		result_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
		result_lbl.text = Localization.t("three_chests_result_big" if won_big else "three_chests_result_small") % GameManager.format_number(reward)
		container.add_child(result_lbl)
	else:
		var intro := Label.new()
		intro.autowrap_mode = TextServer.AUTOWRAP_WORD
		intro.text = Localization.t("three_chests_intro") % [GameManager.format_number(GameManager.THREE_CHESTS_BIG_CRYSTALS), GameManager.format_number(GameManager.THREE_CHESTS_SMALL_CRYSTALS)]
		container.add_child(intro)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	for i in range(3):
		var chest_btn := Button.new()
		chest_btn.custom_minimum_size = Vector2(80, 90)
		chest_btn.icon = ICON_CHEST
		chest_btn.expand_icon = true
		chest_btn.add_theme_font_size_override("font_size", 13)
		if revealed:
			chest_btn.disabled = true
			var is_big: int = int(_three_chests_result.get("big_index", -1))
			chest_btn.text = Localization.t("three_chests_big_tag") if i == is_big else Localization.t("three_chests_small_tag")
			if i == _three_chests_chosen:
				var chosen_sb := StyleBoxFlat.new()
				chosen_sb.bg_color = Color(1.0, 0.85, 0.35, 0.25)
				chosen_sb.border_width_left = 2
				chosen_sb.border_width_right = 2
				chosen_sb.border_width_top = 2
				chosen_sb.border_width_bottom = 2
				chosen_sb.border_color = Color(1.0, 0.85, 0.35)
				chosen_sb.corner_radius_top_left = 8
				chosen_sb.corner_radius_top_right = 8
				chosen_sb.corner_radius_bottom_left = 8
				chosen_sb.corner_radius_bottom_right = 8
				chest_btn.add_theme_stylebox_override("disabled", chosen_sb)
		else:
			var idx := i
			chest_btn.pressed.connect(func():
				_three_chests_result = GameManager.play_three_chests(idx)
				_three_chests_chosen = idx
				SoundManager.play_sfx("chest")
				_refresh_open_popup()
			)
		row.add_child(chest_btn)
	container.add_child(row)

	if revealed:
		var again_btn := Button.new()
		again_btn.text = Localization.t("three_chests_again_btn")
		again_btn.icon = ICON_CHEST
		again_btn.pressed.connect(func():
			_three_chests_result = {}
			_three_chests_chosen = -1
			_refresh_open_popup()
		)
		container.add_child(again_btn)


# ============================================================
# Nivel de cuenta del jugador (Fase 16, parte 120) — resume el progreso
# general en un solo número, separado del Nivel de cada piso/rol. Sube con
# Logros, pisos desbloqueados, prestigios, nodos de Investigación y
# minerales nuevos (ver GameManager._add_account_xp).
# ============================================================

func _open_account_level_popup() -> void:
	_open_popup(Localization.t("account_level_title"), func(container):
		_fill_account_level_popup(container)
	, Color(0.85, 0.65, 0.25))


func _fill_account_level_popup(container: VBoxContainer) -> void:
	var level: int = GameManager.account_level()

	var level_lbl := Label.new()
	level_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_lbl.add_theme_font_size_override("font_size", 22)
	level_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
	level_lbl.text = Localization.t("account_level_badge") % level
	container.add_child(level_lbl)

	var title_lbl := Label.new()
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.text = Localization.t(GameManager.account_title())
	container.add_child(title_lbl)

	container.add_child(_build_progress_bar(GameManager.account_level_progress(), Color(1.0, 0.75, 0.30)))

	var xp_lbl := Label.new()
	xp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	xp_lbl.modulate = Color(1, 1, 1, 0.7)
	var cur_floor: float = GameManager.account_xp_for_level(level)
	var next_floor: float = GameManager.account_xp_for_level(level + 1)
	xp_lbl.text = Localization.t("account_xp_progress") % [int(GameManager.account_xp - cur_floor), int(next_floor - cur_floor)]
	container.add_child(xp_lbl)

	container.add_child(HSeparator.new())

	var sources_lbl := Label.new()
	sources_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	sources_lbl.modulate = Color(1, 1, 1, 0.65)
	sources_lbl.text = Localization.t("account_xp_sources")
	container.add_child(sources_lbl)


# ============================================================
# Mina cronometrada (Fase 16, parte 122) — último ítem del plan de
# jugabilidad/retención (inspirado en "Chrono Mine" de Idle Miner Tycoon,
# pero con récord PERSONAL guardado local, sin backend ni tabla online).
# Una ronda corta a velocidad x3 (ver GameManager.chrono_mine_speed_
# multiplier) — el puntaje es cuánto Dinero se ganó de verdad en esa
# ventana (diferencia de total_money_earned antes/después). Superar el
# récord personal da Cristales de premio.
# ============================================================

func _open_chrono_mine_popup() -> void:
	_open_popup(Localization.t("chrono_mine_title"), func(container):
		_fill_chrono_mine_popup(container)
	, Color(0.85, 0.35, 0.25))


func _fill_chrono_mine_popup(container: VBoxContainer) -> void:
	if _chrono_mine_active:
		_build_chrono_mine_play_ui(container)
		return

	if not _chrono_mine_last_result.is_empty():
		var r: Dictionary = _chrono_mine_last_result
		var result_lbl := Label.new()
		result_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		result_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		result_lbl.add_theme_font_size_override("font_size", 18)
		result_lbl.add_theme_color_override("font_color", Color(1.0, 0.812, 0.510))
		var key: String = "chrono_mine_result_record" if r["is_record"] else "chrono_mine_result_normal"
		result_lbl.text = Localization.t(key) % GameManager.format_number(float(r["score"]))
		container.add_child(result_lbl)
		container.add_child(HSeparator.new())

	var best_lbl := Label.new()
	best_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best_lbl.modulate = Color(1, 1, 1, 0.75)
	best_lbl.text = Localization.t("chrono_mine_best") % GameManager.format_number(GameManager.chrono_best_score)
	container.add_child(best_lbl)

	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	intro.text = Localization.t("chrono_mine_intro") % [int(GameManager.CHRONO_MINE_DURATION_SECONDS), int(GameManager.CHRONO_MINE_SPEED_MULTIPLIER), GameManager.format_number(GameManager.CHRONO_MINE_RECORD_BONUS_CRYSTALS)]
	container.add_child(intro)

	var start_btn := Button.new()
	start_btn.text = Localization.t("chrono_mine_again_btn") if not _chrono_mine_last_result.is_empty() else Localization.t("chrono_mine_start_btn")
	start_btn.icon = ICON_FIRE
	start_btn.pressed.connect(func():
		_chrono_mine_active = true
		_chrono_mine_last_result = {}
		_refresh_open_popup()
		_run_chrono_mine_round()
	)
	container.add_child(start_btn)


func _build_chrono_mine_play_ui(container: VBoxContainer) -> void:
	var hud := HBoxContainer.new()
	hud.add_theme_constant_override("separation", 14)
	hud.alignment = BoxContainer.ALIGNMENT_CENTER

	_chrono_mine_score_lbl = Label.new()
	_chrono_mine_score_lbl.text = Localization.t("chrono_mine_score") % GameManager.format_number(0.0)
	_chrono_mine_score_lbl.add_theme_font_size_override("font_size", 16)
	hud.add_child(_chrono_mine_score_lbl)

	_chrono_mine_timer_lbl = Label.new()
	_chrono_mine_timer_lbl.text = "%ds" % int(ceil(GameManager.CHRONO_MINE_DURATION_SECONDS))
	_chrono_mine_timer_lbl.add_theme_font_size_override("font_size", 16)
	_chrono_mine_timer_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	hud.add_child(_chrono_mine_timer_lbl)
	container.add_child(hud)

	var note := Label.new()
	note.autowrap_mode = TextServer.AUTOWRAP_WORD
	note.modulate = Color(1, 1, 1, 0.65)
	note.text = Localization.t("chrono_mine_running_note") % int(GameManager.CHRONO_MINE_SPEED_MULTIPLIER)
	container.add_child(note)


# Token-guarded (mismo criterio que _run_tap_rush_round): si el popup se
# cierra a mitad de la ronda, el token ya no coincide y el bucle corta solo
# sin tocar nodos liberados. La ronda en sí (el bonus de velocidad x3) sigue
# corriendo igual hasta el final aunque el popup se haya cerrado — dura
# pocos segundos, se banca sin problema.
func _run_chrono_mine_round() -> void:
	_chrono_mine_round_token += 1
	var token := _chrono_mine_round_token
	GameManager.start_chrono_mine()
	_chrono_mine_start_earned = GameManager.total_money_earned
	var time_left: float = GameManager.CHRONO_MINE_DURATION_SECONDS
	while time_left > 0.0:
		await get_tree().create_timer(0.1).timeout
		if token != _chrono_mine_round_token:
			return
		time_left -= 0.1
		if is_instance_valid(_chrono_mine_timer_lbl):
			_chrono_mine_timer_lbl.text = "%ds" % int(ceil(max(time_left, 0.0)))
		if is_instance_valid(_chrono_mine_score_lbl):
			_chrono_mine_score_lbl.text = Localization.t("chrono_mine_score") % GameManager.format_number(GameManager.total_money_earned - _chrono_mine_start_earned)
	if token != _chrono_mine_round_token:
		return
	var score: float = GameManager.total_money_earned - _chrono_mine_start_earned
	_chrono_mine_last_result = GameManager.end_chrono_mine(score)
	_chrono_mine_active = false
	_refresh_open_popup()


# Lista las 5 minas del juego. La activa se marca, las bloqueadas explican
# qué falta (prestigiar la anterior) y no se pueden tocar todavía.
func _fill_mine_popup(container: VBoxContainer) -> void:
	var intro := Label.new()
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD
	intro.text = Localization.t("choose_mine_intro")
	container.add_child(intro)
	container.add_child(HSeparator.new())

	for i in range(GameManager.MINES.size()):
		var mine: Dictionary = GameManager.MINES[i]
		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 4)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		var is_unlocked_mine: bool = i == GameManager.current_mine or GameManager.can_switch_to_mine(i)
		var palette: Dictionary = MINE_PALETTES.get(mine["id"], {})
		if palette.has("floor_empty"):
			var thumb := TextureRect.new()
			thumb.texture = palette["floor_empty"]
			# EXPAND_IGNORE_SIZE hace falta para que el tamaño de abajo se
			# respete de verdad — sin él, Godot dibuja el SVG a su tamaño
			# nativo (800x220) sin importar custom_minimum_size (mismo bug
			# que las islas del mapa de Continentes, parte 55).
			thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			thumb.custom_minimum_size = Vector2(46, 32)
			thumb.modulate = Color(1, 1, 1) if is_unlocked_mine else Color(1, 1, 1, 0.35)
			row.add_child(thumb)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD

		# Fase 14 (parte 111) — bug encontrado al revisar el popup combinado de
		# Recompensas (mismo bug, en _fill_achievements_popup): un botón AL
		# LADO de `lbl` con ancho mínimo fijo (para que su propio texto se
		# viera, fix de la parte 109) volvía a empujar el texto de la mina a
		# una columna angosta — el MISMO bug que el comentario original de
		# esta función advertía, con los roles invertidos. Ahora el botón va
		# en su PROPIA fila, debajo, pegado a la derecha — no compite por
		# ancho con el texto de arriba, así que puede tener su ancho natural
		# sin volver a angostar nada.
		var btn := Button.new()
		btn.size_flags_horizontal = Control.SIZE_SHRINK_END
		var idx := i

		var speed_note := Localization.t("mine_speed_note") % float(mine.get("speed", 1.0))

		if i == GameManager.current_mine:
			lbl.text = Localization.t("mine_row_playing_now") % [Localization.t(mine["name"]), speed_note]
			btn.text = Localization.t("mine_popup_btn_active")
			btn.disabled = true
		elif GameManager.can_switch_to_mine(i):
			lbl.text = "%s%s" % [Localization.t(mine["name"]), speed_note]
			btn.text = Localization.t("mine_btn_enter")
			btn.icon = ICON_SWAP
			btn.pressed.connect(func():
				if GameManager.switch_mine(idx):
					_close_popup()
			)
		else:
			lbl.text = Localization.t("mine_row_locked_note") % [Localization.t(mine["name"]), speed_note]
			lbl.modulate = Color(1, 1, 1, 0.5)
			btn.text = Localization.t("mine_btn_locked")
			btn.icon = ICON_LOCK
			btn.disabled = true

		row.add_child(lbl)
		card.add_child(row)
		card.add_child(btn)
		container.add_child(card)


# Popup de prestigio: explica el trato (reiniciar la mina a cambio de
# Cristales, que dan un bono permanente para siempre) y deja confirmar
# solo cuando conviene (mina 100% automatizada y al menos 1 Cristal a ganar).
func _fill_prestige_popup(container: VBoxContainer) -> void:
	# El número de Cristales como protagonista visual (ícono grande + fuente
	# grande), en vez de enterrado en medio de un párrafo — es lo primero que
	# importa de este popup.
	var hero := HBoxContainer.new()
	hero.add_theme_constant_override("separation", 12)
	var hero_icon := TextureRect.new()
	hero_icon.texture = ICON_CRYSTAL
	hero_icon.custom_minimum_size = Vector2(44, 44)
	hero_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	hero.add_child(hero_icon)
	var hero_lbl := Label.new()
	hero_lbl.text = "%s %s" % [GameManager.format_number(GameManager.crystals), Localization.t("crystals_word")]
	hero_lbl.add_theme_font_size_override("font_size", 24)
	hero_lbl.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	hero.add_child(hero_lbl)
	container.add_child(hero)

	var bonus_lbl := Label.new()
	bonus_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	bonus_lbl.text = Localization.t("prestige_bonus_current") % [
		(GameManager.prestige_multiplier() - 1.0) * 100.0,
	]
	container.add_child(bonus_lbl)

	container.add_child(HSeparator.new())

	var explain_lbl := Label.new()
	explain_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	explain_lbl.text = Localization.t("prestige_explain")
	container.add_child(explain_lbl)

	container.add_child(HSeparator.new())

	var potential := GameManager.prestige_potential_crystals()
	var status_lbl := Label.new()
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD

	var confirm_btn := Button.new()
	confirm_btn.text = Localization.t("prestige_confirm_btn") % potential
	confirm_btn.icon = ICON_CRYSTAL

	if not GameManager.is_fully_automatic():
		status_lbl.text = Localization.t("prestige_status_not_automatic")
		confirm_btn.disabled = true
	elif potential < 1:
		status_lbl.text = Localization.t("prestige_status_not_enough")
		confirm_btn.disabled = true
	else:
		status_lbl.text = Localization.t("prestige_status_will_earn") % potential
		var next_mine := GameManager.current_mine + 1
		if next_mine < GameManager.MINES.size() and not GameManager.mines_unlocked[next_mine]:
			status_lbl.text += Localization.t("prestige_status_also_unlocks") % Localization.t(GameManager.MINES[next_mine]["name"])
		confirm_btn.disabled = false

	container.add_child(status_lbl)
	confirm_btn.pressed.connect(func():
		var spawn_pos: Vector2 = confirm_btn.global_position + confirm_btn.size / 2.0
		if GameManager.do_prestige():
			SoundManager.play_sfx("prestige")
			_close_popup()
			_spawn_confetti(spawn_pos, fx_layer)
	)
	container.add_child(confirm_btn)


# Popup de "instalar" — solo potenciadores de tipo Efecto que apliquen a este
# piso/rol específico. floor_index = -1 significa que es para un rol entero
# (Ascensorista/Recolector), no un piso puntual del Minero.
func _fill_install_popup(container: VBoxContainer, role_name: String, floor_index: int) -> void:
	# El ícono + título de cada rol (Minero/Ascensorista/Recolector) ya no
	# vive en la pantalla principal (ver _build_ui / _build_role_panel) —
	# ahora aparece acá, arriba de todo, justo al abrir el popup de "Cambiar
	# potenciador", que es el momento en que de verdad hace falta identificar
	# de qué rol se trata.
	var role_header := HBoxContainer.new()
	role_header.add_theme_constant_override("separation", 10)
	var role_header_icon := TextureRect.new()
	role_header_icon.texture = _current_role_texture(role_name)
	role_header_icon.custom_minimum_size = Vector2(40, 44)
	role_header_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	role_header_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	role_header.add_child(role_header_icon)
	var role_header_title := Label.new()
	role_header_title.text = _role_display_name(role_name)
	role_header_title.add_theme_font_size_override("font_size", 18)
	role_header.add_child(role_header_title)
	container.add_child(role_header)

	# El texto de estado ("X/Y pisos automatizados..." del Minero, o
	# "Nivel X/5 — modo manual"/"Automático — <potenciador>" de Ascensorista/
	# Recolector) tampoco vive en la pantalla principal — este popup de
	# "Cambiar potenciador" es el único lugar donde aparece completo (la
	# pantalla principal solo muestra una insignia chica de Progreso, ver
	# _refresh_role_badges). Este popup ahora se puede abrir en CUALQUIER
	# momento (antes solo una vez automatizado), así que `_role_status_text`
	# cubre los dos casos.
	var status_lbl := Label.new()
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	status_lbl.text = _minero_status_text() if role_name == "minero" else _role_status_text(role_name)
	container.add_child(status_lbl)

	# Nivel (1-1000, aparte del Progreso 0-5 de más arriba) — a pedido del
	# usuario ("el ascensorista no tiene niveles"), mismo sistema que el
	# Nivel de piso del Minero (ver _open_role_level_popup).
	if role_name != "minero":
		var role_level: int = int(GameManager.roles[role_name].get("level", 1))
		var level_btn := Button.new()
		level_btn.text = Localization.t("floor_level_btn") % role_level
		level_btn.icon = ICON_SPARKLE
		var role_name_for_level := role_name
		level_btn.pressed.connect(func(): _open_role_level_popup(role_name_for_level))
		container.add_child(level_btn)

	# Botón de "Trabajar"/"Obtener potenciador" — a pedido del usuario
	# (comparando con una captura de Idle Miner Tycoon), esto ya no vive
	# siempre visible en la pantalla principal (antes era un panel fijo,
	# ver BITACORA partes 61-65), ahora es la acción principal de este
	# popup mientras el rol siga en modo manual. El Minero no entra acá: su
	# "trabajar" es tocar cada piso directamente, no tiene este botón.
	if role_name != "minero" and not GameManager.roles[role_name].get("automated", false):
		var role_level_now: int = int(GameManager.roles[role_name].get("level", 1))
		var required_role_level: int = GameManager.ROLE_POTENCIADOR_LEVEL_REQUIRED
		var role_slot_unlocked: bool = GameManager.role_potenciador_slot_unlocked(role_name)
		# Barra visual del progreso hacia el espacio de potenciador — ahora
		# mide el Nivel real del rol (antes medía toques manuales).
		container.add_child(_build_progress_bar(float(min(role_level_now, required_role_level)) / float(required_role_level), Color(1.0, 0.82, 0.25)))
		var role_action_btn := Button.new()
		if role_slot_unlocked:
			role_action_btn.text = Localization.t("get_booster")
			role_action_btn.icon = ICON_EMPTY_SLOT
			role_action_btn.pressed.connect(func():
				if GameManager.claim_role_potenciador(role_name):
					SoundManager.play_sfx("potenciador")
				_refresh_open_popup()
			)
		else:
			role_action_btn.text = Localization.t("work")
			role_action_btn.icon = ICON_PICKAXE
			role_action_btn.pressed.connect(func():
				var spawn_pos: Vector2 = role_action_btn.global_position + role_action_btn.size / 2.0
				var produced: float = GameManager.tap_role(role_name)
				SoundManager.play_sfx("tap")
				if produced > 0.0:
					_spawn_floating_text(spawn_pos, "+%s" % GameManager.format_number(produced), produced)
				_refresh_open_popup()
			)
		container.add_child(role_action_btn)

	container.add_child(HSeparator.new())

	# A pedido del usuario: esto (Descuento/Velocidad/Efecto activos) ya no
	# está siempre visible arriba de toda la pantalla — ahora aparece acá,
	# al tocar el piso/rol correspondiente, que es donde tiene sentido verlo.
	var buffs_text := _role_relevant_buffs_text(role_name)
	if buffs_text != "":
		var buffs_lbl := Label.new()
		buffs_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		buffs_lbl.text = buffs_text
		container.add_child(buffs_lbl)
		container.add_child(HSeparator.new())

	var current
	if floor_index >= 0:
		current = GameManager.floors[floor_index].get("potenciador")
	else:
		current = GameManager.roles[role_name].get("potenciador")

	var current_lbl := Label.new()
	current_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	current_lbl.text = "Instalado ahora: %s" % ("(ninguno)" if current == null else GameManager.potenciador_label(current))
	container.add_child(current_lbl)

	if current != null:
		var remove_btn := Button.new()
		remove_btn.text = "Quitar"
		remove_btn.pressed.connect(func():
			if floor_index >= 0:
				GameManager.uninstall_floor_potenciador(floor_index)
			else:
				GameManager.uninstall_role_potenciador(role_name)
			_refresh_open_popup()
		)
		container.add_child(remove_btn)

	container.add_child(HSeparator.new())

	var subtitle := Label.new()
	subtitle.text = "Potenciadores de Efecto disponibles para acá:"
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD
	container.add_child(subtitle)

	var found_any := false
	for i in range(GameManager.inventory.size()):
		var pot: Dictionary = GameManager.inventory[i]
		if pot["type"] != "efecto" or String(pot.get("role", "")) != role_name:
			continue
		found_any = true

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_child(_make_icon(_icon_for_potenciador(pot)))
		var lbl := Label.new()
		lbl.text = GameManager.potenciador_label(pot)
		row.add_child(lbl)

		var install_btn := Button.new()
		install_btn.text = "Instalar"
		var idx := i
		install_btn.pressed.connect(func():
			var ok: bool
			if floor_index >= 0:
				ok = GameManager.install_floor_potenciador(floor_index, idx)
			else:
				ok = GameManager.install_role_potenciador(role_name, idx)
			if ok:
				_refresh_open_popup()
		)
		row.add_child(install_btn)
		container.add_child(row)

	if not found_any:
		var empty_lbl := Label.new()
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		empty_lbl.text = "(no tenés ninguno todavía — comprá abajo, o seguí trabajando pisos/roles para ganar más)"
		empty_lbl.modulate = Color(1, 1, 1, 0.6)
		container.add_child(empty_lbl)

	container.add_child(HSeparator.new())
	_add_buy_button(container)


# Popup general del almacén (🎒): todos los potenciadores, para usarlos como
# buff temporal (los de Descuento/Velocidad son globales, no van en un piso).
func _fill_general_popup(container: VBoxContainer) -> void:
	# Antes esto (Descuento/Velocidad/Efecto activos) estaba siempre visible
	# arriba de todo, ocupando lugar aunque no hubiera nada activo la mayor
	# parte del tiempo — ahora solo aparece acá (el almacén) y en el popup de
	# cada rol (ver _fill_install_popup), donde tiene más sentido mirarlo.
	var summary := _active_buffs_summary()
	if summary != "":
		var buffs_lbl := Label.new()
		buffs_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		buffs_lbl.text = summary
		container.add_child(buffs_lbl)
		container.add_child(HSeparator.new())

	var found_any := false
	for i in range(GameManager.inventory.size()):
		var pot: Dictionary = GameManager.inventory[i]
		found_any = true

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.add_child(_make_icon(_icon_for_potenciador(pot)))
		var lbl := Label.new()
		lbl.text = GameManager.potenciador_label(pot)
		row.add_child(lbl)

		var use_btn := Button.new()
		use_btn.text = "Usar"
		var idx := i
		use_btn.pressed.connect(func():
			GameManager.use_potenciador(idx)
			_refresh_open_popup()
		)
		row.add_child(use_btn)

		container.add_child(row)

	if not found_any:
		var empty_box := VBoxContainer.new()
		empty_box.add_theme_constant_override("separation", 6)
		empty_box.alignment = BoxContainer.ALIGNMENT_CENTER
		var empty_icon := TextureRect.new()
		empty_icon.texture = ICON_BACKPACK
		empty_icon.custom_minimum_size = Vector2(0, 48)
		empty_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		empty_icon.modulate = Color(1, 1, 1, 0.35)
		empty_box.add_child(empty_icon)
		var empty_lbl := Label.new()
		empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.text = "Vacío — conseguí potenciadores trabajando los pisos, o comprando abajo."
		empty_lbl.modulate = Color(1, 1, 1, 0.6)
		empty_box.add_child(empty_lbl)
		container.add_child(empty_box)

	container.add_child(HSeparator.new())
	_add_buy_button(container)

	var watch_ad_btn := Button.new()
	watch_ad_btn.text = "Ver anuncio → potenciador (próximamente)"
	watch_ad_btn.icon = ICON_TV
	watch_ad_btn.disabled = true
	container.add_child(watch_ad_btn)


func _add_buy_button(container: VBoxContainer) -> void:
	var buy_btn := Button.new()
	buy_btn.text = "Comprar potenciador al azar (costo: %s)" % GameManager.format_number(GameManager.POTENCIADOR_BUY_COST)
	buy_btn.icon = ICON_DICE
	buy_btn.disabled = GameManager.money < GameManager.POTENCIADOR_BUY_COST
	buy_btn.pressed.connect(func():
		var spawn_pos: Vector2 = buy_btn.global_position + buy_btn.size / 2.0
		if GameManager.buy_potenciador():
			SoundManager.play_sfx("potenciador")
			_spawn_confetti(spawn_pos)
		_refresh_open_popup()
	)
	container.add_child(buy_btn)

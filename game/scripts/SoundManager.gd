extends Node

# Reproduce efectos de sonido y música de fondo — generados por síntesis en
# este mismo proyecto (sin bancos de sonido de internet: el entorno donde se
# programa este juego no tiene acceso para descargarlos). Pool chico de
# AudioStreamPlayer para que dos sonidos casi simultáneos (ej. dos pisos
# automatizados pagando casi al mismo tiempo) no se corten entre sí.

const SFX := {
	"tap": preload("res://assets/sfx/tap.wav"),
	"pickaxe": preload("res://assets/sfx/pickaxe.wav"),
	"coin": preload("res://assets/sfx/coin.wav"),
	"level_up": preload("res://assets/sfx/level_up.wav"),
	"unlock": preload("res://assets/sfx/unlock.wav"),
	"potenciador": preload("res://assets/sfx/potenciador.wav"),
	"prestige": preload("res://assets/sfx/prestige.wav"),
	"wheel": preload("res://assets/sfx/wheel.wav"),
	"chest": preload("res://assets/sfx/chest.wav"),
}

const SFX_POOL_SIZE := 6

# Nota: el stream de música NO es "const" (a diferencia de SFX más arriba) —
# hace falta mutar su propiedad loop_mode en _ready() (ver más abajo), y
# GDScript no deja tocar ninguna propiedad de un valor preload()-eado
# declarado "const" (error real encontrado al probar: "Cannot assign a new
# value to a constant", aunque lo que cambia es una propiedad del recurso,
# no la variable en sí).
var _music_stream: AudioStreamWAV = preload("res://assets/music/ambient_loop.wav")
var _sfx_players: Array = []
var _next_player_index := 0
var _music_player: AudioStreamPlayer


func _ready() -> void:
	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_players.append(p)

	# loop_mode se fija por código (no depende de la configuración de
	# importación del .wav) para que el loop ambiente repita solo, sin
	# escuchar el "clic" del corte — el propio .wav ya viene con un fundido
	# cruzado en las puntas para que calce bien (ver gen_audio.py).
	_music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_music_player = AudioStreamPlayer.new()
	_music_player.stream = _music_stream
	_music_player.volume_db = -8.0
	add_child(_music_player)


func play_sfx(name: String) -> void:
	if GameManager.sfx_muted or not SFX.has(name):
		return
	var p: AudioStreamPlayer = _sfx_players[_next_player_index]
	_next_player_index = (_next_player_index + 1) % _sfx_players.size()
	p.stream = SFX[name]
	p.play()


# Se llama una sola vez, apenas el jugador toca "Jugar" en la pantalla de
# inicio — ese toque es el primer gesto real del usuario, lo que además
# destraba el audio en navegadores que exigen interacción antes de dejar
# sonar cualquier cosa (política común de autoplay en la Web).
func start_music() -> void:
	if GameManager.music_muted:
		return
	if not _music_player.playing:
		_music_player.play()


func set_music_muted(muted: bool) -> void:
	GameManager.music_muted = muted
	if muted:
		_music_player.stop()
	else:
		start_music()


func set_sfx_muted(muted: bool) -> void:
	GameManager.sfx_muted = muted

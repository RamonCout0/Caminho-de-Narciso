extends Node

# ================================================================
# CONFIGURAÇÕES — autoload "Configuracoes"
# Volume (geral, música, efeitos), tela cheia, resolução e VSync.
# Salvo em user://configuracoes.cfg e aplicado ao abrir o jogo.
#
# Áudio: todo AudioStreamPlayer que nasce no barramento "Master" é
# movido para "Efeitos" automaticamente. A música (Trilha, cutscenes)
# usa o barramento "Musica". Assim ninguém precisa configurar à mão.
# ================================================================

signal mudou

const CAMINHO := "user://configuracoes.cfg"
const RESOLUCOES: Array[Vector2i] = [
	Vector2i(950, 540), Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080),
]
const BUS_MUSICA := &"Musica"
const BUS_EFEITOS := &"Efeitos"

var volume_geral: float = 1.0
var volume_musica: float = 0.8
var volume_efeitos: float = 1.0
var tela_cheia: bool = true
var resolucao: int = 1
var vsync: bool = true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)
	_carregar()
	aplicar_audio()
	aplicar_video()

# ---------------- áudio ----------------

func aplicar_audio() -> void:
	_volume("Master", volume_geral)
	_volume(BUS_MUSICA, volume_musica)
	_volume(BUS_EFEITOS, volume_efeitos)

func _volume(bus: StringName, linear: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i < 0:
		return
	AudioServer.set_bus_mute(i, linear <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(linear, 0.001)))

func _on_node_added(n: Node) -> void:
	if (n is AudioStreamPlayer or n is AudioStreamPlayer2D or n is AudioStreamPlayer3D) \
			and n.bus == &"Master":
		n.bus = BUS_EFEITOS

# ---------------- vídeo ----------------

func aplicar_video() -> void:
	if DisplayServer.get_name() == "headless":
		return
	DisplayServer.window_set_vsync_mode(
		DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	if tela_cheia:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var tam := RESOLUCOES[clampi(resolucao, 0, RESOLUCOES.size() - 1)]
		var tela := DisplayServer.screen_get_size()
		tam = Vector2i(mini(tam.x, tela.x), mini(tam.y, tela.y))
		DisplayServer.window_set_size(tam)
		DisplayServer.window_set_position(DisplayServer.screen_get_position() + (tela - tam) / 2)

# ---------------- alterar (usado pelo painel de opções) ----------------

func definir(chave: String, valor: Variant) -> void:
	set(chave, valor)
	if chave.begins_with("volume"):
		aplicar_audio()
	else:
		aplicar_video()
	_salvar()
	mudou.emit()

# ---------------- disco ----------------

func _salvar() -> void:
	var cfg := ConfigFile.new()
	for k in ["volume_geral", "volume_musica", "volume_efeitos", "tela_cheia", "resolucao", "vsync"]:
		cfg.set_value("opcoes", k, get(k))
	cfg.save(CAMINHO)

func _carregar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CAMINHO) != OK:
		return
	for k in ["volume_geral", "volume_musica", "volume_efeitos", "tela_cheia", "resolucao", "vsync"]:
		set(k, cfg.get_value("opcoes", k, get(k)))

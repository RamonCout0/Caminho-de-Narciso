extends Node

# ================================================================
# PARANOIA — autoload "Paranoia"
#
# O foco do jogo. De tempos em tempos, com CHANCE, algo acontece:
#   • ecos da vida dele: sirene, ambulância, carro acelerando, a batida
#   • barulhos baixinhos do hospital: passos, porta, relógio, risada
#   • efeitos visuais: luz piscando, clarão vermelho, frase subliminar
#
# Quanto menor a sanidade, mais frequente e mais alto.
# Para desligar numa cena (menu, final, cutscene): coloque a cena raiz
# no grupo "sem_paranoia".
# ================================================================

const FONTE := preload("res://Content/Fontes/mea_culpa/MeaCulpa-Regular.otf")

## Sons de fundo: [caminho, peso]. Os ecos do acidente pesam mais.
const SONS := [
	["res://efeitos_sonoros/1min_siren.mp3", 3],
	["res://efeitos_sonoros/ambulance_passing.mp3", 3],
	["res://efeitos_sonoros/placeholders/carro_acelerando.ogg", 3],
	["res://efeitos_sonoros/placeholders/batida_carro.ogg", 2],
	["res://efeitos_sonoros/running_in_a_hall.mp3", 2],
	["res://efeitos_sonoros/room_door_O.mp3", 2],
	["res://efeitos_sonoros/terror_clock.mp3", 1],
	["res://efeitos_sonoros/coarse_laughing.mp3", 1],
	["res://efeitos_sonoros/ghost_calling.mp3", 1],
	["res://efeitos_sonoros/barking_dog_in_dream.mp3", 1],
	["res://efeitos_sonoros/pc_keyboard.mp3", 1],
	["res://efeitos_sonoros/wind_at_night2.mp3", 1],
]

## Frases que piscam na tela com a sanidade baixa.
const FRASES := [
	"todos olhavam para ela",
	"você nunca foi o bastante",
	"quem te aplaudiu?",
	"ela só fingiu",
	"a culpa é sua",
	"você ainda está deitado",
	"ouve a máquina?",
]

@export var ativo: bool = true
@export var intervalo_min: float = 20.0
@export var intervalo_max: float = 55.0
## Chance de algo acontecer quando o tempo vence.
@export var chance_evento: float = 0.6
## Duração máxima de um som de fundo (os mp3 longos são cortados com fade).
@export var duracao_max_som: float = 9.0

var _tempo := 0.0
var _canvas: CanvasLayer
var _flash: ColorRect
var _frase: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_montar_overlay()
	_sortear_tempo()

func _process(delta: float) -> void:
	if not _pode_agir():
		return
	_tempo -= delta * _multiplicador()
	if _tempo <= 0.0:
		_sortear_tempo()
		if randf() < chance_evento:
			evento_aleatorio()

func _multiplicador() -> float:
	# Sanidade 100 -> 1x ; sanidade 0 -> 3x mais rápido
	return 1.0 + 2.0 * (1.0 - GameManager.current_sanity / GameManager.max_sanity)

func _sortear_tempo() -> void:
	_tempo = randf_range(intervalo_min, intervalo_max)

func _pode_agir() -> bool:
	if not ativo or GameManager._em_transicao or GameManager.esta_morto:
		return false
	var cena := get_tree().current_scene
	if cena == null or cena.is_in_group("sem_paranoia"):
		return false
	if Cutscenes.esta_tocando():
		return false
	return get_tree().get_first_node_in_group("player") != null

# ---------------- eventos ----------------

func evento_aleatorio() -> void:
	var sanidade: float = GameManager.current_sanity
	var r := randf()
	if sanidade < 40.0 and r < 0.2:
		frase_subliminar()
	elif r < 0.5:
		som_distante()
	elif r < 0.72:
		vulto()
	elif r < 0.88:
		piscar_luzes()
	else:
		clarao_vermelho()

## Um vulto aparece dentro do campo de visão, longe do jogador, e some.
## Sprites: qualquer PNG em Assets/Vultos/ (é só desenhar e soltar lá).
func vulto(textura: Texture2D = null) -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	if textura == null:
		var lista := _texturas_vulto()
		if lista.is_empty():
			return
		textura = lista.pick_random()
	var v := Vulto.new()
	v.texture = textura
	v.global_position = _ponto_na_visao(player.global_position)
	get_tree().current_scene.add_child(v)

func _ponto_na_visao(origem: Vector2) -> Vector2:
	var cam := get_viewport().get_camera_2d()
	var tela := get_viewport().get_visible_rect().size
	if cam:
		tela /= cam.zoom
	var centro := cam.get_screen_center_position() if cam else origem
	var area := Rect2(centro - tela * 0.5, tela).grow(-40.0)
	# Tenta um ponto visível, longe do jogador (de canto de olho)
	for i in 12:
		var p := Vector2(randf_range(area.position.x, area.end.x), randf_range(area.position.y, area.end.y))
		if p.distance_to(origem) >= 130.0:
			return p
	return origem + Vector2.from_angle(randf() * TAU) * 160.0

var _cache_vultos: Array[Texture2D] = []

func _texturas_vulto() -> Array[Texture2D]:
	if not _cache_vultos.is_empty():
		return _cache_vultos
	var pasta := "res://Assets/Vultos/"
	for arquivo in DirAccess.get_files_at(pasta):
		# No jogo exportado os PNG aparecem como ".png.import"
		var nome := arquivo.trim_suffix(".import")
		if nome.ends_with(".png") and not nome in _cache_vultos.map(func(t): return t.resource_path.get_file()):
			var tex := load(pasta + nome) as Texture2D
			if tex:
				_cache_vultos.append(tex)
	return _cache_vultos

## Toca um som "no mundo", a uma distância aleatória do jogador.
func som_distante(caminho: String = "") -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	if caminho == "":
		caminho = _sortear_som()
	var stream := load(caminho) as AudioStream
	if stream == null:
		return
	var a := AudioStreamPlayer2D.new()
	a.stream = stream
	a.max_distance = 1200
	a.attenuation = 1.5
	a.pitch_scale = randf_range(0.85, 1.05)
	var baixo: bool = GameManager.current_sanity > 50.0
	a.volume_db = randf_range(-18, -10) if baixo else randf_range(-10, -4)
	var ang := randf() * TAU
	a.position = player.global_position + Vector2.from_angle(ang) * randf_range(180, 450)
	get_tree().current_scene.add_child(a)
	a.play()
	var dur: float = min(stream.get_length(), duracao_max_som) if stream.get_length() > 0 else duracao_max_som
	var t := a.create_tween()
	t.tween_interval(max(dur - 1.5, 0.1))
	t.tween_property(a, "volume_db", -60.0, 1.5)
	t.tween_callback(a.queue_free)

func piscar_luzes() -> void:
	var luz := get_tree().get_first_node_in_group("iluminacao_sala")
	if luz and luz.has_method("piscar"):
		luz.piscar()
	else:
		_piscar_overlay(Color(0, 0, 0, 0.85))

func clarao_vermelho() -> void:
	_piscar_overlay(Color(0.6, 0.0, 0.05, 0.35))

func frase_subliminar(texto: String = "") -> void:
	_frase.text = texto if texto != "" else FRASES.pick_random()
	_frase.modulate.a = 0.0
	_frase.visible = true
	var t := create_tween()
	t.tween_property(_frase, "modulate:a", 0.8, 0.05)
	t.tween_interval(0.12)
	t.tween_property(_frase, "modulate:a", 0.0, 0.25)
	t.tween_callback(func(): _frase.visible = false)

func _sortear_som() -> String:
	var total := 0
	for s in SONS:
		total += s[1]
	var r := randi() % total
	for s in SONS:
		r -= s[1]
		if r < 0:
			return s[0]
	return SONS[0][0]

# ---------------- overlay ----------------

func _piscar_overlay(cor: Color) -> void:
	_flash.color = cor
	_flash.modulate.a = 0.0
	_flash.visible = true
	var t := create_tween()
	t.tween_property(_flash, "modulate:a", 1.0, 0.05)
	t.tween_property(_flash, "modulate:a", 0.0, 0.35)
	t.tween_callback(func(): _flash.visible = false)

func _montar_overlay() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = 70
	add_child(_canvas)
	_flash = ColorRect.new()
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.visible = false
	_canvas.add_child(_flash)
	_frase = Label.new()
	_frase.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_frase.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_frase.add_theme_font_override("font", FONTE)
	_frase.add_theme_font_size_override("font_size", 64)
	_frase.add_theme_color_override("font_color", Color(0.75, 0.05, 0.1))
	_frase.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frase.visible = false
	_canvas.add_child(_frase)

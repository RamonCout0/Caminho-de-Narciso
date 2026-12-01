extends CharacterBody2D

# ================================================================
# A FILHA (antiga "boneca")
# Ela só se move quando você NÃO está vendo:
#   • Na luz da lanterna -> congela (e troca de pose entre um olhar e outro)
#   • Fora da luz / lanterna apagada -> rasteja na sua direção
#   • Quando você PISCA (as pálpebras fecham sozinhas perto dela)
#     -> ela teleporta para mais perto, mesmo estando na luz
#   • Se te alcança: 1 de dano, tela escura, e ela volta para o canto dela
#
# Sprite: Assets/boneca/filha-Sheet.png — 6 quadros de 64x64 lado a lado.
#   0 parada | 1 agachada | 2 braços erguidos | 3 alcançando
#   4 pescoço quebrado | 5 cabeça torta
# ================================================================

@export var player: Node2D

@export_group("Comportamento")
## Distância em que ela "acorda" e começa a caçar.
@export var raio_percepcao: float = 300.0
@export var velocidade_rastejar: float = 34.0
@export var alcance_ataque: float = 22.0
@export var dano: int = 1
## Tempo parada depois de atacar, antes de voltar a caçar.
@export var descanso_apos_ataque: float = 5.0

@export_group("Piscada")
## Intervalo (segundos) entre piscadas do jogador enquanto ela está perto.
@export var piscada_min: float = 6.0
@export var piscada_max: float = 10.0
## Só pisca com ela a esta distância (longe, ela não "aproveita" a piscada).
@export var raio_piscada: float = 200.0
## Quanto ela avança a cada piscada (cresce a cada salto).
@export var salto: float = 55.0
@export var salto_crescimento: float = 10.0

@export_group("Lanterna")
@export var cone_lanterna: float = 30.0 ## graus para cada lado
@export var alcance_lanterna: float = 260.0

@export_group("Sanidade")
@export var range_sanidade: float = 170.0
## Drenagem por segundo quando ela está no escuro, caçando.
@export var taxa_sanidade: float = 5.0
## Fração da drenagem enquanto você a mantém na luz (encarar ainda pesa um pouco).
@export var fator_na_luz: float = 0.4

const POSES_PARADA := [0, 2, 4, 5]
const POSES_RASTEJAR := [1, 3]

@onready var sprite: Sprite2D = $Sprite2D
@onready var audio: AudioStreamPlayer2D = $AudioStreamPlayer2D

var _id_ameaca := ""
var _origem := Vector2.ZERO
var _salto_atual := 0.0
var _proxima_piscada := 0.0
var _ocupada := false          # atacando, piscando ou descansando
var _estava_iluminada := false
var _tempo_pose := 0.0

var _palpebras: CanvasLayer
var _palpebra_cima: ColorRect
var _palpebra_baixo: ColorRect
var _escuro: ColorRect

func _ready() -> void:
	_id_ameaca = "filha_%d" % get_instance_id()
	_origem = global_position
	_salto_atual = salto
	_sortear_piscada()
	sprite.frame = 0
	if player == null:
		player = get_tree().get_first_node_in_group("player")
	_montar_palpebras()

func _exit_tree() -> void:
	GameManager.remover_ameaca(_id_ameaca)

func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player) or GameManager.esta_morto:
		return
	var dist := global_position.distance_to(player.global_position)

	if _ocupada or dist > raio_percepcao:
		velocity = Vector2.ZERO
		GameManager.remover_ameaca(_id_ameaca)
		return

	var iluminada := _esta_iluminada()

	# Sanidade: só perto dela, e bem menos se você a mantém na luz
	if dist <= range_sanidade:
		GameManager.registrar_ameaca(_id_ameaca, taxa_sanidade * (fator_na_luz if iluminada else 1.0))
	else:
		GameManager.remover_ameaca(_id_ameaca)

	# Encostou: ataque
	if dist <= alcance_ataque:
		_atacar()
		return

	# Piscada do jogador: ela salta, mesmo na luz (só quando está perto)
	if dist <= raio_piscada:
		_proxima_piscada -= delta
		if _proxima_piscada <= 0.0:
			_piscar()
			return

	if iluminada:
		velocity = Vector2.ZERO
		if not _estava_iluminada:
			# Toda vez que a luz volta a cair nela, ela está numa pose nova
			sprite.frame = POSES_PARADA.pick_random()
		_estava_iluminada = true
		return
	_estava_iluminada = false

	# No escuro: rasteja
	var dir := (player.global_position - global_position).normalized()
	velocity = dir * velocidade_rastejar
	sprite.flip_h = dir.x < 0
	_tempo_pose -= delta
	if _tempo_pose <= 0.0:
		_tempo_pose = 0.35
		sprite.frame = POSES_RASTEJAR[0] if sprite.frame != POSES_RASTEJAR[0] else POSES_RASTEJAR[1]
	move_and_slide()

# ---------------- lanterna ----------------

func _esta_iluminada() -> bool:
	var lanterna := get_tree().get_first_node_in_group("lanterna_player") as PointLight2D
	if lanterna == null or not lanterna.enabled or not lanterna.is_visible_in_tree():
		return false
	var para_ela := global_position - lanterna.global_position
	if para_ela.length() > alcance_lanterna:
		return false
	var frente := Vector2.RIGHT.rotated(lanterna.global_rotation)
	return absf(rad_to_deg(frente.angle_to(para_ela.normalized()))) <= cone_lanterna

# ---------------- piscada ----------------

func _sortear_piscada() -> void:
	_proxima_piscada = randf_range(piscada_min, piscada_max)

func _piscar() -> void:
	_ocupada = true
	_sortear_piscada()
	velocity = Vector2.ZERO
	await _fechar_olhos(0.12)
	_saltar()
	await get_tree().create_timer(0.15, false).timeout
	await _abrir_olhos(0.2)
	_ocupada = false

func _saltar() -> void:
	var dist := global_position.distance_to(player.global_position)
	# Para um pouco antes do jogador: ele abre os olhos e ela está ali
	var alvo: float = min(_salto_atual, max(dist - alcance_ataque * 1.5, 0.0))
	if alvo <= 1.0:
		return
	var desloc := (player.global_position - global_position).normalized() * alvo
	# Não atravessa paredes: anda até onde colidiria
	var colisao := move_and_collide(desloc, true)
	if colisao:
		desloc = colisao.get_travel()
	_fantasma(global_position)
	global_position += desloc
	_salto_atual += salto_crescimento
	sprite.frame = POSES_PARADA.pick_random()
	sprite.flip_h = desloc.x < 0
	if audio.stream:
		audio.pitch_scale = randf_range(0.85, 1.15)
		audio.play()

# ---------------- ataque ----------------

func _atacar() -> void:
	_ocupada = true
	velocity = Vector2.ZERO
	sprite.frame = 3
	GameManager.remover_ameaca(_id_ameaca)
	if player.has_method("levar_dano"):
		player.levar_dano(dano)
	var t := create_tween()
	t.tween_property(_escuro, "color:a", 0.85, 0.15)
	await t.finished
	# Volta para o canto dela (nunca para dentro de uma parede)
	global_position = _origem
	_salto_atual = salto
	sprite.frame = 0
	if audio.stream:
		audio.pitch_scale = randf_range(0.7, 0.9)
		audio.play()
	t = create_tween()
	t.tween_property(_escuro, "color:a", 0.0, 0.4)
	await t.finished
	await get_tree().create_timer(descanso_apos_ataque, false).timeout
	_sortear_piscada()
	_ocupada = false

# ---------------- efeitos ----------------

func _fantasma(pos: Vector2) -> void:
	var g := sprite.duplicate() as Sprite2D
	g.global_position = pos
	g.scale = sprite.global_scale
	g.modulate = Color(1, 1, 1, 0.45)
	get_parent().add_child(g)
	var t := g.create_tween()
	t.tween_property(g, "modulate:a", 0.0, 0.5)
	t.tween_callback(g.queue_free)

func _fechar_olhos(dur: float) -> void:
	var t := create_tween().set_parallel(true)
	t.tween_property(_palpebra_cima, "anchor_bottom", 0.5, dur)
	t.tween_property(_palpebra_baixo, "anchor_top", 0.5, dur)
	await t.finished

func _abrir_olhos(dur: float) -> void:
	var t := create_tween().set_parallel(true)
	t.tween_property(_palpebra_cima, "anchor_bottom", 0.0, dur)
	t.tween_property(_palpebra_baixo, "anchor_top", 1.0, dur)
	await t.finished

func _montar_palpebras() -> void:
	_palpebras = CanvasLayer.new()
	_palpebras.layer = 60
	add_child(_palpebras)
	_palpebra_cima = _retangulo(0.0, 0.0)
	_palpebra_baixo = _retangulo(1.0, 1.0)
	_escuro = ColorRect.new()
	_escuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_escuro.color = Color(0, 0, 0, 0)
	_escuro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palpebras.add_child(_escuro)

func _retangulo(topo: float, base: float) -> ColorRect:
	var r := ColorRect.new()
	r.color = Color.BLACK
	r.anchor_left = 0.0
	r.anchor_right = 1.0
	r.anchor_top = topo
	r.anchor_bottom = base
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palpebras.add_child(r)
	return r

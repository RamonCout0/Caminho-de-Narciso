extends Node2D
class_name PecaXadrez

# ================================================================
# PEÇA DE XADREZ (bailarina) — base comum de Torre, Bispo e Cavalo.
# Cada peça só define para onde pode andar (_direcoes / _desliza).
# No seu turno, vai para a casa válida mais próxima do jogador.
# ================================================================

@export var grid_cell_size: int = 32
@export var movement_speed: float = 100.0
@export var board_origin: Vector2 = Vector2.ZERO

const TAMANHO_TABULEIRO := 8

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var detector: Area2D = $CollisionDetector

var grid_pos: Vector2i = Vector2i.ZERO

func _ready() -> void:
	add_to_group("bailarina")
	grid_pos = world_to_grid(global_position)
	global_position = grid_to_world(grid_pos)
	GameManager.registrar_posicao_peca(get_instance_id(), grid_pos)

# ---------- definido por cada peça ----------

## Nome usado na mensagem de morte.
func _nome() -> String:
	return "peça"

## Direções (ou saltos) possíveis.
func _direcoes() -> Array[Vector2i]:
	return []

## true = anda várias casas na direção (torre, bispo); false = um salto só (cavalo).
func _desliza() -> bool:
	return true

# ---------- turno ----------

func execute_turn() -> void:
	var player := get_tree().get_first_node_in_group("player")
	var alvo: Vector2i = player.pos_grid_do_player if player else grid_pos
	var proxima := calculate_move(alvo)
	if proxima != grid_pos:
		await move_to(proxima)
	else:
		await get_tree().create_timer(0.1, false).timeout

## Casa válida mais próxima do alvo. Se nenhuma aproxima, ela ainda assim
## dança para a primeira casa válida (a peça nunca fica parada).
func calculate_move(alvo: Vector2i) -> Vector2i:
	var melhor := grid_pos
	var primeira := grid_pos
	var menor_dist := Vector2(grid_pos).distance_to(Vector2(alvo))
	for dir in _direcoes():
		var passos := TAMANHO_TABULEIRO - 1 if _desliza() else 1
		for i in range(1, passos + 1):
			var casa := grid_pos + dir * i
			if not is_valid_pos(casa) or not GameManager.casa_esta_livre(casa, get_instance_id()):
				break
			if primeira == grid_pos:
				primeira = casa
			var dist := Vector2(casa).distance_to(Vector2(alvo))
			if dist < menor_dist:
				menor_dist = dist
				melhor = casa
	return melhor if melhor != grid_pos else primeira

func move_to(nova: Vector2i) -> void:
	GameManager.remover_posicao_peca(grid_pos)
	grid_pos = nova
	GameManager.registrar_posicao_peca(get_instance_id(), grid_pos)
	var destino := grid_to_world(nova)
	sprite.play("walk")
	var t := create_tween()
	t.tween_property(self, "global_position", destino,
		global_position.distance_to(destino) / movement_speed).set_trans(Tween.TRANS_SINE)
	await t.finished
	sprite.play("idle")
	# Pela grade (confiável) e pela física (caso o jogador esteja fora do grid)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.in_chess_mode and player.pos_grid_do_player == grid_pos:
		_matar(player)
	else:
		check_collisions()

# ---------- grade ----------

func world_to_grid(world_pos: Vector2) -> Vector2i:
	var rel := world_pos - board_origin
	return Vector2i(int(rel.x / grid_cell_size), int(rel.y / grid_cell_size))

func grid_to_world(pos: Vector2i) -> Vector2:
	return board_origin + (Vector2(pos) + Vector2(0.5, 0.5)) * grid_cell_size

func is_valid_pos(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.y >= 0 and pos.x < TAMANHO_TABULEIRO and pos.y < TAMANHO_TABULEIRO

# ---------- colisão com o jogador ----------

func check_collisions() -> void:
	for body in detector.get_overlapping_bodies():
		if body.is_in_group("player"):
			_matar(body)
			return

func _matar(player: Node) -> void:
	player.morrer_instantaneamente("Pisou na bailarina (%s)!" % _nome())

# Conectados no .tscn ao CollisionDetector
func _on_collision_detector_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_matar(body)

func _on_collision_detector_area_entered(area: Area2D) -> void:
	var dono: Node = area if area.is_in_group("player") else area.get_parent()
	if dono.is_in_group("player"):
		_matar(dono)

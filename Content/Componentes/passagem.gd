extends Area2D
class_name Passagem

# ================================================================
# PASSAGEM — base de portas e gatilhos de troca de sala.
#
# Proteções contra o "vai-e-volta" que travava o jogo:
#   1. A passagem só arma depois que o jogador chega na sala e, se ele
#      nasceu em cima dela, só depois que ele SAIR da área.
#   2. Se o GameManager recusar a troca (outra já em andamento), o
#      jogador recebe o controle de volta — nunca fica congelado.
# ================================================================

@export_file("*.tscn") var next_scene_path: String
@export var target_spawn: String = ""

var _armada := false
var _usada := false

func _ready() -> void:
	# body_entered já vem conectado pelas cenas (.tscn) a _on_body_entered
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_armar()

func _armar() -> void:
	await get_tree().create_timer(0.4, false).timeout
	if not is_inside_tree():
		return
	for b in get_overlapping_bodies():
		if b.is_in_group("player"):
			return # nasceu em cima: arma quando ele sair
	_armada = true

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_armada = true

func _on_body_entered(body: Node2D) -> void:
	if _usada or not _armada or not body.is_in_group("player"):
		return
	if not _pode_passar(body):
		return
	_atravessar(body)

## Sobrescreva para trancar a passagem (ex.: porta com chave).
func _pode_passar(_player: Node2D) -> bool:
	return true

## Sobrescreva para animar antes do fade (ex.: porta abrindo).
func _antes_da_troca() -> void:
	pass

func _atravessar(player: Node2D) -> void:
	if next_scene_path == "" or GameManager.esta_em_transicao():
		return
	_usada = true
	_travar(player, true)
	await _antes_da_troca()
	GameManager.target_spawn_point = target_spawn
	if not GameManager.change_scene_with_fade(next_scene_path):
		# Recusada: devolve o controle e deixa tentar de novo
		GameManager.target_spawn_point = ""
		_travar(player, false)
		_usada = false

func _travar(player: Node2D, travado: bool) -> void:
	if is_instance_valid(player) and "pode_se_mover" in player:
		player.pode_se_mover = not travado

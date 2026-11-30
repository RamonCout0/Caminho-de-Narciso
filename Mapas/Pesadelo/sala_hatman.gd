extends Node2D

# ================================================================
# SALA VERMELHA — luta contra o Hatman
# Quando o boss cai: a verdade (cutscene) -> a segunda chave aparece
# onde ele morreu -> o portal (teleporte forçado) leva de volta à
# recepção, onde estão as duas trancas.
# ================================================================

@export var chave_scene: PackedScene
@export var cutscene_verdade: Cutscene

@onready var hatman: Node2D = get_node_or_null("Hatman")
@onready var portal: Node2D = $Portal

var _posicao_boss := Vector2.ZERO

func _ready() -> void:
	portal.visible = false
	portal.process_mode = Node.PROCESS_MODE_DISABLED
	GameManager.boss_morreu.connect(_on_boss_morreu)

	# Já venceu o Hatman numa vida anterior: sala vazia, só o caminho de volta
	if GameManager.tem_flag("hatman_derrotado"):
		if hatman:
			hatman.queue_free()
		_abrir_portal()
		_soltar_chave(Vector2(320, 150))

func _process(_delta: float) -> void:
	if is_instance_valid(hatman):
		_posicao_boss = hatman.global_position

func _on_boss_morreu() -> void:
	GameManager.marcar_flag("hatman_derrotado")
	await get_tree().create_timer(1.2).timeout
	await Cutscenes.tocar(cutscene_verdade)
	_soltar_chave(_posicao_boss)
	_abrir_portal()

func _soltar_chave(pos: Vector2) -> void:
	if chave_scene == null or GameManager.tem_item("chave_hatman"):
		return
	var c := chave_scene.instantiate()
	c.id_chave = "chave_hatman"
	c.nome_exibido = "uma chave velha, quente como brasa"
	c.global_position = pos
	add_child(c)

func _abrir_portal() -> void:
	portal.visible = true
	portal.process_mode = Node.PROCESS_MODE_INHERIT
	portal.modulate.a = 0.0
	create_tween().tween_property(portal, "modulate:a", 1.0, 1.5)

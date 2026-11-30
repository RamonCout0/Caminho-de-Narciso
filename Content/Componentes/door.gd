extends Area2D

@export var open_door_sprite: Texture2D
@export_file("*.tscn") var next_scene_path: String
@export var target_spawn: String = ""

@export_group("Aparência")
## Troca a imagem da porta fechada (vazio = usa a do door.tscn).
@export var textura_fechada: Texture2D

@export_group("Tranca")
## IDs das chaves exigidas (ex.: ["chave_ala", "chave_hatman"]). Vazio = destrancada.
@export var chaves_necessarias: Array[String] = []
@export_multiline var mensagem_trancada: String = "Está trancada."

var is_opening: bool = false
var _aviso_cooldown := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D

func _ready() -> void:
	if textura_fechada:
		sprite.texture = textura_fechada

func chaves_faltando() -> int:
	var n := 0
	for c in chaves_necessarias:
		if not GameManager.tem_item(c):
			n += 1
	return n

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not is_opening:
		var faltam := chaves_faltando()
		if faltam > 0:
			_avisar_trancada(faltam)
			return

		# A RESTRIÇÃO AQUI: Acessamos a variável que criamos no player
		if "pode_se_mover" in body:
			body.pode_se_mover = false
			print("[DEBUG] Movimento do Player bloqueado pela porta.")

		open_door_and_transition()

func _avisar_trancada(faltam: int) -> void:
	if _aviso_cooldown:
		return
	_aviso_cooldown = true
	var extra := ""
	if chaves_necessarias.size() > 1:
		extra = "\n(%d de %d trancas abertas)" % [chaves_necessarias.size() - faltam, chaves_necessarias.size()]
	Leitor.aviso(mensagem_trancada + extra, 3.5)
	await get_tree().create_timer(2.0).timeout
	_aviso_cooldown = false

func open_door_and_transition() -> void:
	is_opening = true

	if open_door_sprite:
		sprite.texture = open_door_sprite

	audio_player.play()

	# Pequeno delay para o jogador ver a porta abrindo antes do fade
	await get_tree().create_timer(0.2).timeout

	if next_scene_path != "":
		GameManager.target_spawn_point = target_spawn
		GameManager.change_scene_with_fade(next_scene_path)

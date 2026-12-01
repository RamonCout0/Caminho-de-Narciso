extends Passagem

# Porta: abre (sprite + som) antes da troca de sala e pode ter trancas.

@export var open_door_sprite: Texture2D

@export_group("Aparência")
## Troca a imagem da porta fechada (vazio = usa a do door.tscn).
@export var textura_fechada: Texture2D

@export_group("Tranca")
## IDs das chaves exigidas (ex.: ["chave_ala", "chave_hatman"]). Vazio = destrancada.
@export var chaves_necessarias: Array[String] = []
@export_multiline var mensagem_trancada: String = "Está trancada."

var _aviso_cooldown := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var audio_player: AudioStreamPlayer2D = $AudioStreamPlayer2D

func _ready() -> void:
	super._ready()
	if textura_fechada:
		sprite.texture = textura_fechada

func chaves_faltando() -> int:
	return chaves_necessarias.filter(func(c): return not GameManager.tem_item(c)).size()

func _pode_passar(_player: Node2D) -> bool:
	var faltam := chaves_faltando()
	if faltam == 0:
		return true
	_avisar_trancada(faltam)
	return false

func _antes_da_troca() -> void:
	if open_door_sprite:
		sprite.texture = open_door_sprite
	audio_player.play()
	# O jogador vê a porta abrindo antes do fade
	await get_tree().create_timer(0.2, false).timeout

func _avisar_trancada(faltam: int) -> void:
	if _aviso_cooldown:
		return
	_aviso_cooldown = true
	var texto := mensagem_trancada
	if chaves_necessarias.size() > 1:
		texto += "\n(%d de %d trancas abertas)" % [chaves_necessarias.size() - faltam, chaves_necessarias.size()]
	Leitor.aviso(texto, 3.5)
	await get_tree().create_timer(2.0, false).timeout
	_aviso_cooldown = false

extends Area2D
class_name Interativo

# ================================================================
# INTERATIVO — base de tudo que se usa com [E] (nota, chave, puzzle).
# Mostra a dica "[E] ..." flutuando enquanto o player está perto.
# As classes filhas só sobrescrevem _interagir().
# ================================================================

const FONTE_DICA := preload("res://Content/Fontes/VT323/VT323-Regular.ttf")

## Texto da dica que aparece em cima do objeto.
@export var rotulo: String = "examinar"

var _player_perto: Node2D = null
var _dica: Label

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_dica = Label.new()
	_dica.text = "[E] " + rotulo
	_dica.add_theme_font_override("font", FONTE_DICA)
	_dica.add_theme_font_size_override("font_size", 12)
	_dica.add_theme_color_override("font_outline_color", Color.BLACK)
	_dica.add_theme_constant_override("outline_size", 4)
	_dica.position = Vector2(-50, -30)
	_dica.custom_minimum_size = Vector2(100, 0)
	_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dica.z_index = 50
	var sem_sombra := CanvasItemMaterial.new()
	sem_sombra.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_dica.material = sem_sombra # legível mesmo no breu
	_dica.visible = false
	add_child(_dica)

func atualizar_rotulo(novo: String) -> void:
	rotulo = novo
	if _dica:
		_dica.text = "[E] " + novo

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_perto = body
		_dica.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body == _player_perto:
		_player_perto = null
		_dica.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if _player_perto == null or not event.is_action_pressed("interagir"):
		return
	if Leitor.esta_aberta() or Cutscenes.esta_tocando() or not _player_perto.get("pode_se_mover"):
		return
	get_viewport().set_input_as_handled()
	_interagir(_player_perto)

## Sobrescreva nas classes filhas.
func _interagir(_player: Node2D) -> void:
	pass

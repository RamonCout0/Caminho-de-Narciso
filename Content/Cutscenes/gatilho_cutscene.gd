extends Area2D
class_name GatilhoCutscene

# Toca uma cutscene quando o player entra na área (ou logo ao carregar
# a sala, se 'ao_carregar' estiver ligado — usado na intro).

@export var cutscene: Cutscene
@export var ao_carregar: bool = false

var _disparou := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if ao_carregar:
		# espera o fade de entrada da sala terminar
		await get_tree().create_timer(0.8).timeout
		_disparar()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_disparar()

func _disparar() -> void:
	if _disparou or cutscene == null:
		return
	_disparou = true
	await Cutscenes.tocar(cutscene)

extends Interativo
class_name ObjetoSequencia

# Uma peça do puzzle de sequência (ex.: caixinha de música numerada).
# Precisa ser filha de um nó PuzzleSequencia.
# Sprite com 2 quadros lado a lado: [apagado | aceso].

@export var numero: int = 1

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	super._ready()
	if sprite:
		sprite.hframes = 2
	acender(false)

func acender(aceso: bool) -> void:
	if sprite:
		sprite.frame = 1 if aceso else 0

func _interagir(_player: Node2D) -> void:
	var puzzle := get_parent()
	if puzzle and puzzle.has_method("registrar"):
		puzzle.registrar(self)

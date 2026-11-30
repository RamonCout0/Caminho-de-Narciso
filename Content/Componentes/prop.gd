@tool
extends StaticBody2D
class_name Prop

# ================================================================
# PROP — objeto de cenário (maca, armário, estante...)
#
# Para trocar a arte: redesenhe o PNG em Assets/Placeholders/ com o
# MESMO nome e exporte por cima. A colisão se ajusta sozinha ao tamanho
# da nova imagem, então não precisa mexer em nada na cena.
# ================================================================

@export var textura: Texture2D:
	set(v):
		textura = v
		_atualizar()

## Se desligado, vira só decoração (sangue no chão, papéis...)
@export var tem_colisao: bool = true:
	set(v):
		tem_colisao = v
		_atualizar()

## Quanto da altura (de baixo para cima) bloqueia o jogador.
## 0.4 = só a "base" colide, o topo do móvel fica atrás do player.
@export_range(0.1, 1.0) var altura_colisao: float = 0.4:
	set(v):
		altura_colisao = v
		_atualizar()

## Para sprite sheets: quantos quadros lado a lado a imagem tem.
@export var quadros: int = 1:
	set(v):
		quadros = max(1, v)
		_atualizar()

func _ready() -> void:
	_atualizar()

func _atualizar() -> void:
	if not is_inside_tree():
		return
	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	var forma := get_node_or_null("CollisionShape2D") as CollisionShape2D
	if sprite == null or forma == null:
		return

	sprite.texture = textura
	sprite.hframes = quadros
	forma.disabled = not tem_colisao
	if textura == null:
		return

	var tam := Vector2(textura.get_width() / float(quadros), textura.get_height())
	var ret := forma.shape as RectangleShape2D
	if ret == null:
		ret = RectangleShape2D.new()
		forma.shape = ret
	ret.size = Vector2(tam.x, tam.y * altura_colisao)
	# O sprite é centralizado; a colisão fica encostada na base dele.
	forma.position = Vector2(0, tam.y * 0.5 - ret.size.y * 0.5)

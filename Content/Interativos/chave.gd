extends Interativo
class_name Chave

# Chave coletável. As duas chaves da história abrem as duas trancas da
# porta da recepção: "chave_ala" (a filha) e "chave_hatman" (o pacto).

@export var id_chave: String = "chave_ala"
@export var nome_exibido: String = "uma chave"

func _ready() -> void:
	if rotulo == "examinar":
		rotulo = "pegar"
	super._ready()
	# Já foi pega numa vida anterior: não reaparece
	if GameManager.tem_item(id_chave):
		queue_free()

func _interagir(_player: Node2D) -> void:
	GameManager.adicionar_item(id_chave)
	Leitor.aviso("Você pegou %s." % nome_exibido)
	queue_free()

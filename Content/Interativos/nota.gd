extends Interativo
class_name Nota

# Bilhete / prontuário / recorte espalhado pelo hospital. Cada nota conta
# um pedaço da vida do protagonista — ele lê sem se reconhecer nelas.

@export var titulo: String = ""
@export_multiline var texto: String = ""
## ID para lembrar que a nota foi lida (deixe vazio para gerar sozinho).
@export var id_nota: String = ""

func _ready() -> void:
	if rotulo == "examinar":
		rotulo = "ler"
	super._ready()

func _interagir(_player: Node2D) -> void:
	var id := id_nota if id_nota != "" else "%s::%s" % [get_tree().current_scene.scene_file_path, name]
	GameManager.marcar_flag("nota_lida:" + id)
	Leitor.mostrar_nota(titulo, texto)

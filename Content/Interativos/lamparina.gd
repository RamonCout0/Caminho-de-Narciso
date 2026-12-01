extends Interativo
class_name LamparinaChao

# ================================================================
# A LAMPARINA NO CHÃO — logo na entrada do corredor da torre.
# Quebrada, vidro rachado, mas ainda acende. Ao pegar:
#   1. ela passa a acender sozinha nas salas escuras
#   2. ao longe, uma caixinha de música... "Estou escutando uma música?"
#   3. alguns segundos depois, a torre vem (inimigo_torre.gd espera a flag)
# ================================================================

const MUSICA_DISTANTE := "res://Assets/bailarina/La Esmeralda - Ballet Variation - Inspired by The Hunchback of Notre Dame.mp3"

func _ready() -> void:
	if rotulo == "examinar":
		rotulo = "pegar a lamparina"
	super._ready()
	if GameManager.tem_flag("lamparina"):
		queue_free()

func _interagir(player: Node2D) -> void:
	if player.has_method("pegar_lamparina"):
		player.pegar_lamparina()
	Leitor.aviso("Uma lamparina velha, com o vidro rachado. Ainda acende.")
	visible = false
	set_deferred("monitoring", false)
	Paranoia.som_distante(MUSICA_DISTANTE)
	await get_tree().create_timer(1.6, false).timeout
	Leitor.fala("Estou escutando uma música?")
	queue_free()

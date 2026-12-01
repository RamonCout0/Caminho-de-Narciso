extends Node

# A torre é um susto único: dispara, o jogador sai do corredor antes
# de ela terminar o trilho, volta — e ela não pode estar lá de novo.
#   Godot_console.exe --headless --path . res://tools/teste_torre.tscn

const CORREDOR := "res://Mapas/Hospital/corredor_torre.tscn"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()

func _torre() -> Node:
	return get_tree().current_scene.find_child("InimigoTorre", true, false)

func _rodar() -> void:
	var fantoche := Node.new()
	get_tree().root.add_child(fantoche)
	get_tree().current_scene = fantoche
	GameManager.iniciar_novo_jogo()

	get_tree().change_scene_to_file(CORREDOR)
	await get_tree().create_timer(1.0).timeout
	var torre := _torre()
	print("1ª visita: torre presente=", torre != null)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	torre.iniciar_torre() # o jogador entrou na área dela
	await get_tree().create_timer(0.5).timeout
	print("disparou: em_movimento=", torre.em_movimento, " finalizadas=", GameManager.torres_finalizadas)

	# sai antes de ela terminar e volta
	get_tree().change_scene_to_file("res://Mapas/Hospital/sala_de_espera.tscn")
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file(CORREDOR)
	await get_tree().create_timer(1.0).timeout
	print("2ª visita: torre presente=", _torre() != null and is_instance_valid(_torre()) and not _torre().is_queued_for_deletion())
	print(">>> FIM")
	get_tree().quit()

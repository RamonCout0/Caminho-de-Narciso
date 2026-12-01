extends Node

# A cena da lamparina e da torre, do jeito que o jogador vive:
#  1. a torre NÃO vem antes de pegar a lamparina
#  2. pega a lamparina -> "Estou escutando uma música?"
#  3. a torre vem; o jogador desvia pela lateral -> "O que está acontecendo?"
#  4. saindo e voltando, a torre não aparece de novo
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
	await get_tree().create_timer(4.0).timeout
	var torre := _torre()
	var player := get_tree().get_first_node_in_group("player")
	print("1. sem lamparina, depois de 4s: torre andando=", torre.em_movimento, " | luz acesa=", player.lanterna.enabled)

	var lamp := get_tree().current_scene.find_child("Lamparina", true, false)
	lamp._interagir(player)
	await get_tree().create_timer(2.0).timeout
	print("2. pegou a lamparina: luz acesa=", player.lanterna.enabled, " | fala=", Leitor._aviso.text)

	# desvia: encosta na parede lateral, fora do trilho da torre
	player.global_position = Vector2(254, 420)
	await get_tree().create_timer(2.5).timeout
	print("3. torre vindo=", is_instance_valid(torre) and torre.em_movimento)
	var espera := 0.0
	while is_instance_valid(torre) and espera < 12.0:
		await get_tree().create_timer(0.25).timeout
		espera += 0.25
	print("   torre passou=", not is_instance_valid(torre), " | vida=", GameManager.current_hp, " | fala=", Leitor._aviso.text)

	get_tree().change_scene_to_file("res://Mapas/Hospital/sala_de_espera.tscn")
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file(CORREDOR)
	await get_tree().create_timer(1.0).timeout
	var t2 := _torre()
	print("4. 2ª visita: torre presente=", t2 != null and is_instance_valid(t2) and not t2.is_queued_for_deletion(),
		" | lamparina no chão=", get_tree().current_scene.find_child("Lamparina", true, false) != null)
	print(">>> FIM")
	get_tree().quit()

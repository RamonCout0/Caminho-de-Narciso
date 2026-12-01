extends Node

# Joga o xadrez das bailarinas respeitando os turnos: o jogador anda
# uma casa para cima quando é a vez dele. Confere que as 3 peças
# revezam, que ninguém fica empilhado e como a partida termina.
#   Godot_console.exe --headless --path . res://tools/teste_xadrez.tscn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()

func _rodar() -> void:
	var fantoche := Node.new()
	get_tree().root.add_child(fantoche)
	get_tree().current_scene = fantoche
	GameManager.iniciar_novo_jogo()
	GameManager.marcar_flag("cutscene:memoria") # pula a cutscene
	get_tree().change_scene_to_file("res://Mapas/Pesadelo/fragmento_memoria.tscn")
	await get_tree().create_timer(1.0).timeout

	var cena := get_tree().current_scene
	var manager := cena.get_node("ChessTurnManager")
	var gatilho := cena.get_node("Area2D")
	var player := get_tree().get_first_node_in_group("player")
	var pecas := get_tree().get_nodes_in_group("bailarina")
	print("início: ", pecas.map(func(p): return "%s%s" % [p.name, p.grid_pos]))
	player.iniciar_modo_xadrez(manager, gatilho.start_grid_x, gatilho.start_grid_y)
	manager.start_chess_encounter()

	var movidas := {}
	var antes := pecas.map(func(p): return p.grid_pos)
	for turno in 12:
		# espera a vez do jogador
		var espera := 0.0
		if not is_instance_valid(player):
			print("FIM: venceu o xadrez e foi para ", get_tree().current_scene.scene_file_path.get_file())
			break
		while is_instance_valid(player) and not player.is_my_turn_in_chess and espera < 6.0 and not GameManager.esta_morto:
			await get_tree().create_timer(0.1).timeout
			espera += 0.1
		if not is_instance_valid(player):
			print("FIM: venceu o xadrez e foi para ", get_tree().current_scene.scene_file_path.get_file())
			break
		if GameManager.esta_morto:
			print("FIM: jogador morreu no turno ", turno)
			break
		if not player.in_chess_mode:
			print("FIM: jogador venceu o xadrez")
			break
		var agora := pecas.map(func(p): return p.grid_pos)
		for i in pecas.size():
			if agora[i] != antes[i]:
				movidas[pecas[i].name] = true
		antes = agora
		print("turno %d: player %s | %s" % [turno, player.pos_grid_do_player,
			pecas.map(func(p): return "%s%s" % [p.name.trim_prefix("Bailarina"), p.grid_pos])])
		# tenta subir; se a casa de cima tem peça, desvia para o lado
		var alvo: Vector2i = player.pos_grid_do_player + Vector2i.UP
		if player.esta_em_cheque(alvo):
			alvo = player.pos_grid_do_player + Vector2i(1 if player.pos_grid_do_player.x < 7 else -1, 0)
		player.tentar_mover_jogador(alvo)
		await get_tree().create_timer(0.4).timeout
	print("peças que se moveram: ", movidas.keys())
	print(">>> FIM")
	get_tree().quit()

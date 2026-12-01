extends Node

# Teste da filha na Ala psiquiátrica: lamparina coberta (escuro),
# jogador parado perto dela. Ela deve rastejar, saltar nas piscadas
# e atacar (1 de dano), voltando para o canto dela.
#   Godot_console.exe --headless --path . res://tools/teste_filha.tscn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()

func _rodar() -> void:
	var fantoche := Node.new()
	get_tree().root.add_child(fantoche)
	get_tree().current_scene = fantoche
	GameManager.iniciar_novo_jogo()
	get_tree().change_scene_to_file("res://Mapas/Hospital/ala_psiquiatrica.tscn")
	await get_tree().create_timer(1.0).timeout

	var cena := get_tree().current_scene
	var filha := cena.get_node("Boneca")
	var player := get_tree().get_first_node_in_group("player")
	var origem: Vector2 = filha._origem
	player.global_position = origem + Vector2(170, -40)
	player.pegar_lamparina()
	player.coberta = true # cobre a lamparina: escuro total
	player._atualizar_luz()
	print("inicio: dist=%.0f hp=%d" % [filha.global_position.distance_to(player.global_position), GameManager.current_hp])

	var atacou := false
	for i in 40:
		await get_tree().create_timer(0.25).timeout
		var d: float = filha.global_position.distance_to(player.global_position)
		print("t=%.2f dist=%.0f frame=%d hp=%d" % [i * 0.25, d, filha.sprite.frame, GameManager.current_hp])
		if GameManager.current_hp < GameManager.max_hp:
			atacou = true
			break
	await get_tree().create_timer(1.0).timeout
	print("atacou=", atacou, " voltou_pro_canto=", filha.global_position.distance_to(origem) < 2.0)

	# Na luz: aponta a lanterna para ela e confirma que congela
	await get_tree().create_timer(3.0).timeout
	player.global_position = filha.global_position + Vector2(70, 0)
	player.coberta = false # descobre a lamparina: ela fica dentro da luz
	player._atualizar_luz()
	var antes: Vector2 = filha.global_position
	await get_tree().create_timer(1.0).timeout
	print("na_luz_moveu=%.1f px (piscada pode causar salto)" % filha.global_position.distance_to(antes))
	print(">>> FIM")
	get_tree().quit()

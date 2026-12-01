extends Node

# Testa três coisas:
#  1. Som: a trilha das salas para no Game Over (só a música dele toca)
#  2. Ritmo: o jogador anda mais devagar no corredor da bailarina
#  3. Vultos: aparecem na visão e somem se a lanterna pegar neles
#   Godot_console.exe --headless --path . res://tools/teste_som_ritmo_vultos.tscn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()

func _trilha_tocando() -> bool:
	return Trilha._a.playing or Trilha._b.playing

func _ir(cena: String) -> void:
	GameManager.change_scene_with_fade(cena)
	await get_tree().create_timer(2.5).timeout

func _rodar() -> void:
	var fantoche := Node.new()
	get_tree().root.add_child(fantoche)
	get_tree().current_scene = fantoche
	GameManager.iniciar_novo_jogo()

	# 1. SOM
	await _ir("res://Mapas/Hospital/consultorio_2.tscn")
	print("[som] na sala: trilha tocando=", _trilha_tocando())
	await _ir("res://UI/Gameover/gaver_over.tscn")
	var musica_go := get_tree().current_scene.get_node("AudioStreamPlayer2D")
	print("[som] game over: trilha tocando=", _trilha_tocando(), " | música do game over=", musica_go.playing, " bus=", musica_go.bus)

	# 2. RITMO
	await _ir("res://Mapas/Hospital/consultorio_2.tscn")
	var p := get_tree().get_first_node_in_group("player")
	print("[ritmo] consultório: max_speed=%d ritmo=%.2f -> %.0f px/s" % [p.max_speed, p.ritmo, p.max_speed * p.ritmo])
	await _ir("res://Mapas/Pesadelo/corredor_bailarina.tscn")
	p = get_tree().get_first_node_in_group("player")
	print("[ritmo] corredor da bailarina: ritmo=%.2f -> %.0f px/s | trilha tocando=%s" % [p.ritmo, p.max_speed * p.ritmo, _trilha_tocando()])

	# 3. VULTOS
	await _ir("res://Mapas/Hospital/deposito.tscn")
	p = get_tree().get_first_node_in_group("player")
	p.pegar_lamparina()
	p.coberta = true
	p._atualizar_luz()
	print("[vulto] texturas em Assets/Vultos: ", Paranoia._texturas_vulto().map(func(t): return t.resource_path.get_file()))
	Paranoia.vulto()
	await get_tree().process_frame
	var v := get_tree().current_scene.find_children("*", "Vulto", true, false)
	print("[vulto] apareceu=", v.size() == 1, " a %.0f px do jogador" % (v[0].global_position.distance_to(p.global_position) if v.size() else -1.0))
	await get_tree().create_timer(2.0).timeout
	print("[vulto] sumiu sozinho=", get_tree().current_scene.find_children("*", "Vulto", true, false).is_empty())
	# na luz: some na hora
	Paranoia.vulto()
	await get_tree().process_frame
	var v2: Node2D = get_tree().current_scene.find_children("*", "Vulto", true, false)[0]
	p.coberta = false
	p._atualizar_luz()
	v2.global_position = p.global_position + Vector2(70, 0)
	await get_tree().create_timer(0.3).timeout
	print("[vulto] na luz da lamparina sumiu em <0.3s=", not is_instance_valid(v2))
	print(">>> FIM")
	get_tree().quit()

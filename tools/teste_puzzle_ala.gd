extends Node

# Faz o puzzle das caixinhas na Ala psiquiátrica com a filha ativa,
# como um jogador faria: anda até cada caixinha na ordem 3-5-7-9,
# fica ~3s em cada uma, e registra sanidade e vida.
#   modo "olhando": lanterna sempre apontada para a filha
#   modo "de costas": lanterna apontada para o lado oposto
#   Godot_console.exe --headless --path . res://tools/teste_puzzle_ala.tscn

var _player: Node2D
var _filha: Node2D
var _olhando := true

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()

func _physics_process(_delta: float) -> void:
	if is_instance_valid(_player) and is_instance_valid(_filha):
		var alvo := _filha.global_position
		if not _olhando:
			alvo = _player.global_position * 2.0 - alvo
		_player.lanterna.look_at(alvo)

func _rodar() -> void:
	var fantoche := Node.new()
	get_tree().root.add_child(fantoche)
	get_tree().current_scene = fantoche
	for modo in ["olhando", "de costas", "real (olhando, 6s/caixa, 1 erro)"]:
		_olhando = not modo.begins_with("de costas")
		await _partida(modo)
	get_tree().quit()

func _partida(modo: String) -> void:
	GameManager.iniciar_novo_jogo()
	get_tree().change_scene_to_file("res://Mapas/Hospital/ala_psiquiatrica.tscn")
	await get_tree().create_timer(1.0).timeout
	var cena := get_tree().current_scene
	_player = get_tree().get_first_node_in_group("player")
	_filha = cena.get_node("Boneca")
	_player.set_process(false)          # a lanterna não segue o mouse
	_player.lanterna.enabled = true
	var puzzle := cena.get_node("PuzzleCaixinhas")
	var min_san := 100.0
	var tempo := 0.0
	var real := modo.begins_with("real")
	var passos := [3, 5, 9, 3, 5, 7, 9] if real else [3, 5, 7, 9]  # o 9 cedo é o erro
	for num in passos:
		if GameManager.esta_morto:
			break
		var caixa := puzzle.get_node("Caixinha%d" % num)
		_player.global_position = caixa.global_position + Vector2(0, 18)
		for i in (60 if real else 30): # tempo na caixinha (andando + girando a corda)
			await get_tree().create_timer(0.1).timeout
			tempo += 0.1
			min_san = minf(min_san, GameManager.current_sanity)
		puzzle.registrar(caixa)
	print("[%s] puzzle=%s tempo=%.0fs sanidade_min=%.0f sanidade_fim=%.0f vida=%d/%d morto=%s" % [
		modo, GameManager.tem_flag("puzzle_ala"), tempo, min_san, GameManager.current_sanity,
		GameManager.current_hp, GameManager.max_hp, GameManager.esta_morto])
	_player = null
	_filha = null

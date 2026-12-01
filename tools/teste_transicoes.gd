extends Node

# Teste de estresse do "vai-e-volta" entre corredor e recepção:
# joga o jogador dentro do gatilho de volta assim que cada sala carrega,
# várias vezes, e confere que no fim ele nunca fica congelado.
#   Godot_console.exe --headless --path . res://tools/teste_transicoes.tscn

const IDA := ["res://Mapas/Hospital/corredor_consultorios.tscn", "LevelTrigger"]
const VOLTA := ["res://Mapas/Hospital/recepcao.tscn", "corredor"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()

func _rodar() -> void:
	var fantoche := Node.new()
	get_tree().root.add_child(fantoche)
	get_tree().current_scene = fantoche
	GameManager.iniciar_novo_jogo()
	get_tree().change_scene_to_file(IDA[0])
	await get_tree().create_timer(0.5).timeout

	var trocas := 0
	for i in 8:
		var cena := get_tree().current_scene
		var nome: String = VOLTA[1] if cena.scene_file_path == VOLTA[0] else IDA[1]
		var gatilho := cena.find_child(nome, true, false) as Area2D
		var player := get_tree().get_first_node_in_group("player") as Node2D
		var forma := gatilho.get_node("CollisionShape2D") as Node2D
		# Martela o gatilho: entra e sai rápido, inclusive durante o fade
		for k in 6:
			player.global_position = forma.global_position
			await get_tree().physics_frame
			await get_tree().physics_frame
			player.global_position = forma.global_position + Vector2(0, 80)
			await get_tree().physics_frame
		var antes := cena.scene_file_path
		await get_tree().create_timer(1.6).timeout
		if get_tree().current_scene.scene_file_path != antes:
			trocas += 1
		var p := get_tree().get_first_node_in_group("player")
		print("rodada %d: sala=%s pode_se_mover=%s em_transicao=%s" % [
			i, get_tree().current_scene.scene_file_path.get_file(), p.pode_se_mover, GameManager.esta_em_transicao()])

	await get_tree().create_timer(2.0).timeout
	var p := get_tree().get_first_node_in_group("player")
	print("RESULTADO: trocas=%d travado=%s" % [trocas, not p.pode_se_mover or GameManager.esta_em_transicao()])
	get_tree().quit()

extends Node

# Teste de fumaça: carrega todas as salas do jogo, uma por uma, e deixa
# cada uma rodar ~2s. Erros aparecem no console como "SCRIPT ERROR".
#   Godot_console.exe --headless --path . res://tools/teste_cenas.tscn

const CENAS := [
	"res://Mapas/Hospital/consultorio_1.tscn",
	"res://Mapas/Hospital/consultorio_2.tscn",
	"res://Mapas/Hospital/raio_x.tscn",
	"res://Mapas/Hospital/corredor_consultorios.tscn",
	"res://Mapas/Hospital/recepcao.tscn",
	"res://Mapas/Hospital/sala_de_espera.tscn",
	"res://Mapas/Hospital/corredor_torre.tscn",
	"res://Mapas/Hospital/deposito.tscn",
	"res://Mapas/Hospital/ala_psiquiatrica.tscn",
	"res://Mapas/Hospital/sala_de_limpeza.tscn",
	"res://Mapas/Hospital/corredor_servico.tscn",
	"res://Mapas/Hospital/farmacia.tscn",
	"res://Mapas/Hospital/sala_eletrica.tscn",
	"res://Mapas/Pesadelo/corredor_bailarina.tscn",
	"res://Mapas/Pesadelo/fragmento_memoria.tscn",
	"res://Mapas/Pesadelo/sala_hatman.tscn",
	"res://Mapas/Final/final.tscn",
	"res://UI/Menu/Orquestrador/Orquestrador.tscn",
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()

func _rodar() -> void:
	# O teste não pode ser a cena atual, senão a troca de cena o apaga
	var fantoche := Node.new()
	get_tree().root.add_child(fantoche)
	get_tree().current_scene = fantoche
	GameManager.iniciar_novo_jogo()
	for c in CENAS:
		print(">>> ", c)
		if not ResourceLoader.exists(c):
			printerr("FALTANDO: ", c)
			continue
		var err := get_tree().change_scene_to_file(c)
		if err != OK:
			printerr("FALHOU AO CARREGAR: ", c, " erro ", err)
			continue
		await get_tree().create_timer(2.0).timeout
		get_tree().paused = false
	# Exercita os sistemas novos
	Paranoia.som_distante()
	Paranoia.clarao_vermelho()
	Paranoia.frase_subliminar()
	GameManager.adicionar_item("chave_ala")
	print("itens: ", GameManager.itens)
	# Configurações, painel de opções e menu de pausa
	var vol_antes: float = Configuracoes.volume_musica
	Configuracoes.definir("volume_musica", 0.5)
	print("bus Musica dB: ", AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musica")))
	Configuracoes.definir("volume_musica", vol_antes)
	var painel := PainelOpcoes.new()
	add_child(painel)
	print("painel de opções: ", painel.get_child_count(), " linhas")
	painel.queue_free()
	get_tree().change_scene_to_file("res://Mapas/Hospital/recepcao.tscn")
	await get_tree().create_timer(1.0).timeout
	MenuPausa.abrir()
	print("pausado=", get_tree().paused)
	MenuPausa.fechar()
	print("despausado=", not get_tree().paused)
	GameManager.iniciar_novo_jogo()
	print(">>> FIM DO TESTE")
	get_tree().quit()

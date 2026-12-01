extends Node

# A cutscene com legenda não pode avançar sozinha: só com clique/E.
# 1º clique durante a escrita completa o texto; o seguinte avança.
#   Godot_console.exe --headless --path . res://tools/teste_cutscene.tscn

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()

func _clicar() -> void:
	var e := InputEventAction.new()
	e.action = "interagir"
	e.pressed = true
	Input.parse_input_event(e)
	await get_tree().create_timer(0.1).timeout
	var s := InputEventAction.new()
	s.action = "interagir"
	s.pressed = false
	Input.parse_input_event(s)
	await get_tree().create_timer(0.1).timeout

func _rodar() -> void:
	var intro := load("res://Content/Cutscenes/intro.tres") as Cutscene
	intro.id_unico = "" # deixa tocar no teste
	Cutscenes.tocar(intro)
	await get_tree().create_timer(10.0).timeout
	print("após 10s sem clicar: ainda no 1º quadro=", Cutscenes.esta_tocando(), " texto completo=", Cutscenes._legenda.visible_ratio >= 1.0, " indicador=", Cutscenes._indicador.visible)
	await _clicar() # avança para o 2º quadro
	await get_tree().create_timer(1.2).timeout # fade + começo da escrita
	print("2º quadro escrevendo: ratio=%.2f" % Cutscenes._legenda.visible_ratio)
	await _clicar() # completa o texto
	print("1º clique completou o texto=", Cutscenes._legenda.visible_ratio >= 1.0, " ainda tocando=", Cutscenes.esta_tocando())
	await _clicar() # avança e termina
	await get_tree().create_timer(1.5).timeout
	print("2º clique terminou a cutscene=", not Cutscenes.esta_tocando())
	print(">>> FIM")
	get_tree().quit()

extends CanvasLayer

# ================================================================
# MENU DE PAUSA — autoload "MenuPausa"
# [Esc] durante o jogo: Continuar · Opções · Menu principal · Sair.
# Não abre por cima de nota, cutscene, troca de sala ou do próprio menu.
# ================================================================

const FONTE := preload("res://Content/Fontes/VT323/VT323-Regular.ttf")
const MENU_PRINCIPAL := "res://UI/Menu/Orquestrador/Orquestrador.tscn"

var _fundo: ColorRect
var _botoes: VBoxContainer
var _opcoes: PainelOpcoes
var _aberto := false

func _ready() -> void:
	layer = 85
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar()
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _aberto:
		get_viewport().set_input_as_handled()
		if _opcoes.visible:
			_mostrar_opcoes(false)
		else:
			fechar()
	elif _pode_abrir():
		get_viewport().set_input_as_handled()
		abrir()

func _pode_abrir() -> bool:
	return get_tree().get_first_node_in_group("player") != null \
		and not Leitor.esta_aberta() \
		and not Cutscenes.esta_tocando() \
		and not GameManager.esta_em_transicao() \
		and not GameManager.esta_morto \
		and not get_tree().paused

func abrir() -> void:
	_aberto = true
	visible = true
	get_tree().paused = true
	_mostrar_opcoes(false)

func fechar() -> void:
	_aberto = false
	visible = false
	get_tree().paused = false

func _mostrar_opcoes(sim: bool) -> void:
	_opcoes.visible = sim
	_botoes.visible = not sim
	if sim:
		_opcoes.focar()
	else:
		(_botoes.get_child(0) as Button).grab_focus()

func _ir_para_menu() -> void:
	fechar()
	GameManager.change_scene_with_fade(MENU_PRINCIPAL)

func _montar() -> void:
	_fundo = ColorRect.new()
	_fundo.color = Color(0, 0, 0, 0.75)
	_fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fundo)

	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fundo.add_child(centro)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 18)
	centro.add_child(coluna)

	var titulo := Label.new()
	titulo.text = "PAUSADO"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_override("font", FONTE)
	titulo.add_theme_font_size_override("font_size", 44)
	titulo.add_theme_color_override("font_color", Color(0.75, 0.1, 0.15))
	coluna.add_child(titulo)

	_botoes = VBoxContainer.new()
	_botoes.add_theme_constant_override("separation", 6)
	coluna.add_child(_botoes)
	_botao("CONTINUAR", fechar)
	_botao("OPÇÕES", func(): _mostrar_opcoes(true))
	_botao("MENU PRINCIPAL", _ir_para_menu)
	_botao("SAIR DO JOGO", func(): get_tree().quit())

	_opcoes = PainelOpcoes.new()
	_opcoes.voltar.connect(func(): _mostrar_opcoes(false))
	coluna.add_child(_opcoes)

func _botao(texto: String, acao: Callable) -> void:
	var b := Button.new()
	b.text = texto
	b.add_theme_font_override("font", FONTE)
	b.add_theme_font_size_override("font_size", 26)
	b.custom_minimum_size = Vector2(260, 0)
	b.pressed.connect(acao)
	_botoes.add_child(b)

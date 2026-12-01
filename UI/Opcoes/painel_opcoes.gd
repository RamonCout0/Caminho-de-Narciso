extends VBoxContainer
class_name PainelOpcoes

# ================================================================
# PAINEL DE OPÇÕES — usado no menu principal e no menu de pausa.
# Montado em código: volumes, tela cheia, resolução e VSync.
# Cada mudança é aplicada e salva na hora (autoload Configuracoes).
# ================================================================

signal voltar

const FONTE := preload("res://Content/Fontes/VT323/VT323-Regular.ttf")

## Mostra o botão "Voltar" no fim (o menu principal já tem o dele).
@export var mostrar_voltar: bool = true

var _resolucao: OptionButton

func _ready() -> void:
	add_theme_constant_override("separation", 8)
	_slider("Volume geral", "volume_geral")
	_slider("Música", "volume_musica")
	_slider("Efeitos", "volume_efeitos")
	_check("Tela cheia", "tela_cheia")
	_opcao_resolucao()
	_check("VSync", "vsync")
	if mostrar_voltar:
		var b := Button.new()
		b.text = "VOLTAR"
		_estilo(b, 22)
		b.pressed.connect(func(): voltar.emit())
		add_child(b)
	_atualizar_resolucao()

func focar() -> void:
	var primeiro := find_children("*", "HSlider", true, false)
	if not primeiro.is_empty():
		primeiro[0].grab_focus()

func _linha(titulo: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var l := Label.new()
	l.text = titulo
	l.custom_minimum_size = Vector2(150, 0)
	_estilo(l, 22)
	h.add_child(l)
	add_child(h)
	return h

func _slider(titulo: String, chave: String) -> void:
	var h := _linha(titulo)
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = 100
	s.step = 5
	s.custom_minimum_size = Vector2(200, 24)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value = Configuracoes.get(chave) * 100.0
	var valor := Label.new()
	valor.custom_minimum_size = Vector2(48, 0)
	valor.text = "%d%%" % s.value
	_estilo(valor, 22)
	s.value_changed.connect(func(v: float):
		valor.text = "%d%%" % v
		Configuracoes.definir(chave, v / 100.0))
	h.add_child(s)
	h.add_child(valor)

func _check(titulo: String, chave: String) -> void:
	var h := _linha(titulo)
	var c := CheckButton.new()
	c.button_pressed = Configuracoes.get(chave)
	c.toggled.connect(func(on: bool):
		Configuracoes.definir(chave, on)
		_atualizar_resolucao())
	h.add_child(c)

func _opcao_resolucao() -> void:
	var h := _linha("Resolução")
	_resolucao = OptionButton.new()
	_estilo(_resolucao, 20)
	for r in Configuracoes.RESOLUCOES:
		_resolucao.add_item("%d x %d" % [r.x, r.y])
	_resolucao.selected = Configuracoes.resolucao
	_resolucao.item_selected.connect(func(i: int): Configuracoes.definir("resolucao", i))
	h.add_child(_resolucao)

func _atualizar_resolucao() -> void:
	# Em tela cheia a janela usa o tamanho do monitor
	if _resolucao:
		_resolucao.disabled = Configuracoes.tela_cheia
		_resolucao.tooltip_text = "Desligue a tela cheia para escolher." if Configuracoes.tela_cheia else ""

func _estilo(c: Control, tamanho: int) -> void:
	c.add_theme_font_override("font", FONTE)
	c.add_theme_font_size_override("font_size", tamanho)

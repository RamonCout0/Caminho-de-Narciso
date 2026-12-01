extends CanvasLayer

# ================================================================
# LEITOR — autoload "Leitor"
#   Leitor.mostrar_nota(titulo, texto)  -> painel de papel, trava o player
#   Leitor.aviso(texto)                 -> frase curta no rodapé, some sozinha
#   Leitor.fala(texto)                  -> o protagonista falando (legenda entre aspas)
# ================================================================

signal nota_fechada

const FONTE := preload("res://Content/Fontes/VT323/VT323-Regular.ttf")
const COR_PAPEL := Color(0.84, 0.80, 0.67)
const COR_TINTA := Color(0.12, 0.10, 0.10)

var _painel: PanelContainer
var _titulo: Label
var _texto: Label
var _aviso: Label
var _aviso_tween: Tween
var _aberta := false
var _pode_fechar := false

func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar_painel()
	_montar_aviso()

func esta_aberta() -> bool:
	return _aberta

func mostrar_nota(titulo: String, texto: String) -> void:
	if _aberta:
		return
	_aberta = true
	_pode_fechar = false
	_titulo.text = titulo
	_titulo.visible = titulo != ""
	_texto.text = texto
	_painel.visible = true
	_painel.modulate.a = 0.0
	create_tween().tween_property(_painel, "modulate:a", 1.0, 0.25)
	_travar_player(true)
	# Evita que o mesmo 'E' que abriu a nota já feche ela
	await get_tree().create_timer(0.3).timeout
	_pode_fechar = true

func fala(texto: String, duracao: float = 3.5) -> void:
	aviso("“%s”" % texto, duracao)
	_aviso.add_theme_color_override("font_color", Color(1.0, 0.86, 0.62))

func aviso(texto: String, duracao: float = 3.0) -> void:
	_aviso.add_theme_color_override("font_color", Color(0.9, 0.85, 0.8))
	if _aviso_tween:
		_aviso_tween.kill()
	_aviso.text = texto
	_aviso.visible = true
	_aviso.modulate.a = 0.0
	_aviso_tween = create_tween()
	_aviso_tween.tween_property(_aviso, "modulate:a", 1.0, 0.3)
	_aviso_tween.tween_interval(duracao)
	_aviso_tween.tween_property(_aviso, "modulate:a", 0.0, 0.6)

func _unhandled_input(event: InputEvent) -> void:
	if not (_aberta and _pode_fechar):
		return
	if event.is_action_pressed("interagir") or event.is_action_pressed("ui_cancel") \
			or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_fechar()

func _fechar() -> void:
	_pode_fechar = false
	var t := create_tween()
	t.tween_property(_painel, "modulate:a", 0.0, 0.2)
	await t.finished
	_painel.visible = false
	_aberta = false
	_travar_player(false)
	nota_fechada.emit()

func _travar_player(travado: bool) -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p and "pode_se_mover" in p:
		p.pode_se_mover = not travado

# ---------------- montagem da interface (feita em código) ----------------

func _montar_painel() -> void:
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(centro)

	_painel = PanelContainer.new()
	_painel.custom_minimum_size = Vector2(420, 0)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = COR_PAPEL
	estilo.border_color = Color(0.35, 0.28, 0.2)
	estilo.set_border_width_all(3)
	estilo.set_content_margin_all(18)
	_painel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(_painel)

	var caixa := VBoxContainer.new()
	caixa.add_theme_constant_override("separation", 10)
	_painel.add_child(caixa)

	_titulo = _label(26, COR_TINTA)
	caixa.add_child(_titulo)
	_texto = _label(20, COR_TINTA)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size = Vector2(380, 0)
	caixa.add_child(_texto)
	var dica := _label(16, Color(0.4, 0.3, 0.25))
	dica.text = "[E] fechar"
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	caixa.add_child(dica)
	_painel.visible = false

func _montar_aviso() -> void:
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)

	_aviso = _label(22, Color(0.9, 0.85, 0.8))
	_aviso.anchor_left = 0.0
	_aviso.anchor_right = 1.0
	_aviso.anchor_top = 1.0
	_aviso.anchor_bottom = 1.0
	_aviso.offset_top = -80
	_aviso.offset_bottom = -30
	_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.add_theme_color_override("font_outline_color", Color.BLACK)
	_aviso.add_theme_constant_override("outline_size", 6)
	_aviso.visible = false
	raiz.add_child(_aviso)

func _label(tamanho: int, cor: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", FONTE)
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	return l

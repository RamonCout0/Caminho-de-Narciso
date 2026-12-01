extends CanvasLayer

# ================================================================
# CUTSCENES — autoload "Cutscenes"
# Cutscenes feitas de IMAGENS (quadros), com legenda, som, clarão e
# tremor. A arte é só PNG: troque o arquivo e a cutscene muda.
#
#   await Cutscenes.tocar(load("res://Content/Cutscenes/intro.tres"))
#   Cutscenes.mostrar_quadro(textura, "legenda")   # controle manual
#   Cutscenes.fechar()
# ================================================================

signal terminou

const FONTE := preload("res://Content/Fontes/VT323/VT323-Regular.ttf")

var _fundo: ColorRect
var _imagem: TextureRect
var _legenda: Label
var _clarao: ColorRect
var _musica: AudioStreamPlayer
var _som: AudioStreamPlayer
var _tocando := false
var _pular := false

func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar()
	visible = false

func esta_tocando() -> bool:
	return _tocando

func tocar(cutscene: Cutscene) -> void:
	if cutscene == null or _tocando:
		return
	if cutscene.id_unico != "":
		if GameManager.tem_flag("cutscene:" + cutscene.id_unico):
			return
		GameManager.marcar_flag("cutscene:" + cutscene.id_unico)
	_abrir()
	# Congela o mundo (inimigos, sanidade, paranoia) enquanto a cutscene roda
	var pausou := not get_tree().paused
	get_tree().paused = true
	if cutscene.musica:
		_musica.stream = cutscene.musica
		_musica.volume_db = -8
		_musica.play()
	for q in cutscene.quadros:
		await _quadro(q)
	if _musica.playing:
		var t := create_tween()
		t.tween_property(_musica, "volume_db", -60.0, 1.0)
		await t.finished
		_musica.stop()
	await fechar()
	if pausou:
		get_tree().paused = false

## Mostra um quadro solto (para cenas roteirizadas, como o final).
func mostrar_quadro(tex: Texture2D, legenda: String = "", fade: float = 0.6) -> void:
	if not _tocando:
		_abrir()
	_imagem.texture = tex
	_legenda.text = legenda
	_imagem.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_imagem, "modulate:a", 1.0, fade)
	await t.finished

func fechar() -> void:
	var t := create_tween()
	t.tween_property(_fundo, "modulate:a", 0.0, 0.6)
	await t.finished
	visible = false
	_tocando = false
	_travar_player(false)
	terminou.emit()

func _abrir() -> void:
	_tocando = true
	visible = true
	_fundo.modulate.a = 1.0
	_imagem.texture = null
	_legenda.text = ""
	_travar_player(true)

func _quadro(q: QuadroCutscene) -> void:
	_pular = false
	_imagem.texture = q.imagem
	_imagem.scale = Vector2.ONE
	_imagem.pivot_offset = _imagem.size * 0.5
	_imagem.position = Vector2.ZERO
	_legenda.text = ""
	_imagem.modulate.a = 0.0

	if q.som:
		_som.stream = q.som
		_som.play()
	if q.cor_clarao.a > 0.0:
		_clarao.color = q.cor_clarao
		_clarao.modulate.a = 1.0
		create_tween().tween_property(_clarao, "modulate:a", 0.0, 0.5)

	var t := create_tween()
	t.tween_property(_imagem, "modulate:a", 1.0, 0.6)
	create_tween().tween_property(_imagem, "scale", Vector2.ONE * q.zoom_final, q.duracao + 1.0)
	if q.tremer:
		_tremer(0.6)
	await t.finished
	_escrever(q.legenda)

	var tempo := 0.0
	while tempo < q.duracao and not (_pular and tempo > 0.5):
		await get_tree().process_frame
		tempo += get_process_delta_time()

	var s := create_tween()
	s.tween_property(_imagem, "modulate:a", 0.0, 0.4)
	await s.finished

func _escrever(texto: String) -> void:
	# Efeito máquina de escrever
	_legenda.text = texto
	_legenda.visible_ratio = 0.0
	create_tween().tween_property(_legenda, "visible_ratio", 1.0, max(0.3, texto.length() * 0.03))

func _tremer(dur: float) -> void:
	var t := create_tween()
	var passos := int(dur / 0.04)
	for i in passos:
		t.tween_property(_imagem, "position", Vector2(randf_range(-8, 8), randf_range(-6, 6)), 0.04)
	t.tween_property(_imagem, "position", Vector2.ZERO, 0.04)

func _unhandled_input(event: InputEvent) -> void:
	if _tocando and (event.is_action_pressed("interagir") or event.is_action_pressed("ui_accept")):
		_pular = true
		get_viewport().set_input_as_handled()

func _travar_player(travado: bool) -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p and "pode_se_mover" in p:
		p.pode_se_mover = not travado

func _montar() -> void:
	_fundo = ColorRect.new()
	_fundo.color = Color.BLACK
	_fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fundo)

	_imagem = TextureRect.new()
	_imagem.set_anchors_preset(Control.PRESET_FULL_RECT)
	_imagem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_imagem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_imagem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_fundo.add_child(_imagem)

	_legenda = Label.new()
	_legenda.anchor_left = 0.08
	_legenda.anchor_right = 0.92
	_legenda.anchor_top = 0.82
	_legenda.anchor_bottom = 0.98
	_legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legenda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_legenda.add_theme_font_override("font", FONTE)
	_legenda.add_theme_font_size_override("font_size", 26)
	_legenda.add_theme_color_override("font_color", Color(0.92, 0.88, 0.85))
	_legenda.add_theme_color_override("font_outline_color", Color.BLACK)
	_legenda.add_theme_constant_override("outline_size", 8)
	_fundo.add_child(_legenda)

	_clarao = ColorRect.new()
	_clarao.set_anchors_preset(Control.PRESET_FULL_RECT)
	_clarao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clarao.modulate.a = 0.0
	_fundo.add_child(_clarao)

	_musica = AudioStreamPlayer.new()
	_musica.bus = &"Musica"
	add_child(_musica)
	_som = AudioStreamPlayer.new()
	add_child(_som)

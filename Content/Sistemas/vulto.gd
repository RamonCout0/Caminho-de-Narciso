extends Sprite2D
class_name Vulto

# ================================================================
# VULTO — uma silhueta que aparece no canto da visão e some.
# Criado pelo Paranoia (Paranoia.vulto()). Não colide, não ataca.
#   • aparece rápido, fica um instante, e desliza ou some
#   • se a luz da lamparina chegar nele, desaparece na hora
#   • ignora a escuridão da sala (unshaded): no breu fica só um
#     contorno um pouco mais claro que o fundo — quase invisível
# ================================================================

var _sumindo := false

func _ready() -> void:
	var mat := CanvasItemMaterial.new()
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = mat
	z_index = 10
	offset = Vector2(0, -texture.get_height() * 0.5) if texture else Vector2.ZERO
	# Usa as cores do seu desenho. No breu, clareia um pouco para o vulto
	# virar só um contorno pouco mais claro que o fundo (quase invisível).
	self_modulate = Color(2.4, 2.4, 2.8) if _sala_escura() else Color.WHITE
	modulate.a = 0.0
	flip_h = randf() < 0.5
	_aparecer()

func _process(_delta: float) -> void:
	if not _sumindo and _iluminado():
		_sumir(0.05)

func _aparecer() -> void:
	var t := create_tween()
	t.tween_property(self, "modulate:a", randf_range(0.55, 0.85), 0.15)
	t.tween_interval(randf_range(0.35, 0.9))
	await t.finished
	if _sumindo:
		return
	if randf() < 0.5:
		# atravessa para o lado enquanto some
		var lado := -1.0 if flip_h else 1.0
		create_tween().tween_property(self, "position:x", position.x + 50.0 * lado, 0.45)
	_sumir(0.45)

func _sumir(dur: float) -> void:
	if _sumindo:
		return
	_sumindo = true
	var t := create_tween()
	t.tween_property(self, "modulate:a", 0.0, dur)
	t.tween_callback(queue_free)

func _iluminado() -> bool:
	var p := get_tree().get_first_node_in_group("player")
	return p != null and p.has_method("esta_na_luz") and p.esta_na_luz(global_position)

func _sala_escura() -> bool:
	var sala := get_tree().get_first_node_in_group("iluminacao_sala")
	return sala != null and sala.escura

extends CanvasModulate
class_name IluminacaoSala

# ================================================================
# ILUMINAÇÃO DA SALA
# No mapa: sala CLARA = luz acesa, lamparina apagada.
#          sala ESCURA (cinza-escuro no mapa) = "modo lâmpada":
#          tudo apaga e a lamparina acende sozinha (se ele já a pegou).
# O nó se chama "CanvasModulate" de propósito: o luz_caindo.gd e o
# GameManager procuram por esse nome.
# ================================================================

@export var escura: bool = false
@export var cor_clara: Color = Color(0.92, 0.92, 0.95)
@export var cor_escura: Color = Color(0.04, 0.04, 0.07)
## Faz a luz piscar de vez em quando nas salas claras (lâmpada ruim).
@export var lampada_falhando: bool = true
## Música ambiente da sala (vazio = mantém a que já estiver tocando).
@export var musica: AudioStream
## Para a música ao entrar (salas que têm trilha própria: bailarina, xadrez).
@export var silenciar_musica: bool = false
## Ritmo do jogador nesta sala (1.0 = normal; 0.55 = passos lentos e tensos).
@export_range(0.2, 1.5) var ritmo_jogador: float = 1.0

func _ready() -> void:
	add_to_group("iluminacao_sala")
	color = cor_escura if escura else cor_clara
	if silenciar_musica:
		Trilha.parar()
	elif musica:
		Trilha.tocar(musica)
	# O Player liga a lanterna no _ready dele; ajustamos depois.
	_ajustar_lanterna.call_deferred()
	if lampada_falhando and not escura:
		_loop_falha()

func _ajustar_lanterna() -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p and p.has_method("definir_escuridao"):
		p.definir_escuridao(escura)
	if p and p.has_method("definir_ritmo"):
		p.definir_ritmo(ritmo_jogador)

## Usado pelo Paranoia: apaga e acende rápido.
func piscar() -> void:
	var base := color
	var t := create_tween()
	t.tween_property(self, "color", cor_escura, 0.04)
	t.tween_property(self, "color", base, 0.06)
	t.tween_property(self, "color", cor_escura, 0.05)
	t.tween_interval(randf_range(0.1, 0.5))
	t.tween_property(self, "color", base, 0.1)

func _loop_falha() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(12.0, 30.0)).timeout
		if is_inside_tree() and randf() < 0.5:
			piscar()

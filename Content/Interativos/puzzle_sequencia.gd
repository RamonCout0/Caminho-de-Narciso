extends Node2D
class_name PuzzleSequencia

# ================================================================
# PUZZLE DE SEQUÊNCIA (Ala psiquiátrica)
# Os filhos ObjetoSequencia precisam ser ativados na ordem certa.
# Errou: tudo apaga, a sanidade cai e algo ri no escuro.
# Acertou: a recompensa (a chave) aparece em 'ponto_recompensa'.
# ================================================================

@export var id_puzzle: String = "puzzle_ala"
## Ordem correta usando o 'numero' de cada ObjetoSequencia.
@export var sequencia_correta: Array[int] = [3, 5, 7, 9]
@export var recompensa: PackedScene
## Posição (local) onde a recompensa aparece.
@export var ponto_recompensa: Vector2 = Vector2.ZERO
@export var perda_sanidade_ao_errar: float = 15.0
@export var som_acerto: AudioStream
@export var som_erro: AudioStream
@export var som_concluido: AudioStream

var _progresso: int = 0
var _concluido := false
var _audio: AudioStreamPlayer2D

func _ready() -> void:
	_audio = AudioStreamPlayer2D.new()
	add_child(_audio)
	if GameManager.tem_flag(id_puzzle):
		_concluido = true
		for o in _objetos():
			o.acender(true)
		_soltar_recompensa()

func _objetos() -> Array:
	return get_children().filter(func(c): return c is ObjetoSequencia)

func registrar(obj: ObjetoSequencia) -> void:
	if _concluido:
		return
	if obj.numero == sequencia_correta[_progresso]:
		obj.acender(true)
		_tocar(som_acerto)
		_progresso += 1
		if _progresso >= sequencia_correta.size():
			_concluir()
	else:
		_errar()

func _errar() -> void:
	_progresso = 0
	for o in _objetos():
		o.acender(false)
	_tocar(som_erro)
	GameManager._update_sanity(-perda_sanidade_ao_errar)
	Paranoia.piscar_luzes()
	Leitor.aviso("Não. Não era assim.")

func _concluir() -> void:
	_concluido = true
	GameManager.marcar_flag(id_puzzle)
	_tocar(som_concluido)
	Leitor.aviso("Algo caiu no chão, perto de você.")
	_soltar_recompensa()

func _soltar_recompensa() -> void:
	if recompensa == null:
		return
	var r := recompensa.instantiate()
	# A chave se apaga sozinha se o player já a tiver
	r.position = ponto_recompensa
	add_child(r)

func _tocar(stream: AudioStream) -> void:
	if stream:
		_audio.stream = stream
		_audio.play()

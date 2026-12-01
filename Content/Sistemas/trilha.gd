extends Node

# ================================================================
# TRILHA — autoload "Trilha"
# Música ambiente com crossfade entre salas. As faixas são geradas no
# Chipforge (tools/trilha_chipforge.py) e ficam BEM baixas: o medo vem
# dos efeitos do Paranoia por cima.
#   Trilha.tocar(stream)   # mesma faixa = continua de onde estava
#   Trilha.parar()
# ================================================================

@export var volume_db: float = -16.0

var _a: AudioStreamPlayer
var _b: AudioStreamPlayer
var _atual: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_a = AudioStreamPlayer.new()
	_b = AudioStreamPlayer.new()
	for p in [_a, _b]:
		p.volume_db = -60
		p.bus = &"Musica"
		p.finished.connect(p.play) # loop
		add_child(p)
	_atual = _a

func tocar(stream: AudioStream, fade: float = 2.0) -> void:
	if stream == null:
		return
	if _atual.stream == stream and _atual.playing:
		return
	var antigo := _atual
	_atual = _b if _atual == _a else _a
	_atual.stream = stream
	_atual.volume_db = -60
	_atual.play()
	var t := create_tween().set_parallel(true)
	t.tween_property(_atual, "volume_db", volume_db, fade)
	if antigo.playing:
		t.tween_property(antigo, "volume_db", -60.0, fade)
		t.chain().tween_callback(antigo.stop)

func parar(fade: float = 2.0) -> void:
	for p in [_a, _b]:
		if p.playing:
			var t := create_tween()
			t.tween_property(p, "volume_db", -60.0, fade)
			t.tween_callback(p.stop)

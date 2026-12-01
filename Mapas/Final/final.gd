extends Node

# ================================================================
# FINAL — ele abre as portas para o céu vermelho... e a cena corta
# para o hospital de verdade: o corpo parado na cama, o monitor
# desacelerando até a linha reta.
# Tudo é imagem (Assets/Cutscenes/final_*.png): troque à vontade.
# ================================================================

@export var img_portas: Texture2D = preload("res://Assets/Cutscenes/final_1_portas.png")
@export var img_hospital: Texture2D = preload("res://Assets/Cutscenes/final_2_hospital.png")
@export var img_monitor: Texture2D = preload("res://Assets/Cutscenes/final_3_monitor.png")
@export var som_bip: AudioStream = preload("res://efeitos_sonoros/placeholders/monitor_bip.ogg")
@export var som_flatline: AudioStream = preload("res://efeitos_sonoros/placeholders/monitor_flatline.ogg")
@export var som_sirene: AudioStream = preload("res://efeitos_sonoros/1min_siren.mp3")
@export_file("*.tscn") var cena_menu: String = "res://UI/Menu/Orquestrador/Orquestrador.tscn"

var _bip: AudioStreamPlayer
var _ambiente: AudioStreamPlayer

func _ready() -> void:
	add_to_group("sem_paranoia")
	Trilha.parar(1.0)
	_bip = AudioStreamPlayer.new()
	add_child(_bip)
	_ambiente = AudioStreamPlayer.new()
	add_child(_ambiente)
	_roteiro()

func _roteiro() -> void:
	if not await _esperar(0.8): return
	await Cutscenes.mostrar_quadro(img_portas, "As duas trancas cedem. Lá fora, o céu vermelho espera por ele.", 1.2)
	await Cutscenes.esperar_clique()
	if not is_inside_tree(): return

	# CORTE SECO para o hospital real
	_ambiente.stream = som_sirene
	_ambiente.volume_db = -22
	_ambiente.play()
	await Cutscenes.mostrar_quadro(img_hospital, "", 0.05)

	# O coração desacelera: 0.8s entre bips... até ~2.4s
	var intervalo := 0.8
	for i in 12:
		_tocar(som_bip, -6)
		if not await _esperar(intervalo): return
		intervalo *= 1.11
	if not await _esperar(0.6): return

	await Cutscenes.mostrar_quadro(img_monitor, "", 0.05)
	_tocar(som_flatline, -4)
	create_tween().tween_property(_ambiente, "volume_db", -60.0, 5.0)
	if not await _esperar(6.5): return

	await Cutscenes.mostrar_quadro(null, "Caminho de Narciso", 2.0)
	if not await _esperar(5.0): return
	await Cutscenes.fechar()
	GameManager.marcar_flag("jogo_concluido")
	GameManager.change_scene_with_fade(cena_menu)

## Espera e diz se a cena ainda existe (se o jogador saiu, o roteiro para).
func _esperar(segundos: float) -> bool:
	if not is_inside_tree():
		return false
	await get_tree().create_timer(segundos).timeout
	return is_inside_tree()

func _tocar(stream: AudioStream, vol: float) -> void:
	_bip.stream = stream
	_bip.volume_db = vol
	_bip.play()

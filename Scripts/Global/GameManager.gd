extends Node

# ================================================================
# GAME MANAGER — autoload (cena Content/Componentes/game_manager.tscn)
#   • troca de cena com fade (e spawn point)
#   • vida, sanidade e ameaças
#   • checkpoint, inventário e progresso (salvos em disco)
#   • tabuleiro do xadrez e HP do boss
# ================================================================

signal hp_changed(new_hp: int)
signal player_died
signal sanity_changed(new_value: float)
signal boss_hp_changed(current_hp: int, max_hp: int)
signal boss_morreu

const SAVE_PATH := "user://narciso_save.cfg"
const CENA_GAMEOVER := "res://UI/Gameover/gaver_over.tscn"
## Recuperação passiva de sanidade por segundo quando nada ameaça o jogador.
const RECUPERACAO_SANIDADE := 3.0

@onready var color_rect: ColorRect = $TransitionScreen/ColorRect
@onready var anim_player: AnimationPlayer = $TransitionScreen/AnimationPlayer

# --- TRANSIÇÃO ---
## Onde o jogador deve nascer na próxima cena (nome de um nó da cena).
var target_spawn_point: String = ""
var _em_transicao := false
var _respawn_pendente := false

# --- ILUMINAÇÃO ---
var cor_da_luz: Color = Color.WHITE

# --- VIDA ---
var max_hp: int = 5
var current_hp: int = 5
## Trava de morte: impede que um 2º dano com HP zerado dispare outra morte.
var esta_morto := false

# --- SANIDADE ---
var max_sanity: float = 100.0
var current_sanity: float = 100.0
var is_threatened := false
var _ameacas_ativas: Dictionary = {}
var _sanidade_avisada: float = 100.0

# --- CHECKPOINT E PROGRESSO (vão para o disco) ---
var checkpoint_cena_path: String = ""
var checkpoint_posicao: Vector2 = Vector2.ZERO
var tem_checkpoint := false
var checkpoints_ativados: Array[String] = []
var torres_finalizadas: Array[String] = []
## Itens coletados (ex.: "chave_ala", "chave_hatman").
var itens: Array[String] = []
## Marcos da história: puzzles, notas lidas, cutscenes vistas...
var flags: Dictionary = {}

# --- XADREZ ---
var casas_ocupadas: Dictionary = {}

func _ready() -> void:
	color_rect.hide()
	# O fade precisa rodar mesmo com o jogo pausado (cutscene, menu de pausa)
	$TransitionScreen.process_mode = Node.PROCESS_MODE_ALWAYS
	_carregar_do_disco()
	player_died.connect(_on_player_died)

func _process(delta: float) -> void:
	var drenagem := 0.0
	for taxa in _ameacas_ativas.values():
		drenagem += taxa
	_update_sanity(-drenagem * delta if drenagem > 0.0 else RECUPERACAO_SANIDADE * delta)

# ==========================================
#              TROCA DE CENA
# ==========================================

## Troca de cena com fade. Retorna false se já houver uma troca em andamento
## (quem chamou deve devolver o controle ao jogador nesse caso).
func change_scene_with_fade(target_path: String) -> bool:
	if _em_transicao:
		return false
	_em_transicao = true
	_trocar_cena(target_path)
	return true

func esta_em_transicao() -> bool:
	return _em_transicao

func _trocar_cena(target_path: String) -> void:
	color_rect.show()
	anim_player.play("fade_to_black")
	await anim_player.animation_finished

	# Estado que pertence à sala anterior
	casas_ocupadas.clear()
	if get_tree().paused:
		get_tree().paused = false

	if get_tree().change_scene_to_file(target_path) != OK:
		printerr("[GameManager] Falha ao carregar: ", target_path)
	await get_tree().process_frame
	# Menu, Game Over e final têm música própria: a trilha das salas não
	# pode continuar por baixo. (Cada sala liga a trilha dela de novo.)
	if get_tree().get_first_node_in_group("iluminacao_sala") == null:
		Trilha.parar(0.4)

	if _respawn_pendente:
		_respawn_pendente = false
		await get_tree().process_frame
		await get_tree().process_frame # garante que os _ready() rodaram
		var player := get_tree().get_first_node_in_group("player")
		if player:
			player.global_position = checkpoint_posicao
			if "velocity" in player:
				player.velocity = Vector2.ZERO

	anim_player.play_backwards("fade_to_black")
	await anim_player.animation_finished
	color_rect.hide()
	_em_transicao = false

func atualizar_luz_da_cena_atual() -> void:
	var luz := get_tree().current_scene.find_child("CanvasModulate", true, false)
	if luz:
		luz.color = cor_da_luz

# ==========================================
#                  VIDA
# ==========================================

func take_damage(amount: int) -> void:
	if esta_morto:
		return
	current_hp = clampi(current_hp - amount, 0, max_hp)
	hp_changed.emit(current_hp)
	if current_hp <= 0:
		esta_morto = true
		_ameacas_ativas.clear()
		is_threatened = false
		player_died.emit()

func heal(amount: int) -> void:
	if esta_morto:
		return
	current_hp = clampi(current_hp + amount, 0, max_hp)
	hp_changed.emit(current_hp)

## Vida e sanidade cheias (novo jogo / renascer no checkpoint).
func reviver() -> void:
	esta_morto = false
	current_hp = max_hp
	_ameacas_ativas.clear()
	is_threatened = false
	hp_changed.emit(current_hp)
	_definir_sanidade(max_sanity)

func _on_player_died() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and "pode_se_mover" in player:
		player.pode_se_mover = false
	# A morte espera um fade em andamento terminar, senão a tela de
	# Game Over seria recusada e o jogador ficaria preso.
	while _em_transicao:
		await get_tree().process_frame
	change_scene_with_fade(CENA_GAMEOVER)

# ==========================================
#                SANIDADE
# ==========================================

func registrar_ameaca(id: String, taxa_por_segundo: float) -> void:
	_ameacas_ativas[id] = taxa_por_segundo
	is_threatened = true

func remover_ameaca(id: String) -> void:
	_ameacas_ativas.erase(id)
	is_threatened = not _ameacas_ativas.is_empty()

func _update_sanity(amount: float) -> void:
	_definir_sanidade(current_sanity + amount)

func tomar_remedio() -> void:
	_definir_sanidade(max_sanity)

func _definir_sanidade(valor: float) -> void:
	current_sanity = clampf(valor, 0.0, max_sanity)
	# Só avisa a HUD/shader quando muda de verdade (não todo frame)
	if absf(current_sanity - _sanidade_avisada) >= 0.5 \
			or (current_sanity != _sanidade_avisada and (current_sanity <= 0.0 or current_sanity >= max_sanity)):
		_sanidade_avisada = current_sanity
		sanity_changed.emit(current_sanity)

# ==========================================
#                  BOSS
# ==========================================

func notificar_boss_hp(hp_atual: int, hp_maximo: int) -> void:
	boss_hp_changed.emit(hp_atual, hp_maximo)

func notificar_boss_morreu() -> void:
	boss_morreu.emit()

# ==========================================
#                 XADREZ
# ==========================================

func registrar_posicao_peca(id: int, grid_pos: Vector2i) -> void:
	casas_ocupadas[grid_pos] = id

func remover_posicao_peca(grid_pos: Vector2i) -> void:
	casas_ocupadas.erase(grid_pos)

func casa_esta_livre(grid_pos: Vector2i, meu_id: int) -> bool:
	return casas_ocupadas.get(grid_pos, meu_id) == meu_id

# ==========================================
#        INVENTÁRIO E PROGRESSO DA HISTÓRIA
# ==========================================

func adicionar_item(id: String) -> void:
	if id not in itens:
		itens.append(id)
		_salvar_em_disco()

func tem_item(id: String) -> bool:
	return id in itens

func marcar_flag(id: String, valor: Variant = true) -> void:
	flags[id] = valor
	_salvar_em_disco()

func tem_flag(id: String) -> bool:
	return flags.get(id, false) == true

func finalizar_torre(id: String) -> void:
	if id not in torres_finalizadas:
		torres_finalizadas.append(id)
		_salvar_em_disco()

# ==========================================
#               CHECKPOINT
# ==========================================

## Chamado pelo nó Checkpoint. Cada checkpoint salva uma única vez.
func salvar_checkpoint(id: String, cena_path: String, posicao_global: Vector2) -> void:
	if id in checkpoints_ativados:
		return
	checkpoints_ativados.append(id)
	checkpoint_cena_path = cena_path
	checkpoint_posicao = posicao_global
	tem_checkpoint = true
	_salvar_em_disco()

## Renasce no último checkpoint com vida e sanidade cheias.
func respawnar_no_checkpoint() -> bool:
	if not tem_checkpoint or checkpoint_cena_path == "" \
			or not ResourceLoader.exists(checkpoint_cena_path):
		return false
	reviver()
	while _em_transicao:
		await get_tree().process_frame
	target_spawn_point = ""
	_respawn_pendente = true
	change_scene_with_fade(checkpoint_cena_path)
	return true

## Zera todo o progresso — Novo Jogo.
func iniciar_novo_jogo() -> void:
	checkpoint_cena_path = ""
	checkpoint_posicao = Vector2.ZERO
	tem_checkpoint = false
	checkpoints_ativados.clear()
	torres_finalizadas.clear()
	itens.clear()
	flags.clear()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	reviver()

func _salvar_em_disco() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("checkpoint", "cena_path", checkpoint_cena_path)
	cfg.set_value("checkpoint", "posicao", checkpoint_posicao)
	cfg.set_value("checkpoint", "tem_checkpoint", tem_checkpoint)
	cfg.set_value("checkpoint", "ativados", checkpoints_ativados)
	cfg.set_value("progresso", "torres_finalizadas", torres_finalizadas)
	cfg.set_value("progresso", "itens", itens)
	cfg.set_value("progresso", "flags", flags)
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		printerr("[Save] Falha ao gravar o save: ", err)

func _carregar_do_disco() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	checkpoint_cena_path = cfg.get_value("checkpoint", "cena_path", "")
	checkpoint_posicao = cfg.get_value("checkpoint", "posicao", Vector2.ZERO)
	tem_checkpoint = cfg.get_value("checkpoint", "tem_checkpoint", false)
	checkpoints_ativados.assign(cfg.get_value("checkpoint", "ativados", []))
	torres_finalizadas.assign(cfg.get_value("progresso", "torres_finalizadas", []))
	itens.assign(cfg.get_value("progresso", "itens", []))
	flags = cfg.get_value("progresso", "flags", {})

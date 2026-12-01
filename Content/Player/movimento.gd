extends CharacterBody2D

# --- NÓS E RECURSOS ---
@onready var animated_sprite = $AnimatedSprite2D
@onready var footstep_sound = $FootstepSound
## A LAMPARINA (o nó ainda se chama "Lanterna" e fica no grupo "lanterna_player").
@onready var lanterna: PointLight2D = $Lanterna
@onready var som_lanterna = $SomLanterna
@onready var som_dano = $SomDano
@onready var som_cura = $SomCura
@onready var pivot_escudo = $pivot_escudo

# --- CONFIGURAÇÕES ---
## Velocidade de caminhada. Lento de propósito: é um jogo de tensão.
@export var max_speed: int = 95
@export var acceleration: int = 1500
@export var friction: int = 1200

## Multiplicador da sala atual (IluminacaoSala.ritmo_jogador).
var ritmo: float = 1.0

# --- LAMPARINA ---
# Acha no chão antes do corredor da torre. Acende sozinha nas salas
# escuras e ilumina em volta (não é mais um cone). [F] cobre com a mão.
## Raio da luz da lamparina em pixels.
@export var raio_luz: float = 115.0
var tem_lamparina: bool = false
var coberta: bool = false
var _sala_escura: bool = false
var _energia_base: float = 1.1
var _tempo_chama: float = 0.0

var current_direction = "down"
var has_shield: bool = false

var pode_se_mover: bool = true
var in_chess_mode: bool = false
var is_my_turn_in_chess: bool = false
var pos_grid_do_player: Vector2i = Vector2i.ZERO
var grid_size: int = 32 # Ou o tamanho que você estiver usando
var xadrez_manager: Node = null
var movimentos_restantes: int = 0

func _ready():
	_montar_lamparina()

	# Conecta o shader de morte
	GameManager.player_died.connect(_on_morrer_animacao)

	# --- SISTEMA DE SPAWN ---
	# Lê o spawn point definido pela porta da cena anterior
	var spawn_name = GameManager.target_spawn_point
	if spawn_name != "":
		var spawn = get_tree().current_scene.find_child(spawn_name, true, false)
		if spawn:
			global_position = spawn.global_position
		else:
			push_warning("[Player] Spawn point '%s' não encontrado na cena!" % spawn_name)
		GameManager.target_spawn_point = "" # Reseta para não reusar

func _physics_process(delta):
	
	# Cobre também os diálogos: o GatilhoDialogo desliga 'pode_se_mover'
	# enquanto a timeline do Dialogic estiver na tela.
	if not pode_se_mover:
		velocity = Vector2.ZERO # Para o boneco imediatamente
		move_and_slide()        # Aplica a parada
		footstep_sound.stop()
		handle_animations(Vector2.ZERO)
		return

	# --- TRAVA DO XADREZ ---
	if in_chess_mode:
		_process_chess_input()
		return
	# ------------------------

	# MOVIMENTAÇÃO LIVRE NORMAL
	var input_direction = Input.get_vector("mv_left", "mv_right", "mv_up", "mv_down")
	var target_velocity = input_direction * max_speed * ritmo
	
	if input_direction.length() > 0:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
		if !footstep_sound.playing:
			footstep_sound.pitch_scale = randf_range(0.8, 1.2) * clampf(ritmo, 0.6, 1.2)
			footstep_sound.play()
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		footstep_sound.stop()
	
	move_and_slide()
	handle_animations(input_direction)
	
	# Checagem de colisão física (move_and_slide)
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var objeto = collision.get_collider()
		
		# Se encostar em algo que está no grupo das bailarinas
		if objeto.is_in_group("bailarina"):
			morrer_instantaneamente("Atropelado por uma bailarina!")


func _process(_delta):
	_processar_lamparina(_delta)

	# 'pode_se_mover' também bloqueia a coleta: sem isso, o mesmo 'E' que avança
	# a fala do Dialogic recolhia itens sem querer durante a conversa.
	if pode_se_mover and Input.is_action_just_pressed("interagir"):
		if has_node("Area_Coleta"):
			var areas = $Area_Coleta.get_overlapping_areas()
			for area in areas:
				if area.is_in_group("pickup_shield"):
					has_shield = true
					area.queue_free()
					break
					
	if pivot_escudo:
		if has_shield:
			pivot_escudo.visible = true
			pivot_escudo.look_at(get_global_mouse_position())
		else:
			pivot_escudo.visible = false

# ==========================================
#              LAMPARINA
# ==========================================

func _montar_lamparina() -> void:
	tem_lamparina = GameManager.tem_flag("lamparina")
	# A luz vira um círculo quente em volta do jogador
	lanterna.rotation = 0.0
	lanterna.scale = Vector2.ONE
	lanterna.position = Vector2(0, -4)
	lanterna.offset = Vector2.ZERO
	lanterna.texture = _textura_chama()
	lanterna.texture_scale = raio_luz * 2.0 / 256.0
	lanterna.color = Color(1.0, 0.78, 0.5)
	lanterna.energy = _energia_base
	if lanterna.has_node("sprite_lanterna"):
		lanterna.get_node("sprite_lanterna").visible = false
	_atualizar_luz()

func _textura_chama() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.55, Color(1, 1, 1, 0.55))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 256
	t.height = 256
	return t

func _processar_lamparina(delta: float) -> void:
	if tem_lamparina and _sala_escura and pode_se_mover 			and Input.is_action_just_pressed("toggle_lanterna"):
		coberta = not coberta
		som_lanterna.play()
		_atualizar_luz()
	# A chama tremula
	if lanterna.enabled:
		_tempo_chama += delta
		lanterna.energy = _energia_base * (0.88 + 0.08 * sin(_tempo_chama * 9.0) + 0.06 * randf())

## Chamado pela sala ao carregar.
func definir_escuridao(escura: bool) -> void:
	_sala_escura = escura
	coberta = false
	_atualizar_luz()

func pegar_lamparina() -> void:
	tem_lamparina = true
	GameManager.marcar_flag("lamparina")
	_atualizar_luz()

func _atualizar_luz() -> void:
	lanterna.enabled = tem_lamparina and _sala_escura and not coberta

## true se o ponto está dentro da luz da lamparina (usado pela filha e pelos vultos).
func esta_na_luz(ponto: Vector2) -> bool:
	return lanterna.enabled and ponto.distance_to(lanterna.global_position) <= raio_luz * 0.9

## Chamado pela sala ao carregar: passos mais lentos = animação e som mais lentos.
func definir_ritmo(r: float) -> void:
	ritmo = r
	animated_sprite.speed_scale = r
	footstep_sound.pitch_scale = clampf(r, 0.6, 1.2)

func handle_animations(input_direction: Vector2):
	if input_direction.length() > 0:
		if abs(input_direction.x) > abs(input_direction.y):
			current_direction = "side"
			animated_sprite.play("walk_side")
			animated_sprite.flip_h = (input_direction.x > 0)
		else:
			if input_direction.y > 0:
				current_direction = "down"
				animated_sprite.play("walk_down")
			else:
				current_direction = "up"
				animated_sprite.play("walk_up")
			animated_sprite.flip_h = false
	else:
		match current_direction:
			"down": animated_sprite.play("idle_down")
			"up": animated_sprite.play("idle_up")
			"side": animated_sprite.play("idle_side")

# ==========================================
#        SISTEMA DE COMBATE / STATUS
# ==========================================

func levar_dano(quantidade: int):
	GameManager.take_damage(quantidade)
	if som_dano:
		som_dano.pitch_scale = randf_range(0.9, 1.1)
		som_dano.play()
	
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate", Color.RED, 0.1)
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.1)

func receber_cura(quantidade: int):
	if som_cura:
		som_cura.pitch_scale = randf_range(1.0, 1.2)
		som_cura.play()
	GameManager.heal(quantidade)
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate", Color.GREEN, 0.1)
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.1)

func take_damage():
	levar_dano(1)

func consume_shield() -> void:
	has_shield = false
	if pivot_escudo:
		pivot_escudo.visible = false
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate", Color(0.3, 0.8, 2.0), 0.06)
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.15)


# ==========================================
#        SISTEMA DE XADREZ (NOVO)
# ==========================================

func iniciar_modo_xadrez(manager_node: Node, inicio_grid_x: int, inicio_grid_y: int):
	in_chess_mode = true
	xadrez_manager = manager_node
	
	if not xadrez_manager.player_turn_started.is_connected(iniciar_turno_jogador):
		xadrez_manager.player_turn_started.connect(iniciar_turno_jogador)
	
	pos_grid_do_player = Vector2i(inicio_grid_x, inicio_grid_y)
	# Usa o board_origin da primeira bailarina para calcular posição correta
	var origem := _get_board_origin()
	global_position = origem + Vector2(pos_grid_do_player.x * grid_size + grid_size / 2.0,
									  pos_grid_do_player.y * grid_size + grid_size / 2.0)
	velocity = Vector2.ZERO
	handle_animations(Vector2.ZERO)

## Retorna o board_origin da primeira bailarina na cena (ou Vector2.ZERO se não encontrar).
func _get_board_origin() -> Vector2:
	var b = get_tree().get_first_node_in_group("bailarina")
	if b and b.get("board_origin") != null:
		return b.board_origin
	return Vector2.ZERO

func iniciar_turno_jogador():
	movimentos_restantes = 1
	is_my_turn_in_chess = true

func _process_chess_input():
	if not is_my_turn_in_chess:
		return

	var direcao_movimento = Vector2i.ZERO
	
	if Input.is_action_just_pressed("mv_right"): direcao_movimento = Vector2i.RIGHT
	elif Input.is_action_just_pressed("mv_left"): direcao_movimento = Vector2i.LEFT
	elif Input.is_action_just_pressed("mv_up"): direcao_movimento = Vector2i.UP
	elif Input.is_action_just_pressed("mv_down"): direcao_movimento = Vector2i.DOWN

	if direcao_movimento != Vector2i.ZERO:
		tentar_mover_jogador(pos_grid_do_player + direcao_movimento)

func tentar_mover_jogador(nova_pos_grid: Vector2i):
	var diff_x = abs(nova_pos_grid.x - pos_grid_do_player.x)
	var diff_y = abs(nova_pos_grid.y - pos_grid_do_player.y)

	# REGRAS: Aceita reta ou diagonal (1 quadrado)
	var eh_diagonal = (diff_x == diff_y)
	var eh_reta = (diff_x == 0 or diff_y == 0)
	var moveu_um_quadrado = (diff_x <= 1 and diff_y <= 1)

	# Regra do tabuleiro 8x8 (0 a 7)
	var fora_dos_limites = nova_pos_grid.x < 0 or nova_pos_grid.x > 7 or nova_pos_grid.y < 0 or nova_pos_grid.y > 7

	# --- AJUSTE AQUI ---
	# Se estiver fora do grid, a gente só cancela o movimento em vez de matar!
	if fora_dos_limites:
		return # Sai da função sem tirar HP e sem gastar o turno

	# Se for um movimento maluco (tipo pular 3 casas), a gente também só ignora
	if (not eh_reta and not eh_diagonal) or not moveu_um_quadrado:
		return

	# O ÚNICO jeito de morrer agora é o cheque-mate (pisar na bailarina)
	if esta_em_cheque(nova_pos_grid):
		morrer_instantaneamente("Cheque-Mate!")
		return

	# Se tudo der certo, executa o movimento
	is_my_turn_in_chess = false 
	pos_grid_do_player = nova_pos_grid
	animar_movimento_xadrez(nova_pos_grid)

func animar_movimento_xadrez(nova_pos_grid: Vector2i):
	var origem := _get_board_origin()
	var nova_pos_visual = origem + Vector2(nova_pos_grid.x * grid_size + (grid_size / 2.0), nova_pos_grid.y * grid_size + (grid_size / 2.0))
	
	handle_animations((nova_pos_visual - global_position).normalized())
	
	var tween = create_tween()
	tween.tween_property(self, "global_position", nova_pos_visual, 0.2).set_trans(Tween.TRANS_SINE)
	
	await tween.finished
	handle_animations(Vector2.ZERO)

	# --- VERIFICAÇÃO DE VITÓRIA (LINHA DE CHEGADA) ---
	# Se a posição Y for 0, significa que você chegou na última linha!
	if nova_pos_grid.y <= 0:
		vencer_xadrez()
		return # Sai da função para não gastar movimentos ou passar o turno
	# ------------------------------------------------

	movimentos_restantes -= 1
	
	if movimentos_restantes > 0:
		is_my_turn_in_chess = true
	else:
		if xadrez_manager:
			xadrez_manager.player_finished_move()

# Função para limpar o estado de jogo e te libertar
func vencer_xadrez():
	in_chess_mode = false
	is_my_turn_in_chess = false
	
	# Chama o manager para fazer o fade-out da música
	if xadrez_manager and xadrez_manager.has_method("finalizar_encontro"):
		xadrez_manager.finalizar_encontro()
	
	GameManager.casas_ocupadas.clear()
	
	# Avisa o manager que o encontro acabou (opcional)
	if xadrez_manager:
		xadrez_manager.is_encounter_active = false
func morrer_instantaneamente(motivo: String):
	GameManager.take_damage(GameManager.max_hp)

# ==========================================
#        ANIMACAO DE MORTE (DISSOLVE)
# ==========================================

func _on_morrer_animacao() -> void:
	var mat = animated_sprite.material as ShaderMaterial
	if not mat or not mat.shader:
		return
	mat.set_shader_parameter("dissolve_progress", 0.0)

	var tween = create_tween()
	tween.tween_method(
		func(v: float): mat.set_shader_parameter("dissolve_progress", v),
		0.0, 1.0, 0.8
	).set_trans(Tween.TRANS_SINE)

func esta_em_cheque(pos_grid_alvo: Vector2i) -> bool:
	# Consulta direta no grid_pos das bailarinas — sem depender de layer de física
	for b in get_tree().get_nodes_in_group("bailarina"):
		if b.get("grid_pos") == pos_grid_alvo:
			return true
	return false

extends Enemy
class_name Boss # Adiciona pra o segundo boss herdar as caracteristicas desse

signal boss_defeated
signal lost_to_boss

@export var speed: float = 200.0
# o hp e max_hp agora vem da classe base
var movement_direction = 1

# fix: limites ampliados de 230 pra 465, o boss percorre ~80% da tela (1152px de largura)
const LEFT_WALL_BOUND_POS: float = -465.0
const RIGHT_WALL_BOUND_POS: float = 465.0

@onready var shooting_timer: Timer = %ShootingTimer
@onready var laser_scene = preload("res://Scenes/invader_shot.tscn")
@onready var beam_timer: Timer = %BeamTimer

# pontos de tiro onde o tiro do boss pode sair & onde sai o raio do stun
@onready var shooting_point_1: Node2D = %ShootingPoint1
@onready var shooting_point_2: Node2D = %ShootingPoint2
@onready var shooting_point_3: Node2D = %ShootingPoint3
@onready var shooting_point_4: Node2D = %ShootingPoint4
@onready var shooting_point_5: Node2D = %ShootingPoint5
var beam_scene = preload("res://Scenes/paralyze_beam.tscn")
# novo: usado pra repor os bunkers quando a boss fight comeca
var bunker_scene: PackedScene = preload("res://Scenes/bunker.tscn")

@onready var shooting_points: Array[Node2D]

# barra de vida do boss
@onready var stat_bar: StatBar = %StatBar

# controla se o boss pode atirar
var pode_atirar: bool
var pode_mover: bool
# fix: fica true enquanto o raio paralisante existe na tela
var soltando_raio: bool = false
var raio_atual: ParalyzeBeam = null

# fix: ajustes do raio no Inspector (o intervalo entre raios eh o wait_time do BeamTimer)
@export_group("Raio paralisante")
@export var velocidade_durante_raio: float = 0.0 # px/s, 0 = parado (speed eh a velocidade normal)
@export var tempo_aviso_raio: float = 0.9 # segundos piscando antes de disparar
@export var tempo_raio_ativo: float = 0.35 # segundos em que o raio da stun
@export_group("")

# fix: de -128 pra -61, pra barra de vida nao cobrir o topo do boss
const POSICAO_Y_FINAL: float = -61.0
const TEMPO_ENTRADA: float = 3.0

func _ready() -> void:
	super()
	# a barra de vida so aparece quando a luta comeca
	stat_bar.visible = false
	print("BOSS HP: ", str(hp))
	pode_atirar = false
	pode_mover = false
	shooting_points = [shooting_point_1, shooting_point_2, shooting_point_3, shooting_point_4, shooting_point_5]
	can_take_damage = false

	# se a cena tiver o InvaderSpawner, o boss espera o sinal 'game_won' pra aparecer
	# nas cenas so de boss (sem spawner) ele ja comeca a luta na hora
	var invader_spawner: InvaderSpawner = get_node_or_null("%InvaderSpawner")
	if invader_spawner:
		invader_spawner.game_won.connect(posicionar_boss)
	else:
		iniciar_luta()

func _process(delta: float) -> void:
	# O boss nao se move enquanto entra na tela nem enquanto estah stunnado
	# fix: tambem fica parado enquanto pisca (imunidade pos-stun)
	if not pode_mover or is_stunned or is_stun_immune:
		return

	# fix: durante o raio usa a velocidade propria dele
	var velocidade: float = velocidade_durante_raio if soltando_raio else speed
	if velocidade == 0.0:
		return

	global_position.x += velocidade * delta * movement_direction

	if position.x < LEFT_WALL_BOUND_POS or position.x > RIGHT_WALL_BOUND_POS:
		movement_direction *= -1
		# fix: nao deixa travar na borda quando a velocidade muda
		position.x = clamp(position.x, LEFT_WALL_BOUND_POS, RIGHT_WALL_BOUND_POS)

	# fix: se o boss andar durante o raio, o raio acompanha
	if raio_atual:
		raio_atual.global_position.x = shooting_point_3.global_position.x

func _on_shooting_timer_timeout() -> void:
	if pode_atirar:
		shooting_timer.start()
		# Stunnado: nao atira, mas o timer segue rodando pra ele voltar a atirar depois
		if is_stunned:
			return
		var random_point = shooting_points.pick_random()
		var laser = laser_scene.instantiate()
		# TODO: consertar posicao e escala do laser
		# laser.top_level = true
		laser.position = random_point.position
		# sobreescrever escala do laser
		laser.scale = Vector2(0.5, 0.5)
		add_child(laser)
		# som do tiro do boss, o mesmo dos invaders
		AudioManager.play_enemy_laser_audio()

func posicionar_boss() -> void:
	# novo: arena restaurada na entrada do boss (adiado por causa da fisica)
	restaurar_fase.call_deferred()
	var tween := create_tween()
	tween.tween_property(self, "global_position:y", POSICAO_Y_FINAL, TEMPO_ENTRADA) \
		.set_trans(Tween.TRANS_SINE) \
		.set_ease(Tween.EASE_OUT)
	await tween.finished
	iniciar_luta()

# deixa a fase pronta pra boss fight: bunkers inteiros e vida cheia
func restaurar_fase() -> void:
	# troca cada bunker da cena por um inteiro, no mesmo lugar
	for filho in get_parent().get_children():
		if filho.scene_file_path == bunker_scene.resource_path:
			var novo = bunker_scene.instantiate()
			novo.transform = filho.transform
			filho.add_sibling(novo)
			filho.queue_free()

	# quem cuida da vida eh o LifeManager, a HUD se atualiza pelo sinal dele
	var life_manager: LifeManager = get_node_or_null("%LifeManager")
	if life_manager:
		life_manager.restaurar_vida()

# Libera o boss pra lutar: mover, atirar, tomar dano e mostrar a barra de vida
func iniciar_luta() -> void:
	pode_mover = true
	pode_atirar = true
	shooting_timer.start()
	can_take_damage = true
	stat_bar.visible = true

# Novamente: on_area_entered se torna da classe base
# Metodo herdado da classe base muda barra de vida baseado no dano recebido
func take_hit(damage: int) -> void:
	# som do boss tomando dano, so quando o tiro vale
	if can_take_damage and hp > 0:
		AudioManager.play_boss_hit_audio()
	super(damage)
	stat_bar.update_bar(hp,float(max_hp))
	print("BOSS HP: ", str(hp))

# No boss, o override gira em torno da barra de vida
# Metodo herdado da classe base retira personagem e barra de vida da tela
func die() -> void:
	stat_bar.queue_free()
	# Ao morrer, o boss solta o seu chip do poder
	drop_chip()
	super()
	boss_defeated.emit()

# Esse metodo sofrerah override nos proximos bosses
func drop_chip() -> void:
	if not GameState.has_shock_chip:
		GameState.has_shock_chip = true
		print ("Você obteve o Chip do Choque!")

# Coloca a cena do raio saindo do boss como filho
func _on_beam_timer_timeout() -> void: #aura
	# Stunnado ou ainda entrando na tela: nao solta o raio
	if pode_atirar and not is_stunned:
		var beam = beam_scene.instantiate() as ParalyzeBeam
		beam.global_position = shooting_point_3.global_position
		# fix: aplica os tempos do Inspector e marca que o raio esta ativo
		beam.telegraph_time = tempo_aviso_raio
		beam.active_time = tempo_raio_ativo
		soltando_raio = true
		raio_atual = beam
		beam.tree_exited.connect(_on_beam_ended)
		get_tree().root.get_node("main").add_child(beam)
		# som do choque do boss
		AudioManager.play_boss_choque_audio()

# fix: volta pra velocidade normal quando o raio sai da cena
func _on_beam_ended() -> void:
	soltando_raio = false
	raio_atual = null

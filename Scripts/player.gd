extends Area2D

class_name Player

signal player_destroyed

# Fix: ao jogar, e perder, notei que o player morria pq os invaders ainda atiravam
# entao deixei ele invencivel ao renascer
@export var spawn_invencible_time: float = 2.0
var is_invencible: bool = false

# fix: tempo extra de espera entre a animacao de morte e o respawn (antes era 1s fixo)
@export var respawn_delay: float = 0.3

@export var speed: float = 400.0
var direction: Vector2 = Vector2.ZERO

# fix: distancia minima do centro da nave ate a borda (antes 130, agora meia nave)
@export var margem_lateral: float = 65.0

@onready var collision_rect: CollisionShape2D = $CollisionShape2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var stun_duration: float = 2.2 # Duracao base do stun
var is_stunned: bool = false
var is_dead: bool = false # Para impedir que o player atire enquanto morre
@onready var stun_timer: Timer = $StunTimer
@onready var sprite_2d: Sprite2D = $Sprite2D
var original_color: Color

var bounding_size_x
var start_bound
var end_bound
# var stunTime:=0.0

func _ready() -> void:
	# obter o tamanho horizontal da collision shape
	bounding_size_x = collision_rect.shape.get_rect().size.x
	
	# obter a posicao da extremidade esquerda e direita da tela
	var rect = get_viewport().get_visible_rect()
	var camera = get_viewport().get_camera_2d()
	var camera_position = camera.position
	start_bound = (camera_position.x - rect.size.x) / 2
	end_bound = (camera_position.x + rect.size.x) / 2
	original_color = sprite_2d.self_modulate # Le a cor original do player para mudar depois do stun
	start_invencible()
	add_to_group("player") # Isso ajuda o boss a mirar no player muahahaha

# Funcao auxiliar pra bloquear o tiro
func can_act() -> bool:
	return not is_stunned and not is_dead

func start_invencible() -> void:
	# Aqui colocamos um efeito orochinho, adaptado do paralyzbeam, para indicar
	# que o player esta invencivel 
	is_invencible = true
	var blink = create_tween().set_loops(max(1, int(spawn_invencible_time/0.2)))
	blink.tween_property(sprite_2d,"modulate:a", 0.2, 0.1)
	blink.tween_property(sprite_2d,"modulate:a", 1.0, 0.1)
	get_tree().create_timer(spawn_invencible_time).timeout.connect(_on_invencible_ended)

func _on_invencible_ended() -> void:
	is_invencible = false
	
func _process(delta: float) -> void:
	# Pro player nao se mover durante o stun, o if checa se o efeito eh true
	# e libera os controles apos o timeout 
	if is_stunned:
		return
	var input = Input.get_axis("move_left", "move_right")

	if input > 0:
		direction = Vector2.RIGHT
	elif input < 0:
		direction = Vector2.LEFT
	else:
		direction = Vector2.ZERO
	
	var delta_movement = speed * delta * direction.x
	
	# se ao aplicar o movimento, a nava sairia do limite da tela, nao faca nada
	# fix: o limite usa a margem_lateral pra chegar nos invaders dos cantos
	if (
		position.x + delta_movement < start_bound + margem_lateral ||
		position.x + delta_movement > end_bound - margem_lateral
	):
		return
	
	position.x += delta_movement
	
func on_player_destroyed():
	# Verifica se o player morreu ou estah invencivel para nao morrer de novo
	# na animacao de destroy
	if is_dead or is_invencible: 
		return
	is_dead = true
	speed = 0
	animation_player.play("destroy")
	# som da nave sendo atingida
	AudioManager.play_player_hit_audio()

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "destroy":
		await get_tree().create_timer(respawn_delay).timeout
		player_destroyed.emit()
		queue_free()

# Paralisa o player pelo tempo colocado na variavel 
# e muda a sua cor. O if verifica se estah stunnado
# pra impedir que outro raio resete o stun
func stun(duration: float = stun_duration) -> void:
	if is_stunned: 
		return
	is_stunned = true
	sprite_2d.self_modulate = Color(0.769, 0.82, 0.0, 1.0)
	stun_timer.start(duration)
	
# Quando o stun acaba, is_stunned = false e o player volta a cor original 
func _on_stun_timer_timeout() -> void:
	is_stunned = false
	sprite_2d.self_modulate = original_color


	

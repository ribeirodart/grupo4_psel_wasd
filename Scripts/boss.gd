extends Area2D

@export var speed: float = 200.0
@export var hp: int = 100
const MAX_HP: float = 100.0

var movement_direction = 1

const LEFT_WALL_BOUND_POS: float = -230.0
const RIGHT_WALL_BOUND_POS: float = 230.0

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

@onready var shooting_points: Array[Node2D]

@onready var stat_bar: StatBar = %StatBar



func _ready() -> void:
	print("BOSS HP: ", str(hp))

func _process(delta: float) -> void:
	global_position.x += speed * delta * movement_direction
	# Tentei fazer com que o boss nao fique tao travado no movimento
	# Ao chegar em um ponto menor que a borda, ele inverte a posicao
	if position.x < LEFT_WALL_BOUND_POS:
		movement_direction *= -1
		
	if position.x > RIGHT_WALL_BOUND_POS:
		movement_direction *= -1
		
	shooting_points = [shooting_point_1, shooting_point_2, shooting_point_3, shooting_point_4, shooting_point_5]

func _on_shooting_timer_timeout() -> void:
	shooting_timer.start()
	var random_point = shooting_points.pick_random()
	var laser = laser_scene.instantiate()
	# TODO: consertar posicao e escala do laser
	# laser.top_level = true
	laser.position = random_point.position
	# sobreescrever escala do laser
	laser.scale = Vector2(0.5, 0.5)
	add_child(laser)
	

func _on_area_entered(area: Area2D) -> void:
	if area is Laser:
		stat_bar.update_bar(hp - 20, MAX_HP)
		area.queue_free()
		print("BOSS HP: ", str(hp))
		hp -= 20
		if hp == 0:
			queue_free()
			stat_bar.queue_free()

# Coloca a cena do raio saindo do boss como filho
func _on_beam_timer_timeout() -> void: #aura
	var beam = beam_scene.instantiate() as ParalyzeBeam
	beam.global_position = shooting_point_3.global_position
	get_tree().root.get_node("main").add_child(beam)

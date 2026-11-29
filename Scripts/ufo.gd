extends Enemy

class_name Ufo

@export var speed: int = 200
@onready var sprite_2d: Sprite2D = $Sprite2D

@onready var shooting_point: Node2D = $ShootingPoint
var explosion_texture = preload("res://Assets/Ufo/Ufo-explosion.png")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	add_to_group("ufos") 	

func _process(delta: float) -> void:
	position.x -= delta * speed

# remover o ufo da tela quando ele sair da tela
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

# Substituindo o _on_area_entered por um metodo da classe base
# Ele traz o metodo die agora pondo a animacao de explosao do ufo
# e fazendo ele morrer de vez. Como a fase é rapida, pensei nao haver
# necessidade dele renascer
func die() -> void:
	shooting_point.queue_free()
	speed = 0
	sprite_2d.texture = explosion_texture
	await get_tree().create_timer(1.5).timeout
	queue_free()
		
		
		
		

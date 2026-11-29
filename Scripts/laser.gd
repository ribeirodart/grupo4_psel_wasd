extends Area2D

class_name Laser

@export var speed: float = 700.0
@export var damage: int = 20 # Colocar o valor aqui para mudar em caso de override do tiro

func _process(delta: float) -> void:
	position.y -= delta * speed

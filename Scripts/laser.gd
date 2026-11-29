extends Area2D

class_name Laser

@export var speed: float = 700.0
@export var damage: int = 20 # Colocar o valor aqui para mudar em caso de override do tiro
var is_shock: bool = false
@export var shock_stun_time: float = 0.8 # Define o tempo de stun causado pelo chip do choque

func _ready() -> void:
	if is_shock:
		modulate = Color(0.769, 0.82, 0.0, 1.0) # Muda a cor do tiro para sinalizar a arma do choque

func _process(delta: float) -> void:
	position.y -= delta * speed

extends Area2D

class_name ParalyzeBeam

@export var telegraph_time: float = 0.9
@export var active_time: float = 0.35

@onready var visual: ColorRect = $Visual
@onready var telegraph_timer: Timer = $TelegraphTimer
@onready var active_timer: Timer = $ActiveTimer

# Efeito Orochinho (pisca)
var blink_tween: Tween

# Eh setado o ready que contem onde o raio do boss aparecerah na cena
func _ready() -> void:
	monitoring = false # monitoring eh setado false pra o aviso nao dar stun no player
	visual.color = Color(0.769, 0.82, 0.0, 0.35)
	blink_tween = create_tween().set_loops()
	blink_tween.tween_property(visual, "modulate:a",0.2,0.12)
	blink_tween.tween_property(visual, "modulate:a",1.0,0.12)
	telegraph_timer.start(telegraph_time) # Depois de aparecer, ele inicia o raio

func _process(delta: float) -> void:
	pass

# O efeito orochinho eh parado e o raio aparece na cena
func _on_telegraph_timer_timeout() -> void:
	blink_tween.kill()
	visual.modulate.a = 1.0
	visual.color = Color(1.0,1.0,0.5,0.95)
	monitoring = true
	active_timer.start(active_time)

# Tira o raio da cena
func _on_active_timer_timeout() -> void:
	queue_free()

# Se o raio atingir o player, ele aplica o stun
func _on_area_entered(area: Area2D) -> void:
	if area is Player:
		area.stun()

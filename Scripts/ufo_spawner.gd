extends Node2D

@export var invader_spawner: InvaderSpawner
@onready var spawn_timer: SpawnTimer = $SpawnTimer
var ufo_scene: PackedScene = preload("res://Scenes/ufo.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawn_timer.setup_timer()
	invader_spawner.game_won.connect(on_game_won)


# spawnar o ufo
func _on_spawn_timer_timeout() -> void:
	var ufo = ufo_scene.instantiate()
	ufo.global_position = position
	get_tree().root.add_child(ufo)
	
# Fix: retira o ufo do campo apos o triunfo, alem de por a animacao agora que
# ufo eh da classe Enemy
func on_game_won() -> void:
	spawn_timer.stop()
	get_tree().call_group("ufos", "die")

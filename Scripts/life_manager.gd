extends Node

class_name LifeManager

signal life_lost(lives_left: int)
# avisa a HUD que a vida voltou pro maximo
signal vida_restaurada(lives_total: int)

const VIDA_MAXIMA: int = 3

@export var lives = 3

@onready var player: Player = %Player
var player_scene = preload("res://Scenes/player.tscn")

func _ready() -> void:
	player.player_destroyed.connect(on_player_destroyed)
	
func on_player_destroyed():
	lives -= 1
	life_lost.emit(lives)
	# som de quando acaba a ultima vida
	if lives == 0:
		AudioManager.play_player_death_audio()
	if lives != 0:
		player = player_scene.instantiate() as Player
		# posicionar o jogador na posicao inicial dele
		player.global_position = Vector2(0, 302)
		# reconectar o jogador ao sinal de destruicao
		player.player_destroyed.connect(on_player_destroyed)
		# inserir o jogador na arvore
		get_tree().root.get_node("main").add_child(player)
		

# se a vida estiver entre 0 e 2, volta pra 3
func restaurar_vida() -> void:
	if lives < 0 or lives >= VIDA_MAXIMA:
		return
	# com 0 vidas nao tem mais nave na tela, entao precisa criar outra
	var sem_nave: bool = lives == 0
	lives = VIDA_MAXIMA
	if sem_nave:
		player = player_scene.instantiate() as Player
		player.global_position = Vector2(0, 302)
		player.player_destroyed.connect(on_player_destroyed)
		get_tree().root.get_node("main").add_child(player)
	vida_restaurada.emit(lives)

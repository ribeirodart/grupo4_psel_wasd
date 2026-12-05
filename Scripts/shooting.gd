extends Node2D

# referencia pra cena do laser
@export var laser_scene: PackedScene

# controle para determinar se o jogador pode atirar
var can_player_shoot: bool = true

# processa input do jogador
func _input(_event: InputEvent) -> void:
	# Adicionei um get_parent que verifica se player nao estah stunnado e se nao estah morto (fix), funcao can_act, antes de deixar atirar
	if Input.is_action_just_pressed("shoot") and can_player_shoot and (get_parent() as Player).can_act():
		can_player_shoot = false
		
		# instanciar o laser
		var laser = laser_scene.instantiate() as Laser
		# adiciona laser da arma do choque
		laser.is_shock = GameState.has_shock_chip
		# setar a posicao inicial do laser
		laser.global_position = get_parent().global_position - Vector2(0, 20)
		# adicionar o laser a arvore do jogo
		get_tree().root.get_node("main").add_child(laser)
		# som do tiro da nave
		AudioManager.play_player_laser_audio()
		laser.tree_exited.connect(on_laser_destroyed)


func on_laser_destroyed() -> void:
	can_player_shoot = true

extends Boss
class_name Boss2

# Puxa a cena da bomba
var bomb_scene = preload("res://Scenes/bomb.tscn")

# Como ele herda tudo no Boss 1, eh so dar override no especial do boss
func _on_beam_timer_timeout() -> void: #ex aura
	# Stunnado ou ainda entrando na tela: nao solta bomba
	if not pode_atirar or is_stunned:
		return
	# Dispara as bombas em pontos aleatorios
	var bomb = bomb_scene.instantiate() as Bomb
	bomb.global_position = shooting_points.pick_random().global_position 
	get_tree().root.get_node("main").add_child(bomb)
	
func drop_chip() -> void:
	if not GameState.has_bomb_chip:
		GameState.has_bomb_chip = true
		print ("Você obteve o Chip do Circuito!")
	

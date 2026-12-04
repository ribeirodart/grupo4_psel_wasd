extends "res://Scripts/start_screen.gd"

# Entrada de teste: menu -> fase 1 (so 1 invader) -> Boss 1
# Herda tudo do start_screen do Daniel e so troca pra onde o botao Jogar leva,
# assim a start_screen.tscn original continua intacta

const FASE_DEMO: String = "res://Scenes/fase1.tscn"

func load_game() -> void:
	get_tree().change_scene_to_file(FASE_DEMO)

extends CanvasLayer

var life_texture = preload("res://Assets/Player/Player.png")
@onready var lives_ui_container: HBoxContainer = %HBoxContainer
@onready var points_label: Label = %Points

@onready var points_counter = %PointsCounter
@onready var life_manager: LifeManager = %LifeManager
@onready var boss: Enemy = %Boss
@onready var invader_spawner: InvaderSpawner = %InvaderSpawner

@onready var game_over_label: Label = %GameOverLabel
@onready var game_over_button: Button = %GameOverButton

@onready var game_over_container: CenterContainer = %GameOverContainer

# fix: pra reiniciar do comeco depois de uma vitoria
var venceu: bool = false


func _ready() -> void:
	points_label.text = "PONTOS: 0"
	# fix: ao voltar direto no boss, mantem os pontos feitos nos invaders
	if GameState.reiniciar_no_boss:
		points_counter.points = GameState.pontos_no_boss
		points_label.text = "PONTOS: " + str(GameState.pontos_no_boss)
	points_counter.on_points_increased.connect(points_increased)
	invader_spawner.game_lost.connect(on_game_lost)
	# TODO: implementar boss_defeated_player
	#boss.game_lost.connect(on_game_lost)
	boss.boss_defeated.connect(on_game_won)
	game_over_button.pressed.connect(on_restart_button_pressed)
	life_manager.life_lost.connect(on_life_lost)
	life_manager.vida_restaurada.connect(on_vida_restaurada)
	
	for i in range(life_manager.lives):
		var life_texture_rect = TextureRect.new()
		life_texture_rect.expand_mode = TextureRect.EXPAND_KEEP_SIZE
		life_texture_rect.custom_minimum_size = Vector2(40, 25)
		life_texture_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		life_texture_rect.texture = life_texture
		lives_ui_container.add_child(life_texture_rect)
	
func points_increased(points: int) -> void:
	points_label.text = "PONTOS: " + str(points)

func on_game_lost():
	game_over_container.visible = true
	
func on_game_won():
	venceu = true
	game_over_label.text = "Você Venceu!"
	game_over_label.add_theme_color_override("font_color", Color.GREEN)
	game_over_container.visible = true


func on_restart_button_pressed():
	# fix: game over com todos os invaders mortos = estava no boss, volta direto nele
	# o reload da cena ja restaura os bunkers e as vidas
	GameState.reiniciar_no_boss = not venceu and invader_spawner.invader_destroyed_count >= invader_spawner.invader_total_count
	GameState.pontos_no_boss = points_counter.points
	get_tree().reload_current_scene()
	
func on_life_lost(lives_left: int) -> void:
	if lives_left != 0:
		var life_texture_rect = lives_ui_container.get_child(lives_left)
		life_texture_rect.queue_free()
	else:
		# fix: ao zerar as vidas, tira tambem o ultimo icone antes do game over
		if lives_ui_container.get_child_count() > 0:
			lives_ui_container.get_child(0).queue_free()
		on_game_lost()
		
		
		
		
		
		
		
		
		
	

# refaz os icones de vida e tira o game over caso ele ja tenha aparecido
func on_vida_restaurada(lives_total: int) -> void:
	for icone in lives_ui_container.get_children():
		lives_ui_container.remove_child(icone)
		icone.queue_free()
	for i in range(lives_total):
		var life_texture_rect = TextureRect.new()
		life_texture_rect.expand_mode = TextureRect.EXPAND_KEEP_SIZE
		life_texture_rect.custom_minimum_size = Vector2(40, 25)
		life_texture_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		life_texture_rect.texture = life_texture
		lives_ui_container.add_child(life_texture_rect)
	if not venceu:
		game_over_container.visible = false

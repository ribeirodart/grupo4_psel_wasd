extends Enemy
class_name Bomb

# Atributos de queda e dano de explosao
@export var fall_speed: float = 100.0
@export var explosion_damage: int = 20
@export var hover_time: float = 0.6 # Bomba flutua por um tempo podendo machucar o boss ao detonar com tiro
@export var chase_speed: float = 60.0 # Velocidade com que a bomba vai ate o player

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var explosion_area: Area2D = $ExplosionArea

# Herda os atributos da classe base
func _ready() -> void:
	super()


# Define a queda e o efeito de stun
func _process(delta: float) -> void:
	if is_stunned: # Por enquanto, apenas adicionando efeito para depois setar a mecanica
		return
	if hover_time > 0:
		hover_time -= delta
		return
	position.y += fall_speed*delta
	var target = get_tree().get_first_node_in_group("player")
	if target: # A bomba persegue o player
		global_position.x = move_toward(global_position.x,target.global_position.x, chase_speed * delta)

# Override na morte transforma inimigo em uma bomba
func die() -> void:
	hp = 0 # A bomba nao tem vida porque so explode
	set_process(false) # Quando ta explodindo para o process de cair
	set_deferred("monitoring", false) # Desliga a colisao quando explode
	for area in explosion_area.get_overlapping_areas(): # Percorre os array de inimigos que tao no raio da explosao
		if area is Enemy:
			area.take_hit(explosion_damage) # Se adapta ao dano do inimigo, mesmo que esse tenha override
											# Alem de ser importante pra fase final
		elif area is Player: # Se o player estoura a bomba com a arma cedo demais ele morre
			area.on_player_destroyed()
	# Cria efeito de explosao
	var boom = create_tween()
	boom.tween_property(sprite_2d, "scale", sprite_2d.scale * 3, 0.15)
	boom.parallel().tween_property(sprite_2d, "modulate:a", 0.0,0.15) # efeito da bomba explodir e sumir depois
	boom.finished.connect(queue_free)
	
# Se a bomba atingir o player, da hit kill
# Se nao, usa o metodo da classe base	
func _on_area_entered(area: Area2D) -> void:
	if area is Player:
		area.on_player_destroyed()
		die()
		return
	super(area)

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()

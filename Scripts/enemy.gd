extends Area2D
# Classe base herdada pelos bosses e inimigos a partir da segunda fase
class_name Enemy

@export var max_hp: int = 1
@export var stun_immunity_time: float = 1.5
@onready var stun_sprite: CanvasItem = get_node_or_null("Sprite2D")

var hp: int
# determina se o inimigo pode sofrer dano (por exemplo, quando estiver descendo pra tela)
var can_take_damage: bool
var is_stunned: bool = false
var is_stun_immune: bool = false

func _ready() -> void:
	hp = max_hp
	can_take_damage = true

# Remove o personagem da cena
func die() -> void:
	queue_free()

# Prezando pelo clean code, temos aqui o metodo de tomar dano
func take_hit(damage: int) -> void:
	if not can_take_damage:
		return

	# Ignora dano extra caso o inimigo ja tenha morrido
	if hp <= 0:
		return
	# O metodo em si, com uma vida normal, desconta o dano do tiro do hp
	hp -= damage
	# Se a vida chega a zero ou menos que isso, o personagem morre
	if hp <= 0:
		die()

func _on_area_entered(area: Area2D) -> void:
	if not can_take_damage:
		return

	if area is Laser:
		# guarda os dados do tiro antes de apagar ele
		var shock: bool = area.is_shock
		var shock_time: float = area.shock_stun_time
		area.queue_free()
		take_hit(area.damage)
		# Se houver shock no laser, o inimigo eh stunnado
		if shock:
			stun(shock_time)

func stun(duration: float) -> void:
	# Garante que o efeito nao se duplique caso o inimigo tenha morrido ou ja esteja stunnado
	if is_stunned or is_stun_immune or hp <= 0:
		return
	# Ao ser pego, o inimigo fica stunnado e muda de cor
	is_stunned = true
	if stun_sprite:
		stun_sprite.modulate = Color(0.769, 0.82, 0.0, 1.0)
	# Inicia a contagem do stun
	get_tree().create_timer(duration).timeout.connect(_on_stun_ended)

func _on_stun_immunity_ended() -> void:
	# Remove a imunidade ao raio
	is_stun_immune = false

func _on_stun_ended() -> void:
	# Remove o stun e da imunidade ao inimigo
	is_stunned = false
	if stun_sprite:
		# Adicionei um efeito orochinho pra indicar que o inimigo ta
		# imune a paralisia
		var blink = create_tween().set_loops(max(1, int(stun_immunity_time/0.2)))
		blink.tween_property(stun_sprite,"modulate:a", 0.2, 0.1)
		blink.tween_property(stun_sprite,"modulate:a", 1.0, 0.1)
		stun_sprite.modulate = Color.WHITE
	is_stun_immune = true
	get_tree().create_timer(stun_immunity_time).timeout.connect(_on_stun_immunity_ended)

extends Area2D
# Classe base herdada pelos bosses e inimigos a partir da segunda fase
class_name Enemy

@export var max_hp: int = 1
var hp: int
# determina se o inimigo pode sofrer dano (por exemplo, quando estiver descendo pra tela)
var can_take_damage: bool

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
		area.queue_free()
		take_hit(area.damage)
			

		

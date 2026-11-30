extends Area2D
# Classe base herdada pelos bosses e inimigos a partir da segunda fase
class_name Enemy

@export var max_hp: int = 1
var hp: int

func _ready() -> void:
	hp = max_hp
	
# Remove o personagem da cena
func die() -> void:
	queue_free()
# Prezando pelo clean code, temos aqui o metodo de tomar dano
func take_hit(damage: int) -> void:
	# Ignora dano extra caso o inimigo ja tenha morrido
	if hp <= 0:
		return
	# O metodo em si, com uma vida normal, desconta o dano do tiro do hp
	hp -= damage
	# Se a vida chega a zero ou menos que isso, o personagem morre
	if hp <= 0:
		die()

func _on_area_entered(area: Area2D) -> void:
	if area is Laser:
		area.queue_free()
		take_hit(area.damage)
		

		

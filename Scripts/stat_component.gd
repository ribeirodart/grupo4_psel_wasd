extends Node2D

@export var health_bar: StatBar

# TODO: vem de um sistema de atributos que ainda nao existe no jogo.
# Por enquanto o componente nao eh usado por nenhuma cena (o boss usa o StatBar direto)
var attributes
 
func _ready():
	if get_parent():
		attributes = get_parent().attribute
 
	if health_bar:
		health_bar.update_bar(get_parent().health, attributes.get_total_life())
 
func update_health_bar(current, max_health):
	if health_bar:
		health_bar.update_bar(current, max_health)
		get_parent().health = current
 
func _physics_process(delta):
	var new_hp = min(
		get_parent().health + attributes.life_regen * delta,
		attributes.get_total_life()
	)
	if new_hp != get_parent().health and not health_bar.back_tween.is_running():
		get_parent().health = new_hp
		if health_bar:
			health_bar.update_bar(new_hp, attributes.get_total_life())

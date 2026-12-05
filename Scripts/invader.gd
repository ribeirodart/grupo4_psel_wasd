extends Enemy

class_name Invader

signal invader_destroyed(points: int)

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var config: Resource

func _ready() -> void:
	super() # Serve pra puxar os atributos da classe base e nao apenas os ja existentes
	sprite_2d.texture = config.sprite
	animation_player.play(config.animation_name)

# O _on_area_entered agora vem da classe base

# Toca a animacao de destruir quando hp <= 0 e ativa o metodo seguinte
func die () -> void:
	animation_player.play("destroy")
	# som do alien morrendo
	AudioManager.play_invader_death_audio()
	
# remover o alien do jogo depois de tocar a animacao de destruir
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "destroy":
		invader_destroyed.emit(config.points)
		queue_free()
		

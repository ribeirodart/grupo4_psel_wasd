extends Node

# código para o gerente de áudio do jogo
# simples mas funcional
# como usar: crie uma cena 'AudioManager' e insira os áudios no jogo como filhos 'AudioStreamPlayer2D'

# adicione o nó AudioManager ao jogo e em cada script invoque os métodos do AudioManager
# exemplo: if Input.is_action_just_pressed("shoot"):
#		$AudioManager.play_player_laser_audio()

func play_boss_choque_audio():
	$BossChoque.play()
	
func play_boss_hit_audio():
	$BossHit.play()
	
func play_enemy_laser_audio():
	$EnemyLaser.play()

func play_invader_death_audio():
	$InvaderDeath.play()
	
func play_player_death_audio():
	$PlayerDeath.play()
	
func play_player_hit_audio():
	$PlayerHit.play()

func play_player_laser_audio():
	$PlayerLaser.play()

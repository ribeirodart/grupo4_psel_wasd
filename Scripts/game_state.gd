# Aqui os chips de habilidades serao guardados
extends Node

var has_shock_chip: bool = false
var has_bomb_chip: bool = false

# fix: lembra, entre reloads da cena, se o game over foi na boss fight
var reiniciar_no_boss: bool = false
var pontos_no_boss: int = 0

extends Node2D

# intro estilo historia em quadrinhos: cada filho de "Paginas" eh uma pagina
# e cada Sprite2D dentro dela eh um quadro, na ordem da arvore (seta direita, espaco ou clique avanca)

const PROXIMA_CENA: String = "res://Scenes/fase1.tscn"
# tamanho base do jogo, usado pra centralizar em janelas maiores
const TAMANHO_BASE: Vector2 = Vector2(1152, 648)

# o quadro novo sobe essa distancia enquanto aparece
@export var distancia_subida: float = 40.0
@export var tempo_subida: float = 0.25

@onready var paginas: Node2D = $Paginas

var quadros: Array[Node] = []
var quadro_atual: int = 0
var animacao: Tween
# pra nao trocar de cena duas vezes se apertar rapido
var saindo: bool = false

func _ready() -> void:
	position = (get_viewport_rect().size - TAMANHO_BASE) / 2
	for pagina in paginas.get_children():
		quadros.append_array(pagina.get_children())
	mostrar_quadro()

func _unhandled_input(event: InputEvent) -> void:
	var clicou: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	# move_right eh a mesma seta que move a nave, ja vai acostumando
	if clicou or event.is_action_pressed("move_right") or event.is_action_pressed("ui_accept") or event.is_action_pressed("shoot"):
		avancar()

# vai pro proximo quadro, e depois do ultimo comeca a fase
func avancar() -> void:
	if saindo:
		return
	quadro_atual += 1
	if quadro_atual >= quadros.size():
		saindo = true
		get_tree().change_scene_to_file(PROXIMA_CENA)
		return
	mostrar_quadro()

func mostrar_quadro() -> void:
	# se apertar antes da animacao acabar, os anteriores ja vao pro lugar
	if animacao:
		animacao.kill()
	var pagina_atual = quadros[quadro_atual].get_parent()
	for i in quadros.size():
		var quadro = quadros[i]
		# so aparece quem eh da pagina atual e ja foi liberado
		quadro.visible = i <= quadro_atual and quadro.get_parent() == pagina_atual
		quadro.position.y = 0
		quadro.modulate.a = 1.0

	var novo = quadros[quadro_atual]
	novo.position.y = distancia_subida
	novo.modulate.a = 0.0
	animacao = create_tween().set_parallel()
	animacao.tween_property(novo, "position:y", 0.0, tempo_subida)
	animacao.tween_property(novo, "modulate:a", 1.0, tempo_subida)

extends Node2D

@export_group("Configuración de zona")

@export var propietario: Card.Propietario = Card.Propietario.ARRIBA

@export_group("Colores")

@export var color_base: Color = Color("C86BC7")
@export var color_ayuda: Color = Color("FFE681")
@export var color_invalido: Color = Color("FF6B60")
@onready var es_batalla_boss: bool = get_parent().get_parent() is BossBattle
@onready var marco: Panel = $MarcoDropeo
@onready var animador: AnimationPlayer = $MarcoDropeo/AnimationPlayer

var estilo: StyleBoxFlat


func _ready() -> void:
	adaptar_a_colision()
	
	marco.modulate.a = 0.0

	estilo = marco.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	marco.add_theme_stylebox_override("panel", estilo)

	cambiar_color(color_base)

	Events.card_drag_started.connect(_al_arrastrar_carta)
	Events.card_drag_ended.connect(_al_soltar_carta)

	Events.card_aim_started.connect(mostrar_zona)
	Events.card_aim_ended.connect(ocultar_zona)


func _al_arrastrar_carta(carta: CardUI) -> void:
	if carta.card.is_single_targeted() and not es_batalla_boss:
		return

	mostrar_zona(carta)


func _al_soltar_carta(carta: CardUI) -> void:
	if carta.card.is_single_targeted() and not es_batalla_boss:
		return

	ocultar_zona(carta)


func mostrar_zona(ui: CardUI) -> void:
	var carta := ui.card
	var es_ayuda := carta.dueno != propietario

	var coste_total := carta.cost

	if es_ayuda:
		coste_total += carta.costeExtra

	if ui.char_stats.mana < coste_total:
		cambiar_color(color_invalido)
	elif es_ayuda:
		cambiar_color(color_ayuda)
	else:
		cambiar_color(color_base)

	animador.play("aparecer")


func ocultar_zona(_carta: CardUI) -> void:
	animador.play("desaparecer")


func cambiar_color(color: Color) -> void:
	estilo.border_color = color
	estilo.bg_color = Color(color, 0.12)

func adaptar_a_colision() -> void:
	var colision := get_parent().get_node("CollisionShape2D") as CollisionShape2D
	var forma := colision.shape as RectangleShape2D

	var margen := Vector2(2, 2)

	marco.size = forma.size - margen * 2

	marco.pivot_offset = marco.size / 2

	position = colision.position - marco.size / 2

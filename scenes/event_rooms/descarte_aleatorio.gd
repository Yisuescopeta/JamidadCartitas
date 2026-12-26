extends EventRoom

const COSTE_VIDA := 3

@onready var titulo: Label = $HBoxContainer/VBoxContainer/Label
@onready var cambiar_button: Button = $HBoxContainer/VBoxContainer/CambiarButton
@onready var descartar_button: EventRoomButton = $HBoxContainer/VBoxContainer/DescartarButton

@onready var contenedor_carta: HBoxContainer = $HBoxContainer/VBoxContainerCarta
@onready var carta_ui: CardVisuals = $HBoxContainer/VBoxContainerCarta/CenterContainer/CardVisuals
@onready var descripcion: RichTextLabel = $HBoxContainer/VBoxContainerCarta/Descripcion

var carta_actual: Card
var personaje_que_paga: CharacterStats


func _ready() -> void:
	cambiar_button.pressed.connect(_cambiar_carta)
	descartar_button.event_button_callback = _descartar_carta


func setup() -> void:
	if character_stats.deck.empty():
		titulo.text = "No tienes cartas"
		contenedor_carta.hide()
		cambiar_button.hide()
		descartar_button.text = "Continuar"
		return

	_sortear_carta()


func _sortear_carta() -> void:
	var cartas := character_stats.deck.cards.duplicate()

	if carta_actual:
		cartas.erase(carta_actual)

	if cartas.is_empty():
		return

	carta_actual = RNG.array_pick_random(cartas)

	_actualizar_carta()
	_actualizar_personaje()


func _actualizar_carta() -> void:
	carta_ui.card = carta_actual
	print("entra")
	print(carta_actual.get_default_tooltip())
	print(carta_actual.id)
	print(carta_actual.tooltip_text)
	descripcion.text = carta_actual.tooltip_text
	


func _actualizar_personaje() -> void:
	var nombre_pagador: String

	if carta_actual.dueno == Card.Propietario.ARRIBA:
		personaje_que_paga = character_stats
		nombre_pagador = "Guerrero"
		titulo.text = "Descarta una carta\ndel mago"
	else:
		personaje_que_paga = character_stats_arriba
		nombre_pagador = "Mago"
		titulo.text = "Descarta una carta\ndel guerrero"

	cambiar_button.text = "%s pierde %d de vida\nVolver a sortear" % [nombre_pagador,COSTE_VIDA]

	descartar_button.text = "Descartar carta"

	cambiar_button.disabled = (personaje_que_paga.health <= COSTE_VIDA or character_stats.deck.cards.size() <= 1)


func _cambiar_carta() -> void:
	if personaje_que_paga.health <= COSTE_VIDA:
		return

	if character_stats.deck.cards.size() <= 1:
		return

	personaje_que_paga.health -= COSTE_VIDA

	_sortear_carta()


func _descartar_carta() -> void:
	if carta_actual:
		character_stats.deck.remove_card(carta_actual)

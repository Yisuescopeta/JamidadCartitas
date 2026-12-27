class_name CardVisuals
extends Control

@export var card: Card : set = set_card

@onready var panel: Panel = $Panel
@onready var cost: Label = $Cost
@onready var rarity: TextureRect = $Rarity
@onready var base: TextureRect = $Base
@onready var art: TextureRect = $Art
@onready var cardName: Label = $Name


func set_card(value: Card) -> void:
	if not is_node_ready():
		await ready

	card = value
	cost.text = str(card.cost)
	rarity.modulate = Card.RARITY_COLORS[card.rarity]
	base.texture = Card.TYPE_STYLES[card.type]
	var material_carta := base.material as ShaderMaterial
	material_carta.set_shader_parameter("es_maga", card.dueno == Card.Propietario.ARRIBA)
	var art_path := "res://art/cards/" + str(card.id) + ".png"

	
	if ResourceLoader.exists(art_path):
		art.texture = load(art_path)
	else:
		art.texture = null
	cardName.text = card.name
	ajustar_nombre()

func ajustar_nombre() -> void:
	var fuente := cardName.get_theme_font("font")
	var tamano := 20
	var ancho_disponible := cardName.size.x - 6

	while tamano > 1:
		var dimensiones := fuente.get_string_size(cardName.text,HORIZONTAL_ALIGNMENT_LEFT,-1,tamano)

		if dimensiones.x <= ancho_disponible:
			break

		tamano -= 1

	cardName.add_theme_font_size_override("font_size", tamano)

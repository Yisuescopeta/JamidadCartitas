class_name CardVisuals
extends Control

@export var card: Card : set = set_card

@onready var panel: Panel = $Panel
@onready var cost: Label = $Cost
@onready var rarity: TextureRect = $Rarity
@onready var coste_extra: Label = $Rarity/CosteExtra
@onready var base: TextureRect = $Base
@onready var art: TextureRect = $Art
@onready var cardName: Label = $Name


func set_card(value: Card) -> void:
	if not is_node_ready():
		await ready

	card = value

	if card == null:
		return

	var es_toxina := card.id == 27

	cost.text = str(card.cost)
	rarity.self_modulate = Color("#FFD43B")
	coste_extra.text = "+" + str(card.costeExtra)
	base.texture = Card.TYPE_STYLES[card.type]

	var material_carta := base.material as ShaderMaterial

	material_carta.set_shader_parameter(
		"es_maga",
		card.dueno == Card.Propietario.ARRIBA
	)

	material_carta.set_shader_parameter(
		"es_toxina",
		es_toxina
	)

	if es_toxina:
		art.texture = preload("res://art/tile_0114.png")

		art.position = Vector2(7.5, 1)
		art.size = Vector2(10, 10)
		art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

		

		cardName.add_theme_color_override(
			"font_color",
			Color("#adff63")
		)

	else:
		var art_path := "res://art/cards/" + str(card.id) + ".png"

		art.position = Vector2(-8, -6)
		art.size = Vector2(40, 40)
		art.texture_filter = CanvasItem.TEXTURE_FILTER_PARENT_NODE

		if ResourceLoader.exists(art_path):
			art.texture = load(art_path)
		else:
			art.texture = null

		

		cardName.remove_theme_color_override("font_color")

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

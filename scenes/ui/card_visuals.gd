class_name CardVisuals
extends Control

@export var card: Card : set = set_card

@onready var panel: Panel = $Panel
@onready var cost: Label = $Cost
@onready var icon: TextureRect = $Icon
@onready var rarity: TextureRect = $Rarity
@onready var base: TextureRect = $Base
@onready var art: TextureRect = $Art
@onready var cardName: Label = $Name


func set_card(value: Card) -> void:
	if not is_node_ready():
		await ready

	card = value
	cost.text = str(card.cost)
	icon.texture = card.icon
	rarity.modulate = Card.RARITY_COLORS[card.rarity]
	base.texture = Card.TYPE_STYLES[card.type]
	var art_path := "res://art/cards/" + str(card.name) + ".png"

	if ResourceLoader.exists(art_path):
		art.texture = load(art_path)
	else:
		art.texture = null
	cardName.text = card.name

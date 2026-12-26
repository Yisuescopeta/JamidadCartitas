class_name CardRewards
extends ColorRect

signal card_reward_selected(card: Card)

const CARD_MENU_UI = preload("res://scenes/ui/card_menu_ui.tscn")

@export var rewards: Array[Card] : set = set_rewards

@onready var cards: HBoxContainer = %Cards
@onready var skip_card_reward: Button = %SkipCardReward


func _ready() -> void:
	_clear_rewards()

	skip_card_reward.pressed.connect(elegir_carta.bind(null))


func _clear_rewards() -> void:
	for card: Node in cards.get_children():
		card.queue_free()


func elegir_carta(card: Card) -> void:
	if is_queued_for_deletion():
		return

	card_reward_selected.emit(card)
	queue_free()


func set_rewards(new_cards: Array[Card]) -> void:
	rewards = new_cards

	if not is_node_ready():
		await ready

	_clear_rewards()

	for card: Card in rewards:
		var new_card := CARD_MENU_UI.instantiate() as CardMenuUI
		cards.add_child(new_card)

		new_card.card = card
		new_card.animar_hover = true
		new_card.tooltip_requested.connect(elegir_carta)

		
		

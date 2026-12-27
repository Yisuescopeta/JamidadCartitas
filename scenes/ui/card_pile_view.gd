class_name CardPileView
extends Control

signal card_selected(card: Card)
signal selection_cancelled

const CARD_MENU_UI_SCENE := preload("res://scenes/ui/card_menu_ui.tscn")

@export var card_pile: CardPile

@onready var title: Label = %Title
@onready var cards: GridContainer = %Cards
@onready var card_tooltip_popup: CardTooltipPopup = %CardTooltipPopup
@onready var back_button: Button = %BackButton
@onready var confirm_button: Button = %ConfirmButton

var selection_mode: bool = false
var selected_card: Card

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	confirm_button.pressed.connect(_on_confirm_pressed)
	confirm_button.hide()
	
	for card: Node in cards.get_children():
		card.queue_free()
	
	card_tooltip_popup.hide_tooltip()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	if event.is_action_pressed("ui_cancel"):
		if card_tooltip_popup.visible:
			card_tooltip_popup.hide_tooltip()
		else:
			_on_back_pressed()
		
		get_viewport().set_input_as_handled()


func show_current_view(new_title: String, randomized: bool = false) -> void:
	if not card_pile:
		return
	selection_mode = false
	confirm_button.hide()
	var all_cards := card_pile.cards.duplicate()
	if randomized:
		all_cards.shuffle()
	_show_cards(new_title, all_cards)


func show_selection_view(new_title: String, available_cards: Array[Card]) -> void:
	selection_mode = true
	confirm_button.show()

	_show_cards(new_title, available_cards)



func _show_cards(new_title: String, available_cards: Array[Card]) -> void:
	for card: Node in cards.get_children():
		cards.remove_child(card)
		card.queue_free()

	selected_card = null
	card_tooltip_popup.hide_tooltip()
	title.text = new_title

	for card: Card in available_cards:
		var new_card := CARD_MENU_UI_SCENE.instantiate() as CardMenuUI
		cards.add_child(new_card)
		new_card.custom_minimum_size = Vector2(35, 46)
		new_card.card = card
		new_card.tooltip_requested.connect(_on_card_pressed)

	show()

func _on_card_pressed(card: Card) -> void:
	if selection_mode:
		selected_card = card

	card_tooltip_popup.show_tooltip(card)


func _on_confirm_pressed() -> void:
	if not selection_mode or not selected_card:
		return

	var chosen_card := selected_card

	selected_card = null
	selection_mode = false
	card_tooltip_popup.hide_tooltip()
	hide()

	card_selected.emit(chosen_card)


func _on_back_pressed() -> void:
	var was_selecting := selection_mode

	selected_card = null
	selection_mode = false
	card_tooltip_popup.hide_tooltip()
	hide()

	if was_selecting:
		selection_cancelled.emit()


func _on_back_button_pressed() -> void:
	MusicPlayer.play_confirm_effect()


func _on_back_button_mouse_entered() -> void:
	MusicPlayer.play_hover_effect()

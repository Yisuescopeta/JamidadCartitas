class_name WinScreen
extends Control

const MAIN_MENU_PATH = "res://scenes/ui/main_menu.tscn"
const MESSAGE := "The %s\nis victorious!"

@export var character: CharacterStats : set = set_character

@onready var message: Label = %Message
@onready var character_portrait: TextureRect = %CharacterPortrait


func set_character(new_character: CharacterStats) -> void:
	character = new_character
	message.text = MESSAGE % character.character_name
	character_portrait.texture = character.portrait


func _on_main_menu_button_pressed() -> void:
	MusicPlayer.play_confirm_effect()
	get_tree().change_scene_to_file(MAIN_MENU_PATH)


func _on_main_menu_button_mouse_entered() -> void:
	MusicPlayer.play_hover_effect()

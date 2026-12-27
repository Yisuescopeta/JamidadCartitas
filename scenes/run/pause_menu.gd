class_name PauseMenu
extends CanvasLayer

signal save_and_quit

@onready var back_to_game_button: Button = %BackToGameButton
@onready var save_and_quit_button: Button = %SaveAndQuitButton


func _ready() -> void:
	back_to_game_button.pressed.connect(_unpause)
	save_and_quit_button.pressed.connect(_on_save_and_quit_button_pressed)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if visible:
			_unpause()
		else:
			_pause()
			
		get_viewport().set_input_as_handled()


func _pause() -> void:
	show()
	get_tree().paused = true


func _unpause() -> void:
	hide()
	get_tree().paused = false


func _on_save_and_quit_button_pressed() -> void:
	get_tree().paused = false
	MusicPlayer.play_confirm_effect()
	save_and_quit.emit()


func _on_save_and_quit_button_mouse_entered() -> void:
	MusicPlayer.play_hover_effect()


func _on_back_to_game_button_pressed() -> void:
	MusicPlayer.play_confirm_effect()


func _on_back_to_game_button_mouse_entered() -> void:
	MusicPlayer.play_hover_effect()

extends Control


const RUN_SCENE = preload("res://scenes/run/run.tscn")

@export var run_startup: RunStartup

@onready var continue_button: Button = %Continue


func _ready() -> void:
	get_tree().paused = false
	continue_button.disabled = SaveGame.load_data() == null
	MusicPlayer.play_main_menu_music()


func _on_continue_pressed() -> void:
	run_startup.type = RunStartup.Type.CONTINUED_RUN
	MusicPlayer.play_confirm_effect()
	get_tree().change_scene_to_packed(RUN_SCENE)


func _on_new_run_pressed() -> void:
	run_startup.type = RunStartup.Type.NEW_RUN
	MusicPlayer.play_confirm_effect()
	get_tree().change_scene_to_packed(RUN_SCENE)


func _on_exit_pressed() -> void:
	get_tree().quit()


func _on_continue_mouse_entered() -> void:
	MusicPlayer.play_hover_effect()


func _on_new_run_mouse_entered() -> void:
	MusicPlayer.play_hover_effect()


func _on_exit_mouse_entered() -> void:
	MusicPlayer.play_hover_effect()

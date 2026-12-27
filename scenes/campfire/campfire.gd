class_name Campfire
extends Control

@export var char_stats: CharacterStats
@export var char_stats_arriba: CharacterStats

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var rest_button: Button = %RestButton


func _on_rest_button_pressed() -> void:
	rest_button.disabled = true
	
	MusicPlayer.play_confirm_effect()

	char_stats.heal(ceili(char_stats.max_health * 0.3))
	char_stats_arriba.heal(ceili(char_stats_arriba.max_health * 0.3))

	animation_player.play("fade_out")


func _on_fade_out_finished() -> void:
	Events.campfire_exited.emit()


func _on_rest_button_mouse_entered() -> void:
	MusicPlayer.play_hover_effect()

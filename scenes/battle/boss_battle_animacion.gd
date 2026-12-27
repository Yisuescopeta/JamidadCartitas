extends Node2D


func _ready() -> void:
	SaveGame.delete_data()
	%AnimationPlayer.play("correr_derecha")


func _on_animation_player_animation_finished(
	_anim_name: StringName
) -> void:
	get_tree().change_scene_to_file(
		"res://scenes/win_screen/win_screen.tscn"
	)

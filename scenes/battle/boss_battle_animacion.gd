
extends Node2D

var member_var := 0


func _ready() -> void:
	%AnimationPlayer.play("correr_derecha")


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	get_tree().change_scene_to_file("res://scenes/win_screen/win_screen.tscn")

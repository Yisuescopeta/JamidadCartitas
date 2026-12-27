class_name EventRoomButton
extends Button

var event_button_callback: Callable


func _on_pressed() -> void:
	if event_button_callback:
		event_button_callback.call()
	
	MusicPlayer.play_confirm_effect()
	Events.event_room_exited.emit()


func _on_mouse_entered() -> void:
	MusicPlayer.play_hover_effect()

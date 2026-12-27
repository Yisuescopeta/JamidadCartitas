extends Card

func get_updated_tooltip(_player_modifiers: ModifierHandler, _enemy_modifiers: ModifierHandler) -> Array:
	var batalla := _player_modifiers.get_parent().get_parent() as Battle
	return [batalla.energia_gastada_ayudar]


func apply_effects(targets: Array[Node], _modifiers: ModifierHandler) -> void:
	SFXPlayer.play(sound)
	var batalla := _modifiers.get_parent().get_parent() as Battle
	batalla.char_stats.mana += batalla.energia_gastada_ayudar

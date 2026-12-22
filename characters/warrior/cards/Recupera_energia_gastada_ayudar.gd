extends Card

func get_default_tooltip() -> String:
	return "Recupera la energía gastada en ayudar este turno."


func get_updated_tooltip(_player_modifiers: ModifierHandler, _enemy_modifiers: ModifierHandler) -> String:
	var batalla := _player_modifiers.get_parent().get_parent() as Battle
	return tooltip_text % batalla.energia_gastada_ayudar


func apply_effects(targets: Array[Node], _modifiers: ModifierHandler) -> void:
	var batalla := _modifiers.get_parent().get_parent() as Battle
	batalla.char_stats.mana += batalla.energia_gastada_ayudar

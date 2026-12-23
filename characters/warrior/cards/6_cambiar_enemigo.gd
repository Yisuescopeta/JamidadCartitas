extends Card

func apply_effects(targets: Array[Node], _modifiers: ModifierHandler) -> void:
	var enemigo := targets[0] as Enemy
	Events.cambiar_enemigo.emit(enemigo)
	

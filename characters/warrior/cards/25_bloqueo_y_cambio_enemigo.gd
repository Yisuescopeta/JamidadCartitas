extends Card

var base_block := 5


func get_default_tooltip() -> Array:
	return [base_block]

func apply_effects(targets: Array[Node], _modifiers: ModifierHandler) -> void:
	var block_effect := BlockEffect.new()
	var enemigo := targets[0] as Enemy
	Events.cambiar_enemigo.emit(enemigo)
	block_effect.amount = base_block
	block_effect.sound = sound
	block_effect.execute(targets[0].get_tree().get_nodes_in_group("player"))

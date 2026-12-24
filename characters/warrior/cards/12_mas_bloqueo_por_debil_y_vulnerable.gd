extends Card

var base_block := 7


func block(targets: Array[Node]) -> int:
	var enemies = targets[0].get_tree().get_nodes_in_group("enemies")
	for enemy: Enemy in enemies:
		if enemy.status_handler.has_weak_and_exposed():
			return base_block + 4
	return base_block 

func get_default_tooltip() -> String:
	return tooltip_text % base_block


func get_updated_tooltip(_player_modifiers: ModifierHandler, _enemy_modifiers: ModifierHandler) -> String:
	return tooltip_text % base_block


func apply_effects(targets: Array[Node], _modifiers: ModifierHandler) -> void:
	var block_effect := BlockEffect.new()
	block_effect.amount = block(targets)
	block_effect.sound = sound
	block_effect.execute(targets)

	

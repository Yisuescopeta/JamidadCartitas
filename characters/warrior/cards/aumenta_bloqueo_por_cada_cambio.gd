extends Card

var base_block := 7
var exhaust_amount := 1

func block(modifiers: ModifierHandler) -> int:
	var battle := modifiers.get_parent().get_parent() as Battle
	return base_block + battle.num_changes_per_turn

func get_default_tooltip() -> String:
	return tooltip_text % base_block


func get_updated_tooltip(_player_modifiers: ModifierHandler, _enemy_modifiers: ModifierHandler) -> String:
	return tooltip_text % base_block


func apply_effects(targets: Array[Node], _modifiers: ModifierHandler) -> void:
	var block_effect := BlockEffect.new()
	block_effect.amount = block(_modifiers)
	block_effect.sound = sound
	block_effect.execute(targets)

	

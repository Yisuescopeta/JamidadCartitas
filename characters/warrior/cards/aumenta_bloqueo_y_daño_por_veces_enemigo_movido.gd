extends Card

var base_block := 0
var base_dmg :=6
var exhaust_amount := 1

func block(modifiers: ModifierHandler) -> int:
	var battle := modifiers.get_parent().get_parent() as Battle
	return base_block 

func get_default_tooltip() -> String:
	return tooltip_text % base_block


func get_updated_tooltip(_player_modifiers: ModifierHandler, _enemy_modifiers: ModifierHandler) -> String:
	return tooltip_text % base_block


func apply_effects(targets: Array[Node], _modifiers: ModifierHandler) -> void:
	var block_effect := BlockEffect.new()
	var damage_effect := DamageEffect.new()
	var battle := _modifiers.get_parent().get_parent() as Battle
	
	for target: Node in targets:
		var enemy := target as Enemy
		if enemy == null:
			continue
		block_effect.amount = enemy.nun_changes
		damage_effect.amount = base_dmg
		block_effect.sound = sound
		damage_effect.sound = sound
		block_effect.execute(targets[0].get_tree().get_nodes_in_group("player"))
		damage_effect.execute(targets)

	

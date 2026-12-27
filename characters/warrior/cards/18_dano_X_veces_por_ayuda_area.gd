extends Card

var base_damage := 5 

func damage(modifiers: ModifierHandler) -> int:
	var battle := modifiers.get_parent().get_parent() as Battle
	return battle.ayudas_por_turno


func get_default_tooltip() -> Array:
	return [base_damage]


func get_updated_tooltip(player_modifiers: ModifierHandler, enemy_modifiers: ModifierHandler) -> Array:
	var modified_dmg := player_modifiers.get_modified_value(damage(player_modifiers )* base_damage, Modifier.Type.DMG_DEALT)

	if enemy_modifiers:
		modified_dmg = enemy_modifiers.get_modified_value(modified_dmg, Modifier.Type.DMG_TAKEN)
		
	var battle := player_modifiers.get_parent().get_parent() as Battle
	var enemies= player_modifiers.get_tree().get_nodes_in_group("enemies")
	if enemies.size()>=1:
		return [base_damage]
	else:
		return [modified_dmg, battle.ayudas_por_turno]


func apply_effects(targets: Array[Node], modifiers: ModifierHandler) -> void:
	
	var golpes := damage(modifiers)

	for i in range(golpes):
		var damage_effect := DamageEffect.new()
		damage_effect.amount = modifiers.get_modified_value(base_damage, Modifier.Type.DMG_DEALT)
		damage_effect.sound = sound
		damage_effect.retiene = i < golpes - 1
		damage_effect.execute(targets)
	

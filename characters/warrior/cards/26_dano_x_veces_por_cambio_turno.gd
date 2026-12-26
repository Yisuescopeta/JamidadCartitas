extends Card

var base_damage := 2 

func numero_de_golpes(modifiers: ModifierHandler) -> int:
	var battle := modifiers.get_parent().get_parent() as Battle
	return battle.num_changes_per_turn


func get_default_tooltip() -> Array:
	return [base_damage]


func get_updated_tooltip(player_modifiers: ModifierHandler, enemy_modifiers: ModifierHandler) -> Array:
	var modified_dmg := player_modifiers.get_modified_value(numero_de_golpes(player_modifiers )* base_damage, Modifier.Type.DMG_DEALT)

	if enemy_modifiers:
		modified_dmg = enemy_modifiers.get_modified_value(modified_dmg, Modifier.Type.DMG_TAKEN)
		
	var battle := player_modifiers.get_parent().get_parent() as Battle
	
	return [modified_dmg, battle.num_changes_per_turn]

func apply_effects(targets: Array[Node], modifiers: ModifierHandler) -> void:
	if targets.is_empty():
		return

	var enemigo := targets[0] as Enemy
	var golpes := numero_de_golpes(modifiers)

	var efecto := DamageEffect.new()
	efecto.amount = modifiers.get_modified_value(base_damage, Modifier.Type.DMG_DEALT)
	efecto.sound = sound

	for i in range(golpes):
		if not is_instance_valid(enemigo) or enemigo.stats.health <= 0:
			break
		efecto.retiene = i < golpes - 1
		efecto.execute([enemigo])

		if i < golpes - 1:
			await enemigo.get_tree().create_timer(0.25, false).timeout
	

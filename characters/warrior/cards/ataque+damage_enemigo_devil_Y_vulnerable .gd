extends Card

var base_damage := 6

func damage_against(enemigo: Enemy) -> int:
	if enemigo == null:
		return base_damage
	
	var estados := enemigo.status_handler
	if estados._has_status("weak") and estados._has_status("exposed"):
		return base_damage + 4
		
	return base_damage

func get_default_tooltip() -> String:
	return tooltip_text % base_damage


func get_updated_tooltip(player_modifiers: ModifierHandler, enemy_modifiers: ModifierHandler) -> String:
	var enemigo: Enemy = null
	if enemy_modifiers != null:
		enemigo = enemy_modifiers.get_parent() as Enemy
	
	var modified_dmg := player_modifiers.get_modified_value(damage_against(enemigo), Modifier.Type.DMG_DEALT)

	if enemy_modifiers:
		modified_dmg = enemy_modifiers.get_modified_value(modified_dmg, Modifier.Type.DMG_TAKEN)
		
	return tooltip_text % modified_dmg


func apply_effects(targets: Array[Node], modifiers: ModifierHandler) -> void:
	var enemigo := targets[0] as Enemy
	var damage_effect := DamageEffect.new()
	damage_effect.amount = modifiers.get_modified_value(damage_against(enemigo), Modifier.Type.DMG_DEALT)
	damage_effect.sound = sound
	damage_effect.execute(targets)

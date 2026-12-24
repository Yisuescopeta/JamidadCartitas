extends Card

const WEAK_STATUS = preload("res://statuses/weak.tres")

var base_damage := 4
var weak_duration := 2


func get_default_tooltip() -> String:
	return tooltip_text % [base_damage, weak_duration]


func get_updated_tooltip(player_modifiers: ModifierHandler, enemy_modifiers: ModifierHandler) -> String:
	var modified_dmg := player_modifiers.get_modified_value(base_damage, Modifier.Type.DMG_DEALT)

	if enemy_modifiers:
		modified_dmg = enemy_modifiers.get_modified_value(modified_dmg, Modifier.Type.DMG_TAKEN)
		
	return tooltip_text % modified_dmg


func apply_effects(targets: Array[Node], modifiers: ModifierHandler) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = modifiers.get_modified_value(base_damage, Modifier.Type.DMG_DEALT)
	damage_effect.sound = sound
	damage_effect.execute(targets)
	
	var status_effect := StatusEffect.new()
	var weak := WEAK_STATUS.duplicate()
	weak.duration = weak_duration
	status_effect.status = weak
	status_effect.execute(targets)

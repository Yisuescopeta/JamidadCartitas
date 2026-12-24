extends Card

const EXPOSED_STATUS = preload("res://statuses/exposed.tres")

var base_damage := 6
var exposed_duration := 1

func get_default_tooltip() -> String:
	return tooltip_text % [base_damage, exposed_duration]
	
func apply_effects(targets: Array[Node], modifiers: ModifierHandler) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = modifiers.get_modified_value(
		base_damage, Modifier.Type.DMG_DEALT
	)
	damage_effect.sound = sound
	damage_effect.execute(targets)

	if es_ayuda:
		var status_effect := StatusEffect.new()
		var exposed := EXPOSED_STATUS.duplicate()
		exposed.duration = exposed_duration
		status_effect.status = exposed
		status_effect.execute(targets)

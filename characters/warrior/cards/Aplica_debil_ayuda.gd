extends Card

const WEAK_STATUS = preload("res://statuses/weak.tres")

var base_damage := 6
var weak_duration := 1

func apply_effects(targets: Array[Node], modifiers: ModifierHandler) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = modifiers.get_modified_value(
		base_damage, Modifier.Type.DMG_DEALT
	)
	damage_effect.sound = sound
	damage_effect.execute(targets)

	if es_ayuda:
		var status_effect := StatusEffect.new()
		var weak := WEAK_STATUS.duplicate()
		weak.duration = weak_duration
		status_effect.status = weak
		status_effect.execute(targets)

extends Card


var base_damage := 6
var base_block := 5

func get_default_tooltip() -> String:
	return tooltip_text % [base_damage, base_block]
	
func apply_effects(targets: Array[Node], modifiers: ModifierHandler) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = modifiers.get_modified_value(
		base_damage, Modifier.Type.DMG_DEALT
	)
	damage_effect.sound = sound
	damage_effect.execute(targets)

	if es_ayuda:
		var block_effect := BlockEffect.new()
		block_effect.amount = base_block
		block_effect.sound = sound
		block_effect.execute([propietario])

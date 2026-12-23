extends Card

var base_damage := 6 



func get_default_tooltip() -> String:
	return tooltip_text % base_damage


func get_updated_tooltip(player_modifiers: ModifierHandler, enemy_modifiers: ModifierHandler) -> String:
	return tooltip_text % base_damage


func apply_effects(targets: Array[Node], modifiers: ModifierHandler) -> void:
	var damage_effect := DamageEffect.new()
	damage_effect.amount = base_damage
	damage_effect.sound = sound
	var real_targets:Array[Node] =[]
	for target: Node in targets:
		var enemy := target as Enemy
		if enemy == null:
			continue
		elif enemy.num_changes>0 :
			real_targets.append(enemy)
	damage_effect.execute(real_targets)

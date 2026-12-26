class_name DamageEffect
extends Effect

static var origen_carta: Player
var atacante: Player = origen_carta
var retiene := false
var amount := 0
var receiver_modifier_type := Modifier.Type.DMG_TAKEN


func execute(targets: Array[Node]) -> void:
	for target in targets:
		if not is_instance_valid(target):
			continue

		if target is Enemy and target.escudo_frontal:
			if is_instance_valid(atacante) and atacante == target.enemy_action_picker.target:
				continue

		if target is Enemy:
			target.take_damage(amount, receiver_modifier_type, retiene and target.escudo_frontal)
		elif target is Player:
			target.take_damage(amount, receiver_modifier_type)
		else:
			continue

		SFXPlayer.play(sound)

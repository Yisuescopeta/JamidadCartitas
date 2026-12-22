class_name DamageEffect
extends Effect

static var origen_carta: Player
var atacante: Player = origen_carta

var amount := 0
var receiver_modifier_type := Modifier.Type.DMG_TAKEN


func execute(targets: Array[Node]) -> void:
	for target in targets:
		if not is_instance_valid(target):
			continue

		if target is Enemy and target.escudo_frontal:
			if not is_instance_valid(atacante) or atacante == target.enemy_action_picker.target:
				continue

		if target is Enemy or target is Player:
			target.take_damage(amount, receiver_modifier_type)
			SFXPlayer.play(sound)

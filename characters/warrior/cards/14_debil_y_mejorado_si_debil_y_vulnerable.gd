extends Card

const WEAK_STATUS = preload("res://statuses/weak.tres")


var weak_duration := 3

func get_default_tooltip() -> Array:
	return [weak_duration]

func apply_effects(targets: Array[Node], _modifiers: ModifierHandler) -> void:
	var enemigo := targets[0] as Enemy
	if enemigo == null or enemigo.status_handler == null:
		return
	SFXPlayer.play(sound)
	var status_effect := StatusEffect.new()
	var weak := WEAK_STATUS.duplicate()
	weak.duration = weak_duration
	status_effect.status = weak
	status_effect.execute(targets)

	if enemigo.status_handler.has_weak_and_exposed():
		var active_weak := _get_enemy_weak_status(enemigo)
		if active_weak != null:
			active_weak.increase_modifier(-0.5, enemigo)


func _get_enemy_weak_status(enemy: Enemy) -> WeakStatus:
	for status in enemy.status_handler._get_all_statuses():
		if status is WeakStatus:
			return status as WeakStatus
	return null

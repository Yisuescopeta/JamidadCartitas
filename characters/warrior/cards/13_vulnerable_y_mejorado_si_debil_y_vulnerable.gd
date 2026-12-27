extends Card

const EXPOSED_STATUS = preload("res://statuses/exposed.tres")


var exposed_duration := 3

func get_default_tooltip() -> Array:
	return [exposed_duration]

func apply_effects(targets: Array[Node], modifiers: ModifierHandler) -> void:
	SFXPlayer.play(sound)
	var status_effect := StatusEffect.new()
	var exposed := EXPOSED_STATUS.duplicate()
	var enemigo := targets[0] as Enemy
	exposed.duration = exposed_duration
	status_effect.status = exposed
	status_effect.execute(targets)
	if enemigo.status_handler.has_weak_and_exposed():
		var active_exposed := _get_enemy_exposed_status(enemigo)
		if active_exposed != null:
			active_exposed.increase_modifier(0.75, enemigo)
	
func _get_enemy_exposed_status(enemy: Enemy) -> ExposedStatus:
	for status in enemy.status_handler._get_all_statuses():
		if status is ExposedStatus:
			return status as ExposedStatus
	return null

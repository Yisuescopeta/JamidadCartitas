class_name StatusEffect
extends Effect

var status: Status


func execute(targets: Array[Node]) -> void:
	if not status:
		return

	for target in targets:
		if not is_instance_valid(target):
			continue

		if target.is_queued_for_deletion():
			continue

		if not target.is_inside_tree():
			continue

		if target is Enemy or target is Player:
			if not target.stats or target.stats.health <= 0:
				continue

			target.status_handler.add_status(status.duplicate())

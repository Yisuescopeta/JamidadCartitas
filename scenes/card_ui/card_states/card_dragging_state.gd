extends CardState

const DRAG_MINIMUM_THRESHOLD := 0.05

var minimum_drag_time_elapsed := false
var batalla_boss: BossBattle


func enter() -> void:
	var ui_layer := get_tree().get_first_node_in_group("ui_layer")

	batalla_boss = null

	if ui_layer:
		card_ui.reparent(ui_layer)

		if card_ui.card.target in [Card.Target.SINGLE_ENEMY,Card.Target.ALL_ENEMIES,Card.Target.ENEMIGOS_ZONA_DROPEADA]:
			batalla_boss = ui_layer.get_parent() as BossBattle

	card_ui.card_visuals.panel.set("theme_override_styles/panel",card_ui.DRAG_STYLEBOX)

	Events.card_drag_started.emit(card_ui)

	minimum_drag_time_elapsed = false

	var threshold_timer := get_tree().create_timer(DRAG_MINIMUM_THRESHOLD, false)

	threshold_timer.timeout.connect(func(): minimum_drag_time_elapsed = true)


func exit() -> void:
	if batalla_boss != null:
		batalla_boss.limpiar_ataque(card_ui)

	Events.card_drag_ended.emit(card_ui)


func on_input(event: InputEvent) -> void:
	var single_targeted := card_ui.card.is_single_targeted()
	var mouse_motion := event is InputEventMouseMotion
	var cancel := event.is_action_pressed("right_mouse")
	var confirm := event.is_action_released("left_mouse") or event.is_action_pressed("left_mouse")

	# Comportamiento boss.
	if batalla_boss != null:
		if mouse_motion:
			batalla_boss.mostrar_ataque(card_ui)

	# Comportamiento batallas normales.
	elif single_targeted and mouse_motion and card_ui.targets.size() > 0:
		transition_requested.emit(self, CardState.State.AIMING)
		return

	if mouse_motion:
		card_ui.global_position = card_ui.get_global_mouse_position() - card_ui.pivot_offset

	if cancel:
		transition_requested.emit(self, CardState.State.BASE)

	elif minimum_drag_time_elapsed and confirm:
		get_viewport().set_input_as_handled()
		transition_requested.emit(self, CardState.State.RELEASED)

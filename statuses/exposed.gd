class_name ExposedStatus
extends Status

const MODIFIER := 0.5
var _active_modifier: Modifier
var _is_boosted: bool

func get_tooltip() -> String:
	return tooltip % duration


func initialize_status(target: Node) -> void:
	assert(target.get("modifier_handler"), "No modifiers on %s" % target)
	
	var dmg_taken_modifier: Modifier = target.modifier_handler.get_modifier(Modifier.Type.DMG_TAKEN)
	assert(dmg_taken_modifier, "No dmg taken modifier on %s" % target)

	var exposed_modifier_value := dmg_taken_modifier.get_value("exposed")

	if not exposed_modifier_value:
		exposed_modifier_value = ModifierValue.create_new_modifier("exposed", ModifierValue.Type.PERCENT_BASED)
		exposed_modifier_value.percent_value = MODIFIER
		dmg_taken_modifier.add_new_value(exposed_modifier_value)
	
	var player_handler :=target.get_tree().get_first_node_in_group("player_handler") as PlayerHandler
	if player_handler.player.status_handler._has_status("Robar_por_vulnerable"):
		if player_handler:
			player_handler.draw_cards(1)
			
	if not status_changed.is_connected(_on_status_changed):
		status_changed.connect(_on_status_changed.bind(dmg_taken_modifier))


func _on_status_changed(dmg_taken_modifier: Modifier) -> void:
	if duration <= 0 and dmg_taken_modifier:
		dmg_taken_modifier.remove_value("exposed")

func increase_modifier(increase, target: Node)->void:
	var dmg_taken_modifier: Modifier = target.modifier_handler.get_modifier(Modifier.Type.DMG_TAKEN)
	assert(dmg_taken_modifier, "No dmg taken modifier on %s" % target)
	var exposed_modifier_value := dmg_taken_modifier.get_value("exposed")
	_active_modifier = dmg_taken_modifier
	_is_boosted = true
	exposed_modifier_value = ModifierValue.create_new_modifier("exposed", ModifierValue.Type.PERCENT_BASED)
	exposed_modifier_value.percent_value = increase
	dmg_taken_modifier.add_new_value(exposed_modifier_value)
	if not status_changed.is_connected(_on_status_changed):
		status_changed.connect(_on_status_changed.bind(dmg_taken_modifier))

func reset_modifier():
	
	if _is_boosted:
		_active_modifier.get_value("exposed").percent_value=0.5
		

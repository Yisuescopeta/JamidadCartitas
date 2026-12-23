extends Card




func apply_effects(_targets: Array[Node], modifiers: ModifierHandler) -> void:
	var jugador := modifiers.get_parent() as Player
	var poder := RobarPorDebil.new()
	poder.id = "Robar_por_debil"
	poder.type = Status.Type.EVENT_BASED
	poder.icon = icon
	poder.tooltip = tooltip_text
	jugador.status_handler.add_status(poder)


class RobarPorDebil extends Status:
	var stats: CharacterStats

	func initialize_status(target: Node) -> void:
		stats = (target as Player).stats
		Events.card_played.connect(_on_card_played)

	func _on_card_played(carta: Card) -> void:
		pass

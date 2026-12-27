extends Card

var damage:=4

func get_default_tooltip() -> Array:
	return [damage]
	

func apply_effects(_targets: Array[Node], modifiers: ModifierHandler) -> void:
	SFXPlayer.play(sound)
	var jugador := modifiers.get_parent() as Player
	var poder := DañoPorCambio.new()
	poder.id = "Daño_por_cambio"
	poder.type = Status.Type.EVENT_BASED
	
		#TODO modificar al tener arte
	if ResourceLoader.exists("res://art/powers/"+str(id)+".png"):
		poder.icon = load("res://art/powers/"+str(id)+".png")
	else:
		poder.icon = null
		
	poder.tooltip = tooltip_text
	jugador.status_handler.add_status(poder)


class DañoPorCambio extends Status:
	var stats: CharacterStats

	func initialize_status(target: Node) -> void:
		stats = (target as Player).stats
		Events.card_played.connect(_on_card_played)

	func _on_card_played(carta: Card) -> void:
		pass

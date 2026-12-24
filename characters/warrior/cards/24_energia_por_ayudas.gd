extends Card

const AYUDAS_NECESARIAS := 3
const ENERGIA_GANADA := 1

func get_default_tooltip() -> String:
	return tooltip_text % [AYUDAS_NECESARIAS, ENERGIA_GANADA]
	

func apply_effects(_targets: Array[Node], modifiers: ModifierHandler) -> void:
	var jugador := modifiers.get_parent() as Player
	var poder := EnergiaPorAyudas.new()
	poder.id = "energia_por_ayudas"
	poder.type = Status.Type.EVENT_BASED
	
	#TODO modificar al tener arte
	if ResourceLoader.exists("res://art/powers/"+str(id)+".png"):
		poder.icon = load("res://art/powers/"+str(id)+".png")
	else:
		poder.icon = null
		
	poder.tooltip = tooltip_text
	jugador.status_handler.add_status(poder)


class EnergiaPorAyudas extends Status:
	var contador := 0
	var stats: CharacterStats

	func initialize_status(target: Node) -> void:
		stats = (target as Player).stats
		Events.card_played.connect(_on_card_played)

	func _on_card_played(carta: Card) -> void:
		if not carta.es_ayuda:
			return

		contador += 1

		if contador >= AYUDAS_NECESARIAS:
			contador = 0
			stats.mana += ENERGIA_GANADA

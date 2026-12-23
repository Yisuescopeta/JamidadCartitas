extends Relic

@export var block_bonus := 3

var relic_ui: RelicUI
var num_ayudas:=0
var ult_ayudas_turno:=0

		
func initialize_relic(owner: RelicUI) -> void:
	relic_ui = owner
	
	Events.card_played.connect(_on_card_played)
	Events.map_exited.connect(_on_map_exited)
	


func deactivate_relic(_owner: RelicUI) -> void:
	Events.card_played.disconnect(_on_card_played)
	Events.map_exited.disconnect(_on_map_exited)


func _on_map_exited(_room: Room) -> void:
	return


func _on_card_played(carta: Card) -> void:
	
	
	if carta.es_ayuda:
		var player := relic_ui.get_tree().get_nodes_in_group("player")
		var block_effect := BlockEffect.new()
		block_effect.amount = block_bonus
		block_effect.execute(player)
		relic_ui.flash()
	
	

extends Relic

@export var help_required := 3
@export var card := 1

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
		var battle : Battle= carta.aliado_ayudado.get_parent()
	
		if ult_ayudas_turno<battle.ayudas_por_turno:
			num_ayudas+=1
		print(num_ayudas)
		ult_ayudas_turno=battle.ayudas_por_turno
		if num_ayudas>= help_required:
			
			var player_handler := relic_ui.get_tree().get_first_node_in_group("player_handler") as PlayerHandler
			if player_handler:
				player_handler.draw_cards(card)
				relic_ui.flash()
				num_ayudas=0
	
	

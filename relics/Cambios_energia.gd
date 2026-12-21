extends Relic

@export var change_required := 1
@export var energia_extra := 1

var relic_ui: RelicUI
var change_this_turn: int

		
func initialize_relic(owner: RelicUI) -> void:
	relic_ui = owner
	Events.cambiar_enemigo.connect(_on_enemy_swich)
	Events.map_exited.connect(_on_map_exited)
	


func deactivate_relic(_owner: RelicUI) -> void:
	Events.cambiar_enemigo.disconnect(_on_map_exited)
	Events.map_exited.disconnect(_on_map_exited)


func _on_map_exited(_room: Room) -> void:
	change_this_turn = 0


func _on_enemy_swich(_enemigo: Enemy) -> void:
	change_this_turn += 1
	
	if change_this_turn < change_required:
		return
	
	change_this_turn = 0
	var run := relic_ui.get_tree().get_first_node_in_group("run")
	if run:
		run.character.mana += energia_extra
		relic_ui.flash()
	

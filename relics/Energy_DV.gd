extends Relic

@export var energy_bonus := 1
@export var applications_required := 3

var relic_ui: RelicUI
var applications_count := 0


func initialize_relic(owner: RelicUI) -> void:
	relic_ui = owner
	Events.enemy_weak_and_exposed.connect(_on_enemy_weak_and_exposed)
	Events.battle_over_screen_requested.connect(_on_battle_over)


func deactivate_relic(_owner: RelicUI) -> void:
	Events.enemy_weak_and_exposed.disconnect(_on_enemy_weak_and_exposed)
	Events.battle_over_screen_requested.disconnect(_on_battle_over)


func _on_enemy_weak_and_exposed(_enemy: Enemy) -> void:
	applications_count += 1
	
	if applications_count < applications_required:
		return
	
	applications_count = 0
	
	var player_handler := relic_ui.get_tree().get_first_node_in_group("player_handler") as PlayerHandler
	
	if player_handler:
		player_handler.character.mana += energy_bonus
		relic_ui.flash()


func _on_battle_over(_text: String, _type: BattleOverPanel.Type) -> void:
	applications_count = 0

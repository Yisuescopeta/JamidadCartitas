extends Relic

@export var block_bonus := 3
var relic_ui: RelicUI



func initialize_relic(owner: RelicUI) -> void:
	relic_ui = owner
	Events.enemy_weak_and_exposed.connect(_on_enemy_weak_and_exposed)


func deactivate_relic(_owner: RelicUI) -> void:
	Events.enemy_weak_and_exposed.disconnect(_on_enemy_weak_and_exposed)



func _on_enemy_weak_and_exposed(_enemy: Enemy) -> void:
	var player := relic_ui.get_tree().get_nodes_in_group("player")
	var block_effect := BlockEffect.new()
	block_effect.amount = block_bonus
	block_effect.execute(player)
	
	relic_ui.flash()

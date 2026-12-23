class_name Enemy
extends Area2D

const ARROW_OFFSET := 5
const WHITE_SPRITE_MATERIAL := preload("res://art/white_sprite_material.tres")

@export var stats: EnemyStats : set = set_enemy_stats
@export var escudo_frontal := false

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var arrow: Sprite2D = $Arrow
@onready var stats_ui: StatsUI = $StatsUI
@onready var intent_ui: IntentUI = $IntentUI
@onready var status_handler: StatusHandler = $StatusHandler
@onready var modifier_handler: ModifierHandler = $ModifierHandler
@onready var posicion_inicial: Vector2 = position

var esta_en_b := false
var enemy_action_picker: EnemyActionPicker
var current_action: EnemyAction : set = set_current_action
var num_changes=0




func _ready() -> void:
	status_handler.status_owner = self
	
	var damage_modifier := modifier_handler.get_modifier(Modifier.Type.DMG_DEALT)
	
	if damage_modifier:
		damage_modifier.child_order_changed.connect(update_intent, CONNECT_DEFERRED)
	


func set_current_action(value: EnemyAction) -> void:
	current_action = value
	update_intent()


func set_enemy_stats(value: EnemyStats) -> void:
	stats = value.create_instance()
	
	if not stats.stats_changed.is_connected(update_stats):
		stats.stats_changed.connect(update_stats)
		stats.stats_changed.connect(update_action)
	
	update_enemy()


func setup_ai() -> void:
	if enemy_action_picker:
		enemy_action_picker.queue_free()
		
	var new_action_picker := stats.ai.instantiate() as EnemyActionPicker
	add_child(new_action_picker)
	enemy_action_picker = new_action_picker
	enemy_action_picker.enemy = self


func update_stats() -> void:
	stats_ui.update_stats(stats)


func update_action() -> void:
	if not enemy_action_picker:
		return
	
	if not current_action:
		current_action = enemy_action_picker.get_action()
		return
	
	var new_conditional_action := enemy_action_picker.get_first_conditional_action()
	if new_conditional_action and current_action != new_conditional_action:
		current_action = new_conditional_action


func update_enemy() -> void:
	if not stats is Stats: 
		return
	if not is_inside_tree(): 
		await ready
	
	sprite_2d.texture = stats.art
	if escudo_frontal:
		sprite_2d.flip_h = not esta_en_b
	
	arrow.position = Vector2.RIGHT * (sprite_2d.get_rect().size.x / 2 + ARROW_OFFSET)
	setup_ai()
	update_stats()


func update_intent() -> void:
	if current_action:
		current_action.update_intent_text()
		intent_ui.update_intent(current_action.intent)


func do_turn() -> void:
	stats.block = 0
	
	if not current_action:
		return
	
	current_action.perform_action()


func take_damage(damage: int, which_modifier: Modifier.Type, retiene:bool=false) -> void:
	if stats.health <= 0:
		return

	var golpe := modifier_handler.get_modified_value(damage, which_modifier)

	if escudo_frontal:
		var vida_antes := stats.health
		stats.take_damage(golpe)

		if stats.health == vida_antes:
			return

		if stats.health > 0 and !retiene:
			Events.cambiar_enemigo.emit(self)

	sprite_2d.material = WHITE_SPRITE_MATERIAL

	var tween := create_tween()

	tween.tween_callback(
		Shaker.shake.bind(sprite_2d if escudo_frontal else self, 16, 0.15)
	)

	if not escudo_frontal:
		tween.tween_callback(stats.take_damage.bind(golpe))

	tween.tween_interval(0.17)

	tween.finished.connect(
		func():
			sprite_2d.material = null

			if stats.health <= 0:
				if not is_queued_for_deletion():
					Events.enemy_died.emit(self)
					queue_free()

			elif not escudo_frontal and !retiene:
				Events.cambiar_enemigo.emit(self)
	)
	


func _on_area_entered(_area: Area2D) -> void:
	arrow.show()


func _on_area_exited(_area: Area2D) -> void:
	arrow.hide()

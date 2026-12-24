class_name MapRoom
extends Area2D

signal clicked(room: Room)
signal selected(room: Room)
signal room_selected_mirrored(room: Room)

const ICONS := {
	Room.Type.NOT_ASSIGNED: [null, Vector2.ONE],
	Room.Type.MONSTER: [preload("res://art/map_sprites/fight.png")],
	Room.Type.TREASURE: [preload("res://art/map_sprites/bounty.png")],
	Room.Type.CAMPFIRE: [preload("res://art/map_sprites/campfire.png")],
	Room.Type.SHOP: [preload("res://art/map_sprites/bounty.png")],
	Room.Type.BOSS: [preload("res://art/map_sprites/boss.png"),],
	Room.Type.EVENT: [preload("res://art/map_sprites/rand.png"),],
}

@onready var sprite_2d: Sprite2D = $Visuals/Sprite2D
@onready var line_2d: Line2D = $Visuals/Line2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var available := false : set = set_available
var room: Room : set = set_room


func set_available(new_value: bool) -> void:
	available = new_value
	
	if available:
		animation_player.play("highlight")
	elif not room.selected:
		animation_player.play("RESET")


func set_room(new_data: Room) -> void:
	room = new_data
	position = room.position
	line_2d.rotation_degrees = randi_range(0, 360)
	sprite_2d.texture = ICONS[room.type][0]

func show_selected() -> void:
	line_2d.modulate = Color.WHITE
	


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if not available or not event.is_action_pressed("left_mouse"):
		return

	room.selected = true
	if room.mirror_room != null:
		room.mirror_room.selected = true
		room_selected_mirrored.emit(room)
	
	clicked.emit(room)
	animation_player.play("select")


# Called by the AnimationPLayer when the 
# "select" animation finishes.
func _on_map_room_selected() -> void:
	selected.emit(room)

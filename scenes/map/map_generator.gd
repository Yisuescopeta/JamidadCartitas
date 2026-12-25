class_name MapGenerator
extends Node

const X_DIST := 30
const Y_DIST := 25
const PLACEMENT_RANDOMNESS := 5
const FLOORS:int = 29
const MAP_WIDTH := 7
const PATHS := 6
const MONSTER_ROOM_WEIGHT := 12.0
const EVENT_ROOM_WEIGHT := 5.0
const SHOP_ROOM_WEIGHT := 2.5
const CAMPFIRE_ROOM_WEIGHT := 4.0
const MAX_FLOORS := 28 

@export var battle_stats_pool: BattleStatsPool
@export var event_room_pool: EventRoomPool
var used_events:=[]

var random_room_type_weights = {
	Room.Type.MONSTER: 0.0,
	Room.Type.CAMPFIRE: 0.0,
	Room.Type.SHOP: 0.0,
	Room.Type.EVENT: 0.0
}
var random_room_type_total_weight := 0
var map_data: Array[Array]


func generate_map() -> Array[Array]:
	map_data = _generate_initial_grid()
	var starting_points := _get_random_starting_points()
	
		
	for j in starting_points:
		var current_j := j
		for i in FLOORS/2 - 1:
			current_j = _setup_connection(i, current_j)
			
	
	battle_stats_pool.setup()
	
	_setup_boss_room()
	_setup_random_room_weights()
	_setup_room_types()
	
	return map_data



func _generate_initial_grid() -> Array[Array]:
	var total_rows := MAX_FLOORS + 1
	var result: Array[Array] = []
	result.resize(total_rows)
	for r in total_rows:
		var row_arr: Array[Room] = []
		row_arr.resize(MAP_WIDTH)
		result[r] = row_arr

	var boss_row := MAX_FLOORS / 2 # 14

	for i in range(boss_row + 1):
		var mirror_i := MAX_FLOORS - i
		for j in MAP_WIDTH:
			var offset := Vector2(randf(), randf()) * PLACEMENT_RANDOMNESS

			var current_room := Room.new()
			current_room.position = Vector2(j * X_DIST, i * -Y_DIST) + offset
			current_room.row = i
			current_room.column = j
			current_room.next_rooms = []

			# Boss room has a non-random Y
			if i == boss_row:
				current_room.position.y = i * -Y_DIST

			result[i][j] = current_room

			if mirror_i != i:
				var mirrowed_room: Room = current_room.duplicate()
				mirrowed_room.row = mirror_i
				mirrowed_room.position = Vector2(j * X_DIST, mirror_i * -Y_DIST) + offset
				mirrowed_room.next_rooms = []
				current_room.mirror_room=mirrowed_room
				mirrowed_room.mirror_room=current_room
				result[mirror_i][j] = mirrowed_room

	return result


func _get_random_starting_points() -> Array[int]:
	var y_coordinates: Array[int]
	var unique_points: int = 0
	
	while unique_points < 2:
		unique_points = 0
		y_coordinates = []

		for i in PATHS:
			var starting_point := randi_range(0, MAP_WIDTH - 1)
			if not y_coordinates.has(starting_point):
				unique_points += 1
			
			y_coordinates.append(starting_point)
		
	return y_coordinates


func _setup_connection(i: int, j: int) -> int:
	var next_room: Room = null
	var next_mirrowed_room: Room = null
	var current_room := map_data[i][j] as Room
	var mirrowed_room := map_data[MAX_FLOORS-i][j] as Room
	
	while not next_room or _would_cross_existing_path(i, j, next_room):
		var random_j := clampi(randi_range(j - 1, j + 1), 0, MAP_WIDTH - 1)
		next_room = map_data[i + 1][random_j]
		next_mirrowed_room=map_data[MAX_FLOORS-i - 1][random_j]
		
	current_room.next_rooms.append(next_room)
	mirrowed_room.next_rooms.append(next_mirrowed_room) 
	return next_room.column


func _would_cross_existing_path(i: int, j: int, room: Room) -> bool:
	var left_neighbour: Room
	var right_neighbour: Room
	
	# if j == 0, there's no left neighbour
	if j > 0:
		left_neighbour = map_data[i][j - 1]
	# if j == MAP_WIDTH - 1, there's no right neighbour
	if j < MAP_WIDTH - 1:
		right_neighbour = map_data[i][j + 1]
	
	# can't cross in right dir if right neighbour goes to left
	if right_neighbour and room.column > j:
		for next_room: Room in right_neighbour.next_rooms:
			if next_room.column < room.column:
				return true
	
	# can't cross in left dir if left neighbour goes to right
	if left_neighbour and room.column < j:
		for next_room: Room in left_neighbour.next_rooms:
			if next_room.column > room.column:
				return true
	
	return false


func _setup_boss_room() -> void:
	var middle := floori(MAP_WIDTH * 0.5)
	var boss_room := map_data[14][middle] as Room
	
	for j in MAP_WIDTH:
		var current_room = map_data[14- 2][j] as Room
		if !current_room.next_rooms.is_empty():
			for room in current_room.next_rooms:
				var mirroed_room=map_data[14+1][room.column]
				room.next_rooms = [] as Array[Room]
				mirroed_room.next_rooms = [] as Array[Room]
				room.next_rooms.append(boss_room)
				mirroed_room.next_rooms.append(boss_room)
			
		
	boss_room.type = Room.Type.BOSS
	boss_room.battle_stats = battle_stats_pool.get_random_battle_for_tier(2)


func _setup_random_room_weights() -> void:
	random_room_type_weights[Room.Type.MONSTER] = MONSTER_ROOM_WEIGHT
	random_room_type_weights[Room.Type.CAMPFIRE] = MONSTER_ROOM_WEIGHT + CAMPFIRE_ROOM_WEIGHT
	random_room_type_weights[Room.Type.SHOP] = MONSTER_ROOM_WEIGHT + CAMPFIRE_ROOM_WEIGHT + SHOP_ROOM_WEIGHT
	random_room_type_weights[Room.Type.EVENT] = random_room_type_weights[Room.Type.SHOP] + EVENT_ROOM_WEIGHT
	
	random_room_type_total_weight = random_room_type_weights[Room.Type.EVENT]


func _setup_room_types() -> void:
	# first floor is always a battle
	for room: Room in map_data[0]:
		if room.next_rooms.size() > 0:
				var mirrowed_room: Room=map_data[MAX_FLOORS][room.column]
				room.type = Room.Type.MONSTER
				var battle_stats=battle_stats_pool.get_random_battle_for_tier(0)
				room.battle_stats = battle_stats
				mirrowed_room.type =Room.Type.MONSTER
				mirrowed_room.battle_stats = battle_stats

	# 9th floor is always a treasure
	for room: Room in map_data[8]:
		if room.next_rooms.size() > 0:
				var mirrowed_room: Room=map_data[MAX_FLOORS-8][room.column]
				room.type = Room.Type.TREASURE
				mirrowed_room.type =Room.Type.TREASURE
				
	# last floor before the boss is always a campfire
	for room: Room in map_data[13]:
		if room.next_rooms.size() > 0:
				var mirrowed_room: Room=map_data[15][room.column]
				room.type = Room.Type.CAMPFIRE
				mirrowed_room.type=Room.Type.CAMPFIRE
	
	# rest of rooms
	for current_floor in map_data:
		for room: Room in current_floor:
			for next_room: Room in room.next_rooms:
				if next_room.type == Room.Type.NOT_ASSIGNED:
					_set_room_randomly(next_room)


func _set_room_randomly(room_to_set: Room) -> void:
	var campfire_below_4 := true
	var consecutive_campfire := true
	var consecutive_shop := true
	var campfire_on_13 := true
	
	var mirrowed_room:Room=map_data[MAX_FLOORS-room_to_set.row][room_to_set.column]
	
	var type_candidate: Room.Type
	
	while campfire_below_4 or consecutive_campfire or consecutive_shop or campfire_on_13:
		type_candidate = _get_random_room_type_by_weight()
		
		var is_campfire := type_candidate == Room.Type.CAMPFIRE
		var has_campfire_parent := _room_has_parent_of_type(room_to_set, Room.Type.CAMPFIRE)
		var is_shop := type_candidate == Room.Type.SHOP
		var has_shop_parent := _room_has_parent_of_type(room_to_set, Room.Type.SHOP)
		
		campfire_below_4 = is_campfire and room_to_set.row < 3
		consecutive_campfire = is_campfire and has_campfire_parent
		consecutive_shop = is_shop and has_shop_parent
		campfire_on_13 = is_campfire and room_to_set.row == 12
		
	room_to_set.type = type_candidate
	mirrowed_room.type= type_candidate
	

	if type_candidate == Room.Type.MONSTER:
		var tier_for_monster_rooms := 0
		
		if room_to_set.row > 7:
			tier_for_monster_rooms = 1
			
		var battle_stats=battle_stats_pool.get_random_battle_for_tier(tier_for_monster_rooms)
		room_to_set.battle_stats = battle_stats
		mirrowed_room.battle_stats=battle_stats
	
	if type_candidate == Room.Type.EVENT:
		
		var event_scene=event_room_pool.get_random()
		print(event_room_pool.event_rooms.size())
		while used_events.has(event_scene) and used_events.size()<event_room_pool.event_rooms.size():
			event_scene=event_room_pool.get_random()
		room_to_set.event_scene = event_scene
		mirrowed_room.event_scene=event_scene
		used_events.append(event_scene)
		if used_events.size()>=event_room_pool.event_rooms.size():
			used_events.clear()


func _room_has_parent_of_type(room: Room, type: Room.Type) -> bool:
	var parents: Array[Room] = []
	# left parent
	if room.column > 0 and room.row > 0:
		var parent_candidate := map_data[room.row - 1][room.column - 1] as Room
		if parent_candidate.next_rooms.has(room):
			parents.append(parent_candidate)
	# parent below
	if room.row > 0:
		var parent_candidate := map_data[room.row - 1][room.column] as Room
		if parent_candidate.next_rooms.has(room):
			parents.append(parent_candidate)
	# right parent
	if room.column < MAP_WIDTH-1 and room.row > 0:
		var parent_candidate := map_data[room.row - 1][room.column + 1] as Room
		if parent_candidate.next_rooms.has(room):
			parents.append(parent_candidate)
	
	for parent: Room in parents:
		if parent.type == type:
			return true
	
	return false


func _get_random_room_type_by_weight() -> Room.Type:
	var roll := randf_range(0.0, random_room_type_total_weight)
	
	for type: Room.Type in random_room_type_weights:
		if random_room_type_weights[type] > roll:
			return type
	
	return Room.Type.MONSTER

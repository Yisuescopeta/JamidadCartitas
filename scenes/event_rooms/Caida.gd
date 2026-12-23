extends EventRoom

@onready var skip_button: EventRoomButton = %SkipButton


func setup() -> void:
	skip_button.event_button_callback = perder_recursos


func perder_recursos() -> void:
	character_stats_arriba.health = maxi(1, character_stats_arriba.health - 5)
	character_stats.health = maxi(1, character_stats.health - 5)
	run_stats.gold = maxi(0, run_stats.gold - 30)

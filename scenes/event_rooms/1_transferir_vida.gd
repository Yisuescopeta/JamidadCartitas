extends EventRoom

@onready var arriba_button: EventRoomButton = %ArribaButton
@onready var abajo_button: EventRoomButton = %AbajoButton
@onready var skip_button: EventRoomButton = %SkipButton


func setup() -> void:
	arriba_button.disabled = character_stats_arriba.health <= 5
	abajo_button.disabled = character_stats.health <= 5

	skip_button.visible = arriba_button.disabled and abajo_button.disabled

	arriba_button.event_button_callback = sacrificar_arriba
	abajo_button.event_button_callback = sacrificar_abajo


func sacrificar_arriba() -> void:
	character_stats_arriba.health -= 5
	character_stats.heal(10)


func sacrificar_abajo() -> void:
	character_stats.health -= 5
	character_stats_arriba.heal(10)

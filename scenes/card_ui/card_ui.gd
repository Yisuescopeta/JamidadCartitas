class_name CardUI
extends Control

signal reparent_requested(which_card_ui: CardUI)

const BASE_STYLEBOX := preload("res://scenes/card_ui/card_base_stylebox.tres")
const DRAG_STYLEBOX := preload("res://scenes/card_ui/card_drag_stylebox.tres")
const HOVER_STYLEBOX := preload("res://scenes/card_ui/card_hover_stylebox.tres")

@export var player_modifiers: ModifierHandler
@export var card: Card : set = _set_card
@export var char_stats: CharacterStats : set = _set_char_stats

@onready var descripcion: RichTextLabel = $CardVisuals/Descripcion
@onready var card_visuals: CardVisuals = $CardVisuals
@onready var drop_point_detector: Area2D = $DropPointDetector
@onready var card_state_machine: CardStateMachine = $CardStateMachine
@onready var targets: Array[Node] = []
@export_group("Animación de carta")

@export var escala_hover: float = 2.5
@export var elevacion_hover: float = 16.0
@export var duracion_hover: float = 0.15

var hover_tween: Tween


var original_index := 0
var parent: Control
var tween: Tween
var playable := true : set = _set_playable
var disabled := true


func _ready() -> void:
	Events.card_aim_started.connect(_on_card_drag_or_aiming_started)
	Events.card_drag_started.connect(_on_card_drag_or_aiming_started)
	Events.card_drag_ended.connect(_on_card_drag_or_aim_ended)
	Events.card_aim_ended.connect(_on_card_drag_or_aim_ended)
	card_state_machine.init(self)


func _input(event: InputEvent) -> void:
	card_state_machine.on_input(event)

	if event is InputEventMouseMotion:
		var estado := card_state_machine.current_state

		if estado and estado.state in [CardState.State.DRAGGING, CardState.State.AIMING]:
			actualizar_coste()


func animate_to_position(new_position: Vector2, duration: float) -> void:
	tween = create_tween().set_trans(Tween.TRANS_CIRC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", new_position, duration)


func play(aliado: Player = null) -> void:
	if card and card.play(targets, char_stats, player_modifiers, aliado):
		queue_free()


func get_active_enemy_modifiers() -> ModifierHandler:
	if targets.is_empty() or targets.size() > 1 or not targets[0] is Enemy:
		return null
	
	return targets[0].modifier_handler


func is_hovered() -> bool:
	var rect := Rect2(Vector2.ZERO, self.size)
	return rect.has_point(get_local_mouse_position())

func actualizar_descripcion() -> String:
	var valores: Array = card.get_default_tooltip()

	var valores_actualizados: Array = card.get_updated_tooltip(player_modifiers,get_active_enemy_modifiers())

	if card.usar_valor_actualizado and not valores_actualizados.is_empty() and not valores.is_empty():
		valores[0] = valores_actualizados[0]
	else:
		valores.append_array(valores_actualizados)

	var partes := card.tooltip_text.split("%s")
	var texto := partes[0]

	for i in range(1, partes.size()):
		if i - 1 < valores.size():
			texto += str(valores[i - 1])
		else:
			texto += "?"

		texto += partes[i]

	descripcion.text = texto

	return texto


func request_tooltip() -> void:
	var texto := actualizar_descripcion()
	Events.card_tooltip_requested.emit(texto)

func _on_gui_input(event: InputEvent) -> void:
	card_state_machine.on_gui_input(event)


func _on_mouse_entered() -> void:
	card_state_machine.on_mouse_entered()


func _on_mouse_exited() -> void:
	card_state_machine.on_mouse_exited()


func _set_card(value: Card) -> void:
	if not is_node_ready():
		await ready

	card = value
	card_visuals.card = card


func _set_playable(value: bool) -> void:
	playable = value
	if not playable:
		card_visuals.cost.add_theme_color_override("font_color", Color.RED)
		card_visuals.art.modulate = Color(1, 1, 1, 0.5)
	else:
		card_visuals.cost.remove_theme_color_override("font_color")
		card_visuals.art.modulate = Color(1, 1, 1, 1)


func _set_char_stats(value: CharacterStats) -> void:
	char_stats = value
	char_stats.stats_changed.connect(_on_char_stats_changed)
	_on_char_stats_changed()


func _on_drop_point_detector_area_entered(area: Area2D) -> void:
	if not targets.has(area):
		targets.append(area)


func _on_drop_point_detector_area_exited(area: Area2D) -> void:
	targets.erase(area)


func _on_card_drag_or_aiming_started(used_card: CardUI) -> void:
	if used_card == self:
		return
	
	disabled = true


func _on_card_drag_or_aim_ended(_card: CardUI) -> void:
	disabled = false
	playable = char_stats.can_play_card(card)
	card_visuals.cost.text = str(card.cost)


func _on_char_stats_changed() -> void:
	playable = char_stats.can_play_card(card)
	
func ampliar_carta() -> void:
	if hover_tween:
		hover_tween.kill()

	actualizar_descripcion()

	card_visuals.pivot_offset = Vector2(card_visuals.size.x / 2,card_visuals.size.y)

	z_index = 20

	hover_tween = create_tween()
	hover_tween.set_parallel(true)
	hover_tween.set_trans(Tween.TRANS_BACK)
	hover_tween.set_ease(Tween.EASE_OUT)

	hover_tween.tween_property(card_visuals,"scale",Vector2.ONE * escala_hover,duracion_hover)

	hover_tween.tween_property(card_visuals,"position",Vector2(0, -elevacion_hover),duracion_hover)

func reducir_carta(inmediato: bool = false) -> void:
	if hover_tween:
		hover_tween.kill()

	z_index = 0

	if inmediato:
		card_visuals.scale = Vector2.ONE
		card_visuals.position = Vector2.ZERO
		return

	hover_tween = create_tween()
	hover_tween.set_parallel(true)
	hover_tween.set_trans(Tween.TRANS_QUAD)
	hover_tween.set_ease(Tween.EASE_OUT)

	hover_tween.tween_property(card_visuals,"scale",Vector2.ONE,0.10)

	hover_tween.tween_property(card_visuals,"position",Vector2.ZERO,0.10)

func ajustar_texto() -> void:
	var tamano := 18

	descripcion.add_theme_font_size_override("normal_font_size",tamano)

	while descripcion.get_content_height() > descripcion.size.y \
			and tamano > 11:

		tamano -= 1

		descripcion.add_theme_font_size_override("normal_font_size",tamano)

func actualizar_coste() -> void:
	var aliado: Player = $CardStateMachine/CardReleasedState.aliado_bajo_el_cursor()

	var coste := card.cost

	if aliado != null:
		var batalla := aliado.get_parent() as Battle
		var propietario: Player = batalla.jugador_por_propietario.get(card.dueno)

		if aliado != propietario:
			coste += card.costeExtra

	card_visuals.cost.text = str(coste)

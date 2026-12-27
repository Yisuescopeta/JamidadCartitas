class_name CardMenuUI
extends CenterContainer

signal tooltip_requested(card: Card)

const BASE_STYLEBOX := preload("res://scenes/card_ui/card_base_stylebox.tres")
const HOVER_STYLEBOX := preload("res://scenes/card_ui/card_hover_stylebox.tres")

@export var card: Card : set = set_card

@onready var visuals: CardVisuals = $Visuals
var hover_tween: Tween
var animar_hover := true

func _on_visuals_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("left_mouse"):
		tooltip_requested.emit(card)


func _on_visuals_mouse_exited() -> void:
	if not animar_hover:
		return

	if hover_tween:
		hover_tween.kill()

	z_index = 0

	hover_tween = create_tween()
	hover_tween.set_trans(Tween.TRANS_QUAD)
	hover_tween.set_ease(Tween.EASE_OUT)

	hover_tween.tween_property(visuals, "scale", Vector2.ONE, 0.10)


func _on_visuals_mouse_entered() -> void:
	if not animar_hover:
		return

	if hover_tween:
		hover_tween.kill()

	visuals.pivot_offset = Vector2(visuals.size.x / 2,visuals.size.y * 0.8)

	z_index = 20

	hover_tween = create_tween()
	hover_tween.set_trans(Tween.TRANS_BACK)
	hover_tween.set_ease(Tween.EASE_OUT)

	hover_tween.tween_property(visuals, "scale", Vector2(1.7, 1.7), 0.15)
	
	MusicPlayer.play_hover_card_effect()


func set_card(value: Card) -> void:
	if not is_node_ready():
		await ready

	card = value
	visuals.card = card
	mostrar_descripcion(self)

func mostrar_descripcion(ui: CardMenuUI) -> void:
	var descripcion := ui.visuals.get_node("Descripcion") as RichTextLabel
	var carta := ui.card

	var valores := carta.get_default_tooltip()
	var texto := carta.tooltip_text

	# Eliminar los valores adicionales de combate antiguos.
	if texto.count("%s") > valores.size() and texto.contains(" ("):
		texto = texto.get_slice(" (", 0) + "[/center]"

	var partes := texto.split("%s")
	texto = partes[0]

	for i in range(1, partes.size()):
		if i - 1 < valores.size():
			texto += str(valores[i - 1])

		texto += partes[i]

	descripcion.text = texto

	var tamano := 18

	descripcion.add_theme_font_size_override("normal_font_size", tamano)

	while descripcion.get_content_height() > descripcion.size.y and tamano > 11:
		tamano -= 1
		descripcion.add_theme_font_size_override("normal_font_size", tamano)

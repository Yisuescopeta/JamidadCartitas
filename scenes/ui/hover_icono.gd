extends Node

@export var aumento := 1.2
@export var duracion := 0.15

@onready var icono := get_parent() as Control

var tween: Tween
var escala_original: Vector2


func _ready() -> void:
	escala_original = icono.scale

	icono.mouse_entered.connect(ampliar)
	icono.mouse_exited.connect(restaurar)

	if icono is BaseButton:
		icono.pressed.connect(restaurar)


func ampliar() -> void:
	if icono is BaseButton and icono.disabled:
		return

	icono.pivot_offset = icono.size / 2
	icono.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	animar(escala_original * aumento)


func restaurar() -> void:
	icono.mouse_default_cursor_shape = Control.CURSOR_ARROW
	animar(escala_original)


func animar(destino: Vector2) -> void:
	if tween:
		tween.kill()

	tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(icono, "scale", destino, duracion)

extends Node

enum Tipo {
	RESPIRACION,
	FLOTACION,
	BALANCEO,
	LLAMA
}

@export_group("Configuración")
@export var activado := true
@export var tipo: Tipo = Tipo.RESPIRACION
@export_range(0.1, 10.0, 0.1) var duracion := 2.0
@export_range(0.0, 0.3, 0.005) var intensidad := 0.04
@export_range(0.0, 10.0, 0.1) var altura := 2.0
@export_range(0.0, 15.0, 0.1) var rotacion := 2.0
@export var inicio_aleatorio := true

@export_group("Segunda fase")
@export var textura_enfadada: Texture2D
@export var velocidad_enfadada := 2.0

@onready var sprite := get_parent() as Sprite2D

var escala_original: Vector2
var offset_original: Vector2
var rotacion_original: float
var tween: Tween


func _ready() -> void:
	if not activado or not sprite:
		return

	escala_original = sprite.scale
	offset_original = sprite.offset
	rotacion_original = sprite.rotation

	var inicio := randf() * TAU if inicio_aleatorio else 0.0

	tween = create_tween().set_loops()
	tween.tween_method(animar, inicio, inicio + TAU, duracion)

	sprite.texture_changed.connect(actualizar_velocidad)
	actualizar_velocidad()


func animar(fase: float) -> void:
	if not sprite.texture:
		return

	var onda := sin(fase)

	match tipo:
		Tipo.RESPIRACION:
			respirar(onda)

		Tipo.FLOTACION:
			flotar(onda, fase)

		Tipo.BALANCEO:
			respirar(onda)
			sprite.rotation = rotacion_original + deg_to_rad(rotacion) * sin(fase)

		Tipo.LLAMA:
			llama(onda, fase)


func respirar(onda: float) -> void:
	var factor := 1.0 + intensidad * onda

	sprite.scale.y = escala_original.y * factor
	sprite.scale.x = escala_original.x * (1.0 - intensidad * onda * 0.4)

	var mitad := sprite.texture.get_height() * 0.5

	sprite.offset.y = (offset_original.y + mitad) / factor - mitad


func flotar(onda: float, fase: float) -> void:
	sprite.offset.y = offset_original.y + onda * altura / escala_original.y

	sprite.rotation = rotacion_original + deg_to_rad(rotacion) * cos(fase)


func llama(onda: float, fase: float) -> void:
	var movimiento := onda * 0.7 + sin(fase * 3.0) * 0.3

	respirar(movimiento)

	sprite.rotation = rotacion_original + deg_to_rad(rotacion) * sin(fase * 2.0)


func actualizar_velocidad() -> void:
	if textura_enfadada and sprite.texture == textura_enfadada:
		tween.set_speed_scale(velocidad_enfadada)
	else:
		tween.set_speed_scale(1.0)
